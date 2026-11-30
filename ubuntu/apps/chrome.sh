#!/bin/bash
# Chrome из .deb; репозиторий Google добавляет сам пакет. После do-release-upgrade он выключен —
# repo_add_once=true заставляет postinst добавить его снова.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 755 "$tmp" # apt читает .deb от пользователя _apt

wget -qO "$tmp/chrome.deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
if [ -f /etc/default/google-chrome ]; then
  sudo sed -i 's/^repo_add_once=.*/repo_add_once="true"/' /etc/default/google-chrome
fi
# --reinstall: при той же версии apt иначе пропустит postinst, и репозиторий не вернётся
sudo apt install -y --reinstall "$tmp/chrome.deb"
