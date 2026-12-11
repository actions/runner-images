Import-Module "$PSScriptRoot/../helpers/Common.Helpers.psm1"
Import-Module "$PSScriptRoot/../helpers/Xcode.Helpers.psm1"
Import-Module "$PSScriptRoot/Helpers.psm1" -DisableNameChecking

$arch = Get-Architecture
$xcodeVersions = (Get-ToolsetContent).xcode.${arch}.versions
$defaultXcode = (Get-ToolsetContent).xcode.default
$latestXcodeVersion = $xcodeVersions | Select-Object -First 1
$os = Get-OSVersion
$systemResources = (Get-ToolsetContent).xcode.$arch.system_resources

if ($systemResources) {
    Describe "CoreSimulator version" {
        It "Installed framework matches the pinned version" -TestCases @(@{ ExpectedVersion = $systemResources.coresimulator_version }) {
            Get-CoreSimulatorVersion | Should -Be $ExpectedVersion
        }
    }

    Describe "Xcode system resources compatibility" {
        $testCases = $xcodeVersions | ForEach-Object { @{ XcodeVersion = $_.link } }
        It "Xcode <XcodeVersion> can enumerate simulators" -TestCases $testCases {
            $developerDirectory = "$(Get-XcodeRootPath -Version $XcodeVersion)/Contents/Developer"
            $result = Get-CommandResult "DEVELOPER_DIR='$developerDirectory' /usr/bin/xcrun simctl list --json"
            $result.ExitCode | Should -Be 0 -Because $result.Output
            $simulators = $result.Output | ConvertFrom-Json -ErrorAction Stop
            $simulators.PSObject.Properties.Name | Should -Contain "devices"
        }
    }
}

Describe "Xcode" {
    $testCases = $xcodeVersions | ForEach-Object {
        @{
            XcodeVersion = $_.link;
            LatestXcodeVersion = $xcodeVersions[0].link;
            Symlinks = $_.symlinks
        }
    }

    Context "Versions" {
        It "<XcodeVersion>" -TestCases $testCases {
            $xcodebuildPath = Get-XcodeToolPath -Version $XcodeVersion -ToolName "xcodebuild"
            "$xcodebuildPath -version" | Should -ReturnZeroExitCode
        }
    }

    Context "Default" {
        $defaultXcodeTestCase = @{ DefaultXcode = $defaultXcode }
        It "Default Xcode is <DefaultXcode>" -TestCases $defaultXcodeTestCase {
            "xcodebuild -version" | Should -ReturnZeroExitCode
            If ($DefaultXcode -ilike "*_*") {
                Write-Host "Composite version detected (beta/RC/preview)"
                $DefaultXcode = $DefaultXcode.split("_")[0]
                If ($DefaultXcode -notlike "*.*") {
                    $DefaultXcode = "${DefaultXcode}.0"
                }
            }
            (Get-CommandResult "xcodebuild -version").Output | Should -BeLike "Xcode ${DefaultXcode}*"
        }

        It "Xcode.app points to default Xcode" -TestCases $defaultXcodeTestCase {
            $xcodeApp = "/Applications/Xcode.app"
            $expectedTarget = Get-XcodeRootPath -Version $DefaultXcode
            $xcodeApp | Should -Exist
            $expectedTarget | Should -Exist
            (Get-Item $xcodeApp).Target | Should -Be $expectedTarget
        }
    }

    Context "Additional tools" {
        It "Xcode <XcodeVersion> tools are installed" -TestCases $testCases {
            $TOOLS_NOT_INSTALLED_EXIT_CODE = 69
            $xcodebuildPath = Get-XcodeToolPath -Version $XcodeVersion -ToolName "xcodebuild"
            $result = Get-CommandResult "$xcodebuildPath -checkFirstLaunchStatus"

            if ($XcodeVersion -ne $LatestXcodeVersion) {
                $result.ExitCode | Should -Not -Be $TOOLS_NOT_INSTALLED_EXIT_CODE
            } else {
                $result.ExitCode | Should -BeIn (0, $TOOLS_NOT_INSTALLED_EXIT_CODE)
            }
        }
    }

    Context "Symlinks" {
        It "Xcode <XcodeVersion> has correct symlinks" -TestCases $testCases {
            $sourcePath = Get-XcodeRootPath -Version $XcodeVersion
            $Symlinks | Where-Object { $_ } | ForEach-Object {
                $targetPath = Get-XcodeRootPath -Version $_
                $targetPath | Should -Exist
                (Get-Item $targetPath).Target | Should -Be $sourcePath
            }
        }
    }

    It "/Applications/Xcode* symlinks are valid" {
        $symlinks = Get-ChildItem "/Applications" -Filter "Xcode*" | Where-Object { $_.LinkType }

        $symlinks.Target | ForEach-Object {
            $_ | Should -Exist
        }
    }
}

Describe "XCODE_DEVELOPER_DIR variables" {
    $exactVersionsList = $xcodeVersions.link | Where-Object { Test-XcodeStableRelease -Version $_ } | ForEach-Object {
        $xcodeRootPath = Get-XcodeRootPath -Version $_
        $xcodeVersionInfo = Get-XcodeVersionInfo -XcodeRootPath $xcodeRootPath
        return @{
            RootPath = $xcodeRootPath
            Version = [SemVer]::Parse($xcodeVersionInfo.Version)
        }
    } | Sort-Object -Property Version -Descending
    $majorVersions = $exactVersionsList.Version.Major | Select-Object -Unique
    $testCases = $majorVersions | ForEach-Object { @{ MajorVersion = $_; VersionsList = $exactVersionsList } }

    It "XCODE_<MajorVersion>_DEVELOPER_DIR" -TestCases $testCases {
        $variableName = "XCODE_${MajorVersion}_DEVELOPER_DIR"
        $actualPath = [System.Environment]::GetEnvironmentVariable($variableName)
        $expectedVersion = $VersionsList | Where-Object { $_.Version.Major -eq $MajorVersion } | Select-Object -First 1
        $expectedPath = "$($expectedVersion.RootPath)/Contents/Developer"
        $actualPath | Should -Exist
        $actualPath | Should -Be $expectedPath
    }
}

Describe "Xcode simulators" {
    $xcodeVersions.link | Where-Object { Test-XcodeStableRelease -Version $_ } | ForEach-Object {
        Context "$_" {
            $testCase = @{ XcodeVersion = $_ }
            It "No duplicates in devices" -TestCases $testCase {
                Switch-Xcode -Version $XcodeVersion
                [array]$devicesList = @(Get-XcodeDevicesList | Where-Object { $_ })
                Write-Host "Devices for $XcodeVersion"
                Write-Host ($devicesList -join "`n")
                Confirm-ArrayWithoutDuplicates $devicesList -Because "Found duplicate device simulators"
            }
        }
    }

    It "All devices have their runtime installed" -Skip:(-not $os.IsGoldenGate) {
        $devices = Get-XcodeSimulatorsInfo -Filter "devices"
        [array]$allDevices = $devices.PSObject.Properties.Value
        $allDevices | Should -Not -BeNullOrEmpty -Because "simctl should list the simulator devices"
        [array]$unavailableDevices = $devices.PSObject.Properties | ForEach-Object {
            $runtime = $_.Name
            $_.Value | Where-Object { $_.isAvailable -ne $true } | ForEach-Object { "$runtime $($_.name): $($_.availabilityError)" }
        }
        $unavailableDevices | Should -BeNullOrEmpty -Because "every simulator runtime should be installed"
    }

    It "No runtime runs from a disk-image fallback mount" -Skip:(-not $os.IsGoldenGate) {
        Get-XcodeSimulatorRuntimes | Should -Not -BeNullOrEmpty -Because "simctl should list the simulator runtimes"
        [array]$fallbackRuntimes = Get-XcodeSimulatorRuntimesOnDiskImageFallback | ForEach-Object { "$($_.runtimeIdentifier) ($($_.build))" }
        $fallbackRuntimes | Should -BeNullOrEmpty -Because "these runtimes get remounted as a cryptex, which shuts down running simulators"
    }

    AfterEach {
        $defaultXcode = (Get-ToolsetContent).xcode.default
        Switch-Xcode -Version $defaultXcode
    }
}
