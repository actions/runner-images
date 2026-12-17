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
    cargo install --locked bindgen-cli

    arch=$(uname -m)
    cbindgen_asset="cbindgen-ubuntu22.04"
    if is_arm64; then
        cbindgen_asset="cbindgen-ubuntu22.04-aarch64"
    fi

    cbindgen_path=$(download_github_release_asset "mozilla/cbindgen" "^${cbindgen_asset}$")
    install "$cbindgen_path" "$CARGO_HOME/bin/cbindgen"

    cargo_audit_path=$(download_github_release_asset "rustsec/rustsec" "^cargo-audit-${arch}-unknown-linux-gnu-.*[.]tgz$")
    tar -xzf "$cargo_audit_path" -C "$CARGO_HOME/bin" --strip-components=1 --no-same-owner --wildcards '*/cargo-audit'

    cargo_outdated_path=$(download_github_release_asset "kbknapp/cargo-outdated" "^cargo-outdated-.*-${arch}-unknown-linux-musl[.]tar[.]gz$")
    mkdir -p /tmp/cargo-outdated
    tar -xzf "$cargo_outdated_path" -C /tmp/cargo-outdated
    install "$(find /tmp/cargo-outdated -type f -name cargo-outdated)" "$CARGO_HOME/bin/cargo-outdated"

    # Register the tools in cargo, otherwise "cargo install" of the same tool fails because the binary already exists
    for tool in cbindgen cargo-audit cargo-outdated; do
        # cargo-* tools report their version only as cargo subcommands, e.g. "cargo audit --version"
        version=$(${tool/-/ } --version | grep -m 1 -oP '\d+\.\d+\.\d+')
        echo "\"$tool $version (registry+https://github.com/rust-lang/crates.io-index)\" = [\"$tool\"]" >> "$CARGO_HOME/.crates.toml"
    done
fi

# Cleanup Cargo cache
rm -rf ${CARGO_HOME}/registry/*

# Update /etc/environment
prepend_etc_environment_path '$HOME/.cargo/bin'

invoke_tests "Tools" "Rust"
