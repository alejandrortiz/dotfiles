#!/usr/bin/env bash
# Ubuntu: monta el recurso Media del NAS en /Volumes/Media, la misma ruta que en macOS, para que los catálogos
# de LightCraft valgan en los dos. Lo monta systemd al primer acceso; sin red, el arranque no espera.
# La contraseña se pide una vez y queda en un fichero que solo lee root. En macOS: 30-macos-launchd.sh.
(
  set -uo pipefail
  [[ "$(uname -s)" == Linux ]] || exit 0
  conf="$HOME/.config/nas-media.conf"
  [[ -r "$conf" ]] || { echo "AVISO: nas-media: falta $conf (lo enlaza myelin); repite el bootstrap cuando esté" >&2; exit 0; }
  # shellcheck source=/dev/null
  . "$conf"
  creds=/etc/nas-media.cred
  target="/Volumes/$NAS_SHARE"

  if ! sudo test -s "$creds"; then
    [[ -t 0 ]] || { echo "AVISO: nas-media: falta la contraseña; ejecuta ~/.dotfiles/bootstrap.sh en una terminal" >&2; exit 0; }
    read -rsp "Contraseña de $NAS_USER en el NAS (Intro para saltar): " pass; echo
    [[ -n "$pass" ]] || exit 0
    # Por la entrada estándar: en los argumentos la vería cualquier proceso.
    printf 'username=%s\npassword=%s\n' "$NAS_USER" "$pass" | sudo sh -c "umask 077; cat > $creds"
  fi

  # Antes de cada montaje, la misma comprobación que bin/nas-media: que esa IP sea el NAS y no otro equipo.
  sudo tee /etc/systemd/system/nas-media-check.service >/dev/null <<UNIT
[Unit]
Description=Comprueba que $NAS_HOST es el NAS antes de montar $target
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'ping -c 1 -W 2 $NAS_HOST >/dev/null && ip neigh show $NAS_HOST | grep -qi "lladdr $NAS_MAC"'
UNIT
  # La dependencia va en la unidad .mount y no en fstab: con x-systemd.automount, fstab podría ponérsela al
  # automontaje, y entonces no se comprobaría en cada montaje.
  dropin="/etc/systemd/system/$(systemd-escape -p --suffix=mount "$target").d"
  sudo mkdir -p "$dropin"
  printf '[Unit]\nRequires=nas-media-check.service\nAfter=nas-media-check.service\n' |
    sudo tee "$dropin/check.conf" >/dev/null
  if ! sudo test -s "$dropin/check.conf" || ! sudo test -s /etc/systemd/system/nas-media-check.service; then
    echo "AVISO: nas-media: no se pudo crear la comprobación del NAS; no se configura el montaje" >&2
    exit 0
  fi
  sudo systemctl daemon-reload

  line="//$NAS_HOST/$NAS_SHARE $target cifs credentials=$creds,uid=$(id -u),gid=$(id -g),file_mode=0600,dir_mode=0700,vers=3.1.1,nosuid,nodev,nofail,_netdev,x-systemd.automount,x-systemd.idle-timeout=10min,x-systemd.mount-timeout=15s 0 0"
  if ! grep -qxF "$line" /etc/fstab; then
    sudo mkdir -p "$target"
    sudo cp /etc/fstab "/etc/fstab.bak-$(date +%Y%m%d%H%M%S)"
    # Quita la línea anterior de este mismo punto de montaje, si la había, y añade la actual.
    { awk -v t="$target" '$2 != t' /etc/fstab; echo "$line"; } | sudo sh -c 'cat > /etc/fstab.new && chmod 644 /etc/fstab.new && mv /etc/fstab.new /etc/fstab'
    sudo systemctl daemon-reload
    sudo systemctl restart "$(systemd-escape -p --suffix=automount "$target")" ||
      echo "AVISO: nas-media: no se pudo activar el montaje de $target" >&2
  fi

  mkdir -p "$HOME/.config/systemd/user"
  for unit in lightcraft-biblioteca.{service,timer,path}; do
    ln -sfn "${DOTFILES_PATH:-$HOME/.dotfiles}/os/linux/systemd/$unit" "$HOME/.config/systemd/user/$unit"
  done
  systemctl --user daemon-reload && systemctl --user enable --now lightcraft-biblioteca.timer lightcraft-biblioteca.path ||
    echo "AVISO: nas-media: no se pudo activar la copia del catálogo de LightCraft" >&2
)
