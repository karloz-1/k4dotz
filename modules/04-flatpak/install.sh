#!/bin/bash
# modules/04-flatpak/install.sh - Aplicaciones Flatpak
set -euo pipefail

source "$(dirname "$0")/../../utils/common.sh"

module_flatpak() {
    log_info "Instalando aplicaciones Flatpak..."

    install_dependencies "flatpak" "gnome-software-plugin-flatpak"
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

    # Añadir flatpaks aquí
    local flatpaks=(
        org.vinegarhq.Sober
        com.discordapp.Discord
        org.onlyoffice.desktopeditors
        it.mijorus.gearlever
        org.chromium.Chromium
        com.dec05eba.gpu_screen_recorder
    )

    for app in "${flatpaks[@]}"; do
        if is_flatpak_installed "$app"; then
            log_warn "$app ya está instalado"
        else
            log_info "Instalando $app..."
            flatpak install -y flathub "$app" || die "No se pudo instalar el flatpak $app"
            log_success "$app instalado"
        fi
    done
}

# Solo ejecutar si se llama directamente
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    module_flatpak
fi
