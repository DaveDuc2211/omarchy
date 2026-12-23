# Oligarchy — standalone Arch desktop

A minimal x86-64 Hyprland desktop for **an existing Arch Linux installation**, derived from Omarchy under the MIT license. It does not install a distribution, modify the bootloader, change the kernel, or use Omarchy repositories, packages, migration scripts, or shell APIs.

## Install

Review the package lists, the installer, and the pinned Folio PKGBUILD before running anything. Start from a fully updated Arch installation with working graphics and networking. Run as your normal user with sudo access, preferably from a local TTY.

```bash
./install.sh
```

This performs a full Arch upgrade and installs the listed packages. Brave Origin and LocalSend are installed via the AUR; if no AUR helper exists, the installer offers to build each from its reviewed PKGBUILD. Folio is built from its independently published, pinned source using the included package recipe; its theme path is redirected to the Oligarchy profile and Dropbox, Tailscale and transcoding plugins are removed. No Omarchy installation is needed. The Git commit pins the source but does not replace reviewing the code. Review and update this pin deliberately.

The installer backs up replaced configuration files, sets Brave Origin as the default browser, Folio for directories, Papers for PDFs, and Kitty for XDG terminal launches. Firefox is also installed. Existing packages and dotfiles outside the managed profile are not automatically removed: uninstalling packages on an already configured system could break unrelated workflows.

Enable NetworkManager if it is your chosen network manager (`sudo systemctl enable --now NetworkManager`); do not run two competing network managers. Bluetooth and printing are enabled for next boot. **Graphical login and firewall** are available through the explicit local opt-in script:

```bash
./install/enable-system.sh
```

This preserves an enabled display manager rather than taking over its service. Otherwise it configures greetd/ReGreet on next boot. Review firewall rules before enabling UFW, especially SSH and LocalSend access. No boot splash or bootloader changes are made. Log out and choose Hyprland (current Lua-config version).

## Included

Brave Origin, Firefox, Kitty, Folio, Neovim, LibreOffice, Papers, LocalSend, GNOME Disk Utility, CUPS, Git, Btop, Fastfetch, Bat, Eza, Fd, Fzf, Ripgrep, Zoxide, SMB/NFS/MTP, basic screenshots and UFW. Qt, audio, portals, authentication, keyring and necessary build dependencies remain. The installer intentionally does not auto-install proprietary GPU drivers or remove existing driver/firmware packages; for Intel/AMD/NVIDIA and specialized laptops, follow Arch's hardware guidance. The existing OS owns its boot, hardware and disk setup.

## Desktop

The Quickshell process contains only a fixed status bar: app menu, workspace buttons, clock, system tray, audio state, network and Bluetooth access, battery and power. It has no plugin loader, AI, weather, dock or remote service. Standard independently maintained Hyprland/Arch tools handle lock and idle (hyprlock/hypridle), privileged dialogs (hyprpolkitagent), notifications and volume/brightness OSD (mako), application launcher, clipboard picker and power menus (rofi), audio controls (pavucontrol), Wi-Fi (NetworkManager/nmtui), and Bluetooth (Blueman). These retain the functions without duplicating implementations inside QML.

| Key | Action |
|---|---|
| Super + Enter | Kitty |
| Super + E | Folio |
| Super + B / Super + Shift + B | Default browser / Firefox |
| Super + Space | Application launcher |
| Super + V | Clipboard history |
| Super + L | Lock |
| Super + Shift + S / Print | Region / full screenshot |
| Super + Shift + T | Theme chooser |
| Super + Escape | Power menu |
| Super + 1–0 | Workspaces |
| Super + Shift + 1–0 | Move window |
| Super + arrows | Focus |
| Super + Q | Close window |

Run `~/.local/bin/oligarchy-theme tokyo-night` or select a palette with the keybinding. Palette generation coordinates Quickshell, Kitty, Hyprland borders and Folio. Existing upstream theme palettes are retained; videos, intros, sound and image-picker assets are not. Set a static image with `~/.local/bin/oligarchy-wallpaper /path/to/image`. The no-image fallback is a solid background. Locale/keyboard layout can be edited in Hyprland's user config (default US).

## Validation and limitations

Run `bash test/check.sh` for script syntax and actual palette generation tests. With a matching Quickshell installation, the test also invokes qmllint if installed. This draft must be tested on a disposable, real x86-64 Arch + Hyprland installation before merging: verify all package builds, the Folio chooser and theme watcher, Brave desktop ID, graphical login/logout, monitor scaling, battery/volume/network controls, lock/sleep/resume, screenshots and clipboard. No graphical or full installation test was possible in the editing environment.

The old ISO-specific scripts, app configs, migration pipeline, third-party shell plugin framework and manuals were removed from the branch. Full history and the original branch remain available. No existing system is automatically migrated.

## License

See [LICENSE](LICENSE). Upstream Omarchy code and theme palettes retain their original MIT attribution; Folio retains its own MIT license in its package.
