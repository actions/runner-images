Describe "Rust" {
    BeforeAll {
        $env:RUSTUP_HOME = "C:\Users\Default\.rustup"
        $env:CARGO_HOME = "C:\Users\Default\.cargo"
        $env:Path += ";$env:CARGO_HOME\bin"
    }

    if (Test-IsWin25-X64) {
        $rustTools = @(
            @{ToolName = "rustup"; binPath = "C:\Users\Default\.cargo\bin\rustup.exe"}
            @{ToolName = "rustc"; binPath = "C:\Users\Default\.cargo\bin\rustc.exe"}
            @{ToolName = "cargo"; binPath = "C:\Users\Default\.cargo\bin\cargo.exe"}
        )
    } else {
        $rustTools = @(
            @{ToolName = "rustup"; binPath = "C:\Users\Default\.cargo\bin\rustup.exe"}
            @{ToolName = "rustc"; binPath = "C:\Users\Default\.cargo\bin\rustc.exe"}
            @{ToolName = "bindgen.exe"; binPath = "C:\Users\Default\.cargo\bin\bindgen.exe"}
            @{ToolName = "cbindgen.exe"; binPath = "C:\Users\Default\.cargo\bin\cbindgen.exe"}
            @{ToolName = "cargo"; binPath = "C:\Users\Default\.cargo\bin\cargo.exe"}
            @{ToolName = "cargo audit"; binPath = "C:\Users\Default\.cargo\bin\cargo-audit.exe"}
            @{ToolName = "cargo outdated"; binPath = "C:\Users\Default\.cargo\bin\cargo-outdated.exe"}
        )
    }

    $rustEnvNotExists = @(
        @{envVar = "RUSTUP_HOME"}
        @{envVar = "CARGO_HOME"}
    )

    $rustTargetNames = if (Test-IsArm64) {
        @("aarch64-pc-windows-msvc", "aarch64-pc-windows-gnullvm")
    } else {
        @("i686-pc-windows-msvc", "x86_64-pc-windows-gnu")
    }
    $rustTargets = $rustTargetNames | ForEach-Object { @{ Target = $_ } }

    It "C:\Users\Default\.rustup and C:\Users\Default\.cargo folders exist" {
        "C:\Users\Default\.rustup", "C:\Users\Default\.cargo" | Should -Exist
    }

    It "cargo tools are registered in cargo" -Skip:(Test-IsWin25-X64) {
        $installedTools = (cargo install --list) -join "`n"
        "bindgen-cli", "cbindgen", "cargo-audit", "cargo-outdated" | ForEach-Object { $installedTools | Should -Match "(?m)^$_ v" }
    }

    It "<envVar> environment variable does not exist" -TestCases $rustEnvNotExists {
        [Environment]::GetEnvironmentVariables("Machine").ContainsKey($envVar) | Should -BeFalse
    }

    It "<ToolName> is installed to the '<binPath>' folder" -TestCases $rustTools {
        "$ToolName --version" | Should -ReturnZeroExitCode
        $binPath | Should -Exist
    }

    It "<Target> rustup target is installed" -TestCases $rustTargets {
        (rustup target list --installed) | Should -Contain $Target
    }
}
