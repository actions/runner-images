$chocoPackages = @((Get-ToolsetContent).choco.common_packages.name)

Describe "7-Zip" -Skip:($chocoPackages -notcontains "7zip.install") {
    It "7z" {
        "7z" | Should -ReturnZeroExitCode
    }
}

Describe "Aria2" -Skip:($chocoPackages -notcontains "aria2") {
    It "Aria2" {
        "aria2c --version" | Should -ReturnZeroExitCode
    }
}

Describe "AzCopy" -Skip:($chocoPackages -notcontains "azcopy10") {
    It "AzCopy" {
        "azcopy --version" | Should -ReturnZeroExitCode
    }
}

Describe "Bicep" -Skip:($chocoPackages -notcontains "bicep") {
    It "Bicep" {
        "bicep --version" | Should -ReturnZeroExitCode
    }
}

Describe "InnoSetup" -Skip:($chocoPackages -notcontains "innosetup") {
    It "InnoSetup" {
        (Get-Command -Name iscc).CommandType | Should -BeExactly "Application"
    }
}

Describe "Jq" -Skip:($chocoPackages -notcontains "jq") {
    It "Jq" {
        "jq -n ." | Should -ReturnZeroExitCode
    }
}

Describe "Nuget" -Skip:($chocoPackages -notcontains "NuGet.CommandLine") {
    It "Nuget" {
       "nuget" | Should -ReturnZeroExitCode
    }
}

Describe "Packer" -Skip:($chocoPackages -notcontains "packer") {
    It "Packer" {
       "packer --version" | Should -ReturnZeroExitCode
    }
}

Describe "Perl" -Skip:($chocoPackages -notcontains "strawberryperl") {
    It "Perl" {
       "perl --version" | Should -ReturnZeroExitCode
    }
}

Describe "Pulumi" -Skip:($chocoPackages -notcontains "pulumi") {
    It "pulumi" {
       "pulumi version" | Should -ReturnZeroExitCode
    }
}

Describe "Svn" -Skip:((-not(Test-IsWin22-X64)) -or ($chocoPackages -notcontains "svn")) {
    It "svn" {
        "svn --version --quiet" | Should -ReturnZeroExitCode
    }
}

Describe "Swig" -Skip:($chocoPackages -notcontains "swig") {
    It "Swig" {
        "swig -version" | Should -ReturnZeroExitCode
    }
}

Describe "VSWhere" -Skip:($chocoPackages -notcontains "vswhere") {
    It "vswhere" {
        "vswhere" | Should -ReturnZeroExitCode
    }
}

Describe "Julia" -Skip:($chocoPackages -notcontains "julia") {
    It "Julia path exists" {
        "C:\Julia" | Should -Exist
    }

    It "Julia" {
        "julia --version" | Should -ReturnZeroExitCode
    }
}

Describe "CMake" -Skip:((Test-IsArm64) -or ($chocoPackages -notcontains "cmake.install")) {
    It "cmake" {
        "cmake --version" | Should -ReturnZeroExitCode
    }
}

Describe "ImageMagick" -Skip:($chocoPackages -notcontains "imagemagick") {
    It "ImageMagick" {
        "magick -version" | Should -ReturnZeroExitCode
    }
}

Describe "Ninja" -Skip:((Test-IsArm64) -or ($chocoPackages -notcontains "ninja")) {
    BeforeAll {
        if ($chocoPackages -notcontains "cmake.install") { return }
        $ninjaProjectPath = $(Join-Path $env:TEMP_DIR "ninjaproject")
        New-item -Path $ninjaProjectPath -ItemType Directory -Force
@'
cmake_minimum_required(VERSION 3.10)
project(NinjaTest NONE)
'@ | Out-File -FilePath "$ninjaProjectPath/CMakeLists.txt" -Encoding utf8

        $ninjaProjectBuildPath = $(Join-Path $ninjaProjectPath "build")
        New-item -Path $ninjaProjectBuildPath -ItemType Directory -Force
        Set-Location $ninjaProjectBuildPath
    }

    It "Make a simple ninja project" -Skip:($chocoPackages -notcontains "cmake.install") {
    "cmake -GNinja $ninjaProjectPath" | Should -ReturnZeroExitCode
    }

    It "build.ninja file should exist" -Skip:($chocoPackages -notcontains "cmake.install") {
        $buildFilePath = $(Join-Path $ninjaProjectBuildPath "build.ninja")
        $buildFilePath | Should -Exist
    }

    It "Ninja" {
        "ninja --version" | Should -ReturnZeroExitCode
    }
}
