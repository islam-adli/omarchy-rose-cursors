#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME=$sandbox PATH="$sandbox:$PATH"
mkdir -p "$HOME/.local/state/omarchy/current" "$HOME/.local/share/icons/Rose-white"
for cmd in hyprctl gsettings; do
  printf '%s\n' '#!/bin/sh' 'echo "$@" >> "$HOME/log"' > "$HOME/$cmd"
  chmod +x "$HOME/$cmd"
done
echo matte-black > "$HOME/.local/state/omarchy/current/theme.name"
./install.sh Rose-nord
[[ -f $HOME/.local/share/icons/Rose-nord/cursors/left_ptr ]]
./install.sh --omarchy
./install.sh --omarchy
grep -qx 'setcursor Rose-matte-black 32' "$HOME/log"
echo 48 > "$HOME/.config/omarchy/rose-cursor-size"
echo tokyo-night > "$HOME/.local/state/omarchy/current/theme.name"
"$HOME/.config/omarchy/hooks/theme-set.d/50-omarchy-rose-cursors"
grep -qx 'setcursor Rose-tokyo-night 48' "$HOME/log"
./install.sh --uninstall
[[ -d $HOME/.local/share/icons/Rose-white && ! -L $HOME/.local/share/icons/Rose-nord ]]
[[ ! -L $HOME/.config/omarchy/hooks/theme-set.d/50-omarchy-rose-cursors ]]
echo "Installer checks passed"
