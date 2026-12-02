################################################################################
##  File:  Measure-PowerShellStartup.ps1
##  Desc:  Diagnostic only, not for merge. Times new PowerShell processes right after
##         Install-PowerShellModules.ps1 to find why later scripts start ~2 minutes late,
##         then stops the build on purpose.
################################################################################

$ErrorActionPreference = 'Continue'
$powershell = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$modulesRoot = 'C:\Program Files\WindowsPowerShell\Modules'
$parkRoot = 'D:\temp\parked-modules'

function Measure-Child {
    param(
        [string] $Label,
        [string] $Command,
        [switch] $NoProfile
    )

    $arguments = @('-NonInteractive', '-ExecutionPolicy', 'Bypass')
    if ($NoProfile) { $arguments += '-NoProfile' }
    $arguments += @('-Command', $Command)

    $elapsed = Measure-Command { & $powershell @arguments 2>&1 | Out-Null }
    Write-Host ("[timing] {0,7:N1}s  {1}" -f $elapsed.TotalSeconds, $Label)
}

function Measure-StartupSet {
    param([string] $Title)

    Write-Host "---- $Title"
    Measure-Child -Label 'Write-Host (no profile)' -Command 'Write-Host hi' -NoProfile
    Measure-Child -Label 'Write-Host (no profile, repeat)' -Command 'Write-Host hi' -NoProfile
    Measure-Child -Label 'Test-Path (no profile)' -Command 'Test-Path C:\ | Out-Null' -NoProfile
    Measure-Child -Label 'Get-ToolsetContent (no profile)' -Command 'Get-ToolsetContent | Out-Null' -NoProfile
    Measure-Child -Label 'Packer-like wrapper (with profile)' -Command "& { if (Test-Path variable:global:ProgressPreference) { Set-Variable -Name variable:global:ProgressPreference -Value 'SilentlyContinue' }; Get-ToolsetContent | Out-Null }"
}

function Invoke-WithModuleParked {
    param(
        [string] $Pattern,
        [scriptblock] $Action
    )

    $folders = @(Get-ChildItem $modulesRoot -Directory -Filter $Pattern)
    if ($folders.Count -eq 0) {
        Write-Host "---- No module folders match '$Pattern' under $modulesRoot, skipping"
        return
    }

    New-Item -Path $parkRoot -ItemType Directory -Force | Out-Null
    $folders | ForEach-Object { Move-Item -Path $_.FullName -Destination (Join-Path $parkRoot $_.Name) -Force }
    Write-Host "Hidden $($folders.Count) folder(s) matching '$Pattern'"
    try {
        & $Action
    } finally {
        $folders | ForEach-Object { Move-Item -Path (Join-Path $parkRoot $_.Name) -Destination $_.FullName -Force }
    }
}

Write-Host "==== Environment"
Write-Host "PSVersion: $($PSVersionTable.PSVersion)"
Write-Host "PSModulePath (process): $env:PSModulePath"
Write-Host "PSModulePath (machine): $([Environment]::GetEnvironmentVariable('PSModulePath', 'Machine'))"
Write-Host "PSModuleAnalysisCachePath (process): $env:PSModuleAnalysisCachePath"
$cacheFile = 'C:\PSModuleAnalysisCachePath\ModuleAnalysisCache'
if (Test-Path $cacheFile) {
    Write-Host "Module analysis cache size: $((Get-Item $cacheFile).Length) bytes"
}
Get-ChildItem $modulesRoot -Directory | ForEach-Object {
    $versions = (Get-ChildItem $_.FullName -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name) -join ', '
    Write-Host ("module: {0} [{1}]" -f $_.Name, $versions)
}

Write-Host "==== Startup timings"
Measure-StartupSet -Title 'All modules present'
Invoke-WithModuleParked -Pattern 'AWSPowerShell' -Action { Measure-StartupSet -Title 'AWSPowerShell hidden' }
Invoke-WithModuleParked -Pattern 'Microsoft.Graph*' -Action { Measure-StartupSet -Title 'Microsoft.Graph modules hidden' }
Invoke-WithModuleParked -Pattern 'SqlServer' -Action { Measure-StartupSet -Title 'SqlServer hidden' }
Measure-StartupSet -Title 'All modules present again'

Write-Host "==== AWSPowerShell import"
Measure-Child -Label 'Import-Module AWSPowerShell' -Command 'Import-Module AWSPowerShell' -NoProfile
Measure-Child -Label 'Import-Module AWSPowerShell (repeat)' -Command 'Import-Module AWSPowerShell' -NoProfile

Write-Host "==== Signature checks on AWSPowerShell assemblies"
$awsDlls = Get-ChildItem (Join-Path $modulesRoot 'AWSPowerShell') -Recurse -Filter '*.dll' -ErrorAction SilentlyContinue |
    Sort-Object Length -Descending | Select-Object -First 3
foreach ($dll in $awsDlls) {
    $signature = $null
    $elapsed = Measure-Command { $signature = Get-AuthenticodeSignature -FilePath $dll.FullName }
    Write-Host ("[timing] {0,7:N1}s  Get-AuthenticodeSignature {1} -> {2}, signer: {3}" -f $elapsed.TotalSeconds, $dll.Name, $signature.Status, $signature.SignerCertificate.Subject)
}

Write-Host "==== Certificate revocation endpoints"
foreach ($url in @('http://crl3.digicert.com', 'http://crl4.digicert.com', 'http://ocsp.digicert.com', 'http://cacerts.digicert.com', 'http://crl.microsoft.com', 'http://ocsp.msocsp.com')) {
    $result = 'ok'
    $elapsed = Measure-Command {
        try {
            Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30 -Method Head | Out-Null
        } catch {
            $result = $_.Exception.Message
        }
    }
    Write-Host ("[timing] {0,7:N1}s  {1} -> {2}" -f $elapsed.TotalSeconds, $url, $result)
}

Write-Host "==== Diagnostic finished. Stopping the build on purpose; this branch is not meant to produce an image."
exit 1
