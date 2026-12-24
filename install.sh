#!/bin/bash
# Existing Arch installation only. Never run ISO provisioners, alter bootloader,
# partition a disk, replace drivers, or configure upstream Omarchy repositories.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
mapfile -t packages <"$root/install/oligarchy-lite.packages"
mapfile -t aur <"$root/install/oligarchy-lite.aur"
if [[ ${1:-} == --plan ]]; then
  printf 'Arch packages:\n'; printf '  %s\n' "${packages[@]}"
  printf 'AUR packages:\n'; printf '  %s\n' "${aur[@]}" yay-bin
  printf 'Local package: pinned Folio\nRuntime: ~/.config/quickshell/oligarchy\nThemes: ~/.config/themes\nUser config: backed up\nNo disk/boot changes\n'
  exit 0
fi
if [[ ${1:-} == --stage && $# == 2 ]]; then
  exec python3 "$root/install/extract-dotfiles.py" "$2"
fi
(( $# == 0 )) || { echo "Usage: ./install.sh [--plan | --stage NEW-DIRECTORY]" >&2; exit 2; }
(( EUID != 0 )) || { echo "Run as your regular user." >&2; exit 1; }
source /etc/os-release
[[ $ID == arch && $(uname -m) == x86_64 ]] || { echo "Existing x86-64 Arch required." >&2; exit 1; }
[[ -z ${SSH_CONNECTION:-} ]] || { echo "Run locally, not over SSH." >&2; exit 1; }
if pacman-conf --repo-list | grep -qi omarchy; then
  echo "An upstream Omarchy repository is configured; use a clean Arch test machine." >&2; exit 1
fi
[[ -z $(git -C "$root" status --porcelain --untracked-files=no) ]] || { echo "Commit or stash tracked changes first." >&2; exit 1; }
echo "This installs packages, backs up your desktop config, and creates a new login session."
read -r -p "Continue on a disposable Arch machine? [y/N] " answer
[[ $answer == [yY] ]] || exit 1
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
sudo -v
sudo pacman -Syu --needed "${packages[@]}"
python3 "$root/install/extract-dotfiles.py" "$tmp/runtime"
if ! command -v yay >/dev/null; then
  git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay"
  (cd "$tmp/yay"; cat PKGBUILD; read -r -p "Build reviewed yay-bin? [y/N] " answer; [[ $answer == [yY] ]]; makepkg -si --needed)
fi
# Do not use --noconfirm: AUR build sources are reviewed by the user.
yay -S --needed "${aur[@]}"
# Qtengine is independent of Omarchy; only install if available in configured repositories/AUR.
if yay -Si qtengine >/dev/null 2>&1; then
  yay -S --needed qtengine
elif yay -Si qtengine-git >/dev/null 2>&1; then
  yay -S --needed qtengine-git
else
  echo "Qtengine not available: Qt apps will use their built-in fallback."
fi
cp -a "$root/packaging/folio" "$tmp/folio"
(cd "$tmp/folio"; cat PKGBUILD; read -r -p "Build pinned Folio? [y/N] " answer; [[ $answer == [yY] ]]; makepkg -si --needed)
command -v folio >/dev/null
# User-owned runtime. Neither /usr/share/omarchy nor any root-owned
# session service executes its files as root.
"$root/install/apply-profile.sh" "$tmp/runtime"
sudo install -Dm755 "$root/install/dotfiles-session" /usr/local/bin/oligarchy-dotfiles-session
sudo install -Dm644 "$root/install/oligarchy-dotfiles.desktop" /usr/share/wayland-sessions/oligarchy-dotfiles.desktop
if [[ ! -e /etc/pam.d/omarchy-lock-password ]]; then
  sudo install -Dm644 "$root/install/oligarchy-lite-lock.pam" /etc/pam.d/omarchy-lock-password
fi
sudo systemctl enable bluetooth.service cups.service
# Never replace an active network manager or display manager.
if ! systemctl is-active --quiet NetworkManager.service; then
  echo "For native Wi-Fi controls, enable NetworkManager after disabling any competing network manager."
fi
read -r -p "Enable UFW using its current rules (local console only)? [y/N] " answer
if [[ $answer == [yY] ]]; then sudo ufw enable; sudo systemctl enable ufw.service; fi
if ! systemctl is-enabled --quiet display-manager.service && ! systemctl is-enabled --quiet greetd.service; then
  read -r -p "Enable graphical login with ReGreet? [y/N] " answer
  if [[ $answer == [yY] ]]; then
    if [[ -f /etc/greetd/config.toml ]]; then sudo cp -a /etc/greetd/config.toml "/etc/greetd/config.toml.lite-backup-$(date +%s)"; fi
    sudo install -Dm644 "$root/install/oligarchy-lite-greetd.toml" /etc/greetd/config.toml
    sudo systemctl enable greetd.service
    sudo systemctl set-default graphical.target
  fi
fi
echo "Installation finished. Log out and choose Hyprland (Personal), or start it from a TTY:"
echo "  /usr/local/bin/oligarchy-dotfiles-session"
