#!/bin/bash
# Signal Desktop из официального репозитория (amd64). Формат deb822 (.sources) — текущая инструкция signal.org.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# 1. Ключ и репозиторий качаем во временный каталог: сбой загрузки не оставит пустых файлов в системе
wget -qO- https://updates.signal.org/desktop/apt/keys.asc | gpg --dearmor > "$tmp/keyring.gpg"
wget -qO "$tmp/signal-desktop.sources" https://updates.signal.org/static/desktop/apt/signal-desktop.sources
grep -q '^URIs:' "$tmp/signal-desktop.sources"

# 2. Ставим и убираем старый signal-xenial.list, чтобы не было дубля
sudo install -m 644 "$tmp/keyring.gpg" /usr/share/keyrings/signal-desktop-keyring.gpg
sudo install -m 644 "$tmp/signal-desktop.sources" /etc/apt/sources.list.d/signal-desktop.sources
sudo rm -f /etc/apt/sources.list.d/signal-xenial.list

# 3. Установка
sudo apt update
sudo apt install -y signal-desktop
