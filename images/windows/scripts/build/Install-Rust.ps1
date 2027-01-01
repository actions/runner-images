################################################################################
##  File:  Install-Rust.ps1
##  Desc:  Install Rust for Windows
##  Supply chain security: checksum validation for bootstrap, managed by rustup for workloads
################################################################################

if (Test-IsArm64) {
    $rustArch = "aarch64"
} else {
    $rustArch = "x86_64"
}

# Rust Env
$env:RUSTUP_HOME = "C:\Users\Default\.rustup"
$env:CARGO_HOME = "C:\Users\Default\.cargo"

# Download the latest rustup-init.exe for Windows
# See https://rustup.rs/#
$rustupPath = Invoke-DownloadWithRetry "https://static.rust-lang.org/rustup/dist/${rustArch}-pc-windows-msvc/rustup-init.exe"

#region Supply chain security
$distributorFileHash = (Invoke-RestMethod -Uri "https://static.rust-lang.org/rustup/dist/${rustArch}-pc-windows-msvc/rustup-init.exe.sha256").Trim()
Test-FileChecksum $rustupPath -ExpectedSHA256Sum $distributorFileHash
#endregion

# Install Rust by running rustup-init.exe (disabling the confirmation prompt with -y)
& $rustupPath -y --default-toolchain=stable --profile=minimal
if ($LASTEXITCODE -ne 0) {
    throw "Rust installation failed with exit code $LASTEXITCODE"
}

# Add %USERPROFILE%\.cargo\bin to USER PATH
Add-DefaultPathItem "%USERPROFILE%\.cargo\bin"
# Add Rust binaries to the path
$env:Path += ";$env:CARGO_HOME\bin"

if (Test-IsArm64) {
    rustup target add aarch64-pc-windows-msvc

    # Add target for building LLVM-MinGW (gnullvm) binaries
    rustup target add aarch64-pc-windows-gnullvm
} else {
    # Add i686 target for building 32-bit binaries
    rustup target add i686-pc-windows-msvc

    # Add target for building mingw-w64 binaries
    rustup target add x86_64-pc-windows-gnu
}

# Install common tools
rustup component add rustfmt clippy
if ($LASTEXITCODE -ne 0) {
    throw "Rust component installation failed with exit code $LASTEXITCODE"
}

if ((Test-IsWin22-X64) -or (Test-IsWin11-Arm64)) {
    # Tools to compile: they have no prebuilt Windows binaries
    $compiledTools = @("bindgen-cli", "cbindgen")
    # Tools to download, because they take the longest to compile: name = GitHub repository
    $prebuiltTools = @{ "cargo-outdated" = "kbknapp/cargo-outdated" }
    if (Test-IsArm64) {
        # cargo-audit has no prebuilt binary for Windows Arm64
        $compiledTools += "cargo-audit"
    } else {
        $prebuiltTools["cargo-audit"] = "rustsec/rustsec"
    }

    cargo install --locked $compiledTools
    if ($LASTEXITCODE -ne 0) {
        throw "Rust tools installation failed with exit code $LASTEXITCODE"
    }

    # The source that cargo records for tools installed from crates.io
    $cratesIoSource = "registry+https://github.com/rust-lang/crates.io-index"

    foreach ($tool in $prebuiltTools.Keys) {
        # Find the newest release file for this platform, GitHub provides its SHA256 digest
        $asset = (Get-GithubReleasesByVersion -Repository $prebuiltTools[$tool] -WithAssetsOnly).assets |
            Where-Object { $_.name -like "$tool-*$rustArch-pc-windows-msvc*.zip" } | Select-Object -First 1
        if (-not $asset.digest) {
            throw "No prebuilt $tool with a SHA256 digest found"
        }

        $archivePath = Invoke-DownloadWithRetry $asset.browser_download_url
        Test-FileChecksum $archivePath -ExpectedSHA256Sum ($asset.digest -replace "^sha256:")
        Expand-7ZipArchive -Path $archivePath -DestinationPath "$env:TEMP_DIR\$tool" -ExtractMethod "e"
        Copy-Item "$env:TEMP_DIR\$tool\$tool.exe" -Destination "$env:CARGO_HOME\bin" -ErrorAction Stop

        # Register the tool in cargo, otherwise "cargo install" of the same tool fails because the binary already exists
        $version = [regex]::Match($asset.name, "\d+\.\d+\.\d+").Value
        Add-Content "$env:CARGO_HOME\.crates.toml" "`"$tool $version ($cratesIoSource)`" = [`"$tool.exe`"]"
    }

    # Cleanup Cargo crates cache
    Remove-Item "${env:CARGO_HOME}\registry\*" -Recurse -Force
}

Invoke-PesterTests -TestFile "Rust"
