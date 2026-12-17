#!/bin/bash
if ! command_exists app-manager; then
    DOWNLOADS_DIR="$(xdg-user-dir DOWNLOAD)"
    file="$DOWNLOADS_DIR/AppManager-3.8.0-anylinux-x86_64.AppImage"
    install_dependencies "curl"

    log_info "Descargando archivo App manager desde github.com"
    curl -fL -o "$file" \
        "https://github.com/kem-a/AppManager/releases/download/v3.8.0/AppManager-3.8.0-anylinux-x86_64.AppImage" || \
        die "No se pudo descargar el archivo App manager desde github.com"
    chmod +x "$file"
else
    log_warn "App Manager ya está instalado"
fi
