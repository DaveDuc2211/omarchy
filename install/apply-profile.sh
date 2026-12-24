#!/bin/bash
# Apply only user desktop files, including on an existing installation.
set -euo pipefail
[[ $EUID != 0 ]] || { echo 'Run as your regular user.' >&2; exit 1; }
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}
data=${XDG_DATA_HOME:-$HOME/.local/share}
state=$HOME/.local/state/oligarchy
backup="$state/backups/$(date +%Y%m%d-%H%M%S)-$$"
theme=tokyo-night
if [[ -s $state/current/theme.name ]]; then
  read -r previous < "$state/current/theme.name"
  if [[ $previous =~ ^[a-zA-Z0-9_-]+$ && -f $root/themes/$previous/colors.toml ]]; then theme=$previous; fi
fi
# Do not follow a symlinked dotfiles directory and modify its source checkout.
for dir in "$config" "$config"/{hypr,kitty,mako,rofi,quickshell,xdg-desktop-portal} "$data/oligarchy" "$data/icons" "$HOME/.local/bin"; do
  [[ ! -L $dir ]] || { echo "Refusing to modify symlinked directory: $dir" >&2; exit 1; }
done
# Check the renderer before moving any existing configuration.
command -v awk >/dev/null
python -c 'import tomllib'
[[ -s $root/appearance/render.py && -s $root/themes/$theme/colors.toml ]]
mkdir -p -m 700 "$backup"
echo "Profile backups: $backup"
archive() {
  local dest=$1 saved="$backup/$2"
  if [[ -e $dest || -L $dest ]]; then
    mkdir -p -- "$(dirname -- "$saved")"
    mv -- "$dest" "$saved"
  fi
}
deploy() {
  local src=$1 dest=$2
  mkdir -p -- "$(dirname -- "$dest")"
  archive "$dest" "$3"
  cp -a -- "$src" "$dest"
}
# Only retire prior entry points and superseded modules. Never source a wildcard.
for name in hyprland.conf bindings.lua monitor.lua windowrules.lua; do
  archive "$config/hypr/$name" "config/hypr/$name"
done
for dir in hypr kitty xdg-desktop-portal; do
  for src in "$root/config/$dir/"*; do
    deploy "$src" "$config/$dir/${src##*/}" "config/$dir/${src##*/}"
  done
done
# Back up generated targets too, before the first palette render.
for name in kitty/theme.conf rofi/oligarchy.rasi mako/config; do
  archive "$config/$name" "config/$name"
done
archive "$data/icons/Oligarchy" "data/icons/Oligarchy"
deploy "$root/config/xdg-terminals.list" "$config/xdg-terminals.list" config/xdg-terminals.list
deploy "$root/shell" "$config/quickshell/oligarchy" config/quickshell/oligarchy
for dir in themes appearance; do
  deploy "$root/$dir" "$data/oligarchy/$dir" "data/oligarchy/$dir"
done
for src in "$root/bin/"*; do
  deploy "$src" "$HOME/.local/bin/${src##*/}" "bin/${src##*/}"
done
# No compositor reloading or process signalling during profile deployment.
env -u HYPRLAND_INSTANCE_SIGNATURE "$HOME/.local/bin/oligarchy-theme" "$theme"
echo 'Log in to a new Hyprland session to use the updated profile.'
