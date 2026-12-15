#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
root=$PWD
icons="$HOME/.local/share/icons"
hook="$HOME/.config/omarchy/hooks/theme-set.d/50-omarchy-rose-cursors"
link() {
  local src=$1 dest=$2
  if [[ -L $dest && $(readlink "$dest") == "$src" ]]; then
    if [[ $action == --uninstall ]]; then unlink "$dest"; fi
  elif [[ $action != --uninstall ]]; then
    if [[ -e $dest || -L $dest ]]; then
      echo "Keeping existing $dest" >&2
    else
      ln -sT "$src" "$dest"
    fi
  fi
}
action=${1:---all}
case "$action" in
  --all|--omarchy|--uninstall) themes=(themes/Rose-*) ;;
  Rose-*) [[ $action != */* && -d themes/$action ]] || { echo "Unknown theme" >&2; exit 1; }
          themes=("themes/$action") ;;
  *) echo "Usage: ./install.sh [--all | --omarchy | Rose-NAME | --uninstall]"; exit 2 ;;
esac
mkdir -p "$icons"
for theme in "${themes[@]}"; do
  link "$root/$theme" "$icons/${theme##*/}"
done
if [[ $action == --omarchy ]]; then
  mkdir -p "$(dirname "$hook")"
  link "$root/sync.sh" "$hook"
  if [[ -L $hook && $(readlink "$hook") == "$root/sync.sh" ]]; then
    ./sync.sh
  fi
elif [[ $action == --uninstall ]]; then
  link "$root/sync.sh" "$hook"
fi
