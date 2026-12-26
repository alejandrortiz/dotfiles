#!/usr/bin/env bash
# Equipo nuevo (macOS o Ubuntu): deja los dotfiles listos en un solo comando. Se puede repetir.
#   git clone https://github.com/alejandrortiz/dotfiles.git ~/.dotfiles && ~/.dotfiles/bootstrap.sh
set -euo pipefail

export DOTFILES_PATH="${DOTFILES_PATH:-$HOME/.dotfiles}"
export DOTLY_PATH="$DOTFILES_PATH/modules/dotly"
# Sin esto, `dot self install` se para porque faltan sus dependencias (docpars, fzf, zsh, python);
# con él las instala sin preguntar. Es lo que hace el restorer de dotly.
export DOTLY_INSTALLER=true

# docpars (via cargo) y mise se instalan ahí; los pasos de después tienen que verlos.
export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"

cd "$DOTFILES_PATH"
git submodule update --init --recursive modules/dotly

# macOS: Homebrew y el Brewfile antes que dotly, porque los enlaces de ICU (symlinks/conf.macos.yaml)
# apuntan a /opt/homebrew/opt/icu4c y mise tiene que venir de brew, no de mise.run. Un cask que
# falle (p. ej. una app ya instalada a mano) no debe dejar el equipo sin dotfiles: se avisa y sigue.
if [[ "$(uname -s)" == "Darwin" ]]; then
  command -v brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
  brew bundle --file os/mac/brew/Brewfile || echo "AVISO: brew bundle no terminó limpio; revisa la salida de arriba." >&2
fi

# Ubuntu: los paquetes van antes que dotly. Su instalador pide el paquete apt `python`, que no
# existe en Ubuntu 24.04, y sin python dotbot no crea los enlaces (lo vimos en un contenedor).
if command -v apt-get >/dev/null; then
  sudo apt-get update -qq
  xargs sudo apt-get install -y < os/linux/apt/packages.txt
fi

# Un ~/.gitconfig de verdad (no enlace) se pisaría al enlazar git/.gitconfig: dotly solo guarda copia
# de los rc de la shell. Lo que tenga (correo, credenciales, safe.directory) pasa a ~/.gitconfig.local,
# que la base incluye; si ese ya existe, queda como copia con fecha para revisarla a mano.
if [[ -f "$HOME/.gitconfig" && ! -L "$HOME/.gitconfig" ]]; then
  if [[ -e "$HOME/.gitconfig.local" ]]; then
    mv "$HOME/.gitconfig" "$HOME/.gitconfig.bak-$(date +%Y%m%d%H%M%S)"
  else
    mv "$HOME/.gitconfig" "$HOME/.gitconfig.local"
  fi
  chmod 600 "$HOME"/.gitconfig.*
fi

"$DOTLY_PATH/bin/dot" self install
"$DOTLY_PATH/bin/dot" package import

# dotly hace `sudo chsh -s zsh` sin usuario, así que se la cambia a root y no a ti (visto en Ubuntu).
# Solo si la shell de inicio aún no es zsh: repetido (p. ej. desde `up`) no debe pedir la contraseña cada vez.
zsh_path="$(command -v zsh)"
if [[ "$(uname -s)" == Darwin ]]; then
  login_shell="$(dscl . -read "/Users/$(id -un)" UserShell | awk '{print $2}')"
else
  login_shell="$(getent passwd "$(id -un)" | cut -d: -f7)"
fi
if [[ "$login_shell" == */zsh ]]; then
  : # ya es zsh (el del sistema o el de brew): nada que hacer
elif grep -qx "$zsh_path" /etc/shells; then
  sudo chsh -s "$zsh_path" "$(id -un)"
else
  echo "AVISO: $zsh_path no está en /etc/shells; añádelo y ejecuta: chsh -s $zsh_path" >&2
fi

# chsh no cambia la shell de la terminal que lanzó este script ni de las que ya están abiertas (este
# script es un proceso hijo). Si se lanzó desde otra shell, avisar: si no, se sigue en bash sin el tema
# ni nada de .zshrc, y parece que el bootstrap no funcionó (visto en Ubuntu, 14-dic-2026).
# Desde `up` (UP_DOTFILES_APPLY) estos avisos no aplican: quien lo lanza es up, no la terminal.
[[ -n "${UP_DOTFILES_APPLY:-}" ]] && exit 0
if [[ "$(ps -o comm= -p "$PPID" 2>/dev/null)" != *zsh ]]; then
  echo "AVISO: esta terminal sigue en $(ps -o comm= -p "$PPID" 2>/dev/null || echo 'otra shell'). Abre una terminal nueva o ejecuta: exec zsh" >&2
  echo "       Si las terminales nuevas siguen sin abrir zsh, cierra sesión y vuelve a entrar." >&2
fi

# Comprobarlo aquí daría falsos fallos: este proceso no tiene en el PATH lo que se acaba de instalar (mise y sus
# herramientas). Se hace desde una terminal nueva, que ya carga la configuración.
echo "Siguiente: abre una terminal nueva y ejecuta check-setup (dice qué falta y cómo arreglarlo)."
