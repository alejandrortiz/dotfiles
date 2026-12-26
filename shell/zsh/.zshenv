export DOTFILES_PATH="$HOME/.dotfiles"
export DOTLY_PATH="$DOTFILES_PATH/modules/dotly"
export DOTLY_THEME="personal"
export ZIM_HOME="$DOTFILES_PATH/shell/zsh/.zim"
# Ubuntu: su /etc/zsh/zshrc lanza compinit antes que zim y este avisa al arrancar. Así no lo hace.
skip_global_compinit=1
[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# Shims de mise para shells no interactivas (scripts, IDE, launchd), donde .zshrc no se lee.
# Si una herramienta no tiene version configurada, el shim delega en el binario del sistema.
[[ ":$PATH:" == *":$HOME/.local/share/mise/shims:"* ]] || export PATH="$HOME/.local/share/mise/shims:$PATH"
# Sin telemetría de OpenSpec.
export OPENSPEC_TELEMETRY=0
