#!/bin/bash
# Node.js из NodeSource, формат deb822. Ключ качается во временный каталог: сбой не оставит пустой keyring.
set -euo pipefail
NODE_MAJOR=24
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# старый/битый источник убрать до первого update, иначе apt 3 упадёт на нём
sudo rm -f /etc/apt/sources.list.d/nodesource.list /etc/apt/sources.list.d/nodesource.sources
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor > "$tmp/keyring.gpg"
sudo install -D -m 644 "$tmp/keyring.gpg" /etc/apt/keyrings/nodesource.gpg
sudo tee /etc/apt/sources.list.d/nodesource.sources > /dev/null <<EOF
Types: deb
URIs: https://deb.nodesource.com/node_$NODE_MAJOR.x
Suites: nodistro
Components: main
Signed-By: /etc/apt/keyrings/nodesource.gpg
EOF

sudo apt-get update
sudo apt-get install -y nodejs
