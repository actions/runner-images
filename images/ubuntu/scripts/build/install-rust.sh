#!/bin/bash -e
################################################################################
##  File:  install-rust.sh
##  Desc:  Install Rust
################################################################################

# Source the helpers for use with the script
source $HELPER_SCRIPTS/etc-environment.sh
source $HELPER_SCRIPTS/os.sh
source $HELPER_SCRIPTS/install.sh

export RUSTUP_HOME=/etc/skel/.rustup
export CARGO_HOME=/etc/skel/.cargo

curl -fsSL https://sh.rustup.rs | sh -s -- -y --default-toolchain=stable --profile=minimal

# Initialize environment variables
source $CARGO_HOME/env

# Install common tools
rustup component add rustfmt clippy

if is_ubuntu22; then
    cargo install --locked bindgen-cli cbindgen

    # Download cargo-audit and cargo-outdated, because they take the longest to compile
    arch=$(uname -m)
    # Make root the owner of the extracted files instead of the user from the archive
    tar_options="--no-same-owner"

    cargo_audit_path=$(download_github_release_asset "rustsec/rustsec" "^cargo-audit-${arch}-unknown-linux-gnu-")
    tar -xzf "$cargo_audit_path" -C "$CARGO_HOME/bin" $tar_options --strip-components=1 --wildcards '*/cargo-audit'

    cargo_outdated_path=$(download_github_release_asset "kbknapp/cargo-outdated" "^cargo-outdated-.*-${arch}-unknown-linux-musl")
    tar -xzf "$cargo_outdated_path" -C "$CARGO_HOME/bin" $tar_options cargo-outdated

    # Register the tools in cargo, otherwise "cargo install" of the same tool fails because the binary already exists
    crates_io_source="registry+https://github.com/rust-lang/crates.io-index"
    for tool in audit outdated; do
        version=$(cargo $tool --version | grep -m 1 -oP '\d+\.\d+\.\d+')
        echo "\"cargo-$tool $version ($crates_io_source)\" = [\"cargo-$tool\"]" >> "$CARGO_HOME/.crates.toml"
    done
fi

# Cleanup Cargo cache
rm -rf ${CARGO_HOME}/registry/*

# Update /etc/environment
prepend_etc_environment_path '$HOME/.cargo/bin'

invoke_tests "Tools" "Rust"
