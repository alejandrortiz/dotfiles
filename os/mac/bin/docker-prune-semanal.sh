#!/bin/bash
# Poda semanal de Docker Desktop: imágenes y build cache sin usar >7 días, volúmenes anónimos.
# Lo lanza ~/Library/LaunchAgents/com.alesquare.docker-prune.plist. Los volúmenes con nombre se respetan.
set -u
docker=(/usr/local/bin/docker --context desktop-linux)

echo "== $(date '+%F %T')"
if ! "${docker[@]}" info >/dev/null 2>&1; then
  echo "Docker Desktop no está arrancado; nada que hacer."
  exit 0
fi

"${docker[@]}" image prune -a -f --filter "until=168h"
"${docker[@]}" builder prune -f --filter "until=168h"
"${docker[@]}" volume prune -f
"${docker[@]}" system df
