# Módulos

Orden de ejecución real: `repo → packages → software → flatpak → dev → ai → gaming → dots → setup`. El alias `ai` corresponde a la carpeta `09-ai`, pero corre antes que `gaming` (06), `dots` (07) y `setup` (08).

Cada módulo se puede lanzar solo con `./install.sh --only-<alias>` o excluir con `--no-<alias>`; también funciona `bash modules/XX-nombre/install.sh`.

## 01-repo

- **Hace:** `sudo apt update`; no añade repositorios por ahora.
- **Llama a:** ningún script hijo.
- **Edita:** `modules/01-repo/install.sh` (añade la configuración de repos antes del `log_success`).

## 02-packages

- **Hace:** acepta el EULA de `ttf-mscorefonts-installer` vía `debconf-set-selections`, instala el array de paquetes con `install_dependencies` e instala JetBrains Mono Nerd Font `v3.4.0` en `$HOME/.local/share/fonts` (con `fc-cache`).
- **Llama a:** `02-packages/jetbrains-mono-nerd-font-install.sh`.
- **Edita:** el array `local packages=(...)` en `modules/02-packages/install.sh`; versión/URL en `jetbrains-mono-nerd-font-install.sh`.

## 03-software

- **Hace:** instala VS Code desde un `.deb`, Typst `v0.15.1` en `$HOME/.local/bin` (añade esa ruta a `.zshrc` o `.bashrc`) y el AppImage de AppManager `v3.8.0` en el directorio de descargas (`xdg-user-dir DOWNLOAD`).
- **Llama a:** `03-software/vscode-install.sh`, `03-software/typst-install.sh`, `03-software/app-manager-install.sh`.
- **Edita:** `modules/03-software/install.sh` para activar/desactivar cada uno; las versiones y URLs están en los scripts hijos.

## 04-flatpak

- **Hace:** instala `flatpak` y `gnome-software-plugin-flatpak`, añade el remoto `flathub` si no existe e instala los IDs del array: Sober (`org.vinegarhq.Sober`), Discord, OnlyOffice Desktop Editors, Gear Lever, Chromium y GPU Screen Recorder.
- **Llama a:** ningún script hijo.
- **Edita:** el array `local flatpaks=(...)` en `modules/04-flatpak/install.sh`.

## 05-dev

- **Hace:** instala `curl`, Docker (repositorio oficial, paquetes `docker-ce`, CLI, `containerd`, buildx y compose; arranca el servicio si hay systemd y añade el usuario al grupo `docker`), Java Temurin 25 JDK desde Adoptium, Node.js LTS mediante nvm `v0.40.6`, Bruno (desde `debian.usebruno.com`), .NET SDK `10.0`, XAMPP `8.2.12` en `/opt/lampp` con Composer, y las extensiones de VS Code.
- **Llama a:** `05-dev/docker-install.sh`, `java-install.sh`, `nodejs-install.sh`, `bruno-install.sh`, `dotnet-install.sh`, `laravel-install.sh`, `vscode-extensions-install.sh` (en ese orden).
- **Edita:** `modules/05-dev/install.sh` para activar/desactivar herramientas; `vscode-extensions-install.sh` para el array `vscode_extensions`, y los respectivos scripts hijos para versiones/repositorios.
- **Nota del propio script:** en Docker con usuario root, comenta el `source_script` de extensiones de VS Code (`code` se niega a ejecutarse como root).

## 06-gaming

- **Hace:** descarga e instala el `.deb` de Steam desde `cdn.akamai.steamstatic.com`.
- **Llama a:** `06-gaming/steam-install.sh`.
- **Edita:** `modules/06-gaming/install.sh` para añadir más software; `steam-install.sh` para cambiar la URL.

## 07-dots

- **Hace:** instala `stow`, crea `$HOME/.backups/dotfiles`, instala los plugins de DuxShell si existen `dms` y `qs`, y enlaza los dotfiles de `configs/` con `stow --target` (ver [arquitectura](00-arquitectura.md) y [personalización](01-personalizacion.md)).
- **Llama a:** `07-dots/link-single-files.sh` (activo), `07-dots/duxshell-plugins-install.sh` (solo con `dms` y `qs`) y `07-dots/link-folders.sh` (**llamada comentada** en `install.sh`).
- **Edita:** los archivos de `configs/`; los arrays `duxshell_config_files` y `autostart_files` en `link-single-files.sh`; `config_packages=()` en `link-folders.sh`; `plugins=(quickCapture dankKDEConnect)` en `duxshell-plugins-install.sh`.
- **Documentación original:** [`modules/07-dots/README.md`](../modules/07-dots/README.md) explica la filosofía Stow; sus ejemplos usan `--target="$HOME"` con rutas `configs/<pkg>/.config/<pkg>`, mientras los scripts actuales usan destinos por archivo.

## 08-setup

- **Hace:** cambia la shell por defecto a zsh con `chsh` si están `zsh` y `~/.zshrc` y la shell actual no es zsh (usa `is_shell_simulated`, que `shell_detector` define en las ramas con zsh), y refresca la caché de fuentes con `sudo fc-cache -f -v`.
- **Llama a:** ningún script hijo.
- **Edita:** `modules/08-setup/install.sh` (marca `TODO: Añadir configuraciones finales aquí`).

## 09-ai

- **Hace:** instala OpenCode si no existe el comando `opencode`, mediante `curl -fsSL https://opencode.ai/v2/install | bash`.
- **Llama a:** `09-ai/opencode-install.sh`.
- **Edita:** `modules/09-ai/install.sh` para añadir otras herramientas; `opencode-install.sh` para cambiar el instalador.

Índice: [README](../README.md) · [arquitectura](00-arquitectura.md) · [personalización](01-personalizacion.md).
