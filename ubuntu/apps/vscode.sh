#!/bin/bash
# VS Code из репозитория Microsoft (deb822), чтобы обновлялся через apt. Ключ — во временный каталог.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > "$tmp/microsoft.gpg"
sudo install -D -m 644 "$tmp/microsoft.gpg" /usr/share/keyrings/microsoft.gpg
sudo tee /etc/apt/sources.list.d/vscode.sources > /dev/null <<EOF
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64,arm64,armhf
Signed-By: /usr/share/keyrings/microsoft.gpg
EOF
sudo rm -f /etc/apt/sources.list.d/vscode.list

sudo apt update
sudo apt install -y code
