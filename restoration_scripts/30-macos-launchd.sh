#!/usr/bin/env bash
# Genera los LaunchAgents con el $HOME real (launchd no expande ~) y los carga. Solo macOS.
[[ "$(uname -s)" == "Darwin" ]] || return 0 2>/dev/null || exit 0
for tmpl in "$DOTFILES_PATH"/os/mac/launchd/*.plist.tmpl; do
  [[ -e "$tmpl" ]] || continue
  name="$(basename "$tmpl" .tmpl)"
  dest="$HOME/Library/LaunchAgents/$name"
  mkdir -p "$HOME/Library/LaunchAgents"
  sed "s#__HOME__#$HOME#g" "$tmpl" > "$dest"
  launchctl bootout "gui/$(id -u)" "$dest" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$dest"
done
