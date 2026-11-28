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
   (instala mise y las herramientas de `mise/config.toml`, crea `~/.gitconfig.local`, carga los LaunchAgents en macOS).
3. `dot package import`.

Probado en Ubuntu 24.04 (contenedor, usuario con sudo, dos pasadas seguidas). En macOS se ha aplicado sobre un equipo
ya configurado, no sobre uno limpio.

## Después, a mano (lo que no puede ir en un repo público)

1. **Secretos desde 1Password.** En macOS el CLI (`op`) viene en el Brewfile; en Ubuntu, instálalo desde
   <https://developer.1password.com/docs/cli/get-started/>. Luego `op signin` y:
   - Clave age de SOPS: `op read "op://<bóveda>/<elemento>/<campo>" > ~/age-key.txt && chmod 600 ~/age-key.txt`
   - Claves SSH: las del agente SSH de 1Password, o `op read` a `~/.ssh/` con `chmod 600`.
   - `~/.gitconfig-alesquare` (identidad de los repos de `gitlab.com:alesquarelab`; su correo es un alias privado).
2. **`~/.gitconfig.local`**: el correo por defecto de la máquina y el *credential helper* (ver la plantilla
   `git/.gitconfig.local.example`). Nunca un token dentro de una URL.
3. **macOS con Rancher Desktop**: Preferences > Application > Environment > PATH management = **Manual**.
   El PATH ya lo pone `shell/exports.sh`; en modo automático Rancher vuelve a escribir su bloque en `.zshrc`/`.bashrc`.
4. Abre una terminal nueva.

## Qué va dónde

| Ruta | Qué |
|---|---|
| `shell/` | zsh/bash; `exports.sh` es el PATH y las variables comunes a las dos shells |
| `git/` | `.gitconfig` base (pública) e identidad personal por remoto |
| `mise/` | `config.toml` común; `macos.toml` solo en macOS (va a `~/.config/mise/conf.d/`) |
| `os/mac/` | Brewfile, scripts de `~/bin` y plantillas de LaunchAgents (`__HOME__` se sustituye al instalar) |
| `os/linux/apt/packages.txt` | paquetes de Ubuntu |
| `symlinks/` | enlaces: `conf.yaml` en todos los sistemas, `conf.<so>.yaml` por sistema |
| `restoration_scripts/` | lo que no es un enlace; dotly los ejecuta al final de `dot self install` |
