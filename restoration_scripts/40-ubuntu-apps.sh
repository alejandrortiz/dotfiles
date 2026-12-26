#!/usr/bin/env bash
# Aplicaciones de escritorio de Ubuntu (en macOS vienen del Brewfile). Cada una se instala en su
# propio proceso bash con -e: si una falla, se avisa y siguen las demás (dotly ejecuta este
# script con `.`, y dentro de un `||` bash ignora set -e). Repetirlo no reinstala nada.
command -v apt-get >/dev/null || return 0 2>/dev/null || exit 0

ubuntu_repo() { # nombre url_clave linea_deb paquetes...
  local name="$1" key_url="$2" deb_line="$3"; shift 3
  local keyring="/etc/apt/keyrings/$name.gpg"
  sudo install -d -m 0755 /etc/apt/keyrings
  [[ -s "$keyring" ]] || curl -fsSL "$key_url" | sudo gpg --dearmor --yes -o "$keyring"
  echo "deb [arch=$(dpkg --print-architecture) signed-by=$keyring] $deb_line" | sudo tee "/etc/apt/sources.list.d/$name.list" >/dev/null
  sudo apt-get update -qq
  sudo apt-get install -y "$@"
}

install_brave() {
  command -v brave-browser >/dev/null && return 0
  ubuntu_repo brave https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg \
    "https://brave-browser-apt-release.s3.brave.com/ stable main" brave-browser
}

install_vscode() {
  command -v code >/dev/null && return 0
  ubuntu_repo vscode https://packages.microsoft.com/keys/microsoft.asc \
    "https://packages.microsoft.com/repos/code stable main" code
}

install_docker() {
  if ! command -v docker >/dev/null; then
    # shellcheck source=/dev/null
    . /etc/os-release
    ubuntu_repo docker https://download.docker.com/linux/ubuntu/gpg \
      "https://download.docker.com/linux/ubuntu $VERSION_CODENAME stable" \
      docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  fi
  sudo usermod -aG docker "$(id -un)" # docker sin sudo, a partir del siguiente inicio de sesión
}

install_flatpaks() {
  sudo apt-get install -y flatpak
  sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  # De una en una: en una sola orden, el fallo de una cancela las demás.
  local app failed=0
  for app in io.dbeaver.DBeaverCommunity com.usebruno.Bruno md.obsidian.Obsidian; do
    sudo flatpak install -y --noninteractive flathub "$app" || { echo "AVISO: flatpak $app falló" >&2; failed=1; }
  done
  return "$failed"
}

install_jetbrains_toolbox() {
  [[ -x "$HOME/.local/opt/jetbrains-toolbox/bin/jetbrains-toolbox" ]] && return 0
  local key=linux url
  [[ "$(dpkg --print-architecture)" == arm64 ]] && key=linuxARM64
  url=$(curl -fsSL 'https://data.services.jetbrains.com/products/releases?code=TBA&latest=true&type=release' |
    python3 -c "import json,sys; print(json.load(sys.stdin)['TBA'][0]['downloads']['$key']['link'])")
  mkdir -p "$HOME/.local/opt/jetbrains-toolbox" "$HOME/.local/bin"
  curl -fsSL "$url" | tar -xz --strip-components=1 -C "$HOME/.local/opt/jetbrains-toolbox"
  ln -sf "$HOME/.local/opt/jetbrains-toolbox/bin/jetbrains-toolbox" "$HOME/.local/bin/jetbrains-toolbox"
}

# Bitwarden por Snap, no por Flatpak: con Flatpak hay casos sin socket del agente SSH
# (https://community.bitwarden.com/t/on-linux-with-bitwarden-flatpak-no-bitwarden-ssh-agent-sock/83114).
# Snap también trae el CLI `bw` (https://bitwarden.com/help/cli/), que no tiene paquete apt.
install_bitwarden() {
  command -v snap >/dev/null || sudo apt-get install -y snapd
  snap list bitwarden >/dev/null 2>&1 || sudo snap install bitwarden
  snap list bw >/dev/null 2>&1 || sudo snap install bw
}

install_claude_code() {
  command -v claude >/dev/null || [[ -x "$HOME/.local/bin/claude" ]] && return 0
  curl -fsSL https://claude.ai/install.sh | bash
}

# LightCraft, PhotoCraft…: sin repositorio apt; el mismo script las actualiza desde `up`.
install_github_debs() {
  "${DOTFILES_PATH:-$HOME/.dotfiles}/os/linux/github-debs.sh"
}

for app in brave vscode docker flatpaks bitwarden jetbrains_toolbox claude_code github_debs; do
  bash -euo pipefail -c "$(declare -f ubuntu_repo "install_$app"); install_$app" ||
    echo "AVISO: no se pudo instalar $app; el resto sigue. Reintenta con ~/.dotfiles/bootstrap.sh" >&2
done
