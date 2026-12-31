#!/bin/bash
set -euo pipefail
# https://adoptium.net/es/installation/linux#instalaci%C3%B3n-de-paquetes-deb-en-debian-o-ubuntu
if ! command_exists java; then
    install_dependencies "wget" "apt-transport-https" "gpg"

    wget -qO - https://packages.adoptium.net/artifactory/api/gpg/key/public | gpg --dearmor | sudo tee /etc/apt/trusted.gpg.d/adoptium.gpg > /dev/null

    echo "deb https://packages.adoptium.net/artifactory/deb $(awk -F= '/^VERSION_CODENAME/{print$2}' /etc/os-release) main" | sudo tee /etc/apt/sources.list.d/adoptium.list

    sudo apt update
    sudo apt install -y temurin-25-jdk
else
    log_warn "Java ya está instalado"
fi
