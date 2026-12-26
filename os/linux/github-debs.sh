#!/usr/bin/env bash
# Instala o actualiza los .deb de os/linux/apt/github-debs.txt desde la última versión estable de cada repo
# (releases/latest de GitHub nunca apunta a una nightly). Cada descarga se comprueba con el SHA256SUMS.txt de la
# release y con su firma .asc contra la clave fijada en os/linux/apt/keys/: el SHA256SUMS viene de la misma release,
# así que solo la firma protege si alguien la manipula. Solo instala si no está o si la versión instalada es más
# vieja. Una app que falla no para las demás.
set -uo pipefail
command -v dpkg >/dev/null || exit 0

dir="${DOTFILES_PATH:-$HOME/.dotfiles}/os/linux/apt"
list="$dir/github-debs.txt"
arch=x86_64; [[ "$(dpkg --print-architecture)" == arm64 ]] && arch=aarch64

update_deb() { # repo paquete clave
  local repo="$1" pkg="$2" key="$dir/keys/$3" base sums line file ver installed tmp
  [[ -f "$key" ]] || { echo "$pkg: falta la clave $key" >&2; return 1; }
  base="https://github.com/$repo/releases/latest/download"
  sums=$(curl -fsSL "$base/SHA256SUMS.txt") || return 1
  line=$(grep -E "[ *]$pkg-[0-9][^ ]*-linux-$arch\.deb\$" <<<"$sums" | head -1)
  [[ -n "$line" ]] || { echo "$repo: no hay .deb para linux-$arch en la última release" >&2; return 1; }
  file=${line##* }; file=${file#\*}
  ver=${file#"$pkg-"}; ver=${ver%-linux-"$arch".deb}
  # Solo cuenta si está instalado de verdad (ii): tras un `apt remove` dpkg sigue dando la versión.
  installed=$(dpkg-query -W -f='${db:Status-Abbrev} ${Version}' "$pkg" 2>/dev/null || true)
  [[ "$installed" == "ii "* ]] && installed=${installed##* } || installed=""
  if [[ -n "$installed" ]] && ! dpkg --compare-versions "$ver" gt "$installed"; then
    echo "$pkg $installed: al día"; return 0
  fi
  echo "$pkg: ${installed:-no instalado} → $ver"
  tmp=$(mktemp -d)
  # shellcheck disable=SC2064
  trap "rm -rf '$tmp'" RETURN
  if ! curl -fsSL -o "$tmp/$file" "$base/$file" || ! curl -fsSL -o "$tmp/$file.asc" "$base/$file.asc" ||
    ! (cd "$tmp" && sha256sum -c --status <<<"$line"); then
    echo "$pkg: descarga fallida o checksum incorrecto" >&2; return 1
  fi
  if ! gpg --dearmor <"$key" >"$tmp/key.gpg" || ! gpgv --keyring "$tmp/key.gpg" "$tmp/$file.asc" "$tmp/$file" 2>/dev/null; then
    echo "$pkg: la firma de $file no cuadra con $key; no se instala" >&2; return 1
  fi
  # La firma dice quién lo hizo, no qué es: el paquete y la versión de dentro (firmados) deben ser los esperados
  # y más nuevos que lo instalado, para que no cuele otro paquete firmado ni una versión vieja.
  local deb_pkg deb_ver
  deb_pkg=$(dpkg-deb -f "$tmp/$file" Package) deb_ver=$(dpkg-deb -f "$tmp/$file" Version)
  if [[ "$deb_pkg" != "$pkg" || "${deb_ver%-*}" != "$ver" ]]; then
    echo "$pkg: $file trae $deb_pkg $deb_ver, no $pkg $ver; no se instala" >&2; return 1
  fi
  if [[ -n "$installed" ]] && ! dpkg --compare-versions "$deb_ver" gt "$installed"; then
    echo "$pkg: $deb_ver no es más nuevo que $installed; no se instala" >&2; return 1
  fi
  sudo apt-get install -y "$tmp/$file"
}

failed=0
# La lista entra por el descriptor 3: apt-get lee de la entrada estándar y se comería el resto.
while read -r repo pkg key _ <&3; do
  [[ -z "$repo" || "$repo" == \#* ]] && continue
  update_deb "$repo" "$pkg" "${key:-}" || { echo "AVISO: $pkg no se pudo instalar o actualizar" >&2; failed=1; }
done 3<"$list"
exit "$failed"
