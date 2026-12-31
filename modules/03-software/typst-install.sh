#!/bin/bash
set -euo pipefail

if ! command_exists typst && [[ ! -f "$HOME"/.local/bin/typst ]]; then
    file_name="typst-x86_64-unknown-linux-musl"
    file_extension=".tar.xz"
    full_file="$file_name$file_extension"
    tmpfile="/tmp/$full_file"

    install_dependencies "curl" "tar" "xz-utils"

    log_info "Descargando paquete de Typst desde github.com"
    curl -fL -o "$tmpfile" \
        "https://github.com/typst/typst/releases/download/v0.15.1/typst-x86_64-unknown-linux-musl.tar.xz" || \
               die "No se pudo descargar el archivo de typst desde github.com"

    log_info "Instalando Typst"

    cd /tmp || die "No se pudo acceder a la carpeta de archivos temporales del sistema"
    tar -xf $full_file || die "No se pudo extraer el archivo $tmpfile"
    mkdir -p "$HOME"/.local/bin || die "No se pudo crear la carpeta $HOME/.local/bin"
    # Añadir el path de lampp al archivo rc de bash o zsh
    add_bin_path(){
        lampp_export_bin_path='export PATH="$HOME/.local/bin:$PATH"'
        local rc_file="$HOME/$1"
        if ! grep -qxF "$lampp_export_bin_path" "$rc_file"; then
            log_info "Agregando la ruta de typst en [$rc_file]"
            echo "$lampp_export_bin_path" >> "$rc_file"
            log_success "Ruta de ~/.local/bin añadida a [$rc_file]"
        else
            log_info "Ya tienes la ruta de typst agregada en [$rc_file]"
        fi
    }

    current_shell=$(basename "$SHELL")
    case "$current_shell" in
        zsh)
            add_bin_path .zshrc
            ;;
        bash)
            add_bin_path .bashrc
            ;;
    esac

    export PATH="$HOME/.local/bin:$PATH" || die "No se pudo agregar la carpeta $HOME/.local/bin a path de binarios del usuario"
    mv $file_name/typst $HOME/.local/bin || die "No se pudo mover el archivo /tmp/$file_name/typst a $HOME/.local/bin"
    log_info "Removiendo descarga temporal"
    rm -f "$tmpfile" || die "No se puedo eliminar la descarga temporal de $tmpfile"
else
    log_warn "Typst ya está instalado"
fi
