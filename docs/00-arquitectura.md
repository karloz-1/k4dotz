# Arquitectura

## Flujo de ejecución

1. `install.sh` valida `sudo -v`, inicia un proceso *keep-alive*, carga `utils/common.sh` y ejecuta `shell_detector`.
2. Define `MODULES` (alias → carpeta), `MODULE_ORDER` (orden real) y `ENABLED` (todo en `true`).
3. `parse_args` interpreta `--no-*`, `--only-*`, `--list` y `--help`.
4. `run_module` busca `modules/<carpeta>/install.sh`, le da permisos y lo ejecuta con `bash` (**proceso hijo**, no `source`).
5. Cada `modules/XX-*/install.sh` carga `utils/common.sh` y usa `source_script` para ejecutar sus scripts hijos en el mismo contexto.
6. El módulo `07-dots` enlaza los paquetes de `configs/` con GNU Stow hacia `$HOME` o `$HOME/.config/...`.

> Orden real: `repo → packages → software → flatpak → dev → ai → gaming → dots → setup`.
> El alias `ai` apunta a la carpeta `09-ai`, pero se ejecuta antes que `gaming`, `dots` y `setup`.

## Diagrama

```mermaid
flowchart TD
    A["install.sh"] -->|source| B["utils/common.sh"]
    A -->|"shell_detector"| B
    A -->|"parse_args: --no-* / --only-*"| C["MODULES + MODULE_ORDER + ENABLED"]
    C -->|"run_module: bash"| D["modules/XX-*/install.sh"]
    D -->|"source_script"| E["scripts hijos (*-install.sh)"]
    B -.->|"log_*, die, install_dependencies, is_*, command_exists"| D
    B -.->|"PROJECT_ROOT, source_script"| E
    D -->|"módulo dots"| F["link-single-files.sh"]
    H --> I["$HOME y $HOME/.config/..."]
```

## Funciones de `utils/common.sh`

Reutilízalas en cualquier script nuevo (todos los módulos ya hacen `source` de este archivo):

| Función | Uso |
|---------|-----|
| `log_info "msg"`, `log_success "msg"`, `log_warn "msg"`, `log_error "msg"` | Mensajes con colores. |
| `is_installed "paquete"` | `dpkg -l` para ver si el paquete está instalado. |
| `is_flatpak_installed "app.id"` | Busca la app en `flatpak list --app`. |
| `command_exists "comando"` | `command -v`; comprueba un ejecutable. |
| `source_script "ruta"` | Hace `source "$PROJECT_ROOT/modules/ruta"`; la ruta es relativa a `modules/`. |
| `die "motivo" [código]` | Imprime script/línea por stderr y sale (código por defecto: `1`). |
| `install_dependencies "cmd1" "cmd2"` | Filtra los comandos ausentes con `command_exists`, hace `apt update` e `install -y`. |
| `separator [carácter]` | Imprime una línea del ancho de la terminal (`=` por defecto). |
| `shell_detector` | Si hay zsh y `~/.zshrc` pero no es la shell por defecto, exporta `SHELL` apuntando a zsh y define `is_shell_simulated=true` tras una cuenta atrás; si ya es zsh, define `is_shell_simulated=false`. |

_variables útiles:_ `PROJECT_ROOT` (raíz del repo, calculada desde `utils/`) y las constantes de color `RED`, `GREEN`, `YELLOW`, `BLUE`, `NC`.

Ejemplo mínimo de script hijo:

```bash
#!/bin/bash
# Se ejecuta desde un install.sh de módulo vía source_script

if ! command_exists miapp; then
    install_dependencies "curl"
    log_info "Instalando miapp..."
    # ...
    log_success "miapp instalada"
else
    log_warn "miapp ya está instalada"
fi
```

Siguiente: [personalización](01-personalizacion.md) · [fichas de módulos](modulos.md).
