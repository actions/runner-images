BeforeAll {
    Import-Module "$PSScriptRoot/../JavaVersion.psm1" -Force
}

Describe "Java full version parsing" {
    It "Preserves the patch and build in <Output>" -TestCases @(
        @{ Output = 'openjdk full version "21.0.13.1+2-LTS"'; Expected = "21.0.13.1+2" }
        @{ Output = 'openjdk full version "17.0.21.1+2"'; Expected = "17.0.21.1+2" }
        @{ Output = 'openjdk full version "21.0.13+9-LTS"'; Expected = "21.0.13+9" }
        @{ Output = 'openjdk full version "1.8.0_512-b09"'; Expected = "8.0.512+9" }
    ) {
        ConvertFrom-JavaFullVersion $Output | Should -BeExactly $Expected
    }

    It "Parses the version line among extra output" -TestCases @(
        @{ Output = "Picked up JAVA_TOOL_OPTIONS: -Xmx1g`nopenjdk full version `"21.0.13.1+2-LTS`""; Expected = "21.0.13.1+2" }
        @{ Output = "openjdk full version `"21.0.13.1+2-LTS`"`r`n"; Expected = "21.0.13.1+2" }
        @{ Output = "openjdk full version `"25-beta+3-ea`" "; Expected = "25-beta+3-ea" }
    ) {
        ConvertFrom-JavaFullVersion $Output | Should -BeExactly $Expected
    }

    It "Rejects unrecognized output <Output>" -TestCases @(
        @{ Output = "unknown version" }
        @{ Output = 'openjdk full version "not-a-version"' }
    ) {
        { ConvertFrom-JavaFullVersion $Output } | Should -Throw
    }

    It "Reads the version from the installed Java ignoring stderr noise" -Skip:([Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT) {
        $null = New-Item -ItemType Directory -Path "$TestDrive/jdk/bin"
        $script = "#!/bin/sh`necho 'Picked up JAVA_TOOL_OPTIONS: -Xmx1g' >&2`necho 'openjdk full version `"21.0.13.1+2-LTS`"' >&2`n"
        Set-Content -Path "$TestDrive/jdk/bin/java" -Value $script -NoNewline
        chmod +x "$TestDrive/jdk/bin/java"
        Get-InstalledJavaVersion -JavaHome "$TestDrive/jdk" | Should -BeExactly "21.0.13.1+2"
    }

    It "Fails when Java is missing" {
        { Get-InstalledJavaVersion -JavaHome $TestDrive } | Should -Throw "*Java executable not found*"
    }
}
