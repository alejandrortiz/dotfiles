# Comandos

Lo que añaden estos dotfiles a la terminal, en macOS y Ubuntu salvo que se indique.

## Mantenimiento del equipo

| Comando | Qué hace |
|---|---|
| `up` | Actualiza todo el equipo (ver abajo). Si un paso falla, sigue con el resto y al final dice cuál falló. |
| `up --dry-run` | Enseña lo que haría `up`, sin ejecutar nada. |
| `doctor` | Revisa el equipo en busca de lo que suele hacerlo ir lento o fallar (ver abajo). Solo lee; sale con error si encuentra algo. |
| `doctor -w 30` | Además vigila 30 minutos (una muestra cada 5 s) y apunta cada momento malo con su culpable. |
| `~/.dotfiles/bootstrap.sh` | Configura un equipo nuevo o re-aplica la configuración. Se puede repetir: paquetes, enlaces, mise, apps y engram. |
| `check-setup` | Comprueba que el equipo quedó bien configurado: shell, herramientas de mise, agente SSH, engram y myelin, homelab y la clave de SOPS. Solo lee y no enseña secretos; de cada fallo dice cómo arreglarlo. |
| `dot self install` | Solo la parte de dotly: enlaces de `symlinks/`, zim y `restoration_scripts/`. |
| `dot package import` | Instala lo de `os/*/` (Brewfile o `packages.txt`) y las extensiones de `editors/code/extensions.txt`. |
| `~/.engram/install.sh` | Re-aplica la configuración de agentes de IA. `--diff` enseña cambios hechos fuera del repo; `--force` los descarta. |

### Qué actualiza `up`

| | macOS | Ubuntu |
|---|---|---|
| Dotfiles | Si `~/.dotfiles` está en `main`: `git pull --ff-only` y, solo si llegan commits, `up` se relanza con la versión nueva y aplica `bootstrap.sh` (enlaces, paquetes y apps nuevas). En otra rama se lo salta; si lo que llega toca un fichero que has cambiado, avisa y sigue con el resto | Lo mismo |
| Sistema y apps | `brew update` + `brew upgrade --greedy-auto-updates` (incluye mise, Claude Code, LightCraft, PhotoCraft y las apps que se actualizan solas, como Chrome o Docker) + `mas upgrade` (App Store) + `brew cleanup` | `apt-get update` + `upgrade -y` (incluye Brave, VS Code y Docker) + `autoremove -y`, `snap refresh` (Bitwarden), `flatpak update` (DBeaver, Bruno, Obsidian), `os/linux/github-debs.sh` (LightCraft y PhotoCraft desde sus releases de GitHub), `claude update` |
| Herramientas de terminal | `mise upgrade` (dentro de las versiones fijadas en `mise/config.toml`) y `mise prune` (borra versiones que ya no pide ninguna configuración) | Lo mismo, más `mise self-update` |
| Editor y shell | Extensiones de VS Code y zim (`zimfw upgrade` + `update`) | Lo mismo |

Si `bootstrap.sh` falla a medias, el siguiente `up` ya no verá commits nuevos: arréglalo y repite `~/.dotfiles/bootstrap.sh`.
Los enlaces se crean con `force`: si en un equipo había un fichero de verdad donde va un enlace (p. ej. la configuración de
Herdr), se sustituye por el del repo; guarda antes lo que quieras conservar.

En Ubuntu pide la contraseña de sudo una vez, al principio. `mise upgrade` no salta de minor: para pasar a otra versión
fijada, cámbiala en `mise/config.toml`. No actualiza los paquetes globales de npm, pip ni cargo (las herramientas van por
mise) ni el propio dotly.

### Qué revisa `doctor`

| | macOS | Ubuntu |
|---|---|---|
| CPU y carga | Carga frente al número de CPUs, CPU ocupada y quién la gasta | Lo mismo, más espera de disco (iowait) y procesos bloqueados en E/S (estado D) |
| Memoria | Presión de memoria del sistema y quién ocupa más | RAM disponible, swap ocupado y swap en uso ahora mismo |
| Disco | Espacio del volumen de datos y salud SMART (`diskutil`) | Espacio, salud SMART (`smartctl`, con sudo) y discos saturados (`iostat`) |
| Temperatura | Avisos térmicos y bajada de velocidad (`pmset -g therm`) | Temperatura máxima de los sensores |
| Errores | Kernel panics, cierres por falta de memoria y programas que se cierran solos (últimos 7 días) | Log del kernel desde el arranque (disco, falta de memoria, enlace de red, calor, tareas colgadas, hardware) y servicios caídos |
| Red | Dos interfaces en la misma red, velocidad del cable, errores, pérdidas y latencia hasta la puerta de enlace, DNS | Lo mismo, más las veces que se ha caído el enlace |

Sirve sobre todo lanzado **mientras** el problema ocurre; si va y viene, `doctor -w 30` deja el detalle en un CSV.
En Linux, sin sudo se salta el SMART: `sudo "$(command -v doctor)"` (sudo no ve el PATH de los dotfiles).

## Navegación

| Comando | Qué hace |
|---|---|
| `..` / `...` | Sube uno o dos directorios. |
| `~` | Va a `$HOME`. |
| `dotfiles` | Va a `~/.dotfiles`. |
| `j <texto>` | Salta al directorio frecuente que coincida (z). |
| `cdd` | Elige con fzf un subdirectorio y entra. |
| `recent_dirs` | Elige con fzf entre los directorios visitados en la sesión. |
| `ll` / `la` | `ls -l` / `ls -la`. |
| `o.` | Abre el directorio actual en Finder. **Solo macOS** (`open`). |
| `c.` | Abre el directorio actual en VS Code. Necesita el comando `code` en el PATH (en macOS lo pone el cask de Homebrew). |
| `i.` | Abre el directorio actual en IntelliJ. Necesita el comando `idea`, que crea JetBrains Toolbox (*Settings → Tools → Shell scripts*). |

## Git

| Comando | Equivale a |
|---|---|
| `gs` | `git status -sb` |
| `gaa` | `git add -A` |
| `gc` | Commit guiado de dotly (`dot git commit`) |
| `gca` | `git add --all && git commit --amend --no-edit` (rehace el último commit) |
| `gco` | `git checkout` |
| `gb` | `git branch` |
| `gd` | Diff legible (`dot git pretty-diff`) |
| `gl` | Log legible (`dot git pretty-log`) |
| `gf` | `git fetch --all -p` |
| `gpl` | `git pull --rebase --autostash` |
| `gps` | `git push` |
| `gpsf` | `git push --force`. Cuidado: pisa la rama remota |

## Otros

| Comando | Qué hace |
|---|---|
| `dot` | Todos los scripts de dotly; sin argumentos, buscador con fzf. |
| `sdot` | `dot` sin depender de las variables de entorno de la shell (p. ej. desde un script). |
| `dot docker logs` | Elige con fzf un contenedor en marcha y sigue sus logs. |
| `dot gen uuid` | Genera un UUID y lo copia al portapapeles. **Solo macOS** (`pbcopy`). |
| `k <pid>` | `kill -9`. |
| `sudo <alias>` | Los alias también funcionan detrás de `sudo`. |

## Automático (sin comando)

- **macOS**: cada semana, un LaunchAgent poda Docker Desktop: imágenes y caché de build sin usar en más de 7 días, y
  volúmenes anónimos. Script en `os/mac/bin/docker-prune-semanal.sh`, plantilla en `os/mac/launchd/`.
