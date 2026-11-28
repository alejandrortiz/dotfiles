# ------------------------------------------------------------------------------
# Codely theme config
# ------------------------------------------------------------------------------
export CODELY_THEME_MINIMAL=false
export CODELY_THEME_MODE="dark"
export CODELY_THEME_PROMPT_IN_NEW_LINE=false
export CODELY_THEME_PWD_MODE="short" # full, short, home_relative

# ------------------------------------------------------------------------------
# Languages
# ------------------------------------------------------------------------------
export GEM_HOME="$HOME/.gem"
export GOPATH="$HOME/.go"
export COMPOSER_HOME="$HOME/.composer"
export EDITOR=nano

# ------------------------------------------------------------------------------
# Apps
# ------------------------------------------------------------------------------
if [ "$CODELY_THEME_MODE" = "dark" ]; then
	fzf_colors="pointer:#ebdbb2,bg+:#3c3836,fg:#ebdbb2,fg+:#fbf1c7,hl:#8ec07c,info:#928374,header:#fb4934"
else
	fzf_colors="pointer:#db0f35,bg+:#d6d6d6,fg:#808080,fg+:#363636,hl:#8ec07c,info:#928374,header:#fffee3"
fi

export FZF_DEFAULT_OPTS="--color=$fzf_colors --reverse"

# Agente SSH de Bitwarden (app de escritorio, Ajustes → Enable SSH agent). Rutas según
# https://bitwarden.com/help/ssh-agent/: macOS (.dmg/cask) y Linux nativo, y Snap en Ubuntu.
# Sin socket (app no instalada o agente apagado) se queda el agente del sistema.
for bw_sock in "$HOME/.bitwarden-ssh-agent.sock" "$HOME/snap/bitwarden/current/.bitwarden-ssh-agent.sock"; do
	if [ -S "$bw_sock" ]; then
		export SSH_AUTH_SOCK="$bw_sock"
		break
	fi
done
unset bw_sock

# ------------------------------------------------------------------------------
# Path - The higher it is, the more priority it has
# ------------------------------------------------------------------------------
# ~/.docker/bin (Docker Desktop) va aquí y no en el bloque que la app escribe en .bash_profile
# con la ruta del usuario fija. Un directorio que no existe (Linux) no molesta en el PATH.
path=(
	"$HOME/bin"
	"$HOME/.local/bin"
	"$DOTLY_PATH/bin"
	"$DOTFILES_PATH/bin"
	"$GEM_HOME/bin"
	"$GOPATH/bin"
	"$HOME/.cargo/bin"
	"/opt/homebrew/bin"
	"/usr/local/bin"
	"/usr/local/sbin"
	"/bin"
	"/usr/bin"
	"/usr/sbin"
	"/sbin"
	"$HOME/.docker/bin"
	${path[@]:-}
)

# zsh: keep only the first occurrence of each directory (bash has no typeset -U)
[[ -n ${ZSH_VERSION:-} ]] && typeset -U path

export path
