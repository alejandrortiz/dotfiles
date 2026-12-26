#!/usr/bin/env bash
# Instala o actualiza los .deb de os/linux/apt/github-debs.txt desde la última versión estable de cada repo
# (releases/latest de GitHub nunca apunta a una nightly). Comprueba cada descarga con el SHA256SUMS.txt de la
# release y solo instala si no está o si la versión instalada es más vieja. Una app que falla no para las demás.
set -uo pipefail
command -v dpkg >/dev/null || exit 0

list="${DOTFILES_PATH:-$HOME/.dotfiles}/os/linux/apt/github-debs.txt"
arch=x86_64; [[ "$(dpkg --print-architecture)" == arm64 ]] && arch=aarch64

update_deb() { # repo paquete
  local repo="$1" pkg="$2" base sums line file ver installed tmp
  base="https://github.com/$repo/releases/latest/download"
  sums=$(curl -fsSL "$base/SHA256SUMS.txt") || return 1
  line=$(grep -E "[ *]$pkg-[0-9][^ ]*-linux-$arch\.deb\$" <<<"$sums" | head -1)
  [[ -n "$line" ]] || { echo "$repo: no hay .deb para linux-$arch en la última release" >&2; return 1; }
  file=${line##* }; file=${file#\*}
  ver=${file#"$pkg-"}; ver=${ver%-linux-"$arch".deb}
  installed=$(dpkg-query -W -f='${Version}' "$pkg" 2>/dev/null || true)
  if [[ -n "$installed" ]] && ! dpkg --compare-versions "$ver" gt "$installed"; then
    echo "$pkg $installed: al día"; return 0
  fi
  echo "$pkg: ${installed:-no instalado} → $ver"
  tmp=$(mktemp -d)
  # shellcheck disable=SC2064
  trap "rm -rf '$tmp'" RETURN
  if ! curl -fsSL -o "$tmp/$file" "$base/$file" || ! (cd "$tmp" && sha256sum -c --status <<<"$line"); then
    echo "$pkg: descarga fallida o checksum incorrecto" >&2; return 1
  fi
  sudo apt-get install -y "$tmp/$file"
}

failed=0
# La lista entra por el descriptor 3: apt-get lee de la entrada estándar y se comería el resto.
while read -r repo pkg _ <&3; do
  [[ -z "$repo" || "$repo" == \#* ]] && continue
  update_deb "$repo" "$pkg" || { echo "AVISO: $pkg no se pudo instalar o actualizar" >&2; failed=1; }
done 3<"$list"
exit "$failed"
