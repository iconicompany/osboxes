#!/bin/bash
# Госплагин (подпись на Госуслугах): из самораспаковывающегося установщика берём .deb, чтобы apt поставил зависимости.
# Расширение браузера: https://chromewebstore.google.com/detail/jabjbhgjaidecageckilhonbggakppme
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 755 "$tmp" # apt читает .deb от пользователя _apt

wget -O "$tmp/gosplugin.zip" https://gu-st.ru/content/Gosplugin/Gosplugin_Linux-Debian_Installer.deb.zip
unzip -q "$tmp/gosplugin.zip" -d "$tmp"
installer="$tmp/Gosplugin_Linux-Debian_Installer.deb.sh"
line=$(grep --text -n '^PAYLOAD:$' "$installer" | cut -d: -f1)
tail -n +"$((line + 1))" "$installer" | tar -x -C "$tmp"
# pcscd и opensc — то же, что ключ установщика --with-token-support
sudo apt install -y "$tmp"/gosuslugi-plugin_*_amd64.deb pcscd opensc
