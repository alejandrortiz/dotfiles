#!/usr/bin/env bash
# ~/.gitconfig.local guarda lo de cada máquina que no va al repo (es público): correo por
# defecto, safe.directory, credenciales. Si no existe, se crea desde la plantilla.
[[ -e "$HOME/.gitconfig.local" ]] || cp "$DOTFILES_PATH/git/.gitconfig.local.example" "$HOME/.gitconfig.local"
