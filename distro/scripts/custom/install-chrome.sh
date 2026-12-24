#!/bin/bash

# Google's own arm64 build from Google's apt repository, so the browser keeps
# getting security updates. Ubuntu only ships Chromium as a snap.

set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

KEY=/etc/apt/keyrings/google-chrome.asc
LIST=/etc/apt/sources.list.d/google-chrome-bootstrap.list

mkdir -p /etc/apt/keyrings /etc/apt/sources.list.d
wget -q https://dl.google.com/linux/linux_signing_key.pub -O "$KEY"
echo "deb [arch=$(dpkg --print-architecture) signed-by=$KEY] https://dl.google.com/linux/chrome-stable/deb/ stable main" > "$LIST"

apt-get update -y
apt-get install -y google-chrome-stable

# The package has now registered the repository and its key itself
rm -f "$LIST" "$KEY"
