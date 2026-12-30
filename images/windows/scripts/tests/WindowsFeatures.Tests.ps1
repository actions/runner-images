Describe "WindowsFeatures" {
    $windowsFeatures = (Get-ToolsetContent).windowsFeatures
    $testCases = $windowsFeatures | ForEach-Object { @{ Name = $_.name; OptionalFeature = $_.optionalFeature } }

    It "Windows Feature <Name> is installed" -TestCases $testCases {
        if ($OptionalFeature) {
            (Get-WindowsOptionalFeature -Online -FeatureName $Name).State | Should -Be "Enabled"
        } else {
            (Get-WindowsFeature -Name $Name).InstallState | Should -Be "Installed"
        }
    }

    it "Check WSL is on path" {
        (Get-Command -Name 'wsl') | Should -BeTrue
    }

    it "Check WLAN service is stopped" {
        (Get-Service -Name wlansvc).Status | Should -Be "Stopped"
    }
}

Describe "DiskSpace" {
    It "The image has enough disk space" {
        $diskInfo = Get-PSDrive -Name C
        $totalSpaceGB = [math]::Floor(($diskInfo.Used + $diskInfo.Free) / 1GB)
        $freeSpaceGB = [math]::Floor($diskInfo.Free / 1GB)
        Write-Host "  [i] Disk size: ${totalSpaceGB} GB; Free space: ${freeSpaceGB} GB"
        $freeSpaceGB | Should -BeGreaterOrEqual 18
    }
}

Describe "DynamicPorts" {
    It "Test TCP dynamicport start=49152 num=16384" {
        $tcpPorts = Get-NetTCPSetting | Where-Object { $_.SettingName -ne "Automatic" } | Where-Object {
            $_.DynamicPortRangeStartPort -ne 49152 -or $_.DynamicPortRangeNumberOfPorts -ne 16384
        }

        $tcpPorts | Should -BeNullOrEmpty
    }

    It "Test UDP dynamicport start=49152 num=16384" {
        $udpPorts = Get-NetUDPSetting | Where-Object {
            $_.DynamicPortRangeStartPort -ne 49152 -or $_.DynamicPortRangeNumberOfPorts -ne 16384
        }

        $udpPorts | Should -BeNullOrEmpty
    }
}

Describe "GDIProcessHandleQuota" {
    It "The GDIProcessHandleQuota value is 20000" {
        $regPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows"
        $regPath32 = "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Windows"
        (Get-ItemProperty $regPath).GDIProcessHandleQuota | Should -BeExactly 20000
        (Get-ItemProperty $regPath32).GDIProcessHandleQuota | Should -BeExactly 20000
    }
}

Describe "Test Signed Drivers" {
    It "bcdedit testsigning should be Yes" {
        "$(bcdedit)" | Should -Match "testsigning\s+Yes"
    }
}

Describe "PrivacyExperience" -Skip:(-not (Test-IsWin11-Arm64)) {
    It "The privacy settings experience is disabled for all users" {
        $regPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\OOBE"
        Get-ItemPropertyValue -Path $regPath -Name DisablePrivacyExperience | Should -BeExactly 1
        (Get-Item -Path $regPath).GetValueKind("DisablePrivacyExperience") | Should -Be "DWord"
    }
}

Describe "Windows Updates" {
    It "WindowsUpdateDone.txt should exist" {
        "$env:windir\WindowsUpdateDone.txt" | Should -Exist
    }

    $testCases = Get-WindowsUpdateStates | Sort-Object Title | ForEach-Object {
        @{
            Title = $_.Title
            State = $_.State
        }
    }

    It "<Title>" -TestCases $testCases {
        $expect = "Installed"
        if ( $Title -match "Microsoft Defender Antivirus" ) {
            $expect = "Installed", "Failed", "Running"
        }
        if ( $Title -match "MicrosoftWindows.Client.WebExperience" ) {
            $expect = "Installed", "Failed", "Running"
        }
        if ( $Title -match "Microsoft.WidgetsPlatformRuntime" ) {
            $expect = "Installed", "Failed", "Running"
        }
        if ( $Title -match "Microsoft.StartExperiencesApp" ) {
            $expect = "Installed", "Failed", "Running"
        }

        $State | Should -BeIn $expect
    }
}

Describe "PythonAliases" -Skip:(-not (Test-IsWin25-X64)) {
    BeforeAll {
        $task = Get-ScheduledTask -TaskPath "\RunnerImages\" -TaskName "Delete Python aliases"
        $testProfile = "C:\Users\PythonAliasesTest"
        $aliasFolder = "$testProfile\AppData\Local\Microsoft\WindowsApps"
    }

    AfterAll {
        Remove-Item -Path $testProfile -Recurse -Force
    }

    It "The task waits for the installed App Installer version" {
        $appInstaller = Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq "Microsoft.DesktopAppInstaller"
        $task.Triggers.Subscription | Should -BeLike "*`"$($appInstaller.PackageName)`"*"
    }

    It "The task deletes only the Python aliases" {
        "python.exe", "python3.exe", "winget.exe" | ForEach-Object { New-Item -Path "$aliasFolder\$_" -Force }
        $task | Start-ScheduledTask

        $deadline = (Get-Date).AddMinutes(1)
        while ((Get-ChildItem -Path $aliasFolder -Filter "python*") -and (Get-Date) -lt $deadline) {
            Start-Sleep -Seconds 1
        }
        (Get-ChildItem -Path $aliasFolder).Name | Should -Be "winget.exe"
    }
}

Describe "WSL package" -Skip:(Test-IsWin22-X64) {
    It "WSL reports an installed package version" {
        $previousEncoding = $env:WSL_UTF8
        try {
            $env:WSL_UTF8 = "1"
            $output = wsl.exe --version | Out-String
            $LASTEXITCODE | Should -Be 0
            $output | Should -Match "WSL version:\s+\d+\.\d+\.\d+"
        } finally {
            $env:WSL_UTF8 = $previousEncoding
        }
    }
}

Describe "WSL2" -Skip:((Test-IsWin22-X64) -or (Test-IsWin11-Arm64)) {
    It "WSL status should return zero exit code" {
        "wsl --status" | Should -ReturnZeroExitCode
    }
}
