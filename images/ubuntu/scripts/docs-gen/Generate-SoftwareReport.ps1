using module ./software-report-base/SoftwareReport.psm1
using module ./software-report-base/SoftwareReport.Nodes.psm1

param (
    [Parameter(Mandatory)]
    [string] $OutputDirectory
)

$global:ErrorActionPreference = "Stop"
$global:ErrorView = "NormalView"
Set-StrictMode -Version Latest

Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Android.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Browsers.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.CachedTools.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Common.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Databases.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Helpers.psm1") -DisableNameChecking
if ($env:HELPER_SCRIPTS) {
    Import-Module (Join-Path $env:HELPER_SCRIPTS "Common.Helpers.psm1") -DisableNameChecking
} else {
    Import-Module "$PSScriptRoot/../helpers/Common.Helpers.psm1" -DisableNameChecking
}
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Java.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Rust.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.Tools.psm1") -DisableNameChecking
Import-Module (Join-Path $PSScriptRoot "SoftwareReport.WebServers.psm1") -DisableNameChecking

# Restore file owner in user profile
sudo chown -R ${env:USER}: $env:HOME

# Software report
$softwareReport = [SoftwareReport]::new("Ubuntu $(Get-OSVersionShort)")
$softwareReport.Root.AddToolVersion("OS Version:", $(Get-OSVersionFull))
$softwareReport.Root.AddToolVersion("Kernel Version:", $(Get-KernelVersion))
$softwareReport.Root.AddToolVersion("Image Version:", $env:IMAGE_VERSION)
$softwareReport.Root.AddToolVersion("Systemd version:", $(Get-SystemdVersion))

$installedSoftware = $softwareReport.Root.AddHeader("Installed Software")

# Language and Runtime
$languageAndRuntime = $installedSoftware.AddHeader("Language and Runtime")
$languageAndRuntime.AddToolVersion("Bash", $(Get-BashVersion))
if (Test-ToolsetModuleEnabled "clang") {
$languageAndRuntime.AddToolVersionsListInline("Clang", $(Get-ClangToolVersions -ToolName "clang"), "^\d+")
$languageAndRuntime.AddToolVersionsListInline("Clang-format", $(Get-ClangToolVersions -ToolName "clang-format"), "^\d+")
$languageAndRuntime.AddToolVersionsListInline("Clang-tidy", $(Get-ClangTidyVersions), "^\d+")
}
$languageAndRuntime.AddToolVersion("Dash", $(Get-DashVersion))
if (Test-ToolsetModuleEnabled "gcc") {
$languageAndRuntime.AddToolVersionsListInline("GNU C++", $(Get-CPPVersions), "^\d+")
}
if (Test-ToolsetModuleEnabled "gfortran") {
$languageAndRuntime.AddToolVersionsListInline("GNU Fortran", $(Get-FortranVersions), "^\d+")
}
if ((Test-ToolsetModuleEnabled "julia") -and ((Test-IsUbuntu22-X64) -or (Test-IsUbuntu24-X64))) {
    $languageAndRuntime.AddToolVersion("Julia", $(Get-JuliaVersion))
}
if (Test-ToolsetModuleEnabled "kotlin") {
$languageAndRuntime.AddToolVersion("Kotlin", $(Get-KotlinVersion))
}
if ((Test-ToolsetModuleEnabled "mono") -and (Test-IsUbuntu22)) {
    $languageAndRuntime.AddToolVersion("Mono", $(Get-MonoVersion))
    $languageAndRuntime.AddToolVersion("MSBuild", $(Get-MsbuildVersion))
}
if (Test-ToolsetModuleEnabled "node") {
$languageAndRuntime.AddToolVersion("Node.js", $(Get-NodeVersion))
}
$languageAndRuntime.AddToolVersion("Perl", $(Get-PerlVersion))
if (Test-ToolsetModuleEnabled "python") {
$languageAndRuntime.AddToolVersion("Python", $(Get-PythonVersion))
}
if (Test-ToolsetModuleEnabled "ruby") {
    $languageAndRuntime.AddToolVersion("Ruby", $(Get-RubyVersion))
}
if (Test-ToolsetModuleEnabled "swift") {
    $languageAndRuntime.AddToolVersion("Swift", $(Get-SwiftVersion))
}


# Package Management
$packageManagement = $installedSoftware.AddHeader("Package Management")
$packageManagement.AddToolVersion("cpan", $(Get-CpanVersion))
if (Test-ToolsetModuleEnabled "kubernetes-tools") {
$packageManagement.AddToolVersion("Helm", $(Get-HelmVersion))
}
if (Test-ToolsetModuleEnabled "brew") {
$packageManagement.AddToolVersion("Homebrew", $(Get-HomebrewVersion))
}
if ((Test-ToolsetModuleEnabled "miniconda") -and ((Test-IsUbuntu22-X64) -or (Test-IsUbuntu24-X64))) {
    $packageManagement.AddToolVersion("Miniconda", $(Get-MinicondaVersion))
}
if (Test-ToolsetModuleEnabled "node") {
$packageManagement.AddToolVersion("Npm", $(Get-NpmVersion))
}
if ((Test-ToolsetModuleEnabled "mono") -and (Test-IsUbuntu22)) {
    $packageManagement.AddToolVersion("NuGet", $(Get-NuGetVersion))
}
if (Test-ToolsetModuleEnabled "python") {
$packageManagement.AddToolVersion("Pip", $(Get-PipVersion))
$packageManagement.AddToolVersion("Pip3", $(Get-Pip3Version))
}
if (Test-ToolsetModuleEnabled "pipx") {
$packageManagement.AddToolVersion("Pipx", $(Get-PipxVersion))
}
if (Test-ToolsetModuleEnabled "ruby") {
    $packageManagement.AddToolVersion("RubyGems", $(Get-GemVersion))
}
if (Test-ToolsetModuleEnabled "vcpkg") {
    $packageManagement.AddToolVersion("Vcpkg", $(Get-VcpkgVersion))
}
if (Test-ToolsetModuleEnabled "node_modules") {
    $packageManagement.AddToolVersion("Yarn", $(Get-YarnVersion))
}
$packageManagement.AddHeader("Environment variables").AddTable($(Build-PackageManagementEnvironmentTable))
if (Test-ToolsetModuleEnabled "brew") {
$packageManagement.AddHeader("Homebrew note").AddNote(@'
Location: /home/linuxbrew
Note: Homebrew is pre-installed on image but not added to PATH.
run the eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)" command
to accomplish this.
'@)
}

# Project Management
$projectManagement = $installedSoftware.AddHeader("Project Management")
if (Test-ToolsetModuleEnabled "java") {
$projectManagement.AddToolVersion("Ant", $(Get-AntVersion))
$projectManagement.AddToolVersion("Gradle", $(Get-GradleVersion))
}
if ((Test-ToolsetModuleEnabled "node_modules") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $projectManagement.AddToolVersion("Lerna", $(Get-LernaVersion))
}
if (Test-ToolsetModuleEnabled "java") {
$projectManagement.AddToolVersion("Maven", $(Get-MavenVersion))
}
if ((Test-ToolsetModuleEnabled "sbt") -and (Test-IsUbuntu22-X64)) {
    $projectManagement.AddToolVersion("Sbt", $(Get-SbtVersion))
}

# Tools
$tools = $installedSoftware.AddHeader("Tools")
if (Test-ToolsetModuleEnabled "ansible") {
$tools.AddToolVersion("Ansible", $(Get-AnsibleVersion))
}
if ((Test-ToolsetModuleEnabled "apt-fast") -and (Test-IsUbuntu22)) {
    $tools.AddToolVersion("apt-fast", $(Get-AptFastVersion))
}
if (Test-ToolsetModuleEnabled "azcopy") {
$tools.AddToolVersion("AzCopy", $(Get-AzCopyVersion))
}
if (Test-ToolsetModuleEnabled "bazel") {
$tools.AddToolVersion("Bazel", $(Get-BazelVersion))
$tools.AddToolVersion("Bazelisk", $(Get-BazeliskVersion))
}
if ((Test-ToolsetModuleEnabled "bicep") -and (Test-IsX64)) {
    $tools.AddToolVersion("Bicep", $(Get-BicepVersion))
}
if (Test-ToolsetModuleEnabled "container-tools") {
$tools.AddToolVersion("Buildah", $(Get-BuildahVersion))
}
if (Test-ToolsetModuleEnabled "cmake") {
$tools.AddToolVersion("CMake", $(Get-CMakeVersion))
}
if ((Test-ToolsetModuleEnabled "codeql-bundle") -and (Test-IsX64)) {
    $tools.AddToolVersion("CodeQL Action Bundle", $(Get-CodeQLBundleVersion))
}
if (Test-ToolsetModuleEnabled "aws-tools") {
$tools.AddToolVersion("Docker Amazon ECR Credential Helper", $(Get-DockerAmazonECRCredHelperVersion))
}
if (Test-ToolsetModuleEnabled "docker") {
$tools.AddToolVersion("Docker Compose", $(Get-DockerComposeVersion))
$tools.AddToolVersion("Docker-Buildx", $(Get-DockerBuildxVersion))
$tools.AddToolVersion("Docker Client", $(Get-DockerClientVersion))
$tools.AddToolVersion("Docker Server", $(Get-DockerServerVersion))
}
if ((Test-ToolsetModuleEnabled "ruby") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $tools.AddToolVersion("Fastlane", $(Get-FastlaneVersion))
}
if (Test-ToolsetModuleEnabled "git") {
$tools.AddToolVersion("Git", $(Get-GitVersion))
}
if (Test-ToolsetModuleEnabled "git-lfs") {
$tools.AddToolVersion("Git LFS", $(Get-GitLFSVersion))
}
if (Test-ToolsetModuleEnabled "git") {
$tools.AddToolVersion("Git-ftp", $(Get-GitFTPVersion))
}
if ((Test-ToolsetModuleEnabled "haveged") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $tools.AddToolVersion("Haveged", $(Get-HavegedVersion))
}
if ((Test-ToolsetModuleEnabled "heroku") -and (Test-IsUbuntu22-X64)) {
    $tools.AddToolVersion("Heroku", $(Get-HerokuVersion))
}
$tools.AddToolVersion("jq", $(Get-JqVersion))
if (Test-ToolsetModuleEnabled "kubernetes-tools") {
$tools.AddToolVersion("Kind", $(Get-KindVersion))
$tools.AddToolVersion("Kubectl", $(Get-KubectlVersion))
$tools.AddToolVersion("Kustomize", $(Get-KustomizeVersion))
}
if ((Test-ToolsetModuleEnabled "leiningen") -and (Test-IsUbuntu22-X64)) {
    $tools.AddToolVersion("Leiningen", $(Get-LeiningenVersion))
}
if ((Test-ToolsetModuleEnabled "media-tools") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $tools.AddToolVersion("MediaInfo", $(Get-MediainfoVersion))
}
if ((Test-ToolsetModuleEnabled "mercurial") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $tools.AddToolVersion("Mercurial", $(Get-HGVersion))
}
if (Test-ToolsetModuleEnabled "kubernetes-tools") {
$tools.AddToolVersion("Minikube", $(Get-MinikubeVersion))
}
if (Test-ToolsetModuleEnabled "node") {
$tools.AddToolVersion("n", $(Get-NVersion))
}
if ((Test-ToolsetModuleEnabled "node_modules") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $tools.AddToolVersion("Newman", $(Get-NewmanVersion))
}
if (Test-ToolsetModuleEnabled "nvm") {
$tools.AddToolVersion("nvm", $(Get-NvmVersion))
}
$tools.AddToolVersion("OpenSSL", $(Get-OpensslVersion))
if (Test-ToolsetModuleEnabled "packer") {
$tools.AddToolVersion("Packer", $(Get-PackerVersion))
}
if ((Test-ToolsetModuleEnabled "node_modules") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $tools.AddToolVersion("Parcel", $(Get-ParcelVersion))
}
if (Test-ToolsetModuleEnabled "container-tools") {
$tools.AddToolVersion("Podman", $(Get-PodManVersion))
}
if ((Test-ToolsetModuleEnabled "pulumi") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $tools.AddToolVersion("Pulumi", $(Get-PulumiVersion))
}
if ((Test-ToolsetModuleEnabled "r") -and (Test-IsUbuntu22-X64)) {
    $tools.AddToolVersion("R", $(Get-RVersion))
}
if (Test-ToolsetModuleEnabled "container-tools") {
$tools.AddToolVersion("Skopeo", $(Get-SkopeoVersion))
}
if ((Test-ToolsetModuleEnabled "sphinx") -and ((Test-IsUbuntu22) -or (Test-IsUbuntu24))) {
    $tools.AddToolVersion("Sphinx Open Source Search Server", $(Get-SphinxVersion))
}
if ((Test-ToolsetModuleEnabled "svn") -and (Test-IsUbuntu22)) {
    $tools.AddToolVersion("SVN", $(Get-SVNVersion))
}
if ((Test-ToolsetModuleEnabled "terraform") -and (Test-IsUbuntu22)) {
    $tools.AddToolVersion("Terraform", $(Get-TerraformVersion))
}
if (Test-ToolsetModuleEnabled "pipx") {
$tools.AddToolVersion("yamllint", $(Get-YamllintVersion))
}
if (Test-ToolsetModuleEnabled "yq") {
$tools.AddToolVersion("yq", $(Get-YqVersion))
}
if (Test-ToolsetModuleEnabled "zstd") {
$tools.AddToolVersion("zstd", $(Get-ZstdVersion))
}
if (Test-ToolsetModuleEnabled "ninja") {
$tools.AddToolVersion("Ninja", $(Get-NinjaVersion))
}

# CLI Tools
$cliTools = $installedSoftware.AddHeader("CLI Tools")
if ((Test-ToolsetModuleEnabled "aliyun-cli") -and (Test-IsUbuntu22-X64)) {
    $cliTools.AddToolVersion("Alibaba Cloud CLI", $(Get-AlibabaCloudCliVersion))
}
if (Test-ToolsetModuleEnabled "aws-tools") {
$cliTools.AddToolVersion("AWS CLI", $(Get-AWSCliVersion))
$cliTools.AddToolVersion("AWS CLI Session Manager Plugin", $(Get-AWSCliSessionManagerPluginVersion))
$cliTools.AddToolVersion("AWS SAM CLI", $(Get-AWSSAMVersion))
}
if (Test-ToolsetModuleEnabled "azure-cli") {
$cliTools.AddToolVersion("Azure CLI", $(Get-AzureCliVersion))
}
if (Test-ToolsetModuleEnabled "azure-devops-cli") {
$cliTools.AddToolVersion("Azure CLI (azure-devops)", $(Get-AzureDevopsVersion))
}
if (Test-ToolsetModuleEnabled "github-cli") {
$cliTools.AddToolVersion("GitHub CLI", $(Get-GitHubCliVersion))
}
if (Test-ToolsetModuleEnabled "google-cloud-cli") {
$cliTools.AddToolVersion("Google Cloud CLI", $(Get-GoogleCloudCLIVersion))
}
if ((Test-ToolsetModuleEnabled "oras-cli") -and (Test-IsUbuntu22-X64)) {
    $cliTools.AddToolVersion("ORAS CLI", $(Get-ORASCliVersion))
}
if ((Test-ToolsetModuleEnabled "node_modules") -and (Test-IsUbuntu22)) {
    $cliTools.AddToolVersion("Netlify CLI", $(Get-NetlifyCliVersion))
    $cliTools.AddToolVersion("Vercel CLI", $(Get-VerselCliversion))
}
if ((Test-ToolsetModuleEnabled "oc-cli") -and (Test-IsUbuntu22)) {
    $cliTools.AddToolVersion("OpenShift CLI", $(Get-OCCliVersion))
}

# Java
if (Test-ToolsetModuleEnabled "java") {
    $installedSoftware.AddHeader("Java").AddTable($(Get-JavaVersionsTable))
}

# PHP Tools
if (Test-ToolsetModuleEnabled "php") {
    $phpTools = $installedSoftware.AddHeader("PHP Tools")
    $phpTools.AddToolVersionsListInline("PHP", $(Get-PHPVersions), "^\d+\.\d+")
    $phpTools.AddToolVersion("Composer", $(Get-ComposerVersion))
    $phpTools.AddToolVersion("PHPUnit", $(Get-PHPUnitVersion))
    $phpTools.AddNote("Both Xdebug and PCOV extensions are installed, but only Xdebug is enabled.")
}

# Haskell Tools
if ((Test-IsX64) -and (Test-ToolsetModuleEnabled "haskell")) {
    $haskellTools = $installedSoftware.AddHeader("Haskell Tools")
    $haskellTools.AddToolVersion("Cabal", $(Get-CabalVersion))
    $haskellTools.AddToolVersion("GHC", $(Get-GHCVersion))
    $haskellTools.AddToolVersion("GHCup", $(Get-GHCupVersion))
    $haskellTools.AddToolVersion("Stack", $(Get-StackVersion))
}

# Rust Tools
if (Test-ToolsetModuleEnabled "rust") {
    Initialize-RustEnvironment
    $rustTools = $installedSoftware.AddHeader("Rust Tools")
    $rustTools.AddToolVersion("Cargo", $(Get-CargoVersion))
    $rustTools.AddToolVersion("Rust", $(Get-RustVersion))
    $rustTools.AddToolVersion("Rustdoc", $(Get-RustdocVersion))
    $rustTools.AddToolVersion("Rustup", $(Get-RustupVersion))

    # Packages
    $rustToolsPackages = $rustTools.AddHeader("Packages")
    if (Test-IsUbuntu22) {
        $rustToolsPackages.AddToolVersion("Bindgen", $(Get-BindgenVersion))
        $rustToolsPackages.AddToolVersion("Cargo audit", $(Get-CargoAuditVersion))
        $rustToolsPackages.AddToolVersion("Cargo clippy", $(Get-CargoClippyVersion))
        $rustToolsPackages.AddToolVersion("Cargo outdated", $(Get-CargoOutdatedVersion))
        $rustToolsPackages.AddToolVersion("Cbindgen", $(Get-CbindgenVersion))
    }
    $rustToolsPackages.AddToolVersion("Rustfmt", $(Get-RustfmtVersion))
}

# Browsers and Drivers
if ((Test-ToolsetModuleEnabled "google-chrome") -or (Test-ToolsetModuleEnabled "microsoft-edge") -or (Test-ToolsetModuleEnabled "firefox") -or (Test-ToolsetModuleEnabled "selenium")) {
    $browsersTools = $installedSoftware.AddHeader("Browsers and Drivers")
    if (Test-IsX64) {
        if (Test-ToolsetModuleEnabled "google-chrome") {
            $browsersTools.AddToolVersion("Google Chrome", $(Get-ChromeVersion))
            $browsersTools.AddToolVersion("ChromeDriver", $(Get-ChromeDriverVersion))
            $browsersTools.AddToolVersion("Chromium", $(Get-ChromiumVersion))
        }
        if (Test-ToolsetModuleEnabled "microsoft-edge") {
            $browsersTools.AddToolVersion("Microsoft Edge", $(Get-EdgeVersion))
            $browsersTools.AddToolVersion("Microsoft Edge WebDriver", $(Get-EdgeDriverVersion))
        }
    }
    if (Test-ToolsetModuleEnabled "selenium") {
        $browsersTools.AddToolVersion("Selenium server", $(Get-SeleniumVersion))
    }
    if (Test-ToolsetModuleEnabled "firefox") {
        $browsersTools.AddToolVersion("Mozilla Firefox", $(Get-FirefoxVersion))
        $browsersTools.AddToolVersion("Geckodriver", $(Get-GeckodriverVersion))
    }

    # Environment variables
    $browsersTools.AddHeader("Environment variables").AddTable($(Build-BrowserWebdriversEnvironmentTable))
}

# .NET Tools
if ((Test-ToolsetModuleEnabled "dotnet") -and (Get-Command dotnet -CommandType Application -ErrorAction SilentlyContinue)) {
$netCoreTools = $installedSoftware.AddHeader(".NET Tools")
$netCoreTools.AddToolVersionsListInline(".NET Core SDK", $(Get-DotNetCoreSdkVersions), "^\d+\.\d+\.\d")
$netCoreTools.AddNodes($(Get-DotnetTools))
}

# Databases
$databasesTools = $installedSoftware.AddHeader("Databases")
if (Get-Command sqlite3 -CommandType Application -ErrorAction SilentlyContinue) {
    $databasesTools.AddToolVersion("sqlite3", $(Get-SqliteVersion))
}
if (Test-ToolsetModuleEnabled "postgresql") {
    $databasesTools.AddNode($(Build-PostgreSqlSection))
}
if (Test-ToolsetModuleEnabled "mysql") {
    $databasesTools.AddNode($(Build-MySQLSection))
}
if ((Test-IsUbuntu22-X64) -and (Test-ToolsetModuleEnabled "mssql-tools")) {
    $databasesTools.AddNode($(Build-MSSQLToolsSection))
}

# Cached Tools
# The cached tool set differs between images and architectures, so report
# whatever is actually present in the toolcache instead of hardcoding it.
$cachedToolVersions = [ordered]@{
    "Go"      = @{ Versions = @(if (Test-ToolsetModuleEnabled "go") { Get-ToolcacheGoVersions });     MajorVersionRegex = "^\d+\.\d+" }
    "Node.js" = @{ Versions = @(if (Test-ToolsetModuleEnabled "node") { Get-ToolcacheNodeVersions });   MajorVersionRegex = "^\d+" }
    "Python"  = @{ Versions = @(if (Test-ToolsetModuleEnabled "python") { Get-ToolcachePythonVersions }); MajorVersionRegex = "^\d+\.\d+" }
    "PyPy"    = @{ Versions = @(if (Test-ToolsetModuleEnabled "pypy") { Get-ToolcachePyPyVersions });   MajorVersionRegex = "^\d+\.\d+" }
    "Ruby"    = @{ Versions = @(if (Test-ToolsetModuleEnabled "ruby") { Get-ToolcacheRubyVersions });   MajorVersionRegex = "^\d+\.\d+" }
}

$availableCachedTools = @($cachedToolVersions.GetEnumerator() | Where-Object { $_.Value.Versions.Count -gt 0 })
if ($availableCachedTools.Count -gt 0) {
    $cachedTools = $installedSoftware.AddHeader("Cached Tools")
    foreach ($tool in $availableCachedTools) {
        $cachedTools.AddToolVersionsList($tool.Key, $tool.Value.Versions, $tool.Value.MajorVersionRegex)
    }
}

# PowerShell Tools
$powerShellTools = $installedSoftware.AddHeader("PowerShell Tools")
$powerShellTools.AddToolVersion("PowerShell", $(Get-PowershellVersion))
$powerShellTools.AddHeader("PowerShell Modules").AddNodes($(Get-PowerShellModules))

if ((Test-ToolsetModuleEnabled "apache") -or (Test-ToolsetModuleEnabled "nginx")) {
    $installedSoftware.AddHeader("Web Servers").AddTable($(Build-WebServersTable))
}

if ((Test-IsX64) -and (Test-ToolsetModuleEnabled "android")) {
    $androidTools = $installedSoftware.AddHeader("Android")
    $androidTools.AddTable($(Build-AndroidTable))

    $androidTools.AddHeader("Environment variables").AddTable($(Build-AndroidEnvironmentTable))
}

$aptPackages = @(Get-AptPackages)
if ($aptPackages.Count -gt 0) {
    $installedSoftware.AddHeader("Installed apt packages").AddTable($aptPackages)
}

$softwareReport.ToJson() | Out-File -FilePath "${OutputDirectory}/software-report.json" -Encoding UTF8NoBOM
$softwareReport.ToMarkdown() | Out-File -FilePath "${OutputDirectory}/software-report.md" -Encoding UTF8NoBOM