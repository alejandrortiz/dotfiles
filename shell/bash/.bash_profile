# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/alejandro.ortiz/.docker/bin"
# End of Docker Desktop section.

source ~/.bashrc

### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
export PATH="/Users/alejandro.ortiz/.rd/bin:$PATH"
### MANAGED BY RANCHER DESKTOP END (DO NOT EDIT)

# Gestor de versiones de herramientas (Java, Maven, PHP...). Sustituye a SDKMAN el 2026-09-28.
eval "$(mise activate bash)"
. "$HOME/.cargo/env"
