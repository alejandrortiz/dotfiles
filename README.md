<h1 align="center">
  .dotfiles created using <a href="https://github.com/CodelyTV/dotly">🌚 dotly</a>
</h1>

## Equipo nuevo (macOS o Ubuntu)

```bash
# Ubuntu: antes, sudo apt-get install -y git curl
git clone https://github.com/alejandrortiz/dotfiles.git ~/.dotfiles && ~/.dotfiles/bootstrap.sh
```

`bootstrap.sh` se puede repetir y hace, en este orden:

1. Instala los paquetes: el `Brewfile` en macOS (y Homebrew si falta) o `os/linux/apt/packages.txt` en Ubuntu.
   Van antes que dotly porque dotly los necesita (python para los enlaces, ICU para mise en macOS).
2. `dot self install`: enlaces (`symlinks/`), zsh como shell, zim y los scripts de `restoration_scripts/`
   (instala mise y las herramientas de `mise/config.toml`, crea `~/.gitconfig.local`, carga los LaunchAgents en macOS
   y, en Ubuntu, las aplicaciones de escritorio: Brave, VS Code y Docker Engine por sus repositorios apt oficiales;
   DBeaver, Bruno y Obsidian por Flatpak; JetBrains Toolbox y Claude Code con sus instaladores oficiales; LightCraft y
   PhotoCraft con el `.deb` de su release de GitHub, ver `os/linux/apt/github-debs.txt`).
3. `dot package import`.

Probado en Ubuntu 24.04 (contenedor, usuario con sudo, dos pasadas seguidas). En macOS se ha aplicado sobre un equipo
ya configurado, no sobre uno limpio.

## Después, a mano (lo que no puede ir en un repo público)

1. **Secretos, desde Bitwarden** (personal; la app y el CLI `bw` vienen en el Brewfile, y en Ubuntu por Snap).
   - **Claves SSH**: no se copian. Abre la app, inicia sesión y activa el agente en la barra de menú,
     *Bitwarden → Settings… (⌘,) → Enable SSH agent*. En una terminal nueva, `ssh-add -L` debe listarlas
     (`shell/exports.sh` apunta `SSH_AUTH_SOCK` al socket de Bitwarden).
   - **Clave age de SOPS**, con el CLI: `export BW_SESSION="$(bw login --raw)"` (o `bw unlock --raw`), luego
     `bw get notes "age-key (SOPS)" > ~/age-key.txt && chmod 600 ~/age-key.txt` y `bw lock`.
2. **`~/.gitconfig.local`**: el correo por defecto de la máquina y el *credential helper* (ver la plantilla
   `git/.gitconfig.local.example`). Nunca un token dentro de una URL.
3. **Ubuntu**: cierra sesión y vuelve a entrar, para usar `docker` sin sudo (grupo `docker`) y ver las apps de Flatpak
   en el menú. JetBrains Toolbox: ejecuta `jetbrains-toolbox` una vez; desde ahí se instala IntelliJ.
4. **Repos privados**: con el agente SSH del paso 1 activo, en una terminal nueva repite `~/.dotfiles/bootstrap.sh`.
   Sin acceso a GitLab, cada uno solo avisa.
   - [engram](https://gitlab.com/aleSquare/engram), configuración de agentes de IA: `restoration_scripts/50-engram.sh`
     lo clona (o lo actualiza) y lo instala. Si `~/Code/homelab` no existía, repítelo después de clonarlo para que la
     memoria apunte a engram.
   - [myelin](https://gitlab.com/aleSquare/myelin), configuración personal (`~/.ssh/config`, `~/.gitconfig-alesquare`):
     `restoration_scripts/60-myelin.sh` lo clona (o lo actualiza) y enlaza sus ficheros.
5. **Herdr.app (macOS)**: instálala a mano, no tiene instalador documentado (ella misma instala Herdr Core). Sus
   ajustes, atajos y temas ya están enlazados desde `herdr/app/`. Para el hook de Claude Code, `herdr integration install
   claude` y luego pasa sus entradas a `~/.engram/claude/settings.local.json` y repite `~/.engram/install.sh`
   (ver el README de engram): si no, engram lo ve como un cambio hecho fuera del repo.
6. **NAS y LightCraft**: `Media` se monta solo en `/Volumes/Media` en los dos sistemas (`bin/nas-media`; los datos del
   NAS vienen de myelin). La contraseña se da una sola vez: en macOS, `open 'smb://…'` (lo dice `nas-media`) y marcar
   «Recordar»; en Ubuntu la pide el bootstrap. En macOS, además, la app «LightCraft Biblioteca» pide una vez acceso a
   volúmenes de red: Permitir. El catálogo de LightCraft (álbumes, carpetas, valoraciones, ediciones) va solo: se
   guarda en el NAS cada hora y al cerrar la app, y cada equipo trae el más nuevo al iniciar sesión. Usa LightCraft en
   un equipo cada vez: si cambia en dos a la vez no se toca nada y sale un aviso para elegir
   (`lightcraft-biblioteca guardar` o `restaurar`). Las fotos se importan con *Add*, no *Copy*: así no se duplican.
7. Abre una terminal nueva y ejecuta `check-setup`: comprueba todo lo anterior y, de lo que falle, dice cómo arreglarlo.

## Qué va dónde

| Ruta | Qué |
|---|---|
| `shell/` | zsh/bash; `exports.sh` es el PATH y las variables comunes a las dos shells |
| `git/` | `.gitconfig` base (pública) e identidad personal por remoto |
| `mise/` | `config.toml`: herramientas de terminal comunes y versiones fijadas; `macos.toml` solo en macOS (va a `~/.config/mise/conf.d/`). PHP no es global: cada proyecto la pide con su `mise.toml` |
| `editors/code/extensions.txt` | extensiones de VS Code (`dot package import` las instala) |
| `editors/code/settings.json` | ajustes de VS Code, enlazados en macOS y Linux (`conf.<so>.yaml`). Settings Sync apagado: una sola fuente |
| `herdr/config.toml` | Herdr de terminal (`herdr`, lo instala mise), macOS y Linux |
| `herdr/app/` | Herdr.app, solo macOS: `settings.json`, `keys.json` (atajos `cmd-`) y los temas propios. Mods, layouts y estado son de la app y no se versionan |
| `os/mac/` | Brewfile, scripts de `~/bin` y plantillas de LaunchAgents (`__HOME__` se sustituye al instalar) |
| `os/linux/apt/packages.txt` | paquetes de Ubuntu |
| `os/linux/apt/github-debs.txt` | apps de Ubuntu sin repositorio apt: `os/linux/github-debs.sh` las instala y `up` las actualiza desde la última release estable de GitHub, verificando su firma contra la clave fijada en `os/linux/apt/keys/` |
| `symlinks/` | enlaces: `conf.yaml` en todos los sistemas, `conf.<so>.yaml` por sistema |
| `restoration_scripts/` | lo que no es un enlace; dotly los ejecuta al final de `dot self install` |
