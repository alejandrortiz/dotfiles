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
   DBeaver, Bruno y Obsidian por Flatpak; JetBrains Toolbox y Claude Code con sus instaladores oficiales).
3. `dot package import`.

Probado en Ubuntu 24.04 (contenedor, usuario con sudo, dos pasadas seguidas). En macOS se ha aplicado sobre un equipo
ya configurado, no sobre uno limpio.

## Después, a mano (lo que no puede ir en un repo público)

1. **Secretos.** En macOS, con el CLI de 1Password (`op`, viene en el Brewfile): `op signin` y luego
   `op read "op://<bóveda>/<elemento>/<campo>" > <destino>`. En Ubuntu no hay `op`: cópialos a mano desde la app o el Mac.
   - Clave age de SOPS: `~/age-key.txt` (`chmod 600`).
   - Claves SSH en `~/.ssh/` (`chmod 600`).
   - `~/.gitconfig-alesquare` (identidad de los repos de `gitlab.com:alesquarelab`; su correo es un alias privado).
2. **`~/.gitconfig.local`**: el correo por defecto de la máquina y el *credential helper* (ver la plantilla
   `git/.gitconfig.local.example`). Nunca un token dentro de una URL.
3. **Ubuntu**: cierra sesión y vuelve a entrar, para usar `docker` sin sudo (grupo `docker`) y ver las apps de Flatpak
   en el menú. JetBrains Toolbox: ejecuta `jetbrains-toolbox` una vez; desde ahí se instala IntelliJ.
4. **Configuración de agentes de IA** ([engram](https://gitlab.com/aleSquare/engram), privado): con las claves SSH del
   paso 1 ya copiadas, repite `~/.dotfiles/bootstrap.sh`. `restoration_scripts/50-engram.sh` lo clona (o lo actualiza)
   y lo instala; sin acceso a GitLab solo avisa. Si `~/Code/homelab` no existía, repítelo después de clonarlo para
   que la memoria apunte a engram.
5. Abre una terminal nueva.

## Qué va dónde

| Ruta | Qué |
|---|---|
| `shell/` | zsh/bash; `exports.sh` es el PATH y las variables comunes a las dos shells |
| `git/` | `.gitconfig` base (pública) e identidad personal por remoto |
| `mise/` | `config.toml`: herramientas de terminal comunes y versiones fijadas; `macos.toml` solo en macOS (va a `~/.config/mise/conf.d/`). PHP no es global: cada proyecto la pide con su `mise.toml` |
| `editors/code/extensions.txt` | extensiones de VS Code (`dot package import` las instala) |
| `os/mac/` | Brewfile, scripts de `~/bin` y plantillas de LaunchAgents (`__HOME__` se sustituye al instalar) |
| `os/linux/apt/packages.txt` | paquetes de Ubuntu |
| `symlinks/` | enlaces: `conf.yaml` en todos los sistemas, `conf.<so>.yaml` por sistema |
| `restoration_scripts/` | lo que no es un enlace; dotly los ejecuta al final de `dot self install` |
