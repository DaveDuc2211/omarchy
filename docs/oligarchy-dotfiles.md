# Personal desktop (local dotfiles)

Install on a disposable, existing **x86-64 Arch Linux** system with working graphics and Hyprland. No Omarchy package repository, ISO installer, bootloader change, or boot splash is used. Folio is an independent pinned package. Brave Origin is the default browser, Firefox is the secondary browser, Kitty is the only installed terminal.

```bash
git clone --branch oligarchy-dotfiles https://github.com/DaveDuc2211/omarchy.git
cd omarchy
./install.sh --plan
./install.sh
```

Run as the intended regular desktop user, at a local console. Review package and AUR prompts. Log out and select **Hyprland (Personal)** or run `/usr/local/bin/oligarchy-dotfiles-session` from a TTY. Enable NetworkManager if it is not already active, after disabling a competing network manager; don't do this over SSH. Existing display managers are left alone. Optional ReGreet and UFW setup is offered.

## Layout

- `~/.config/quickshell/oligarchy/`: native QML, shell assets, selected helper commands and shipped baseline files.
- `~/.config/quickshell/oligarchy-settings/`: editable shell.json, menu extensions and shell settings.
- `~/.config/themes/`: original stock theme colors and still wallpapers (Tokyo Night initially); existing user theme folders are never overwritten.
- `~/.config/hypr/`: modular Lua, including binds.lua, monitors.lua, input.lua, windows.lua, looknfeel.lua, autostart.lua. Standard upstream bindings and gestures are omitted.
- Kitty, btop, Qt and portal user configs; Folio manages its own data and config.
- The native generated color/background state still uses `~/.local/state/omarchy`; this internal namespace and IPC IDs are retained for source compatibility, not visible branding or a dependency.
- System-wide changes are limited to dependencies, a generic login entry/wrapper, lock PAM configuration and selected services. The user-owned runtime is not installed to /usr/share.

First application backs up replaced directories in `~/.local/state/oligarchy-lite/backups/`. Your previous themes and unrelated dotfiles are not removed. Reapplication backs up the old managed runtime and leaves user Hyprland, shell settings and themes untouched; do not edit the managed runtime unless you intend to maintain your own changes. If an install fails partway, inspect the backup before retrying. Do not run this alongside another active Omarchy session sharing its native generated state.

## Test staging without installing anything
```bash
./install.sh --stage ./desktop-stage
```
The destination must not exist. This reads only the checkout's explicit manifest, not your home. No personal dotfiles are committed. The source branch intentionally retains the fork's original files for provenance; the manifest is the deployment boundary.
