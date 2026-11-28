#!/usr/bin/env bash
# myelin: configuración personal privada (ssh/config, identidades de git). Si ya está, lo actualiza e instala; si no, lo clona
# cuando ya hay acceso SSH a GitLab. Sin acceso (equipo nuevo, antes de activar el agente SSH de Bitwarden) solo
# avisa: basta con repetir el bootstrap después. Va en un subshell porque dotly ejecuta este script con `.`.
(
  set -uo pipefail
  repo="${MYELIN_REPO:-git@gitlab.com:aleSquare/myelin.git}"
  dir="$HOME/.myelin"
  # Sin preguntas (BatchMode) y solo contra las claves de gitlab.com fijadas en el repo: justo después se
  # ejecuta install.sh de lo descargado, así que no se acepta una huella nueva a ciegas. Las claves se
  # comprobaron contra las huellas de https://docs.gitlab.com/user/gitlab_com/ (28-nov-2026).
  known_hosts="${DOTFILES_PATH:-$HOME/.dotfiles}/ssh/known_hosts.gitlab"
  export GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$known_hosts"

  if [[ -d "$dir/.git" ]]; then
    git -C "$dir" pull --ff-only -q ||
      echo "AVISO: myelin: no se pudo actualizar (sin acceso o con cambios locales); se instala lo que hay" >&2
  elif git ls-remote "$repo" HEAD >/dev/null 2>&1; then
    git clone -q "$repo" "$dir" || { echo "AVISO: myelin: falló el clon de $repo" >&2; exit 0; }
  else
    echo "AVISO: myelin: sin acceso a $repo. Activa el agente SSH de Bitwarden, abre una terminal nueva y repite ~/.dotfiles/bootstrap.sh" >&2
    exit 0
  fi
  "$dir/install.sh" || echo "AVISO: myelin: install.sh terminó con error; revisa lo de arriba" >&2
)
