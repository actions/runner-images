using module ./software-report-base/SoftwareReport.psm1
using module ./software-report-base/SoftwareReport.Nodes.psm1

$global:ErrorActionPreference = "Stop"
$global:ProgressPreference = "SilentlyContinue"
$ErrorView = "NormalView"
Set-StrictMode -Version Latest

Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Android.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Browsers.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.CachedTools.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Common.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Databases.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Helpers.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Tools.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Java.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.WebServers.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.VisualStudio.psm1") -DisableNameChecking

function Get-ToolsetConfig {
    if ($script:ToolsetConfig) {
        return $script:ToolsetConfig
    }

    $candidatePaths = @()
    if ($env:IMAGE_FOLDER) {
        $candidatePaths += Join-Path $env:IMAGE_FOLDER "toolset.json"
    }

    if ($env:TOOLSET_PATH) {
        $candidatePaths += $env:TOOLSET_PATH
    }

    $candidatePaths += Join-Path $PSScriptRoot "..\..\toolsets\toolset.json"

    foreach ($candidatePath in $candidatePaths) {
        if ($candidatePath -and (Test-Path $candidatePath)) {
            $script:ToolsetConfig = Get-Content -Raw -Path $candidatePath | ConvertFrom-Json
            return $script:ToolsetConfig
        }
    }

    return $null
}

function Test-ToolsetModuleEnabled {
    param(
        [Parameter(Mandatory = $true)]
        [string] $ModuleName
    )

    $toolset = Get-ToolsetConfig
    if (-not $toolset) {
        return $true
    }

    $normalizedModuleName = $ModuleName.ToLowerInvariant()

    foreach ($property in $toolset.PSObject.Properties) {
        if ($property.Name.ToLowerInvariant() -eq $normalizedModuleName) {
            return $true
        }
    }

    if ($toolset.toolcache) {
        foreach ($tool in $toolset.toolcache) {
            if ($tool.name -and $tool.name.ToLowerInvariant() -eq $normalizedModuleName) {
                return $true
            }
        }
    }

    # Chocolatey package ids such as "7zip.install" or "NuGet.CommandLine" match on their base name
    if ($toolset.choco -and $toolset.choco.common_packages) {
        foreach ($package in $toolset.choco.common_packages) {
            if ((($package.name -split '\.')[0]).ToLowerInvariant() -eq $normalizedModuleName) {
                return $true
            }
        }
    }

    return $false
}

# Software report
$softwareReport = [SoftwareReport]::new($(Build-OSInfoSection))
$optionalFeatures = $softwareReport.Root.AddHeader("Windows features")
# WSL is not functional on Arm64: WSL2 needs nested virtualization (unavailable on Azure Arm64 sizes)
# and WSL1 is a legacy component that does not work on Arm64. See actions/runner-images#14076.
if (-not (Test-IsWin11-Arm64)) {
    $optionalFeatures.AddToolVersion("Windows Subsystem for Linux (WSLv1):", "Enabled")
}
if (Test-IsWin25-X64) {
    $optionalFeatures.AddToolVersion("Windows Subsystem for Linux (Default, WSLv2):", $(Get-WSL2Version))
}
$installedSoftware = $softwareReport.Root.AddHeader("Installed Software")

# Language and Runtime
$languageAndRuntime = $installedSoftware.AddHeader("Language and Runtime")
if (Test-ToolsetModuleEnabled "bash") {
    $languageAndRuntime.AddToolVersion("Bash", $(Get-BashVersion))
}
if (Test-ToolsetModuleEnabled "go") {
    $languageAndRuntime.AddToolVersion("Go", $(Get-GoVersion))
}
if (Test-ToolsetModuleEnabled "julia") {
    $languageAndRuntime.AddToolVersion("Julia", $(Get-JuliaVersion))
}
if (Test-ToolsetModuleEnabled "kotlin") {
    $languageAndRuntime.AddToolVersion("Kotlin", $(Get-KotlinVersion))
}
if (Test-ToolsetModuleEnabled "llvm") {
    $languageAndRuntime.AddToolVersion("LLVM", $(Get-LLVMVersion))
}
if (Test-ToolsetModuleEnabled "node") {
    $languageAndRuntime.AddToolVersion("Node", $(Get-NodeVersion))
}
# Perl is bundled with Git for Windows
if (Test-ToolsetModuleEnabled "git") {
    $languageAndRuntime.AddToolVersion("Perl", $(Get-PerlVersion))
}
if (Test-ToolsetModuleEnabled "php") {
    $languageAndRuntime.AddToolVersion("PHP", $(Get-PHPVersion))
}
if (Test-ToolsetModuleEnabled "python") {
    $languageAndRuntime.AddToolVersion("Python", $(Get-PythonVersion))
}
if (Test-ToolsetModuleEnabled "ruby") {
    $languageAndRuntime.AddToolVersion("Ruby", $(Get-RubyVersion))
}

# Package Management
$packageManagement = $installedSoftware.AddHeader("Package Management")
if (Test-ToolsetModuleEnabled "choco") {
    $packageManagement.AddToolVersion("Chocolatey", $(Get-ChocoVersion))
}
if (Test-ToolsetModuleEnabled "php") {
    $packageManagement.AddToolVersion("Composer", $(Get-ComposerVersion))
}
if (Test-ToolsetModuleEnabled "helm") {
    $packageManagement.AddToolVersion("Helm", $(Get-HelmVersion))
}
if ((Test-IsX64) -and (Test-ToolsetModuleEnabled "miniconda")) {
    $packageManagement.AddToolVersion("Miniconda", $(Get-CondaVersion))
}
if (Test-ToolsetModuleEnabled "npm") {
    $packageManagement.AddToolVersion("NPM", $(Get-NPMVersion))
}
if (Test-ToolsetModuleEnabled "NuGet") {
    $packageManagement.AddToolVersion("NuGet", $(Get-NugetVersion))
}
if (Test-ToolsetModuleEnabled "python") {
    $packageManagement.AddToolVersion("pip", $(Get-PipVersion))
}
if (Test-ToolsetModuleEnabled "pipx") {
    $packageManagement.AddToolVersion("Pipx", $(Get-PipxVersion))
}
if (Test-ToolsetModuleEnabled "ruby") {
    $packageManagement.AddToolVersion("RubyGems", $(Get-RubyGemsVersion))
}
if (Test-ToolsetModuleEnabled "vcpkg") {
    $packageManagement.AddToolVersion("Vcpkg", $(Get-VcpkgVersion))
}
if (Test-ToolsetModuleEnabled "npm") {
    $packageManagement.AddToolVersion("Yarn", $(Get-YarnVersion))
}

$packageManagement.AddHeader("Environment variables").AddTable($(Build-PackageManagementEnvironmentTable))

# Project Management
$projectManagement = $installedSoftware.AddHeader("Project Management")
if (Test-ToolsetModuleEnabled "ant") {
    $projectManagement.AddToolVersion("Ant", $(Get-AntVersion))
}
if (Test-ToolsetModuleEnabled "gradle") {
    $projectManagement.AddToolVersion("Gradle", $(Get-GradleVersion))
}
if (Test-ToolsetModuleEnabled "maven") {
    $projectManagement.AddToolVersion("Maven", $(Get-MavenVersion))
}
if (Test-ToolsetModuleEnabled "sbt") {
    $projectManagement.AddToolVersion("sbt", $(Get-SbtVersion))
}

# Tools
$tools = $installedSoftware.AddHeader("Tools")
if (Test-ToolsetModuleEnabled "7zip") {
    $tools.AddToolVersion("7zip", $(Get-7zipVersion))
}
if (Test-ToolsetModuleEnabled "aria2") {
    $tools.AddToolVersion("aria2", $(Get-Aria2Version))
}
if (Test-ToolsetModuleEnabled "azcopy10") {
    $tools.AddToolVersion("azcopy", $(Get-AzCopyVersion))
}
if (Test-ToolsetModuleEnabled "bazel") {
    $tools.AddToolVersion("Bazel", $(Get-BazelVersion))
    $tools.AddToolVersion("Bazelisk", $(Get-BazeliskVersion))
}
if (Test-ToolsetModuleEnabled "Bicep") {
    $tools.AddToolVersion("Bicep", $(Get-BicepVersion))
}
if ((Test-IsX64) -and (Test-ToolsetModuleEnabled "haskell")) {
    $tools.AddToolVersion("Cabal", $(Get-CabalVersion))
}
if (Test-ToolsetModuleEnabled "cmake") {
    $tools.AddToolVersion("CMake", $(Get-CMakeVersion))
}
if (Test-ToolsetModuleEnabled "codeql") {
    $tools.AddToolVersion("CodeQL Action Bundle", $(Get-CodeQLBundleVersion))
}
if (Test-IsX64) {
    if (Test-ToolsetModuleEnabled "docker") {
        $tools.AddToolVersion("Docker", $(Get-DockerVersion))
        $tools.AddToolVersion("Docker Compose", $(Get-DockerComposeVersion))
        $tools.AddToolVersion("Docker-wincred", $(Get-DockerWincredVersion))
    }
    if (Test-ToolsetModuleEnabled "haskell") {
        $tools.AddToolVersion("ghc", $(Get-GHCVersion))
    }
}
if (Test-ToolsetModuleEnabled "git") {
    $tools.AddToolVersion("Git", $(Get-GitVersion))
    $tools.AddToolVersion("Git LFS", $(Get-GitLFSVersion))
}
if (Test-ToolsetModuleEnabled "imagemagick") {
    $tools.AddToolVersion("ImageMagick", $(Get-ImageMagickVersion))
}
if (Test-ToolsetModuleEnabled "innosetup") {
    $tools.AddToolVersion("InnoSetup", $(Get-InnoSetupVersion))
}
if (Test-ToolsetModuleEnabled "jq") {
    $tools.AddToolVersion("jq", $(Get-JQVersion))
}
if (Test-ToolsetModuleEnabled "kind") {
    $tools.AddToolVersion("Kind", $(Get-KindVersion))
}
if (Test-ToolsetModuleEnabled "kubectl") {
    $tools.AddToolVersion("Kubectl", $(Get-KubectlVersion))
}
if ((-not (Test-IsWin25-X64)) -and (Test-ToolsetModuleEnabled "mercurial")) {
    $tools.AddToolVersion("Mercurial", $(Get-MercurialVersion))
}
if (Test-ToolsetModuleEnabled "mingw") {
    $tools.AddToolVersion("gcc", $(Get-GCCVersion))
    $tools.AddToolVersion("gdb", $(Get-GDBVersion))
    $tools.AddToolVersion("GNU Binutils", $(Get-GNUBinutilsVersion))
}
if (Test-ToolsetModuleEnabled "npm") {
    $tools.AddToolVersion("Newman", $(Get-NewmanVersion))
}
if ((-not (Test-IsWin25-X64)) -and (Test-ToolsetModuleEnabled "nsis")) {
    $tools.AddToolVersion("NSIS", $(Get-NSISVersion))
}
if (Test-ToolsetModuleEnabled "openssl") {
    $tools.AddToolVersion("OpenSSL", $(Get-OpenSSLVersion))
}
if (Test-ToolsetModuleEnabled "packer") {
    $tools.AddToolVersion("Packer", $(Get-PackerVersion))
}
if (Test-ToolsetModuleEnabled "pulumi") {
    $tools.AddToolVersion("Pulumi", $(Get-PulumiVersion))
}
if (Test-ToolsetModuleEnabled "r") {
    if (Test-IsArm64) {
        # The choco R.Project package ships only the x86_64 installer, so R runs emulated here
        $tools.AddToolVersion("R", "$(Get-RVersion) (x86_64, emulated)")
    } else {
        $tools.AddToolVersion("R", $(Get-RVersion))
    }
}
if (Test-IsX64) {
    if (Test-ToolsetModuleEnabled "serviceFabric") {
        $tools.AddToolVersion("Service Fabric Runtime", $(Get-ServiceFabricRuntimeVersion))
        $tools.AddToolVersion("Service Fabric SDK", $(Get-ServiceFabricSDKVersion))
    }
}
if (Test-ToolsetModuleEnabled "stack") {
    $tools.AddToolVersion("Stack", $(Get-StackVersion))
}
if ((Test-IsWin22-X64) -and (Test-ToolsetModuleEnabled "svn")) {
    $tools.AddToolVersion("Subversion (SVN)", $(Get-SVNVersion))
}
if (Test-ToolsetModuleEnabled "swig") {
    $tools.AddToolVersion("Swig", $(Get-SwigVersion))
}
if (Test-ToolsetModuleEnabled "vswhere") {
    $tools.AddToolVersion("VSWhere", $(Get-VSWhereVersion))
}
if (Test-ToolsetModuleEnabled "winAppDriver") {
    $tools.AddToolVersion("WinAppDriver", $(Get-WinAppDriver))
}
if ((Test-IsX64) -and (Test-ToolsetModuleEnabled "wix")) {
    $tools.AddToolVersion("WiX Toolset", $(Get-WixVersion))
}
if (Test-ToolsetModuleEnabled "python") {
    $tools.AddToolVersion("yamllint", $(Get-YAMLLintVersion))
}
if (Test-ToolsetModuleEnabled "zstd") {
    $tools.AddToolVersion("zstd", $(Get-ZstdVersion))
}
if (Test-ToolsetModuleEnabled "ninja") {
    $tools.AddToolVersion("Ninja", $(Get-NinjaVersion))
}

# CLI Tools
$cliTools = $installedSoftware.AddHeader("CLI Tools")
if ((-not (Test-IsWin25-X64)) -and (Test-ToolsetModuleEnabled "aliyunCli")) {
    $cliTools.AddToolVersion("Alibaba Cloud CLI", $(Get-AlibabaCLIVersion))
}
if (Test-ToolsetModuleEnabled "aws") {
    $cliTools.AddToolVersion("AWS CLI", $(Get-AWSCLIVersion))
    $cliTools.AddToolVersion("AWS SAM CLI", $(Get-AWSSAMVersion))
    $cliTools.AddToolVersion("AWS Session Manager CLI", $(Get-AWSSessionManagerVersion))
}
if (Test-ToolsetModuleEnabled "azureCLI") {
    $cliTools.AddToolVersion("Azure CLI", $(Get-AzureCLIVersion))
}
if (Test-ToolsetModuleEnabled "azureDevopsExt") {
    $cliTools.AddToolVersion("Azure DevOps CLI extension", $(Get-AzureDevopsExtVersion))
}
if (Test-ToolsetModuleEnabled "github-cli") {
    $cliTools.AddToolVersion("GitHub CLI", $(Get-GHVersion))
}

# Rust Tools
if (Test-ToolsetModuleEnabled "rust") {
    Initialize-RustEnvironment
    $rustTools = $installedSoftware.AddHeader("Rust Tools")
    $rustTools.AddToolVersion("Cargo", $(Get-RustCargoVersion))
    $rustTools.AddToolVersion("Rust", $(Get-RustVersion))
    $rustTools.AddToolVersion("Rustdoc", $(Get-RustdocVersion))
    $rustTools.AddToolVersion("Rustup", $(Get-RustupVersion))

    $rustToolsPackages = $rustTools.AddHeader("Packages")
    if (-not (Test-IsWin25-X64)) {
        $rustToolsPackages.AddToolVersion("bindgen", $(Get-BindgenVersion))
        $rustToolsPackages.AddToolVersion("cargo-audit", $(Get-CargoAuditVersion))
        $rustToolsPackages.AddToolVersion("cargo-outdated", $(Get-CargoOutdatedVersion))
        $rustToolsPackages.AddToolVersion("cbindgen", $(Get-CbindgenVersion))
    }
    $rustToolsPackages.AddToolVersion("Clippy", $(Get-RustClippyVersion))
    $rustToolsPackages.AddToolVersion("Rustfmt", $(Get-RustfmtVersion))
}

# Browsers and Drivers
$browsersAndWebdrivers = $installedSoftware.AddHeader("Browsers and Drivers")
$browsersAndWebdrivers.AddNodes($(Build-BrowserSection -IsEnabled { param($key) Test-ToolsetModuleEnabled $key }))
$browsersAndWebdrivers.AddHeader("Environment variables").AddTable($(Build-BrowserWebdriversEnvironmentTable))

# Java
if (Test-ToolsetModuleEnabled "java") {
    $installedSoftware.AddHeader("Java").AddTable($(Get-JavaVersions))
}

# Shells
$installedSoftware.AddHeader("Shells").AddTable($(Get-ShellTarget))

# MSYS2
if (Test-ToolsetModuleEnabled "MsysPackages") {
    $msys2 = $installedSoftware.AddHeader("MSYS2")
    $msys2.AddToolVersion("Pacman", $(Get-PacmanVersion))

    $notes = @'
Location: C:\msys64

Note: MSYS2 is pre-installed on image but not added to PATH.
'@
    $msys2.AddHeader("Notes").AddNote($notes)
}

# Cached Tools
$installedSoftware.AddHeader("Cached Tools").AddNodes($(Build-CachedToolsSection -IsEnabled { param($key) Test-ToolsetModuleEnabled $key }))

# Databases
if ((Test-IsX64) -and ((Test-ToolsetModuleEnabled "postgresql") -or (Test-ToolsetModuleEnabled "mongodb"))) {
    $databases = $installedSoftware.AddHeader("Databases")
    if (Test-ToolsetModuleEnabled "postgresql") {
        $databases.AddHeader("PostgreSQL").AddTable($(Get-PostgreSQLTable))
    }
    if (Test-ToolsetModuleEnabled "mongodb") {
        $databases.AddHeader("MongoDB").AddTable($(Get-MongoDBTable))
    }
}

# Database tools
if ((Test-ToolsetModuleEnabled "postgresql") -or (Test-ToolsetModuleEnabled "mongodb")) {
    $databaseTools = $installedSoftware.AddHeader("Database tools")
    if (Test-ToolsetModuleEnabled "cosmosDbEmulator") {
        $databaseTools.AddToolVersion("Azure CosmosDb Emulator", $(Get-AzCosmosDBEmulatorVersion))
    }
    if (Test-ToolsetModuleEnabled "dacfx") {
        $databaseTools.AddToolVersion("DacFx", $(Get-DacFxVersion))
    }
    if (Test-ToolsetModuleEnabled "mysql") {
        $databaseTools.AddToolVersion("MySQL", $(Get-MySQLVersion))
    }
    if (Test-ToolsetModuleEnabled "sqlOledbDriver") {
        $databaseTools.AddToolVersion("SQL OLEDB Driver 18", $(Get-SQLOLEDBDriver18Version))
        $databaseTools.AddToolVersion("SQL OLEDB Driver 19", $(Get-SQLOLEDBDriver19Version))
    }
    if (Test-IsX64) {
        if (Test-ToolsetModuleEnabled "sqlPowerShell") {
            $databaseTools.AddToolVersion("SQLPS", $(Get-SQLPSVersion))
        }
        if (Test-ToolsetModuleEnabled "mongodb") {
            $databaseTools.AddToolVersion("MongoDB Shell (mongosh)", $(Get-MongoshVersion))
        }
    }
}

# Web Servers
$installedSoftware.AddHeader("Web Servers").AddTable($(Build-WebServersSection -IsEnabled { param($key) Test-ToolsetModuleEnabled $key }))

# Visual Studio
if (Test-ToolsetModuleEnabled "visualStudio") {
    $vsTable = Get-VisualStudioVersion
    $visualStudio = $installedSoftware.AddHeader($vsTable.Name)
    $visualStudio.AddTable($vsTable)

    $workloads = $visualStudio.AddHeader("Workloads, components and extensions")
    $workloads.AddTable((Get-VisualStudioComponents) + (Get-VisualStudioExtensions))

    $msVisualCpp = $visualStudio.AddHeader("Microsoft Visual C++")
    $msVisualCpp.AddTable($(Get-VisualCPPComponents))

    $visualStudio.AddToolVersionsList("Installed Windows SDKs", $(Get-WindowsSDKs).Versions, '^.+')
}

# .NET Core Tools
if (Test-ToolsetModuleEnabled "dotnet") {
    $netCoreTools = $installedSoftware.AddHeader(".NET Core Tools")
    $netCoreTools.AddToolVersionsListInline(".NET Core SDK", $(Get-DotnetSdks).Versions, '^\d+\.\d+\.\d{3}')
    $netCoreTools.AddToolVersionsListInline(".NET Framework", $(Get-DotnetFrameworkVersions), '^.+')
    Get-DotnetRuntimes | ForEach-Object {
        $netCoreTools.AddToolVersionsListInline($_.Runtime, $_.Versions, '^.+')
    }
    $netCoreTools.AddNodes($(Get-DotnetTools))
}

# PowerShell Tools
if (Test-ToolsetModuleEnabled "pwsh") {
    $psTools = $installedSoftware.AddHeader("PowerShell Tools")
    $psTools.AddToolVersion("PowerShell", $(Get-PowershellCoreVersion))

    if (Test-ToolsetModuleEnabled "powershellModules") {
        $psModules = $psTools.AddHeader("Powershell Modules")
        $psModules.AddNodes($(Get-PowerShellModules))
    }
}


# Android
if ((Test-IsX64) -and (Test-ToolsetModuleEnabled "android")) {
    $android = $installedSoftware.AddHeader("Android")
    $android.AddTable($(Build-AndroidTable))

    $android.AddHeader("Environment variables").AddTable($(Build-AndroidEnvironmentTable))
}

# Cached Docker images
if ((Test-IsWin22-X64) -and (Test-ToolsetModuleEnabled "docker")) {
    $installedSoftware.AddHeader("Cached Docker images").AddTable($(Get-CachedDockerImagesTableData))
}

# Notes (Windows 11 Arm64 only): Defender can't be disabled here, Tamper Protection blocks it. See issue #14326
if (Test-IsWin11-Arm64) {
    $defenderNote = @'
Microsoft Defender is not disabled on this image. Tamper Protection is enabled by default on Windows 11 and prevents the image build from disabling it. See https://github.com/actions/runner-images/issues/14326 for details.
'@
    $softwareReport.Root.AddHeader("Notes").AddNote($defenderNote)
}

# Generate reports
$softwareReport.ToJson() | Out-File -FilePath "C:\software-report.json" -Encoding UTF8NoBOM
$softwareReport.ToMarkdown() | Out-File -FilePath "C:\software-report.md" -Encoding UTF8NoBOM
