#!/bin/bash -e
################################################################################
##  File: configure-system.sh
##  Desc: Post deployment system configuration actions
################################################################################

source $HELPER_SCRIPTS/etc-environment.sh
source $HELPER_SCRIPTS/os.sh

echo "chmod -R 777 /opt"
chmod -R 777 /opt
# pipx >= 1.19.3 refuses to create venvs when any parent directory is group/other-writable
# (unless it is sticky). Keep /opt usable by everyone (sticky), but make PIPX_HOME private.
mkdir -p /opt/pipx/venvs
chmod -R go-w /opt/pipx
chmod 1777 /opt
echo "chmod -R 777 /usr/share"
chmod -R 777 /usr/share

# Remove quotes around PATH
ENVPATH=$(grep 'PATH=' /etc/environment | head -n 1 | sed -z 's/^PATH=*//')
ENVPATH=${ENVPATH#"\""}
ENVPATH=${ENVPATH%"\""}
replace_etc_environment_variable "PATH" "${ENVPATH}"
echo "Updated /etc/environment: $(cat /etc/environment)"
