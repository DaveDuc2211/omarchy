#!/bin/bash
set -euo pipefail
[[ $EUID != 0 ]] || exit 1
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}
[[ ! -L $config ]] || { echo "Refusing symlinked config root"; exit 1; }
data=${XDG_DATA_HOME:-$HOME/.local/share}
backup="$HOME/.local/state/oligarchy/backups/$(date +%Y%m%d-%H%M%S)-$$"
copy() {
  local src=$1 dest=$2
  mkdir -p "$(dirname "$dest")"
  if [[ -e $dest || -L $dest ]]; then
    local saved="$backup/${dest#"$HOME/"}"
    mkdir -p "$(dirname "$saved")"
    cp -a -- "$dest" "$saved"
    rm -rf -- "$dest"
  fi
  cp -a -- "$src" "$dest"
}
for dir in hypr kitty mako xdg-desktop-portal; do
  # Only replace files we own; preserve custom directories and other settings.
  for src in "$root/config/$dir/"*; do
    copy "$src" "$config/$dir/${src##*/}"
  done
done
copy "$root/config/xdg-terminals.list" "$config/xdg-terminals.list"
copy "$root/shell" "$config/quickshell/oligarchy"
copy "$root/themes" "$data/oligarchy/themes"
mkdir -p "$HOME/.local/bin"
for src in "$root/bin/"*; do copy "$src" "$HOME/.local/bin/${src##*/}"; done
# Locate the actual desktop ID installed by Brave Origin, never assume Chrome.
browser=
for f in /usr/share/applications/*brave*origin*.desktop; do
  [[ -f $f ]] && { browser=${f##*/}; break; }
done
[[ -n $browser ]] || { echo "Brave Origin desktop entry missing" >&2; exit 1; }
mkdir -p "$config"
if [[ -e $config/mimeapps.list ]]; then mkdir -p "$backup"; cp -a "$config/mimeapps.list" "$backup/mimeapps.list"; fi
for mime in text/html x-scheme-handler/http x-scheme-handler/https; do xdg-mime default "$browser" "$mime"; done
xdg-mime default folio.desktop inode/directory
xdg-mime default org.gnome.Papers.desktop application/pdf
xdg-user-dirs-update
"$HOME/.local/bin/oligarchy-theme" tokyo-night
echo "Backups: $backup"
