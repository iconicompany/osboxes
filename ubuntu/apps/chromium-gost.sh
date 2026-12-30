#!/bin/bash
# Chromium GOST + КриптоПро ЭЦП plug-in из cades-linux-amd64.tar.gz (аргумент или ~/Downloads).
# Нужны КриптоПро CSP с пакетом cprocsp-rdr-gui-gtk-64; архив качается с cryptopro.ru после входа.
set -euo pipefail
archive=${1:-$HOME/Downloads/cades-linux-amd64.tar.gz}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -n "${1:-}" ] && [ ! -f "$1" ]; then echo "Нет файла $1" >&2; exit 1; fi
chmod 755 "$tmp" # apt читает .deb от пользователя _apt

VERSION=$(curl -sSI https://github.com/deemru/Chromium-Gost/releases/latest | grep -i ^location | sed 's|.*/tag/||;s/\r//') || { echo 'Не удалось узнать версию Chromium-Gost' >&2; exit 1; }
wget -O "$tmp/chromium-gost.deb" "https://github.com/deemru/Chromium-Gost/releases/download/${VERSION}/chromium-gost-${VERSION}-linux-amd64.deb"
sudo apt install -y "$tmp/chromium-gost.deb"

if [ -f "$archive" ]; then
  tar -xzf "$archive" -C "$tmp"
  sudo apt install -y "$tmp"/cades-linux-amd64/cprocsp-pki-cades-64_*_amd64.deb \
    "$tmp"/cades-linux-amd64/cprocsp-pki-plugin-64_*_amd64.deb
  # плагин кладёт .json в extensions, а xtradeb Chromium грузит всё подряд: оставляем только каталоги
  if [ -f /etc/chromium.d/extensions ]; then
    sudo sed -i 's|/usr/share/chromium/extensions/\* |/usr/share/chromium/extensions/*/ |' /etc/chromium.d/extensions
  fi
else
  echo "Плагин ЭЦП не поставлен: нет $archive. Скачайте с https://cryptopro.ru/products/cades/plugin/get_2_0 и запустите снова."
fi
