#!/usr/bin/env bash
# Instala mise si falta (en macOS viene del Brewfile; en Linux no hay paquete apt) y las
# herramientas globales de mise/config.toml. Lo ejecuta `dot self install` al final.
if ! command -v mise >/dev/null 2>&1 && [[ ! -x "$HOME/.local/bin/mise" ]]; then
  curl -fsSL https://mise.run | sh
fi
"$(command -v mise || echo "$HOME/.local/bin/mise")" install --yes
