#!/bin/bash
set -euo pipefail
[[ $EUID != 0 ]] || exit 1
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}
[[ ! -L $config ]] || { echo "Refusing symlinked config root"; exit 1; }
backup="$HOME/.local/state/oligarchy/backups/$(date +%Y%m%d-%H%M%S)-$$"
# Locate the actual desktop ID installed by Brave Origin, never assume Chrome.
browser=
for f in /usr/share/applications/*brave*origin*.desktop; do
  [[ -f $f ]] && { browser=${f##*/}; break; }
done
[[ -n $browser ]] || { echo "Brave Origin desktop entry missing" >&2; exit 1; }
"$root/install/apply-profile.sh"
mkdir -p "$config"
if [[ -e $config/mimeapps.list ]]; then mkdir -p "$backup"; cp -a "$config/mimeapps.list" "$backup/mimeapps.list"; fi
for mime in text/html x-scheme-handler/http x-scheme-handler/https; do xdg-mime default "$browser" "$mime"; done
xdg-mime default folio.desktop inode/directory
xdg-mime default org.gnome.Papers.desktop application/pdf
xdg-user-dirs-update
echo "Backups: $backup"
