#!/bin/bash
# Existing Arch installation only. Never run ISO provisioners, alter bootloader,
# partition a disk, replace drivers, or configure upstream Omarchy repositories.
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
mapfile -t packages <"$root/install/oligarchy-lite.packages"
mapfile -t aur <"$root/install/oligarchy-lite.aur"
if [[ ${1:-} == --plan ]]; then
  printf 'Arch packages:\n%s\n' "${packages[@]}"
  printf 'AUR packages:\n%s\n' "${aur[@]}" yay-bin
  printf 'Local package: pinned Folio\nRuntime: /usr/share/omarchy\nUser config: backed up\nNo disk/boot changes\n'
  exit 0
fi
(( $# == 0 )) || { echo "Usage: ./install.sh [--plan]" >&2; exit 2; }
(( EUID != 0 )) || { echo "Run as your regular user." >&2; exit 1; }
source /etc/os-release
[[ $ID == arch && $(uname -m) == x86_64 ]] || { echo "Existing x86-64 Arch required." >&2; exit 1; }
[[ -z ${SSH_CONNECTION:-} ]] || { echo "Run locally, not over SSH." >&2; exit 1; }
if pacman-conf --repo-list | grep -qi omarchy; then
  echo "An upstream Omarchy repository is configured; use a clean Arch test machine." >&2; exit 1
fi
if [[ -e /usr/share/omarchy && ! -f /usr/share/omarchy/.oligarchy-lite ]]; then
  echo "Refusing to overwrite an existing Omarchy installation." >&2; exit 1
fi
[[ -z $(git -C "$root" status --porcelain --untracked-files=no) ]] || { echo "Commit or stash tracked changes first." >&2; exit 1; }
echo "This installs packages, backs up your desktop config, and creates a new login session."
read -r -p "Continue on a disposable Arch machine? [y/N] " answer
[[ $answer == [yY] ]] || exit 1
sudo -v
sudo pacman -Syu --needed "${packages[@]}"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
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
# Install only the fork's runtime, not the upstream ISO or system settings.
mkdir "$tmp/runtime"
git -C "$root" archive HEAD bin config default shell themes icons applications icon.png logo.svg version | tar -xf - -C "$tmp/runtime"
# Strip unused application configs and theme templates from the deployed runtime.
for dir in alacritty chromium cliamp fcitx5 foot ghostty git herdr lazygit obsidian opencode tmux; do
  rm -rf "$tmp/runtime/config/$dir"
done
for name in alacritty.toml claude.json fcitx5-theme.conf foot.ini ghostty.conf helix.toml herdr-app.json hermes.yaml obsidian.css pi.json t3code.css t3code.json vscode-theme.json; do
  rm -f "$tmp/runtime/default/themed/$name.tpl"
done
touch "$tmp/runtime/.oligarchy-lite"
# Retire old fork runtime before replacement; preserve rollback copy.
if [[ -e /usr/share/omarchy ]]; then sudo mv /usr/share/omarchy "/usr/share/omarchy.lite-backup-$(date +%s)"; fi
sudo install -d -m 755 /usr/share/omarchy
sudo cp -a --no-preserve=ownership "$tmp/runtime/." /usr/share/omarchy/
sudo install -Dm644 "$root/install/oligarchy-lite-sleep-lock.service" /etc/systemd/user/oligarchy-lite-sleep-lock.service
systemctl --user daemon-reload
sudo install -Dm644 "$root/install/oligarchy-lite.desktop" /usr/share/wayland-sessions/oligarchy-lite.desktop
if [[ ! -e /etc/pam.d/omarchy-lock-password ]]; then
  sudo install -Dm644 "$root/install/oligarchy-lite-lock.pam" /etc/pam.d/omarchy-lock-password
fi
"$root/install/apply-profile.sh"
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
echo "Installation finished. Log out and choose Oligarchy Lite, or start it from a TTY:"
echo "  /usr/share/omarchy/bin/omarchy-lite-session"
