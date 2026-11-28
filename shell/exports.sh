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

# ------------------------------------------------------------------------------
# Path - The higher it is, the more priority it has
# ------------------------------------------------------------------------------
# Rancher Desktop y Docker Desktop: van aquí y no en los bloques que cada app escribe en el
# .zshrc/.bashrc (con la ruta del usuario fija). En Rancher: Preferences > Application >
# Environment > PATH management = Manual, o volverá a escribirlos. Un directorio que no
# existe (Linux) no molesta en el PATH.
path=(
	"$HOME/bin"
	"$HOME/.rd/bin"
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
