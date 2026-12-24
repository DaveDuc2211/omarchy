#!/bin/bash
# User-local configuration only. No sudo, no network, no home data uploaded.
set -euo pipefail
(( EUID != 0 )) || { echo "Run as your regular user." >&2; exit 1; }
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
[[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" && ${XDG_STATE_HOME:-$HOME/.local/state} == "$HOME/.local/state" ]] ||
  { echo "The native components require the standard XDG config and state paths." >&2; exit 1; }
(( $# <= 1 )) || { echo "Usage: $0 [staged-runtime]" >&2; exit 2; }
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
if (( $# == 1 )); then staged=$1; else
  staged=$tmp/runtime
  python3 "$root/install/extract-dotfiles.py" "$staged"
fi
[[ -f $staged/.oligarchy-dotfiles ]] || { echo "Invalid staged runtime." >&2; exit 1; }
config=$HOME/.config
runtime=$config/quickshell/oligarchy
settings=$config/quickshell/oligarchy-settings
state=$HOME/.local/state/omarchy
backup=$HOME/.local/state/oligarchy-lite/backups/$(date +%Y%m%d-%H%M%S)-$$
# Do not install through symlinked parent directories.
for dir in "$config" "$config/quickshell" "$config/themes" "$HOME/.local" "$HOME/.local/state" "$state" "$HOME/.local/state/oligarchy-lite" "$HOME/.local/state/oligarchy-lite/backups" "$HOME/.local/share" "$HOME/.local/share/fonts" "$config/systemd" "$config/systemd/user"; do
  [[ ! -L $dir ]] || { echo "Refusing symlinked directory: $dir" >&2; exit 1; }
done
for dir in "$runtime" "$settings"; do
  [[ ! -L $dir ]] || { echo "Refusing symlinked directory: $dir" >&2; exit 1; }
done
first=true
if [[ -e $runtime ]]; then
  [[ -f $runtime/.oligarchy-dotfiles ]] || { echo "Refusing to overwrite an unrelated Quickshell config." >&2; exit 1; }
  [[ ! -f $runtime/.profile-installed ]] || first=false
fi
command -v folio >/dev/null
browser=""
while IFS= read -r entry; do
  if [[ $entry == /usr/share/applications/*.desktop && -f $entry ]]; then browser=${entry##*/}; break; fi
done < <(pacman -Qlq brave-origin-bin 2>/dev/null || true)
[[ -n $browser ]] || { echo "Brave Origin desktop entry missing; run install.sh." >&2; exit 1; }
mkdir -p -m 700 "$backup" "$config/quickshell" "$config/themes" "$state" "$config/systemd/user"
archive() {
  local dest=$1 saved=$backup/$2
  if [[ -e $dest || -L $dest ]]; then
    mkdir -p "$(dirname "$saved")"
    mv -- "$dest" "$saved"
  fi
}
# Preserve manually edited source and all old settings, even on an upgrade.
archive "$runtime" config/quickshell/oligarchy
mkdir -p "$runtime"
cp -a "$staged/." "$runtime/"
# Stock themes are copied once, never overwrite a personal theme.
for theme in "$runtime/themes/"*; do
  [[ -d $theme ]] || continue
  dest=$config/themes/${theme##*/}
  [[ -e $dest || -L $dest ]] || cp -a "$theme" "$dest"
done
rm -rf -- "$runtime/themes"
ln -s "$config/themes" "$runtime/themes"
export OMARCHY_PATH="$runtime"
export PATH="$runtime/bin:$PATH"
export OMARCHY_PACKAGED_THEMES_PATH="$config/themes"
if $first; then
  for dir in hypr kitty btop qtengine xdg-desktop-portal; do
    [[ -d $runtime/config/$dir ]] || continue
    archive "$config/$dir" "config/$dir"
    cp -a "$runtime/config/$dir" "$config/$dir"
  done
  archive "$settings" config/quickshell/oligarchy-settings
  cp -a "$runtime/config/omarchy" "$settings"
  # Preserve older generated state while allowing the new shell to start clean.
  archive "$state/current" state/current
  archive "$state/toggles" state/toggles
  mkdir -p "$state/current" "$state/toggles"
  touch "$state/toggles/background-intros-off"
  # Remove old generated icon overrides, not manually installed app icons.
  icon_links="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/scalable/apps"
  if [[ -d $icon_links && ! -L $icon_links ]]; then
    for link in "$icon_links"/*.svg; do
      [[ -L $link ]] || continue
      target=$(readlink -- "$link")
      if [[ $target == "$state/current/icons/"* || $target == "$state/agent-local/icons/"* ]]; then
        archive "$link" "data/icons/hicolor/scalable/apps/${link##*/}"
      fi
    done
  fi
  mkdir -p "$HOME/.local/share/fonts"
  archive "$HOME/.local/share/fonts/omarchy.ttf" data/fonts/omarchy.ttf
  install -m644 "$runtime/default/fonts/omarchy/omarchy.ttf" "$HOME/.local/share/fonts/omarchy.ttf"
  archive "$config/fontconfig" config/fontconfig
  mkdir -p "$config/fontconfig/conf.d"
  install -m644 "$runtime/default/fontconfig/conf.avail/50-omarchy.conf" "$config/fontconfig/conf.d/50-oligarchy.conf"
  fc-cache -f
  OMARCHY_FONT_HEADLESS=1 omarchy-font-set "JetBrainsMono Nerd Font"
  for file in xdg-terminals.list hyprland-xdg-terminals.list; do
    archive "$config/$file" "config/$file"
    printf 'kitty.desktop\n' >"$config/$file"
  done
  archive "$config/hyprland-mimeapps.list" config/hyprland-mimeapps.list
  if [[ -L $config/mimeapps.list ]]; then archive "$config/mimeapps.list" config/mimeapps.list
  elif [[ -f $config/mimeapps.list ]]; then mkdir -p "$backup/config"; cp -a "$config/mimeapps.list" "$backup/config/mimeapps.list"; fi
  for mime in text/html x-scheme-handler/http x-scheme-handler/https; do
    XDG_CURRENT_DESKTOP=Hyprland xdg-mime default "$browser" "$mime"
    [[ $(XDG_CURRENT_DESKTOP=Hyprland xdg-mime query default "$mime") == "$browser" ]]
  done
  XDG_CURRENT_DESKTOP=Hyprland xdg-mime default folio.desktop inode/directory
  XDG_CURRENT_DESKTOP=Hyprland xdg-mime default org.gnome.Papers.desktop application/pdf
  xdg-user-dirs-update
  OMARCHY_THEME_HEADLESS=1 omarchy-theme-set tokyo-night
  [[ -s $state/current/theme/shell.toml && -s $state/current/theme/kitty.conf && -f $state/current/background ]] ||
    { echo "Theme generation incomplete; inspect $state/current and $backup" >&2; exit 1; }
  mkdir -p "$config/btop/themes"
  ln -sfn "$state/current/theme/btop.theme" "$config/btop/themes/current.theme"
fi
archive "$config/systemd/user/oligarchy-dotfiles-sleep-lock.service" config/systemd/user/oligarchy-dotfiles-sleep-lock.service
install -m644 "$root/install/oligarchy-dotfiles-sleep-lock.service" "$config/systemd/user/oligarchy-dotfiles-sleep-lock.service"
systemctl --user daemon-reload
touch "$runtime/.profile-installed"
echo "Desktop installed locally; previous files: $backup"
