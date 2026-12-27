#!/usr/bin/env bash
# Genera los LaunchAgents con el $HOME real (launchd no expande ~) y los carga. Solo macOS.
[[ "$(uname -s)" == "Darwin" ]] || return 0 2>/dev/null || exit 0

# macOS impide que un script lanzado por launchd escriba en volúmenes de red, y darle «Acceso total al disco» a bash
# se lo daría a cualquier script. Esta app mínima solo llama a lightcraft-biblioteca y pide ese permiso una vez.
# Se crea solo si falta: al regenerarla cambiaría su firma y macOS volvería a preguntar.
app="$HOME/Applications/LightCraft Biblioteca.app"
if [[ ! -d "$app" ]]; then
  mkdir -p "$HOME/Applications"
  /usr/bin/osacompile -o "$app" -e 'do shell script "\"$HOME/.dotfiles/bin/lightcraft-biblioteca\" guardar >> \"$HOME/Library/Logs/lightcraft-biblioteca.log\" 2>&1 || true"' &&
    /usr/bin/plutil -replace LSUIElement -bool true "$app/Contents/Info.plist" &&
    /usr/bin/plutil -replace CFBundleIdentifier -string com.alesquare.lightcraft-biblioteca "$app/Contents/Info.plist" &&
    /usr/bin/codesign --force -s - "$app" 2>/dev/null ||
    { rm -rf "$app"; echo "AVISO: no se pudo crear $app; el catálogo de LightCraft no se copiará solo" >&2; }
fi

for tmpl in "$DOTFILES_PATH"/os/mac/launchd/*.plist.tmpl; do
  [[ -e "$tmpl" ]] || continue
  name="$(basename "$tmpl" .tmpl)"
  dest="$HOME/Library/LaunchAgents/$name"
  mkdir -p "$HOME/Library/LaunchAgents"
  sed "s#__HOME__#$HOME#g" "$tmpl" > "$dest"
  launchctl bootout "gui/$(id -u)" "$dest" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$dest"
done
