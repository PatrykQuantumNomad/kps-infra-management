#!/bin/bash

# Script to download and install Terragrunt
# Usage: ./install_terragrunt.sh <TERRAGRUNT_VERSION> <ARCH>
# Where <TERRAGRUNT_VERSION> is the desired version of Terragrunt,
# and <ARCH> can be 'arm64', 'amd64', or '386'.

set -e

TERRAGRUNT_VERSION=$1
ARCH=$2

# Construct the download URL based on the provided version and architecture
DOWNLOAD_URL="https://github.com/gruntwork-io/terragrunt/releases/download/v${TERRAGRUNT_VERSION}/terragrunt_linux_${ARCH}"

# Download Terragrunt binary
wget -nv "${DOWNLOAD_URL}"

# Install Terragrunt to /usr/local/bin
install -o 0 -g 0 -m 0755 "terragrunt_linux_${ARCH}" /usr/local/bin/terragrunt

# Clean up: remove the downloaded file
rm -f "terragrunt_linux_${ARCH}"

echo "Terragrunt v${TERRAGRUNT_VERSION} for ${ARCH} installed successfully."
