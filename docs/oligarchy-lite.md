# Oligarchy Lite — existing Arch test installation

This profile uses the native Omarchy Quickshell source from this repository, with the original bar, menu, native panels, app grid, wallpaper renderer, theme picker, lock screen, notifications and OSD. It does not install Omarchy packages, add a pacman repository, run ISO provisioning, adjust bootloader/kernel/initramfs, format partitions, or replace GPU drivers. Internal `omarchy-*` names and `/usr/share/omarchy` are retained for source compatibility.

## Install on a disposable x86-64 Arch system

Log into a locally accessible non-root account with sudo and a working internet connection. If Hyprland is already installed, log out of it and do this in a TTY. Make a VM snapshot or other backup before installing. The stock Hyprland configuration directory is moved to the backup and replaced. Existing packages are not forcibly removed.

```bash
sudo pacman -Syu --needed git
git clone --branch oligarchy-lite --single-branch https://github.com/DaveDuc2211/omarchy.git
cd omarchy
./install.sh --plan
./install.sh
```

Review AUR PKGBUILDs before accepting installation. The local Folio package builds the pinned independent upstream source without cloud/transcode plugins. Brave Origin is required; Firefox is secondary. Kitty is the only terminal installed by this profile. Qtengine is attempted when available; the shell does not depend on it. The original fontconfig defaults and Kitty settings are installed with the native theme. If package resolution or compilation fails, stop and retain the output rather than skipping the failing package. The installer will not overwrite a non-Lite Omarchy installation.

Choose yes for UFW and graphical login when prompted on a fresh machine. If another display manager is already installed, it remains untouched. If NetworkManager is not active, arrange for it to be the only active network manager before enabling it:

```bash
sudo systemctl enable --now NetworkManager
```

Do not run that command blindly over an existing working network manager or remote SSH link. Reboot or log out and select **Oligarchy Lite** at the graphical login screen. To start from a TTY instead:

```bash
/usr/share/omarchy/bin/omarchy-lite-session
```

The installer intentionally does not remove previously installed applications or change boot splash configuration on an existing system; it simply does not install a boot splash or run boot changes. On a clean Arch install this means no Omarchy boot splash.

## Live acceptance checklist

- Run `hyprctl configerrors` and check for zero errors. Verify `hyprctl binds` includes the user shortcuts.
- In Kitty run `omarchy-shell shell ping`; the shell must respond. Check `journalctl --user -t omarchy-shell -b` if it does not.
- Open Super+Space, Apps, Appearance → Theme and Background, and select another theme. Confirm wallpaper, icons, terminal palette, borders and native bar change together.
- Setup → Network, Volume, Bluetooth, Monitors must open the original panel. Check Wi-Fi association, volume/mute, Bluetooth pairing, monitor mode/scale and persistence after logout.
- Super+Shift+Enter opens Brave Origin, Super+Shift+B its private window, Super+Ctrl+B Firefox, Super+Shift+F Folio, Super+Enter Kitty. Verify webapp shortcuts, workspace/window controls, clipboard, and screenshots. Optional Vesktop, Steam and fooyin shortcuts show a missing-app notification until you install those apps.
- Super+Alt+Space opens the searchable list launcher (also available from Apps in the main menu). Check that installed applications with valid original icons appear and generic/iconless entries do not; installing or removing apps refreshes the list. The dock grid is disabled.
- Super+Escape opens the native power menu without an About entry. Lock/unlock with your local account password. Test suspend/resume and confirm it locks; verify logout and login. Do not rely on the lock until verified.
- Verify firewall: `sudo ufw status`; network: `systemctl status NetworkManager`; verify browser default with `xdg-mime query default x-scheme-handler/https`.
- Check install/remove package, AUR and webapp actions. Do not remove essential desktop packages in the test.

Backups of replaced user files are printed by `install/apply-profile.sh` under `~/.local/state/oligarchy-lite/backups/`. For a fully reversible test, restore the VM snapshot. For a configuration-only restore, from a TTY move the newly installed config directories aside and move the corresponding directories from the backup to `~/.config` (and `state/current` back to `~/.local/state/omarchy/current`). Package and service changes need separate reversal. The fontconfig directory, font and old browser defaults are also backed up.

## Validation scope

The installer plan, Bash and Lua syntax, menu JSON and plugin allowlist were checked on Debian. Executing the actual binding/window-rule Lua against a recording API registered 83 unique bindings and nine rules; this does not prove that the real Hyprland dispatchers accept them. Real pacman/AUR builds, Hyprland Lua dispatch, Quickshell/Wayland rendering, PAM authentication and hardware controls require an Arch test session; they are not established by static checks.
