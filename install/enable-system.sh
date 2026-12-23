#!/bin/bash
set -euo pipefail
[[ $EUID != 0 ]] || exit 1
echo "This can affect SSH and graphical login. Run locally, not through SSH."
[[ -z ${SSH_CONNECTION:-} ]] || exit 1
read -rp "Enable UFW using its current rules? [y/N] " a
if [[ $a == [yY] ]]; then sudo ufw enable; sudo systemctl enable ufw.service; fi
if systemctl is-enabled display-manager.service >/dev/null 2>&1; then
  echo "An existing display manager is enabled. Keep it and select Hyprland there."
  exit 0
fi
read -rp "Set up ReGreet for graphical login on next boot? [y/N] " a
[[ $a == [yY] ]] || exit 0
sudo cp -a /etc/greetd/config.toml "/etc/greetd/config.toml.backup-$(date +%s)"
sudo install -m 0644 "$(dirname "$0")/greetd.toml" /etc/greetd/config.toml
sudo systemctl enable greetd.service
