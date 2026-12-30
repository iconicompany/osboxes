#!/bin/bash
# Госплагин (подпись на Госуслугах). apt ставит .deb из самораспаковывающегося установщика; Depends в пакете нет,
# рассчитано на десктопную систему.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 755 "$tmp" # apt читает .deb от пользователя _apt

wget -O "$tmp/gosplugin.zip" https://gu-st.ru/content/Gosplugin/Gosplugin_Linux-Debian_Installer.deb.zip
unzip -q "$tmp/gosplugin.zip" -d "$tmp"
installer="$tmp/Gosplugin_Linux-Debian_Installer.deb.sh"
line=$(grep --text -m1 -n '^PAYLOAD:$' "$installer" | cut -d: -f1) || { echo 'В установщике нет PAYLOAD' >&2; exit 1; }
tail -n +"$((line + 1))" "$installer" | tar -x -C "$tmp"
# пакеты для токена, как у ключа установщика --with-token-support
sudo apt install -y "$tmp"/gosuslugi-plugin_*_amd64.deb pcscd pcsc-tools opensc

# Яндекс Браузеру пакет манифест не кладёт
sudo install -D -m 644 /etc/opt/chrome/native-messaging-hosts/chrome.gosuslugi.plugin.json \
  /etc/opt/yandex/browser/native-messaging-hosts/chrome.gosuslugi.plugin.json

echo 'Добавьте расширение и перезапустите браузер: https://chromewebstore.google.com/detail/jabjbhgjaidecageckilhonbggakppme'
