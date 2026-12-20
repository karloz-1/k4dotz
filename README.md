# K4Dotz

Instalador en Bash que replica mi máquina Ubuntu: paquetes, software manual, Flatpaks, herramientas de desarrollo, dotfiles y ajustes finales.

<img src="docs/assets/showcase/desktop.png" alt="Descripción" width="300">
<img src="docs/assets/showcase/fastfetch.png" alt="Descripción" width="300">

## Requisitos

- Ubuntu 26.04.1 LTS *
- DuxShell (Opcional para que el escritorio se vea igual al de las imagenes)

> [!note]
> Recomiendo ejecutar este instalador en una instancia nueva y limpia de Ubuntu. Si desea usar la shell _«Duxshell»_ deberá instalarla antes de ejecutar este instalador.

## Instalación rápida

```bash
chmod +x install.sh

./install.sh                         # ejecutar todo
./install.sh --list                  # módulos y estado ON/OFF
./install.sh --help                  # también -h
./install.sh --only-dev              # solo un módulo
./install.sh --no-flatpak --no-dots  # excluir módulos
```

No requiere `sudo` (el script valida `sudo -v` y mantiene la sesión activa). Las opciones son solo `--no-<módulo>`, `--only-<módulo>`, `--list` y `--help`/`-h`.

Alias válidos: `repo`, `packages`, `software`, `flatpak`, `dev`, `ai`, `gaming`, `dots`, `setup` (equivalen a las carpetas `01-repo` … `09-ai`). Orden de ejecución: `repo → packages → software → flatpak → dev → ai → gaming → dots → setup`.

## Documentación
Todo se orquesta desde `install.sh`, las funciones compartidas viven en `utils/common.sh` y las configuraciones se enlazan desde `configs/` con GNU Stow.

- [Arquitectura: flujo, diagrama Mermaid y funciones de `common.sh`](docs/00-arquitectura.md)
- [Personalización: paquetes, flags, nuevos módulos y dotfiles](docs/01-personalizacion.md)
- [Fichas de los módulos `01-repo` a `09-ai`](docs/modulos.md)
- [Guía original de Stow en `07-dots`](modules/07-dots/README.md)
