#!/bin/bash
# Apply only user configuration; run as the intended desktop user.
set -euo pipefail
(( EUID != 0 )) || { echo "Run as your regular user." >&2; exit 1; }
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
export OMARCHY_PATH=/usr/share/omarchy
export PATH="$OMARCHY_PATH/bin:$PATH"
[[ -f $OMARCHY_PATH/.oligarchy-lite ]] || { echo "Run install.sh first." >&2; exit 1; }
[[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" ]] || { echo "Native shell requires the standard config path." >&2; exit 1; }
[[ ${XDG_STATE_HOME:-$HOME/.local/state} == "$HOME/.local/state" ]] || { echo "Native shell requires the standard state path." >&2; exit 1; }
# Select actual Origin desktop ID shipped by the installed package.
browser=""
while IFS= read -r entry; do
  if [[ $entry == /usr/share/applications/*.desktop && -f $entry ]]; then
    browser=${entry##*/}
    break
  fi
done < <(pacman -Qlq brave-origin-bin 2>/dev/null || true)
[[ -n $browser ]] || { echo "Brave Origin desktop entry missing" >&2; exit 1; }
config=$HOME/.config
state=$HOME/.local/state/omarchy
backup=$HOME/.local/state/oligarchy-lite/backups/$(date +%Y%m%d-%H%M%S)-$$
# Do not follow symlinked dotfiles or an existing native installation's state.
for dir in "$config" "$HOME/.local" "$HOME/.local/state" "$state" "$backup" "$HOME/.local/share" "$HOME/.local/share/fonts"; do
  [[ ! -L $dir ]] || { echo "Refusing symlinked path: $dir" >&2; exit 1; }
done
mkdir -p -m 700 "$backup" "$config" "$state"
archive() {
  local dest=$1 saved=$backup/$2
  if [[ -e $dest || -L $dest ]]; then
    mkdir -p "$(dirname "$saved")"
    mv -- "$dest" "$saved"
  fi
}
# Replace the entire Hyprland config directory; no standard binds or wildcard imports survive.
for dir in hypr kitty omarchy btop qtengine xdg-desktop-portal; do
  [[ -d $root/config/$dir ]] || continue
  archive "$config/$dir" "config/$dir"
  cp -a "$OMARCHY_PATH/config/$dir" "$config/$dir"
done
rm -f "$config/hypr/bindings.lua"
# Preserve previous themes and user data inside the backup, seed fresh native state.
archive "$state/current" state/current
mkdir -p "$state/current" "$state/toggles" "$HOME/.local/share/fonts"
touch "$state/toggles/background-intros-off"
archive "$HOME/.local/share/fonts/omarchy.ttf" data/fonts/omarchy.ttf
install -m 644 "$root/default/fonts/omarchy/omarchy.ttf" "$HOME/.local/share/fonts/omarchy.ttf"
archive "$config/fontconfig" config/fontconfig
mkdir -p "$config/fontconfig/conf.d"
install -m 644 "$root/default/fontconfig/conf.avail/50-omarchy.conf" "$config/fontconfig/conf.d/50-omarchy.conf"
fc-cache -f
OMARCHY_FONT_HEADLESS=1 omarchy-font-set "JetBrainsMono Nerd Font"
archive "$config/xdg-terminals.list" config/xdg-terminals.list
printf 'kitty.desktop\n' >"$config/xdg-terminals.list"
archive "$config/hyprland-xdg-terminals.list" config/hyprland-xdg-terminals.list
printf 'kitty.desktop\n' >"$config/hyprland-xdg-terminals.list"
# Remove only the competing desktop-specific default list; keep a copy of global associations.
archive "$config/hyprland-mimeapps.list" config/hyprland-mimeapps.list
if [[ -L $config/mimeapps.list ]]; then
  archive "$config/mimeapps.list" config/mimeapps.list
elif [[ -f $config/mimeapps.list ]]; then
  mkdir -p "$backup/config"; cp -a "$config/mimeapps.list" "$backup/config/mimeapps.list"
fi
for mime in text/html x-scheme-handler/http x-scheme-handler/https; do
  XDG_CURRENT_DESKTOP=Hyprland xdg-mime default "$browser" "$mime"
  [[ $(XDG_CURRENT_DESKTOP=Hyprland xdg-mime query default "$mime") == "$browser" ]] || {
    echo "Could not set Brave Origin default for $mime" >&2; exit 1;
  }
done
XDG_CURRENT_DESKTOP=Hyprland xdg-mime default folio.desktop inode/directory
XDG_CURRENT_DESKTOP=Hyprland xdg-mime default org.gnome.Papers.desktop application/pdf
xdg-user-dirs-update
# Native theme generation uses the same palette, icons, and still wallpaper assets.
OMARCHY_THEME_HEADLESS=1 OMARCHY_PACKAGED_THEMES_PATH="$OMARCHY_PATH/themes" omarchy-theme-set tokyo-night
[[ -s $state/current/theme/shell.toml && -s $state/current/theme/kitty.conf && -f $state/current/background ]] || {
  echo "Native theme generation incomplete; inspect $state/current and $backup" >&2; exit 1;
}
mkdir -p "$config/btop/themes"
ln -sfn "$state/current/theme/btop.theme" "$config/btop/themes/current.theme"
echo "Profile installed. Previous files: $backup"
