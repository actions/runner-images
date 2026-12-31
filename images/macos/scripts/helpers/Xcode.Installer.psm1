Import-Module "$PSScriptRoot/Common.Helpers.psm1"
Import-Module "$PSScriptRoot/Xcode.Helpers.psm1"

function Install-XcodeVersion {
    param (
        [Parameter(Mandatory)]
        [string] $Version,
        [Parameter(Mandatory)]
        [string] $LinkTo,
        [Parameter(Mandatory)]
        [string] $Sha256Sum
    )

    $xcodeDownloadDirectory = "$env:HOME/Library/Caches/XcodeInstall"
    $xcodeTargetPath = Get-XcodeRootPath -Version $LinkTo
    $xcodeXipDirectory = Invoke-DownloadXcodeArchive -DownloadDirectory $xcodeDownloadDirectory -Version $Version -Sha256Sum $Sha256Sum
    Expand-XcodeXipArchive -DownloadDirectory $xcodeXipDirectory.FullName -TargetPath $xcodeTargetPath
    Remove-Item -Path $xcodeXipDirectory -Force -Recurse
}

function Invoke-DownloadXcodeArchive {
    param (
        [Parameter(Mandatory)]
        [string] $DownloadDirectory,
        [Parameter(Mandatory)]
        [string] $Version,
        [Parameter(Mandatory)]
        [string] $Sha256Sum
    )

    Write-Host "Downloading Xcode $Version"
    $tempXipDirectory = New-Item -Path $DownloadDirectory -Name "Xcode$Version" -ItemType "Directory"
    $xcodeFileName = 'Xcode-{0}.xip' -f $Version
    $xcodeUri = '{0}{1}?{2}'-f ${env:XCODE_INSTALL_STORAGE_URL}, $xcodeFileName, ${env:XCODE_INSTALL_SAS}
    $xcodeFullPath = Join-Path $tempXipDirectory.FullName $xcodeFileName
    Invoke-DownloadWithRetry -Url $xcodeUri -Path $xcodeFullPath | Out-Null

    # Validating checksum
    $xcodeSha256 = Get-FileHash -Path $xcodeFullPath -Algorithm SHA256 | Select-Object -ExpandProperty Hash
    if ($xcodeSha256 -ne $Sha256Sum) {
        throw "Xcode $Version checksum mismatch. Expected: $Sha256Sum, Actual: $xcodeSha256"
    }

    return $tempXipDirectory
}

function Expand-XcodeXipArchive {
    param (
        [Parameter(Mandatory)]
        [string] $DownloadDirectory,
        [Parameter(Mandatory)]
        [string] $TargetPath
    )

    $xcodeXipPath = Get-ChildItem -Path $DownloadDirectory -Filter "Xcode-*.xip" | Select-Object -First 1

    Write-Host "Extracting Xcode from '$xcodeXipPath'"
    Push-Location $DownloadDirectory
    try {
        if ([boolean] (Get-Command 'unxip' -ErrorAction 'SilentlyContinue')) {
            Invoke-ValidateCommand "unxip '$xcodeXipPath'"
        } else {
            Invoke-ValidateCommand "xip -x '$xcodeXipPath'"
        }
    } finally {
        Pop-Location
    }

    if (Test-Path "$DownloadDirectory/Xcode-beta.app") {
        Write-Host "Renaming Xcode-beta.app to Xcode.app"
        Rename-Item -Path "$DownloadDirectory/Xcode-beta.app" -NewName "Xcode.app"
    }

    if (-not (Test-Path "$DownloadDirectory/Xcode.app")) {
        throw "XIP archive '$xcodeXipPath' doesn't contain 'Xcode.app'"
    }

    Write-Host "Moving '$DownloadDirectory/Xcode.app' to '$TargetPath'"
    Move-Item -Path "$DownloadDirectory/Xcode.app" -Destination $TargetPath
}

function Install-XcodeSystemResources {
    param (
        [Parameter(Mandatory)]
        [string] $Version,
        [Parameter(Mandatory)]
        [string] $Sha256Sum,
        [Parameter(Mandatory)]
        [string] $CoreSimulatorVersion
    )

    if (-not $env:XCODE_INSTALL_STORAGE_URL -or -not $env:XCODE_INSTALL_SAS) {
        throw "Xcode archive storage URL and access token are required to install system resources."
    }

    $temporaryDirectory = Join-Path "/tmp" "xcode-system-resources-$([guid]::NewGuid().ToString('N'))"
    New-Item -Path $temporaryDirectory -ItemType Directory | Out-Null
    try {
        $archiveDirectory = Invoke-DownloadXcodeArchive -DownloadDirectory $temporaryDirectory -Version $Version -Sha256Sum $Sha256Sum
        $xcodePath = Join-Path $temporaryDirectory "Xcode.app"
        Expand-XcodeXipArchive -DownloadDirectory $archiveDirectory.FullName -TargetPath $xcodePath
        $packagePath = Join-Path $xcodePath "Contents/Resources/Packages/XcodeSystemResources.pkg"
        if (-not (Test-Path $packagePath)) {
            throw "Xcode $Version does not contain XcodeSystemResources.pkg."
        }

        Invoke-ValidateCommand "/usr/sbin/pkgutil --check-signature '$packagePath'" | Out-Null
        [xml] $packageInfo = (Invoke-ValidateCommand "/usr/bin/tar -xOf '$packagePath' PackageInfo") -join "`n"
        $coreSimulator = $packageInfo.SelectNodes("//bundle[@id='com.apple.CoreSimulator'][@CFBundleVersion]")
        if ($coreSimulator.Count -ne 1 -or $coreSimulator[0].CFBundleVersion -ne $CoreSimulatorVersion) {
            throw "Xcode $Version system resources must contain CoreSimulator $CoreSimulatorVersion."
        }

        # Install the signed package (also CoreDevice and ROCKit), not Xcode 27, which requires macOS 26.6.
        Write-Host "Installing Xcode $Version system resources with CoreSimulator $CoreSimulatorVersion..."
        Invoke-ValidateCommand "sudo /usr/sbin/installer -pkg '$packagePath' -target /"
        $installedVersion = Get-CoreSimulatorVersion
        if ($installedVersion -ne $CoreSimulatorVersion) {
            throw "CoreSimulator version mismatch. Expected: $CoreSimulatorVersion, Actual: $installedVersion"
        }
    } finally {
        Remove-Item -Path $temporaryDirectory -Recurse -Force
    }
}

function Confirm-XcodeIntegrity {
    param (
        [Parameter(Mandatory)]
        [string] $Version
    )

    $XcodeRootPath = Get-XcodeRootPath -Version $Version
    if (Test-XcodeStableRelease -XcodeRootPath $XcodeRootPath) {
        Write-Host "Validating Xcode integrity for '$XcodeRootPath'..."
        Invoke-ValidateCommand "spctl --assess --raw $XcodeRootPath"
    }
}

function Approve-XcodeLicense {
    param (
        [Parameter(Mandatory)]
        [string] $Version
    )

    $os = Get-OSVersion
    $XcodeRootPath = Get-XcodeRootPath -Version $Version
    Write-Host "Approving Xcode license for '$XcodeRootPath'..."
    $xcodeBuildPath = Get-XcodeToolPath -XcodeRootPath $XcodeRootPath -ToolName "xcodebuild"

    if ($os.IsSonoma) {
        Invoke-ValidateCommand -Command "sudo $xcodeBuildPath -license accept" -Timeout 15
    } else {
        Invoke-ValidateCommand -Command "sudo $xcodeBuildPath -license accept"
    }
}

function Install-XcodeAdditionalComponents {
    param (
        [Parameter(Mandatory)]
        [string] $Version
    )

    Write-Host "Installing additional MetalToolchain component for Xcode $Version..."
    $xcodeRootPath = Get-XcodeRootPath -Version $Version
    $xcodeBuildPath = Get-XcodeToolPath -XcodeRootPath $xcodeRootPath -ToolName "xcodebuild"
    Invoke-ValidateCommand -Command "$xcodeBuildPath -downloadComponent MetalToolchain" -RetryCount 3 | Out-Null
}

function Invoke-XcodeRunFirstLaunch {
    param (
        [Parameter(Mandatory)]
        [string] $Version
    )

    Write-Host "Running 'runFirstLaunch' for Xcode $Version..."
    $xcodeRootPath = Get-XcodeToolPath -Version $Version -ToolName "xcodebuild"
    Invoke-ValidateCommand "sudo $xcodeRootPath -runFirstLaunch"
}

function Install-XcodeAdditionalSimulatorRuntimes {
    param (
        [Parameter(Mandatory)]
        [string] $Version,
        [Parameter(Mandatory)]
        [string] $Arch,
        [Parameter(Mandatory)]
        [object] $Runtimes
    )

    Write-Host "Installing Simulator Runtimes for Xcode $Version ..."
    $xcodebuildPath = Get-XcodeToolPath -Version $Version -ToolName 'xcodebuild'
    $validRuntimes = @("iOS", "watchOS", "tvOS")

    # Xcode 27.1+ cannot resolve universal runtimes; let Xcode select the variant.
    $archSuffix = ""
    if ($Version -match '^\d+\.\d+') {
        $xcodeVersion = [version]$matches[0]
        if ($xcodeVersion -ge [version]"26.0" -and $xcodeVersion -lt [version]"27.1") {
            $archSuffix = "-architectureVariant universal"
        }
    }

    # visionOS is only available on arm64
    if ($Arch -eq "arm64") {
        $validRuntimes += "visionOS"
    }

    # Install all runtimes / skip runtimes
    if ($Runtimes -eq "default") {
        Write-Host "Installing all runtimes for Xcode $Version ..."
        Invoke-ValidateCommand -Command "$xcodebuildPath -downloadAllPlatforms $archSuffix" -RetryCount 3 | Out-Null
        return
    } elseif ($Runtimes -eq "none") {
        Write-Host "Skipping runtimes installation for Xcode $Version ..."
        return
    }

    # Convert $Runtimes to hashtable
    if ($Runtimes -is [System.Object[]]) {
        $convertedRuntimes = @{}

        foreach ($entry in $Runtimes) {
            if ($entry -is [PSCustomObject]) {
                $entry = $entry | ConvertTo-Json -Compress | ConvertFrom-Json -AsHashtable
            }
            
            # Copy all keys and values from the entry to the converted runtimes
            foreach ($key in $entry.Keys) {
                if ($convertedRuntimes.ContainsKey($key)) {
                    $convertedRuntimes[$key] += $entry[$key]
                } else {
                    $convertedRuntimes[$key] = $entry[$key]
                }
            }
        }
        $Runtimes = $convertedRuntimes
    }

    # Validate runtimes format
    if ($Runtimes -isnot [System.Collections.Hashtable]) {
        throw "Invalid runtime format for Xcode $(Version): Expected hashtable, got [$($Runtimes.GetType())]"
    }

    # Install runtimes for specified platforms
    foreach ($platform in $validRuntimes) {        
        if (-not $Runtimes.ContainsKey($platform)) {
            Write-Host "No runtimes specified for $platform in the toolset for Xcode $Version, please check the toolset."
            return
        }
        foreach ($platformVersion in $Runtimes[$platform]) {
            switch ($platformVersion) {
                "skip" {
                    Write-Host "Skipping $platform runtimes installation for Xcode $Version ..."
                    continue
                }
                "default" {
                    Write-Host "Installing default $platform runtime for Xcode $Version ..."
                    Invoke-ValidateCommand -Command "$xcodebuildPath -downloadPlatform $platform $archSuffix" -RetryCount 3 | Out-Null
                    continue
                }
                default {
                    # Version might be a semver or a build number
                    if (($platformVersion -match "^\d{1,2}\.\d(\.\d)?$") -or ($platformVersion -match "^[a-zA-Z0-9]{6,8}$")) {
                        Write-Host "Installing $platform $platformVersion runtime for Xcode $Version ..."
                        Invoke-ValidateCommand -Command "$xcodebuildPath -downloadPlatform $platform -buildVersion $platformVersion $archSuffix" -RetryCount 3 | Out-Null
                        continue
                    }
                    throw "$platformVersion is not a valid value for $platform version. Valid values are 'default', or 'skip', or a semver from 0.0 to 99.9.(9), or a build number."
                }
            }
        }
    }
}

function Repair-XcodeSimulatorRuntimes {
    # Some downloaded runtimes can't be mounted as a cryptex after a reboot, so they fall back to a disk-image mount.
    # simdiskimaged later remounts them as a cryptex, which shuts down running simulators (Apple 191574717).
    # Re-register them as plain disk images from their own DMG, so they are never remounted.
    # https://github.com/actions/runner-images/issues/15334
    [array]$builds = Get-XcodeSimulatorRuntimesOnDiskImageFallback | Select-Object -ExpandProperty build -Unique
    if (-not $builds) {
        return
    }

    $dmgDirectory = "$env:HOME/Library/Caches/XcodeInstall"
    New-Item -Path $dmgDirectory -ItemType Directory -Force | Out-Null
    foreach ($build in $builds) {
        Write-Host "Registering simulator runtime $build as a disk image..."
        [array]$registrations = Get-XcodeSimulatorRuntimes | Where-Object { $_.build -eq $build }
        $dmgPath = Invoke-ValidateCommand "sudo find '$($registrations[0].path)' -name '*.dmg' -size +100M" | Select-Object -First 1
        if (-not $dmgPath) {
            throw "Simulator runtime $build has no DMG in '$($registrations[0].path)'"
        }

        # Deleting the runtime also deletes its MobileAsset, so keep a copy of the DMG (an instant APFS clone)
        $dmgCopyPath = "$dmgDirectory/$build.dmg"
        Invoke-ValidateCommand "sudo cp -c '$dmgPath' '$dmgCopyPath'"
        Invoke-ValidateCommand "sudo chown $env:USER '$dmgCopyPath'"

        # simdiskimaged registers the MobileAsset again until its DMG is gone, and adding our copy fails as a duplicate
        # while a registration is left, so keep deleting until neither is left. A delete can be deferred, or remove the
        # registration but keep the MobileAsset (code 30). Apple's advice for the latter is to re-register it with
        # 'scan-and-mount' and delete it again; first give the background purge 30 seconds.
        $retries = 30
        $assetWaits = 0
        while ($true) {
            [array]$registrations = Get-XcodeSimulatorRuntimes | Where-Object { $_.build -eq $build }
            sudo test -e $dmgPath
            $assetLeft = $LASTEXITCODE -eq 0
            if (-not $registrations -and -not $assetLeft) {
                break
            }
            if ($retries-- -eq 0) {
                throw "Simulator runtime $build is still registered ($($registrations.identifier -join ', ')) or its MobileAsset is left ($assetLeft)"
            }
            if ($registrations) {
                $registrations | ForEach-Object { xcrun simctl runtime delete $_.identifier }
            } elseif (++$assetWaits % 3 -eq 0) {
                xcrun simctl runtime scan-and-mount
            }
            Start-Sleep -Seconds 10
        }

        Invoke-ValidateCommand "xcrun simctl runtime add '$dmgCopyPath'"
        Remove-Item -Path $dmgCopyPath -Force
    }

    # Like a VM boot, the restart makes simdiskimaged re-read the registrations and mount the runtimes again
    Invoke-ValidateCommand "sudo launchctl kickstart -k system/com.apple.CoreSimulator.simdiskimaged"
    $retries = 12
    do {
        Start-Sleep -Seconds 10
        $runtimes = Get-XcodeSimulatorRuntimes
        [array]$unfixedBuilds = $builds | Where-Object {
            $build = $_
            [array]$registrations = $runtimes | Where-Object { $_.build -eq $build }
            $registrations.Count -ne 1 -or $registrations[0].kind -ne "Disk Image" -or $registrations[0].state -ne "Ready"
        }
    } while ($unfixedBuilds -and $retries-- -gt 0)

    if ($unfixedBuilds) {
        $registrations = $runtimes | Where-Object { $_.build -in $unfixedBuilds } | ForEach-Object { "$($_.build) $($_.identifier) $($_.kind) $($_.state) $($_.mountPath)" }
        throw "Simulator runtimes $($unfixedBuilds -join ', ') are not registered once as a ready disk image: $($registrations -join '; ')"
    }
}

function Build-XcodeSymlinks {
    param (
        [Parameter(Mandatory)]
        [string] $Version,
        [string[]] $Symlinks
    )

    $sourcePath = Get-XcodeRootPath -Version $Version
    $Symlinks | Where-Object { $_ } | ForEach-Object {
        $targetPath = Get-XcodeRootPath -Version $_
        Write-Host "Creating symlink: '$targetPath' -> '$sourcePath'"
        New-Item -Path $targetPath -ItemType SymbolicLink -Value $sourcePath | Out-Null
    }
}

function Initialize-XcodeLaunchServicesDb {
    param (
        [Parameter(Mandatory)]
        [string] $Version
    )

    $xcodePath = Get-XcodeRootPath -Version $Version
    $lsregister = '/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister'
    Get-ChildItem -Recurse -Filter "*.app" $xcodePath | Foreach-Object { & $lsregister -f $_.FullName}
}

function Build-ProvisionatorSymlink {
    param (
        [Parameter(Mandatory)]
        [string] $Version
    )

    $sourcePath = Get-XcodeRootPath -Version $Version
    $versionInfo = Get-XcodeVersionInfo -XcodeRootPath $sourcePath

    $targetVersion = [SemVer]::Parse($versionInfo.Version).ToString()
    $targetPath = Get-XcodeRootPath -Version $targetVersion
    if ($sourcePath -ne $targetPath) {
        Write-Host "Creating symlink: '$targetPath' -> '$sourcePath'"
        New-Item -Path $targetPath -ItemType SymbolicLink -Value $sourcePath | Out-Null
    }
}

function Set-XcodeDeveloperDirEnvironmentVariables {
    param (
        [Parameter(Mandatory)]
        [string[]] $XcodeList
    )

    $exactVersionsList = $XcodeList | Where-Object { Test-XcodeStableRelease -Version $_ } | ForEach-Object {
        $xcodeRootPath = Get-XcodeRootPath -Version $_
        $xcodeVersionInfo = Get-XcodeVersionInfo -XcodeRootPath $xcodeRootPath
        return @{
            RootPath = $xcodeRootPath
            Version = [SemVer]::Parse($xcodeVersionInfo.Version)
        }
    } | Sort-Object -Property Version -Descending

    $majorVersions = $exactVersionsList.Version.Major | Select-Object -Unique
    $majorVersions | ForEach-Object {
        $majorVersion = $_
        $latestXcodeVersion = $exactVersionsList | Where-Object { $_.Version.Major -eq $majorVersion } | Select-Object -First 1
        $variableName = "XCODE_${_}_DEVELOPER_DIR"
        $variableValue = "$($latestXcodeVersion.RootPath)/Contents/Developer"
        Write-Host "Set ${variableName}=${variableValue}"
        "export ${variableName}=${variableValue}" | Out-File "$env:HOME/.bashrc" -Append
    }
}

function Invoke-ValidateCommand {
    param (
        [Parameter(Mandatory)]
        [string] $Command,
        [Uint] $Timeout = 0,
        [Uint] $RetryCount = 0
    )

    if ($Timeout -eq 0) {
        $interval = 30
        for ($retries = $RetryCount; $retries -ge 0; $retries--) {
            $output = Invoke-Expression -Command $Command
            $exitCode = $LASTEXITCODE
            if ($exitCode -eq 0) {
                return $output
            }

            if ($retries -gt 0) {
                Write-Warning "Command '$Command' has finished with exit code $exitCode"
                Write-Warning "Waiting $interval seconds before retrying (retries left: $retries)..."
                Start-Sleep -Seconds $interval
            }
        }
        throw "Command '$Command' has finished with exit code $exitCode"
    } else {
        $job = $command | Start-Job -ScriptBlock {
            $output = Invoke-Expression -Command $input
            if ($LASTEXITCODE -ne 0) {
                  throw 'Command failed'
            }
            return $output
        }
        $waitObject = $job | Wait-Job -Timeout $Timeout

        if (-not $waitObject) {
             throw "Command '$Command' has timed out"
        }

        if ($waitObject.State -eq 'Failed') {
             throw "Command '$Command' has failed"
        }
        Receive-Job -Job $job
    }
}

function Update-DyldCache {
    param (
        [Parameter(Mandatory)]
        [string] $Version
    )

    Write-Host "Updating dyld shared cache for Xcode $Version ..."
    Switch-Xcode -Version $Version
    Invoke-ValidateCommand "xcrun simctl runtime dyld_shared_cache update --all"
}
