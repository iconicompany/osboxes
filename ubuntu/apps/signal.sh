#!/bin/bash
# Signal Desktop из официального репозитория (amd64). Формат deb822 (.sources) — текущая инструкция signal.org.
set -e

# 1. Ключ подписи репозитория
wget -qO- https://updates.signal.org/desktop/apt/keys.asc | gpg --dearmor |
  sudo tee /usr/share/keyrings/signal-desktop-keyring.gpg > /dev/null

# 2. Репозиторий (старый signal-xenial.list убираем, чтобы не было дубля)
sudo rm -f /etc/apt/sources.list.d/signal-xenial.list
wget -qO- https://updates.signal.org/static/desktop/apt/signal-desktop.sources |
  sudo tee /etc/apt/sources.list.d/signal-desktop.sources > /dev/null

# 3. Установка
sudo apt update && sudo apt install -y signal-desktop
