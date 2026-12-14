Describe "Azure Cosmos DB Emulator" {
    if (-not (Test-ToolsetModuleEnabled "cosmosDbEmulator")) { return }
    $cosmosDbEmulatorRegKey = Get-ChildItem "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*" | Get-ItemProperty | Where-Object { $_.DisplayName -eq 'Azure Cosmos DB Emulator' }
    $installDir = $cosmosDbEmulatorRegKey.InstallLocation

    It "Azure Cosmos DB Emulator install location registry key exists" -TestCases @{installDir = $installDir} {
        $installDir | Should -Not -BeNullOrEmpty
    }

    It "Azure Cosmos DB Emulator exe file exists" -TestCases @{installDir = $installDir} {
        $exeFilePath = Join-Path $installDir 'CosmosDB.Emulator.exe'
        $exeFilePath | Should -Exist
    }
}

Describe "Bazel" {
    if (-not (Test-ToolsetModuleEnabled "bazel")) { return }
    It "<ToolName>" -TestCases @(
        @{ ToolName = "bazel" }
        @{ ToolName = "bazelisk" }
    ) {
        "$ToolName --version"| Should -ReturnZeroExitCode
    }
}

Describe "CodeQL Bundle" {
    if (-not (Test-ToolsetModuleEnabled "codeql")) { return }
    It "Single distribution installed" {
        $CodeQLVersionsWildcard = Join-Path $env:AGENT_TOOLSDIRECTORY -ChildPath "CodeQL" | Join-Path -ChildPath "*"
        $CodeQLVersionPath = Get-ChildItem $CodeQLVersionsWildcard | Should -HaveCount 1
    }

    It "Contains CodeQL executable" {
        $CodeQLVersionsWildcard = Join-Path $env:AGENT_TOOLSDIRECTORY -ChildPath "CodeQL" | Join-Path -ChildPath "*"
        $CodeQLVersionPath = Get-ChildItem $CodeQLVersionsWildcard | Sort-Object -Descending | Select-Object -First 1 -Expand FullName
        $CodeQLPath = Join-Path $CodeQLVersionPath -ChildPath "x64" | Join-Path -ChildPath "codeql" | Join-Path -ChildPath "codeql.exe"
        "$CodeQLPath version --quiet" | Should -ReturnZeroExitCode
    }

    It "Contains CodeQL packs" {
        $CodeQLVersionsWildcard = Join-Path $env:AGENT_TOOLSDIRECTORY -ChildPath "CodeQL" | Join-Path -ChildPath "*"
        $CodeQLVersionPath = Get-ChildItem $CodeQLVersionsWildcard | Sort-Object -Descending | Select-Object -First 1 -Expand FullName
        $CodeQLPacksPath = Join-Path $CodeQLVersionPath -ChildPath "x64" | Join-Path -ChildPath "codeql" | Join-Path -ChildPath "qlpacks"
        $CodeQLPacksPath | Should -Exist
    }
}

Describe "R" {
    if (-not (Test-ToolsetModuleEnabled "r")) { return }
    It "Rscript" {
        "Rscript --version" | Should -ReturnZeroExitCode
    }
}

Describe "DACFx" {
    if (-not (Test-ToolsetModuleEnabled "dacfx")) { return }
    It "DACFx" {
        (Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*).DisplayName -Contains "Microsoft SQL Server Data-Tier Application Framework" | Should -BeTrue
        $sqlPackagePath = 'C:\Program Files\Microsoft SQL Server\170\DAC\bin\SqlPackage.exe'
        "${sqlPackagePath}" | Should -Exist
    }
}

Describe "Mercurial" -Skip:(Test-IsWin25-X64) {
    if (-not (Test-ToolsetModuleEnabled "mercurial")) { return }
    It "Mercurial" {
        "hg --version" | Should -ReturnZeroExitCode
    }
}

Describe "KubernetesTools" {
    It "Kind" {
        "kind version" | Should -ReturnZeroExitCode
    }

    It "kubectl" {
        "kubectl version --client=true" | Should -ReturnZeroExitCode
    }

    It "Helm" {
        "helm version --short" | Should -ReturnZeroExitCode
    }

    It "minikube" {
        "minikube version --short" | Should -ReturnZeroExitCode
    }
}

Describe "Mingw64" {
    if (-not (Test-ToolsetModuleEnabled "mingw")) { return }
    It "<ToolName>" -TestCases @(
        @{ ToolName = "gcc" }
        @{ ToolName = "g++" }
        @{ ToolName = "make" }
    ) {
        "$ToolName --version" | Should -ReturnZeroExitCode
    }
}

Describe "NET48" {
    if (-not (Test-ToolsetModuleEnabled "net48")) { return }
    It "NET48" {
        Get-ChildItem -Path "${env:ProgramFiles(x86)}\Microsoft SDKs\Windows\*\*\NETFX 4.8 Tools" -Directory | Should -HaveCount 1
    }
}

Describe "NSIS" -Skip:(Test-IsWin25-X64) {
    if (-not (Test-ToolsetModuleEnabled "nsis")) { return }
    It "NSIS" {
        "makensis /VERSION" | Should -ReturnZeroExitCode
    }
}

Describe "PowerShell Core" {
    if (-not (Test-ToolsetModuleEnabled "pwsh")) { return }
    It "pwsh" {
        "pwsh --version" | Should -ReturnZeroExitCode
    }

    It "Execute 2+2 command" {
        pwsh -Command "2+2" | Should -BeExactly 4
    }
}

Describe "Sbt" {
    if (-not (Test-ToolsetModuleEnabled "sbt")) { return }
    It "sbt" {
        "sbt --version" | Should -ReturnZeroExitCode
    }
}

Describe "ServiceFabricSDK" -Skip:(Test-IsWin11-Arm64) {
    if (-not (Test-ToolsetModuleEnabled "serviceFabric")) { return }
    It "PowerShell Module" {
        # Ignore PowerShell version check if running in PowerShell Core
        # https://github.com/microsoft/service-fabric/issues/1343
        if ($PSVersionTable.PSEdition -eq 'Core') {
            Get-Module -Name ServiceFabric -SkipEditionCheck -ListAvailable | Should -Not -BeNullOrEmpty
        } else {
            Get-Module -Name ServiceFabric -ListAvailable | Should -Not -BeNullOrEmpty
        }
    }

    It "Service Fabric runtime version" {
        $runtimeVersion = (Get-ToolsetContent).serviceFabric.runtime.version
        Get-ItemPropertyValue 'HKLM:\SOFTWARE\Microsoft\Service Fabric\' -Name FabricVersion | Should -Be $runtimeVersion
    }

    It "ServiceFabricSDK version" {
        Get-ItemPropertyValue 'HKLM:\SOFTWARE\Microsoft\Service Fabric SDK\' -Name FabricSDKVersion | Should -Not -BeNullOrEmpty
    }
}

Describe "Stack" {
    if (-not (Test-ToolsetModuleEnabled "stack")) { return }
    It "Stack" {
        "stack --version" | Should -ReturnZeroExitCode
    }
}

Describe "Vcpkg" {
    if (-not (Test-ToolsetModuleEnabled "vcpkg")) { return }
    It "vcpkg" {
        "vcpkg version" | Should -ReturnZeroExitCode
    }

    It "env variable VCPKG_INSTALLATION_ROOT is set" {
        $env:VCPKG_INSTALLATION_ROOT | Should -Not -BeNullOrEmpty
    }

    It "VCPKG_INSTALLATION_ROOT directory" {
        $env:VCPKG_INSTALLATION_ROOT | Should -Exist
    }
}

Describe "WebPlatformInstaller" {
    if (-not (Test-ToolsetModuleEnabled "webPlatformInstaller")) { return }
    It "WebPlatformInstaller" {
        "WebPICMD" | Should -ReturnZeroExitCode
    }
}

Describe "Zstd" {
    if (-not (Test-ToolsetModuleEnabled "zstd")) { return }
    It "zstd" {
        "zstd -V" | Should -ReturnZeroExitCode
    }
}

Describe "Pipx" {
    if (-not (Test-ToolsetModuleEnabled "pipxInstaller")) { return }
    It "Pipx" {
        "pipx --version" | Should -ReturnZeroExitCode
    }
}

Describe "Kotlin" {
    if (-not (Test-ToolsetModuleEnabled "kotlin")) { return }
    $kotlinPackages = @("kapt", "kotlin", "kotlinc", "kotlinc-jvm")

    It "<toolName> is available" -TestCases ($kotlinPackages | ForEach-Object { @{ toolName = $_ } }) {
        "$toolName -version" | Should -ReturnZeroExitCode
    }

    It "kotlinc-js is available" {
        "kotlinc-js -help" | Should -ReturnZeroExitCode
    }
}

Describe "SQL OLEDB Driver" {
    if (-not (Test-ToolsetModuleEnabled "sqlOledbDriver")) { return }
    It "SQL OLEDB Driver 18" {
        "HKLM:\SOFTWARE\Microsoft\MSOLEDBSQL" | Should -Exist
    }

    It "SQL OLEDB Driver 19" {
        "HKLM:\SOFTWARE\Microsoft\MSOLEDBSQL19" | Should -Exist
    }
}

Describe "OpenSSL" {
    if (-not (Test-ToolsetModuleEnabled "openssl")) { return }
    It "OpenSSL Version" {
        $OpenSSLVersion = (Get-ToolsetContent).openssl.version
        openssl version | Should -BeLike "* ${OpenSSLVersion}*"
    }

    It "OpenSSL Path" {
        (Get-Command openssl).Source -eq (Join-Path ${env:ProgramFiles} 'OpenSSL\bin\openssl.exe') | Should -Be $true
    }

    It "OpenSSL Full package" {
        Join-Path ${env:ProgramFiles} 'OpenSSL\include' | Should -Exist
    }

    It "OpenSSL DLLs not in System32" {
        Get-ChildItem -Path "$env:SystemRoot\System32" -Filter "libcrypto-*.dll" -File -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
	    Get-ChildItem -Path "$env:SystemRoot\System32" -Filter "libssl-*.dll" -File -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
    }
}

Describe "CMake" {
    if (-not (Test-ToolsetModuleEnabled "cmake")) { return }
    It "cmake" {
        "cmake --version" | Should -ReturnZeroExitCode
    }
}

Describe "Ninja" {
    if (-not (Test-ToolsetModuleEnabled "ninja")) { return }
    BeforeAll {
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

    It "Make a simple ninja project" {
        "cmake -GNinja $ninjaProjectPath" | Should -ReturnZeroExitCode
    }

    It "build.ninja file should exist" {
        $buildFilePath = $(Join-Path $ninjaProjectBuildPath "build.ninja")
        $buildFilePath | Should -Exist
    }

    It "Ninja" {
        "ninja --version" | Should -ReturnZeroExitCode
    }
}