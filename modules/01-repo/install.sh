#!/bin/bash
# modules/01-repo/install.sh - Configurar repositorios
set -euo pipefail

source "$(dirname "$0")/../../utils/common.sh"

module_repo() {
    log_info "Configurando repositorios..."

    sudo apt update || die "No se pudieron actualizar los repositorios de APT."

    log_success "Repositorios configurados"
}

# Solo ejecutar si se llama directamente
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    module_repo
fi
