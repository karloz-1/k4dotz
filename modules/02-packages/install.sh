#!/bin/bash
# modules/02-packages/install.sh - Paquetes del sistema
set -euo pipefail

source "$(dirname "$0")/../../utils/common.sh"

module_packages() {
    log_info "Instalando paquetes del sistema..."

    export DEBIAN_FRONTEND=noninteractive

    # Auto-accept microsoft EULA for ttf-mscorefonts-installer package
    echo "ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true" | debconf-set-selections

    # Añadir paquetes aquí
    local packages=(
        curl
        git
        unzip
        fastfetch
        wget
        blueman
        vlc
        eza
        zoxide
        lazygit
        zsh
        starship
        tree
        bat
        stow
        obs-studio
        ttf-mscorefonts-installer
        kdeconnect
        python3
        git-filter-repo
        filezilla
        libsecret-tools
        yt-dlp
    )

    install_dependencies "${packages[@]}"

    # Instalar la fuente JetBrainsMono Nerd Font
    source_script "02-packages/jetbrains-mono-nerd-font-install.sh"
}

# Solo ejecutar si se llama directamente
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    module_packages
fi
