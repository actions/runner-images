################################################################################
##  File:  Invoke-Cleanup.ps1
##  Desc:  Cleanup WinSxS, temp, cache and compress some directories
################################################################################

Write-Host "Cleanup WinSxS"
dism.exe /online /Cleanup-Image /StartComponentCleanup /ResetBase
if ($LASTEXITCODE -ne 0) {
    throw "Failed to cleanup WinSxS"
}

Write-Host "Clean up various directories"
@(
    "$env:SystemDrive\Recovery",
    "$env:SystemRoot\logs",
    "$env:SystemRoot\winsxs\manifestcache",
    "$env:SystemRoot\Temp",
    "$env:SystemDrive\Users\$env:INSTALL_USER\AppData\Local\Temp",
    "$env:TEMP",
    "$env:AZURE_CONFIG_DIR\logs",
    "$env:AZURE_CONFIG_DIR\commands",
    "$env:AZURE_CONFIG_DIR\telemetry"
) | ForEach-Object {
    if (Test-Path $_) {
        Write-Host "Removing $_"
        cmd /c "takeown /d Y /R /f $_ 2>&1" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to take ownership of $_"
        }
        cmd /c "icacls $_ /grant:r administrators:f /t /c /q 2>&1" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to grant administrators full control of $_"
        }
        Remove-Item $_ -Recurse -Force -ErrorAction SilentlyContinue | Out-Null
    }
}

# Remove AllUsersAllHosts profile
Remove-Item $profile.AllUsersAllHosts -Force -ErrorAction SilentlyContinue | Out-Null

# Clean yarn and npm cache
cmd /c "yarn cache clean 2>&1" | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "Failed to clean yarn cache"
}

cmd /c "npm cache clean --force 2>&1" | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "Failed to clean npm cache"
}

# SKIP_COMPACTION is set on the last cleanup run, after the first run has already compressed the directories
if ((Test-IsWin25-X64) -and ($env:SKIP_COMPACTION -ne "true")) {
    $directoriesToCompact = @(
        "C:\Program Files (x86)\Android",
        "$env:SystemRoot\assembly",
        "$env:SystemRoot\WinSxS"
    )
    Write-Host "Starting Image slimming process"
    $systemDrive = [System.IO.DriveInfo]::new($env:SystemDrive)
    $freeSpaceBefore = $systemDrive.AvailableFreeSpace
    $start = Get-Date
    $ErrorActionPreviousValue = $ErrorActionPreference
    $ErrorActionPreference = 'SilentlyContinue'
    Invoke-ParallelCompaction -Path $directoriesToCompact
    $ErrorActionPreference = $ErrorActionPreviousValue
    $systemDrive.Refresh()
    $freedGB = [Math]::Round(($systemDrive.AvailableFreeSpace - $freeSpaceBefore) / 1GB, 2)
    Write-Host "The process took a total of $(((Get-Date) - $start).ToString('hh\:mm\:ss')) and freed $freedGB GB"
}
