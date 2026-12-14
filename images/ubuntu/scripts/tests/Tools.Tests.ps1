Import-Module "$PSScriptRoot/../helpers/Common.Helpers.psm1"
Describe "azcopy" -Skip:(-not (Test-ToolsetModuleEnabled "azcopy")) {
    It "azcopy" {
        "azcopy --version" | Should -ReturnZeroExitCode
    }

    It "azcopy10 link exists" {
        "azcopy10 --version" | Should -ReturnZeroExitCode
    }
}

Describe "Bicep" -Skip:((Test-IsArm64) -or -not (Test-ToolsetModuleEnabled "bicep")) {
    It "Bicep" {
        "bicep --version" | Should -ReturnZeroExitCode
    }
}

Describe "Rust" -Skip:(-not (Test-ToolsetModuleEnabled "rust")) {
    BeforeAll {
        $env:PATH = "/etc/skel/.cargo/bin:/etc/skel/.rustup/bin:$($env:PATH)"
        $env:RUSTUP_HOME = "/etc/skel/.rustup"
        $env:CARGO_HOME = "/etc/skel/.cargo"
    }

    It "Rustup is installed" {
        "rustup --version" | Should -ReturnZeroExitCode
    }

    It "Rustc is installed" {
        "rustc --version" | Should -ReturnZeroExitCode
    }

    It "Rustdoc is installed" {
        "rustdoc --version" | Should -ReturnZeroExitCode
    }

    It "Rustfmt is installed" {
        "rustfmt --version" | Should -ReturnZeroExitCode
    }
    
    It "cargo" {
        "cargo --version" | Should -ReturnZeroExitCode
    }

    Context "Cargo dependencies" -Skip:((-not (Test-IsUbuntu22))) {
        It "bindgen" {
            "bindgen --version" | Should -ReturnZeroExitCode
        }

        It "cbindgen" {
            "cbindgen --version" | Should -ReturnZeroExitCode
        }

        It "cargo-clippy" {
            "cargo-clippy --version" | Should -ReturnZeroExitCode
        }

        It "Cargo audit" {
            "cargo audit --version" | Should -ReturnZeroExitCode
        }

        It "Cargo outdated" {
            "cargo outdated --version" | Should -ReturnZeroExitCode
        }
    }
}

Describe "Docker" -Skip:(-not (Test-ToolsetModuleEnabled "docker")) {
    It "docker client" {
        $version=(Get-ToolsetContent).docker.components | Where-Object { $_.package -eq 'docker-ce-cli' } | Select-Object -ExpandProperty version
        If ($version -ne "latest") {
            $(sudo docker version --format '{{.Client.Version}}') | Should -BeLike "*$version*"
        }else{
            "sudo docker version --format '{{.Client.Version}}'" | Should -ReturnZeroExitCode
        }
    }

    It "docker server" {
        $version=(Get-ToolsetContent).docker.components | Where-Object { $_.package -eq 'docker-ce' } | Select-Object -ExpandProperty version
        If ($version -ne "latest") {
            $(sudo docker version --format '{{.Server.Version}}') | Should -BeLike "*$version*"
        }else{
            "sudo docker version --format '{{.Server.Version}}'" | Should -ReturnZeroExitCode
        }
    }

    It "docker client/server versions match" {
        $clientVersion = $(sudo docker version --format '{{.Client.Version}}')
        $serverVersion = $(sudo docker version --format '{{.Server.Version}}')
        $clientVersion | Should -Be $serverVersion
    }

    It "docker buildx" {
        $version=(Get-ToolsetContent).docker.plugins | Where-Object { $_.plugin -eq 'buildx' } | Select-Object -ExpandProperty version
        If ($version -ne "latest") {
            $(docker buildx version) | Should -BeLike "*$version*"
        }else{
            "docker buildx" | Should -ReturnZeroExitCode
        }
    }

    It "docker compose" {
        $version=(Get-ToolsetContent).docker.plugins | Where-Object { $_.plugin -eq 'compose' } | Select-Object -ExpandProperty version
        If ($version -ne "latest") {
            $(docker compose version --short) | Should -BeLike "*$version*"
        }else{
            "docker compose version --short" | Should -ReturnZeroExitCode
        }
    }

    It "docker-credential-ecr-login" {
        "docker-credential-ecr-login -v" | Should -ReturnZeroExitCode
    }
}

Describe "Ansible" -Skip:(-not (Test-ToolsetModuleEnabled "ansible")) {
    It "Ansible" {
        "ansible --version" | Should -ReturnZeroExitCode
    }
}

Describe "Bazel" -Skip:(-not (Test-ToolsetModuleEnabled "bazel")) {
    It "<ToolName>" -TestCases @(
        @{ ToolName = "bazel" }
        @{ ToolName = "bazelisk" }
    ) {
        "$ToolName --version"| Should -ReturnZeroExitCode
    }
}

Describe "clang" -Skip:(-not (Test-ToolsetModuleEnabled "clang")) {
    $testCases = @()
    if (Test-ToolsetModuleEnabled "clang") {
        $testCases = (Get-ToolsetContent).clang.Versions | ForEach-Object { @{ClangVersion = $_} }
    }

    It "clang <ClangVersion>" -TestCases $testCases {
        "clang-$ClangVersion --version" | Should -ReturnZeroExitCode
        "clang++-$ClangVersion --version" | Should -ReturnZeroExitCode
        "clang-format-$ClangVersion --version" | Should -ReturnZeroExitCode
        "clang-tidy-$ClangVersion --version" | Should -ReturnZeroExitCode
        "run-clang-tidy-$ClangVersion --help" | Should -ReturnZeroExitCode
    }
}

Describe "Cmake" -Skip:(-not (Test-ToolsetModuleEnabled "cmake")) {
    It "cmake" {
        "cmake --version" | Should -ReturnZeroExitCode
    }
}

Describe "gcc" -Skip:(-not (Test-ToolsetModuleEnabled "gcc")) {
    $testCases = @()
    if (Test-ToolsetModuleEnabled "gcc") {
        $testCases = (Get-ToolsetContent).gcc.Versions | ForEach-Object { @{GccVersion = $_} }
    }

    It "gcc <GccVersion>" -TestCases $testCases {
        "$GccVersion --version" | Should -ReturnZeroExitCode
    }
}

Describe "gfortran" -Skip:(-not (Test-ToolsetModuleEnabled "gfortran")) {
    $testCases = @()
    if (Test-ToolsetModuleEnabled "gfortran") {
        $testCases = (Get-ToolsetContent).gfortran.Versions | ForEach-Object { @{GfortranVersion = $_} }
    }

    It "gfortran <GfortranVersion>" -TestCases $testCases {
        "$GfortranVersion --version" | Should -ReturnZeroExitCode
    }
}

Describe "Mono" -Skip:((-not (Test-IsUbuntu22)) -or -not (Test-ToolsetModuleEnabled "mono")) {
    It "mono" {
        "mono --version" | Should -ReturnZeroExitCode
    }

    It "msbuild" {
        "msbuild -version" | Should -ReturnZeroExitCode
    }

    It "nuget" {
        "nuget" | Should -ReturnZeroExitCode
    }
}

Describe "MSSQLCommandLineTools" -Skip:((-not (Test-IsUbuntu22-X64)) -or -not (Test-ToolsetModuleEnabled "mssql-tools")) {
    It "sqlcmd" {
        "sqlcmd -?" | Should -ReturnZeroExitCode
    }
}

Describe "SqlPackage" -Skip:((-not (Test-IsUbuntu22-X64)) -or -not (Test-ToolsetModuleEnabled "sqlpackage")) {
    It "sqlpackage" {
        "sqlpackage /version" | Should -ReturnZeroExitCode
    }
}

Describe "R" -Skip:((-not (Test-IsUbuntu22-X64)) -or -not (Test-ToolsetModuleEnabled "r")) {
    It "r" {
        "R --version" | Should -ReturnZeroExitCode
    }
}

Describe "Sbt" -Skip:((-not (Test-IsUbuntu22-X64)) -or -not (Test-ToolsetModuleEnabled "sbt")) {
    It "sbt" {
        "sbt --version" | Should -ReturnZeroExitCode
    }
}

Describe "Selenium" -Skip:(-not (Test-ToolsetModuleEnabled "selenium")) {
    It "Selenium is installed" {
        $seleniumPath = Join-Path "/usr/share/java" "selenium-server.jar"
        $seleniumPath | Should -Exist
    }
}

Describe "Terraform" -Skip:((-not (Test-IsUbuntu22)) -or -not (Test-ToolsetModuleEnabled "terraform")) {
    It "terraform" {
        "terraform --version" | Should -ReturnZeroExitCode
    }
}

Describe "Zstd" -Skip:(-not (Test-ToolsetModuleEnabled "zstd")) {
    It "zstd" {
        "zstd --version" | Should -ReturnZeroExitCode
    }

    It "pzstd" {
        "pzstd --version" | Should -ReturnZeroExitCode
    }
}

Describe "Vcpkg" -Skip:(-not (Test-ToolsetModuleEnabled "vcpkg")) {
    It "vcpkg" {
        "vcpkg version" | Should -ReturnZeroExitCode
    }
}

Describe "Git" -Skip:(-not (Test-ToolsetModuleEnabled "git")) {
    It "git" {
        "git --version" | Should -ReturnZeroExitCode
    }

    # https://github.com/actions/runner-images/issues/14583
    It "git comes from the git-core PPA" {
        $(dpkg-query -W -f '${Version}' git) | Should -BeLike "*ppa*"
    }

    It "git-ftp" {
        "git-ftp --version" | Should -ReturnZeroExitCode
    }
}

Describe "Git-lfs" -Skip:(-not (Test-ToolsetModuleEnabled "git-lfs")) {
    It "git-lfs" {
        "git-lfs --version" | Should -ReturnZeroExitCode
    }
}

Describe "Heroku" -Skip:((-not (Test-IsUbuntu22-X64)) -or -not (Test-ToolsetModuleEnabled "heroku")) {
    It "heroku" {
        "heroku --version" | Should -ReturnZeroExitCode
    }
}

Describe "Homebrew" -Skip:(-not (Test-ToolsetModuleEnabled "brew")) {
    It "homebrew" {
        "/home/linuxbrew/.linuxbrew/bin/brew --version" | Should -ReturnZeroExitCode
    }
}

Describe "Julia" -Skip:((-not ((Test-IsUbuntu22-X64) -or (Test-IsUbuntu24-X64))) -or -not (Test-ToolsetModuleEnabled "julia")) {
    It "julia" {
        "julia --version" | Should -ReturnZeroExitCode
    }
}

Describe "Kubernetes tools" -Skip:(-not (Test-ToolsetModuleEnabled "kubernetes-tools")) {
    It "kind" {
        "kind version" | Should -ReturnZeroExitCode
    }

    It "kubectl" {
        "kubectl version --client=true" | Should -ReturnZeroExitCode
        "kubectl version --client=true" | Should -OutputTextMatchingRegex "Client Version: v|GitVersion:\s*v|clientVersion"
    }

    It "helm" {
        "helm version --short" | Should -ReturnZeroExitCode
    }

    It "minikube" {
        "minikube version --short" | Should -ReturnZeroExitCode
    }

    It "kustomize" {
        "kustomize version" | Should -ReturnZeroExitCode
    }
}

Describe "Leiningen" -Skip:((-not (Test-IsUbuntu22-X64)) -or -not (Test-ToolsetModuleEnabled "leiningen")) {
    It "leiningen" {
        "lein --version" | Should -ReturnZeroExitCode
    }
}

Describe "Conda" -Skip:((-not ((Test-IsUbuntu22-X64) -or (Test-IsUbuntu24-X64))) -or -not (Test-ToolsetModuleEnabled "miniconda")) {
    It "conda" {
        "conda --version" | Should -ReturnZeroExitCode
    }
}

Describe "Packer" -Skip:(-not (Test-ToolsetModuleEnabled "packer")) {
    It "packer" {
        "packer --version" | Should -ReturnZeroExitCode
    }
}

Describe "Pulumi" -Skip:((Test-IsUbuntu26) -or -not (Test-ToolsetModuleEnabled "pulumi")) {
    It "pulumi" {
        "pulumi version" | Should -ReturnZeroExitCode
    }
}

Describe "Containers" -Skip:(-not (Test-ToolsetModuleEnabled "container-tools")) {
    $testCases = @("podman", "buildah", "skopeo") | ForEach-Object { @{ContainerCommand = $_} }

    It "<ContainerCommand>" -TestCases $testCases {
        "$ContainerCommand -v" | Should -ReturnZeroExitCode
    }

    # https://github.com/actions/runner-images/issues/7753
    It "podman networking" -TestCases "podman CNI plugins" {
        "podman network create -d bridge test-net" | Should -ReturnZeroExitCode
        "podman network ls" | Should -Not -OutputTextMatchingRegex "Error"
        "podman network rm test-net" | Should -ReturnZeroExitCode
    }

    # https://github.com/actions/runner-images/issues/14611
    It "podman is installed from the Ubuntu package" {
        (Get-Command podman).Source | Should -Be "/usr/bin/podman"
        "dpkg-query --show podman" | Should -ReturnZeroExitCode
    }

    # https://github.com/actions/runner-images/issues/14406
    # registries.conf must be valid v2 format; a v1 file is rejected by newer podman.
    It "podman registries.conf" {
        "podman info" | Should -ReturnZeroExitCode

        $registriesConfigPath = "/etc/containers/registries.conf"
        $registriesConfigPath | Should -Exist

        $registriesConfig = Get-Content $registriesConfigPath -Raw
        $registriesConfig | Should -Match ([regex]::Escape('unqualified-search-registries = ["docker.io", "quay.io"]'))
    }

    # https://github.com/actions/runner-images/issues/14477
    It "<Directory> is owned by root" -TestCases @(
        @{ Directory = "/usr" }
        @{ Directory = "/etc" }
        @{ Directory = "/usr/local" }
        @{ Directory = "/usr/local/bin" }
    ) {
        $(stat -c "%U" $Directory) | Should -Be "root"
    }

    # https://github.com/actions/runner-images/issues/14516
    It "fusermount3 resolves to the setuid distro helper, not the podman bundle shadow" -Skip:(Test-IsUbuntu26) {
        (Get-Command fusermount3).Source | Should -Be "/usr/bin/fusermount3"
    }

}

Describe "nvm" -Skip:(-not (Test-ToolsetModuleEnabled "nvm")) {
    It "nvm" {
        "source /etc/skel/.nvm/nvm.sh && nvm --version" | Should -ReturnZeroExitCode
    }
}

Describe "Python" -Skip:(-not (Test-ToolsetModuleEnabled "python")) {
    $testCases = @()

    foreach ($commandName in @("python", "pip", "python3", "pip3")) {
        if (Get-Command $commandName -ErrorAction SilentlyContinue) {
            $testCases += @{ PythonCommand = $commandName }
        }
    }

    if (-not $testCases) {
        It "Python is installed" {
            throw "No Python command was discovered on PATH for the active image."
        }
    }

    It "<PythonCommand>" -TestCases $testCases {
        "$PythonCommand --version" | Should -ReturnZeroExitCode
    }
}

Describe "Ruby" -Skip:(-not (Test-ToolsetModuleEnabled "ruby")) {
    $testCases = @("ruby", "gem") | ForEach-Object { @{RubyCommand = $_} }

    It "<RubyCommand>" -TestCases $testCases {
        "$RubyCommand --version" | Should -ReturnZeroExitCode
    }

    $gemTestCases = @()
    if (Test-ToolsetModuleEnabled "ruby") {
        $rubygems = (Get-ToolsetContent).PSObject.Properties['rubygems']
        if ($rubygems) {
            $gemTestCases = $rubygems.Value | ForEach-Object { @{gemName = $_.name} }
        }
    }

    if ($gemTestCases) {
        It "Gem <gemName> is installed" -TestCases $gemTestCases {
            "gem list -i '^$gemName$'" | Should -OutputTextMatchingRegex "true"
        }
    }
}

Describe "yq" -Skip:(-not (Test-ToolsetModuleEnabled "yq")) {
    It "yq" {
        "yq -V" | Should -ReturnZeroExitCode
    }
}

Describe "Kotlin" -Skip:(-not (Test-ToolsetModuleEnabled "kotlin")) {
    It "kapt" {
        "kapt -version" | Should -ReturnZeroExitCode
    }

    It "kotlin" {
        "kotlin -version" | Should -ReturnZeroExitCode
    }

    It "kotlinc" {
        "kotlinc -version" | Should -ReturnZeroExitCode
    }

    It "kotlinc-jvm" {
        "kotlinc-jvm -version" | Should -ReturnZeroExitCode
    }

    It "kotlinc-js" {
        "kotlinc-js -help" | Should -ReturnZeroExitCode
    }
}

Describe "Ninja" -Skip:(-not (Test-ToolsetModuleEnabled "ninja")) {
    BeforeAll {
        New-item -Path "/tmp/ninjaproject" -ItemType Directory -Force
@'
cmake_minimum_required(VERSION 3.10)
project(NinjaTest C)
add_executable(ninja main.c)
'@ | Out-File -FilePath "/tmp/ninjaproject/CMakeLists.txt"

@'
int main(void) {
    return 0;
}
'@ | Out-File -FilePath "/tmp/ninjaproject/main.c"

        "cmake -GNinja -S /tmp/ninjaproject -B /tmp/ninjaproject/build" | Should -ReturnZeroExitCode
    }

    It "Make a simple ninja project" {
        $buildFilePath = Join-Path "/tmp/ninjaproject/build" "build.ninja"
        $buildFilePath | Should -Exist
    }

    It "build.ninja file should exist" {
        $buildFilePath = Join-Path "/tmp/ninjaproject/build" "build.ninja"
        $buildFilePath | Should -Exist
    }

    It "Build a simple ninja project" {
        "ninja -C /tmp/ninjaproject/build" | Should -ReturnZeroExitCode
    }

    It "Built ninja artifact should exist" {
        $binaryPath = Join-Path "/tmp/ninjaproject/build" "ninja"
        $binaryPath | Should -Exist
    }

    It "Ninja" {
        "ninja --version" | Should -ReturnZeroExitCode
    }

    AfterAll {
        Remove-Item -Path "/tmp/ninjaproject" -Recurse -Force
    }
}

Describe "AWF" -Skip:((Test-IsUbuntu22) -or -not (Test-ToolsetModuleEnabled "awf")) {
    It "AWF toolcache directory exists" {
        $awfPath = Join-Path $env:AGENT_TOOLSDIRECTORY "agentic-workflow-firewall-js"
        $awfPath | Should -Exist
    }

    It "At least 3 versions are installed" {
        $awfPath = Join-Path $env:AGENT_TOOLSDIRECTORY "agentic-workflow-firewall-js"
        (Get-ChildItem -Path $awfPath -Directory).Count | Should -BeGreaterOrEqual 3
    }

    It "AWF JS bundle exists" {
        $awfPath = Join-Path $env:AGENT_TOOLSDIRECTORY "agentic-workflow-firewall-js"
        $latestVersion = Get-ChildItem -Path $awfPath -Directory | Sort-Object -Property { [version]$_.Name } -Descending | Select-Object -First 1
        $bundlePath = Join-Path $latestVersion.FullName "x64" "awf-bundle.js"
        $bundlePath | Should -Exist
    }
}

Describe "Copilot CLI" -Skip:((Test-IsUbuntu22) -or -not (Test-ToolsetModuleEnabled "copilot-cli")) {
    It "Copilot CLI toolcache directory exists" {
        $copilotPath = Join-Path $env:AGENT_TOOLSDIRECTORY "copilot-cli"
        $copilotPath | Should -Exist
    }

    It "Copilot CLI binary exists in toolcache" {
        $arch = if ((uname -m) -eq "aarch64") { "arm64" } else { "x64" }
        $copilotPath = Join-Path $env:AGENT_TOOLSDIRECTORY "copilot-cli"
        $latestVersion = Get-ChildItem -Path $copilotPath -Directory | Sort-Object -Property { [version]$_.Name } -Descending | Select-Object -First 1
        $binPath = Join-Path $latestVersion.FullName $arch "bin" "copilot"
        $binPath | Should -Exist
    }

    It "Copilot CLI toolcache .complete marker exists" {
        $arch = if ((uname -m) -eq "aarch64") { "arm64" } else { "x64" }
        $copilotPath = Join-Path $env:AGENT_TOOLSDIRECTORY "copilot-cli"
        $latestVersion = Get-ChildItem -Path $copilotPath -Directory | Sort-Object -Property { [version]$_.Name } -Descending | Select-Object -First 1
        $completeMarker = Join-Path $latestVersion.FullName "$arch.complete"
        $completeMarker | Should -Exist
    }
}