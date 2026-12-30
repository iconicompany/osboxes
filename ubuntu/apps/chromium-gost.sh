#!/bin/bash
# Chromium GOST + КриптоПро ЭЦП Browser plug-in. https://dev.rutoken.ru/pages/viewpage.action?pageId=72451917
# Плагин качается только с входом на сайт: https://cryptopro.ru/products/cades/plugin/get_2_0
# Архив cades-linux-amd64.tar.gz берётся из ~/Downloads или из первого аргумента; нужен установленный КриптоПро CSP.
set -euo pipefail
archive=${1:-$HOME/Downloads/cades-linux-amd64.tar.gz}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 755 "$tmp" # apt читает .deb от пользователя _apt

VERSION=$(curl -sI https://github.com/deemru/Chromium-Gost/releases/latest | grep -i ^location | sed 's|.*/tag/||;s/\r//')
wget -O "$tmp/chromium-gost.deb" "https://github.com/deemru/Chromium-Gost/releases/download/${VERSION}/chromium-gost-${VERSION}-linux-amd64.deb"
sudo apt install -y "$tmp/chromium-gost.deb"

if [ -f "$archive" ]; then
  tar -xzf "$archive" -C "$tmp"
  sudo apt install -y "$tmp"/cades-linux-amd64/cprocsp-pki-cades-64_*_amd64.deb \
    "$tmp"/cades-linux-amd64/cprocsp-pki-plugin-64_*_amd64.deb
else
  echo "Плагин ЭЦП не поставлен: нет $archive. Скачайте с https://cryptopro.ru/products/cades/plugin/get_2_0 и запустите снова."
fi
