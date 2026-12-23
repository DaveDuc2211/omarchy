#!/bin/bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
[[ $EUID != 0 ]] || { echo "Run as your regular user, not root." >&2; exit 1; }
[[ $(uname -m) == x86_64 ]] || { echo "This profile targets x86_64 Arch Linux." >&2; exit 1; }
source /etc/os-release
[[ $ID == arch ]] || { echo "Existing Arch Linux required." >&2; exit 1; }
if pacman-conf --repo-list | grep -qi omarchy; then
  echo "Remove Omarchy package repositories manually before installing; this script never edits pacman.conf." >&2
  exit 1
fi
mapfile -t packages < "$root/install/packages"
mapfile -t aur < "$root/install/aur-packages"
echo "Install packages with a full Arch upgrade; existing configuration files are backed up."
echo "AUR builds run as your user. Review their PKGBUILDs before accepting."
read -rp "Continue? [y/N] " answer
[[ $answer == [yY] ]] || exit 1
sudo pacman -Syu --needed "${packages[@]}" base-devel cmake
if command -v paru >/dev/null; then helper=paru
elif command -v yay >/dev/null; then helper=yay
else
  echo "Install Brave Origin and LocalSend by reviewing their AUR PKGBUILDs."
  for pkg in "${aur[@]}"; do
    if ! pacman -Q "$pkg" >/dev/null 2>&1; then
      tmp=$(mktemp -d)
      git clone "https://aur.archlinux.org/$pkg.git" "$tmp/$pkg"
      (cd "$tmp/$pkg"; less PKGBUILD; read -rp "Build $pkg? [y/N] " a; [[ $a == [yY] ]] && makepkg -si)
      rm -rf -- "$tmp"
    fi
  done
  helper=
fi
if [[ -n $helper ]]; then "$helper" -S --needed "${aur[@]}"; fi
# Build the pinned, standalone Folio package in a temporary directory.
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cp "$root/packaging/folio/"* "$tmp/"
(cd "$tmp"; makepkg -si --needed)
# Do not overwrite or uninstall existing graphics drivers, kernel or bootloader.
"$root/install/configure-user.sh"
sudo systemctl enable bluetooth.service cups.service
# Existing systems may have other network managers or a display manager.
echo "Enable NetworkManager only if you are not already using another network manager: sudo systemctl enable --now NetworkManager"
echo "Review existing network/firewall/display-manager services before enabling new ones."
echo "To opt in to UFW and graphical login, run: $root/install/enable-system.sh"
echo "Log out, then select Hyprland from your display manager."
