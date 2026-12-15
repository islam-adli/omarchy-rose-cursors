#!/usr/bin/env bash
set -euo pipefail
state="$HOME/.local/state/omarchy/current/theme.name"
slug=$(cat "$state")
[[ $slug =~ ^[a-zA-Z0-9_-]+$ ]] || exit 1
name="Rose-$slug"
if [[ ! -f "$HOME/.local/share/icons/$name/manifest.hl" ]]; then
  echo "No matching cursor for $slug. Keeping the current cursor." >&2
  exit 0
fi
size=32
config="$HOME/.config/omarchy/rose-cursor-size"
if [[ -f $config ]]; then size=$(cat "$config"); fi
case "$size" in 24|32|36|48|64) ;; *) echo "Unsupported cursor size" >&2; exit 1 ;; esac
hyprctl setcursor "$name" "$size"
if command -v gsettings >/dev/null; then
  gsettings set org.gnome.desktop.interface cursor-theme "$name"
  gsettings set org.gnome.desktop.interface cursor-size "$size"
fi
