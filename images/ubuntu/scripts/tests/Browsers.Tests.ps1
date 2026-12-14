Describe "Firefox" -Skip:(-not (Test-ToolsetModuleEnabled "firefox")) {
    It "Firefox" {
        "firefox --version" | Should -ReturnZeroExitCode
    }

    It "Geckodriver" {
        "geckodriver --version" | Should -ReturnZeroExitCode
    }
}

Describe "Chrome" -Skip:((Test-IsArm64) -or -not (Test-ToolsetModuleEnabled "google-chrome")) {
    It "Chrome" {
        "google-chrome --version" | Should -ReturnZeroExitCode
    }

    It "Chrome Driver" {
        "chromedriver --version" | Should -ReturnZeroExitCode
    }

    It "Chrome and Chrome Driver major versions are the same" {
        $chromeMajor = (google-chrome --version).Trim("Google Chrome ").Split(".")[0]
        $chromeDriverMajor = (chromedriver --version).Trim("ChromeDriver ").Split(".")[0]
        $chromeMajor | Should -BeExactly $chromeDriverMajor
    }

    It "Google Chrome apt repository is not configured" {
        "/etc/apt/sources.list.d/google-chrome*" | Should -Not -Exist
    }
}

Describe "Edge" -Skip:((Test-IsArm64) -or -not (Test-ToolsetModuleEnabled "microsoft-edge")) {
    It "Edge" {
        "microsoft-edge --version" | Should -ReturnZeroExitCode
    }

    It "Edge Driver" {
        "msedgedriver --version" | Should -ReturnZeroExitCode
    }
}

Describe "Chromium" -Skip:((Test-IsArm64) -or -not (Test-ToolsetModuleEnabled "google-chrome")) {
    It "Chromium" {
        "chromium-browser --version" | Should -ReturnZeroExitCode
    }
}
