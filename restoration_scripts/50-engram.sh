#!/usr/bin/env bash
# engram: configuración de agentes de IA (repo privado). Si ya está, lo actualiza e instala; si no, lo clona
# cuando ya hay acceso SSH a GitLab. Sin acceso (equipo nuevo, antes de copiar las claves) solo avisa: basta con
# repetir el bootstrap después. Va en un subshell porque dotly ejecuta este script con `.`.
(
  set -uo pipefail
  repo="${ENGRAM_REPO:-git@gitlab.com:aleSquare/engram.git}"
  dir="$HOME/.engram"
  # Sin preguntas (BatchMode) y solo contra las claves de gitlab.com fijadas en el repo: justo después se
  # ejecuta install.sh de lo descargado, así que no se acepta una huella nueva a ciegas. Las claves se
  # comprobaron contra las huellas de https://docs.gitlab.com/user/gitlab_com/ (28-nov-2026).
  known_hosts="${DOTFILES_PATH:-$HOME/.dotfiles}/ssh/known_hosts.gitlab"
  export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$known_hosts"
  # install.sh usa jq, que viene de mise (10-mise.sh) y aún no está en el PATH de esta shell.
  export PATH="$HOME/.local/share/mise/shims:$PATH"

  if [[ -d "$dir/.git" ]]; then
    git -C "$dir" pull --ff-only -q ||
      echo "AVISO: engram: no se pudo actualizar (sin acceso o con cambios locales); se instala lo que hay" >&2
  elif git ls-remote "$repo" HEAD >/dev/null 2>&1; then
    git clone -q "$repo" "$dir" || { echo "AVISO: engram: falló el clon de $repo" >&2; exit 0; }
  else
    echo "AVISO: engram: sin acceso a $repo. Copia las claves SSH y repite ~/.dotfiles/bootstrap.sh" >&2
    exit 0
  fi
  "$dir/install.sh" || echo "AVISO: engram: install.sh terminó con error; revisa lo de arriba" >&2
)
