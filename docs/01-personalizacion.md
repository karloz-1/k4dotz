# Personalización (recetario)

## Agregar o quitar paquetes / software / extensiones

| Qué cambiar | Archivo | Qué editar |
|-------------|---------|------------|
| Paquetes APT | `modules/02-packages/install.sh` | El array `local packages=(...)`. Añade o quita líneas. |
| JetBrains Mono Nerd Font | `modules/02-packages/jetbrains-mono-nerd-font-install.sh` | URL/versión (`v3.4.0`) y directorio `$HOME/.local/share/fonts`. |
| Apps Flatpak | `modules/04-flatpak/install.sh` | El array `local flatpaks=(...)` (IDs de Flathub). |
| Software manual activo | `modules/03-software/install.sh` | Comenta o añade las líneas `source_script "03-software/..."`. |
| VS Code (instalador .deb) | `modules/03-software/vscode-install.sh` | URL de descarga (`go.microsoft.com`). |
| Typst | `modules/03-software/typst-install.sh` | Versión `v0.15.1` y destino `$HOME/.local/bin`. |
| AppManager | `modules/03-software/app-manager-install.sh` | Versión `v3.8.0` y `$DOWNLOADS_DIR` (`xdg-user-dir DOWNLOAD`). |
| Herramientas de dev activas | `modules/05-dev/install.sh` | Comenta o añade `source_script "05-dev/..."`. |
| Extensiones de VS Code | `modules/05-dev/vscode-extensions-install.sh` | El array `local vscode_extensions=(...)`. Requiere `code`. |
| Node.js / nvm | `modules/05-dev/nodejs-install.sh` | Versión de nvm (`v0.40.6`) y `--lts`. |
| Java | `modules/05-dev/java-install.sh` | Repo Adoptium y paquete `temurin-25-jdk`. |
| .NET | `modules/05-dev/dotnet-install.sh` | Paquete `dotnet-sdk-10.0`. |
| Bruno | `modules/05-dev/bruno-install.sh` | Repo `debian.usebruno.com` y paquete `bruno`. |
| XAMPP / Composer | `modules/05-dev/laravel-install.sh` | `xampp-linux-x64-8.2.12-0-installer.run`, `/opt/lampp` y el instalador de Composer. |
| Steam | `modules/06-gaming/steam-install.sh` | URL del `.deb`. |
| OpenCode | `modules/09-ai/opencode-install.sh` | URL del instalador (`https://opencode.ai/v2/install`). |
| Plugins de DuxShell | `modules/07-dots/duxshell-plugins-install.sh` | El array `local plugins=(quickCapture dankKDEConnect)`. |

Ejemplo real (paquetes):

```bash
# modules/02-packages/install.sh
local packages=(
    curl
    git
    # quita una línea para no instalarla
    # añade otra aquí
    stow
)
```

> `install_dependencies` comprueba **comandos** con `command_exists`, no nombres de paquete APT: si el paquete no instala un ejecutable del mismo nombre, se instalará en cada ejecución.

## Ejecutar un módulo o flag concreto

Los alias válidos son las claves de `MODULES`: `repo`, `packages`, `software`, `flatpak`, `dev`, `ai`, `gaming`, `dots`, `setup` (no los nombres de carpeta).

```bash
./install.sh --list                 # ver módulos y estado ON/OFF
./install.sh --help                 # también -h
./install.sh --only-dev             # solo dev (equivalente a la carpeta 05-dev)
./install.sh --no-flatpak --no-dots # todo excepto esos dos
bash modules/05-dev/install.sh      # ejecutar el módulo directamente
```

## Crear un nuevo módulo

Convención: `modules/XX-nombre/install.sh`, con `source` de `common.sh` y la guardia para ejecución directa.

```bash
mkdir -p modules/10-ejemplo
cat > modules/10-ejemplo/install.sh <<'EOF'
#!/bin/bash
# modules/10-ejemplo/install.sh - Descripción del módulo

source "$(dirname "$0")/../../utils/common.sh"

module_ejemplo() {
    log_info "Ejecutando módulo ejemplo..."
    # source_script "10-ejemplo/algo-install.sh"
    log_success "Módulo ejemplo completado"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    module_ejemplo
fi
EOF
chmod +x modules/10-ejemplo/install.sh
```

Regístralo en `install.sh` (tres sitios):

```bash
declare -A MODULES=(
    # ...
    [ejemplo]="10-ejemplo"
)

MODULE_ORDER=(repo packages software flatpak dev ai gaming dots setup ejemplo)
```

Y añade `ejemplo   Descripción del módulo` a `show_help`. Con eso ya existen `--only-ejemplo` y `--no-ejemplo`: las flags se derivan de las claves de `MODULES`. Si el script no existe, `run_module` avisa y continúa.

## Dotfiles: `configs/` + `07-dots`

Cada carpeta de `configs/` es un **paquete Stow**. La estructura interna se replica tal cual en el destino indicado por `--target`:

| Paquete | Destino (`stow --target`) |
|---------|---------------------------|
| `configs/zsh` (`/.zshrc`) | `$HOME` |
| `configs/vscode` (`/settings.json`) | `$HOME/.config/Code/User` |
| `configs/kitty` (`/kitty.conf`) | `$HOME/.config/kitty` |
| `configs/niri` (`/config.kdl`, `/dms/*.kdl`) | `$HOME/.config/niri` |
| `configs/duxshell` (`/*.json`) | `$HOME/.config/dms` (solo con `dms` y `qs`) |
| `configs/autostart` (`/*.desktop`) | `$HOME/.config/autostart` (solo con `dms` y `qs`) |

### Añadir o modificar un archivo suelto

```bash
# 1) crear el paquete con la ruta relativa al destino
mkdir -p configs/miapp
printf 'clave=valor\n' > configs/miapp/mi.conf

# 2) añadir en modules/07-dots/link-single-files.sh
# prepare_and_backup ".config/miapp" "mi.conf"
# stow --target="$HOME/.config/miapp" "miapp"
```

Para editar un dotfile ya enlazado, edita directamente `~/.config/...` o el archivo en `configs/`; son el mismo contenido vía enlace simbólico. Los backups van a `$HOME/.backups/dotfiles`; los enlaces simbólicos preexistentes se eliminan **sin** backup.

### Añadir una carpeta completa
Esta alternativa queda cancelada ya que me daba muchisimos problemas con los enlaces, por eso el la forma en la que se enlazan los paquetes es semi-individual

Para la explicación conceptual de Stow (ventajas, migración, `stow -D`), consulta [`modules/07-dots/README.md`](../modules/07-dots/README.md). Ojo: sus ejemplos usan `stow --target="$HOME"` con rutas `configs/<pkg>/.config/<pkg>`, mientras los scripts actuales usan destinos específicos por archivo; manda siempre el código de `link-single-files.sh`.

Anterior: [arquitectura](00-arquitectura.md) · Siguiente: [fichas de módulos](modulos.md).
