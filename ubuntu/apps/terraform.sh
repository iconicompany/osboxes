#!/bin/bash
# Terraform из репозитория HashiCorp, формат deb822. Ключ качается во временный каталог: сбой не оставит пустой keyring.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

wget -qO- https://apt.releases.hashicorp.com/gpg | gpg --dearmor > "$tmp/keyring.gpg"
sudo install -m 644 "$tmp/keyring.gpg" /usr/share/keyrings/hashicorp-archive-keyring.gpg
sudo tee /etc/apt/sources.list.d/hashicorp.sources > /dev/null <<EOF
Types: deb
URIs: https://apt.releases.hashicorp.com
Suites: $(. /etc/os-release; echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: main
Signed-By: /usr/share/keyrings/hashicorp-archive-keyring.gpg
EOF
sudo rm -f /etc/apt/sources.list.d/hashicorp.list

sudo apt update
sudo apt install -y terraform
