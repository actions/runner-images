Describe "PHP" -Skip:(-not (Test-ToolsetModuleEnabled "php")) {
    $testCases = @()
    if (Test-ToolsetModuleEnabled "php") {
        $testCases = (Get-ToolsetContent).php.versions | ForEach-Object { @{PhpVersion = $_} }
    }

    It "php <phpVersion>" -TestCases $testCases {
        "php${PhpVersion} --version" | Should -ReturnZeroExitCode
        "php-config${PhpVersion} --version" | Should -ReturnZeroExitCode
        "phpize${PhpVersion} --version" | Should -ReturnZeroExitCode
    }

    It "PHPUnit" {
        "phpunit --version" | Should -ReturnZeroExitCode
    }

    It "Composer" {
        "composer --version" | Should -ReturnZeroExitCode
    }

    It "Pear" {
        "pear" | Should -ReturnZeroExitCode
    }

    It "Pecl" {
        "pecl" | Should -ReturnZeroExitCode
    }
}

Describe "Swift" -Skip:(-not (Test-ToolsetModuleEnabled "swift")) {
    It "swift" {
        "swift --version" | Should -ReturnZeroExitCode
    }

    It "swiftc" {
        "swiftc --version" | Should -ReturnZeroExitCode
    }

    It "libsourcekitd" {
        "/usr/local/lib/libsourcekitdInProc.so" | Should -Exist
    }
}

Describe "PipxPackages" -Skip:(-not (Test-ToolsetModuleEnabled "pipx")) {
    $testCases = @()
    if (Test-ToolsetModuleEnabled "pipx") {
        $testCases = (Get-ToolsetContent).pipx.packages | ForEach-Object { @{package=$_.package; cmd = $_.cmd} }
    }

    It "<package>" -TestCases $testCases {
        "$cmd --version" | Should -ReturnZeroExitCode
    }
}