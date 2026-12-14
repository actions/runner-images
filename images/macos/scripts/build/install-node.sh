#!/bin/bash -e -o pipefail
################################################################################
##  File:  install-node.sh
##  Desc:  Install Node.js
################################################################################

source ~/utils/utils.sh

defaultVersion=$(get_toolset_value '.node.default')

if ! is_Arm64; then
    # Node dependency simdjson is not available for Intel macOS images since 2026.08.31
    COMMIT=e13ded35d324fe5e3eb9ac4d3c2be05cab13cf72
    FILE_NAME="s/simdjson.rb"
    FORMULA_NAME="simdjson"
    brew_install_pinned_formula "$FORMULA_NAME" "$FILE_NAME" "$COMMIT"

    # For Intel - installing Node without updating dependencies
    echo "Installing Node.js $defaultVersion"
    brew_smart_install "node@$defaultVersion" 1
else
    # For ARM - normal installation
    echo "Installing Node.js $defaultVersion"
    brew_smart_install "node@$defaultVersion"
fi

brew link node@$defaultVersion --force --overwrite

echo Installing yarn...
yarn_installer_path=$(download_with_retry "https://yarnpkg.com/install.sh")
bash $yarn_installer_path

invoke_tests "Node" "Node.js"
