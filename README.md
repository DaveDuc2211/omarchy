# Oligarchy — standalone Arch desktop

A minimal x86-64 Hyprland desktop for **an existing Arch Linux installation**, derived from Omarchy under the MIT license. It does not install a distribution, modify the bootloader, change the kernel, or use Omarchy repositories, packages, migration scripts, or shell APIs.

![Tokyo Night bar and volume indicator over Liftoff](docs/tokyo-night.jpg)

*Offscreen Qt preview with sample workspace, clock and audio values.*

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

## Update a previous installation

If this branch is already installed, log out of Hyprland and use a local TTY in your checkout as your regular user.

```bash
git switch standalone-minimal-desktop
git pull --ff-only
./install/apply-profile.sh
```

This updates user files only. It does not upgrade the system, rebuild packages or change your MIME defaults. It replaces the profile's managed settings, including local edits to modules such as `monitors.lua` and `input.lua`. The script prints the backup directory under `~/.local/state/oligarchy/backups/`. It moves older `hyprland.conf`, `bindings.lua`, `monitor.lua` and `windowrules.lua` files there and leaves unrecognized user snippets alone. If you have a separate Quickshell service, disable that service yourself if you want just one bar. The profile only guards against duplicate launches of its own shell.

Start a new Hyprland session after applying. Run `hyprctl configerrors` and check for errors. To restore an older configuration, log out and restore the backed-up files to their matching paths, removing the new entry point if the backup used only `hyprland.conf`.

## Hyprland modules

`~/.config/hypr/hyprland.lua` explicitly loads the following files. There is no stock config include or wildcard import.

| File | Settings |
|---|---|
| `envs.lua` | Session, cursor and terminal environment |
| `monitors.lua` | Monitor mode, scale and placement |
| `input.lua` | Keyboard, mouse and touchpad |
| `looknfeel.lua` | Window appearance, animation curves and terminal/file manager opacity |
| `theme.lua` | Generated active and inactive border colors |
| `workspaces.lua` | Tiling and special workspace behavior |
| `windows.lua` | Nine custom application rules |
| `binds.lua` | All 82 keybindings, including workspaces and web apps |
| `autostart.lua` | Session startup services |

## Included

Brave Origin, Firefox, Kitty, Folio, Neovim, LibreOffice, Papers, LocalSend, GNOME Disk Utility, CUPS, Git, Btop, Fastfetch, Bat, Eza, Fd, Fzf, Ripgrep, Zoxide, SMB/NFS/MTP, basic screenshots and UFW. Qt, audio, portals, authentication, keyring and necessary build dependencies remain. The installer intentionally does not auto-install proprietary GPU drivers or remove existing driver/firmware packages; for Intel/AMD/NVIDIA and specialized laptops, follow Arch's hardware guidance. The existing OS owns its boot, hardware and disk setup.

## Desktop

The 26-pixel top bar uses the original menu glyph, a workspace indicator, a centered weekday and time, and compact tray and status icons. The first five workspaces are always shown. Workspaces 6–10 appear when in use. Right-click the menu mark for Kitty. Scroll the speaker to change volume or middle-click it to mute. Quickshell also displays the volume and brightness overlay. The bar uses a subtle fixed tint to keep text readable above the wallpaper.

The profile uses Rofi for application search, clipboard, theme and power menus, Mako for notifications, Hyprlock and Hypridle for screen locking, and hyprpolkitagent for privileged dialogs. These tools are styled to match the original desktop. There is no plugin loader, AI service, dock, weather service or boot splash.

| Key | Action |
|---|---|
| Super + Enter | Kitty |
| Super + Shift + F / Super + E | Folio |
| Super + Shift + Enter / Super + B | Default browser (Brave Origin) |
| Super + Shift + B | Brave Origin private window |
| Super + Ctrl + B | Firefox |
| Super + Shift + Y | YouTube app window |
| Super + Shift + Alt + Y | YouTube Music app window |
| Super + Shift + A | ChatGPT app window |
| Super + Shift + I | Instagram app window |
| Super + Shift + W | WhatsApp Web app window |
| Super + Shift + D / M / P | Vesktop / Fooyin / Steam (optional, if installed) |
| Super + Space / V / L | Launcher / clipboard history / lock |
| Super + P / Super + Alt + P | Region / full screenshot to clipboard only |
| Super + Print / Print | Region / full screenshot to file and clipboard |
| Super + Shift + T / Super + Escape | Theme chooser / power menu |
| Super + 1–0 / Super + Shift + 1–0 | Switch workspace / move window to workspace |
| Super + arrows / Super + Shift + arrows | Focus / move window |
| Super + S / Super + Shift + S | Toggle scratchpad / move window to scratchpad |
| Super + mouse wheel | Cycle existing workspaces |
| Super + left/right mouse drag | Move/resize window |
| Super + Delete / Super + Q | Close window |
| Super + Alt + W | Force kill window (unsaved work may be lost) |
| Super + T / Super + F | Toggle floating / fullscreen |
| Super + Page Up/Down | External monitor brightness +/−10 |
| Super + Alt + Page Up/Down | User-defined DDC/CI monitor color and brightness presets |
| Multimedia keys | Volume, mute, mic mute, laptop brightness, media playback |
| Ctrl + Alt + Left/Right/Space | Previous/next track, play/pause |
| Ctrl + Alt + Up/Down | Volume +/−5% |

External monitor controls use `ddcutil` and require supported DDC/CI hardware, access to the I²C devices, and monitor-specific VCP codes. The presets target the display selected by ddcutil by default and the low preset requests 0% brightness. Media shortcuts use `playerctl` and require an MPRIS-capable player. Vesktop, Fooyin and Steam are not installed by the minimal profile; their shortcuts notify when the app is missing.

The web shortcuts open Brave Origin in Chromium app mode (no additional web-app framework or UWSM required). Window rules float Steam (1010×600 main window), center LocalSend (400×200) and screen-sharing/GTK portal dialogs (700×450), put Fooyin in the scratchpad (800×475), set MPV fullscreen, and keep MPV, Fooyin and the selected Brave web apps opaque. YouTube and Instagram windows opened in the scratchpad are right-aligned (800×1412); the requested height may be too tall for smaller monitors or high scaling. Static rules apply at window creation, not when moving existing windows. Check actual app classes with `hyprctl clients` if a rule does not match; package variants and title changes can affect rule matching. MPV and other optional apps are not newly installed.

## Themes and backgrounds

Use Super + Shift + T or run `~/.local/bin/oligarchy-theme tokyo-night`. Theme switching coordinates Hyprland, Quickshell, Kitty, Folio, Rofi, the launcher icons, Mako, Hyprlock and the desktop wallpaper. The profile starts with Tokyo Night and Liftoff on a fresh install. A prior custom image is preserved on upgrade.

- `~/.local/bin/oligarchy-wallpaper --next` cycles through the local stills for the active theme.
- `~/.local/bin/oligarchy-wallpaper /path/to/image` remembers your chosen picture for that theme.
- `~/.local/bin/oligarchy-wallpaper --default` restores the theme's first still.

The local assets include the original shell mark, Papercraft templates for selected applications, and 101 wallpaper stills across 24 palettes. Most stills are from the fork's history at `c2ea2d87`. The three Anduril Bluechip stills come from [the original backgrounds collection](https://github.com/omacom/omarchy-themes-backgrounds). No external wallpaper package, media player, intro video or runtime download is required. The bundled font is loaded only by this shell.

## Validation and limitations

Run `bash test/check.sh` for script syntax, actual palette generation, mocked browser launches and (with Lua installed) binding and window rule registration tests. With a matching Quickshell installation, the test also invokes qmllint if installed. This draft must be tested on a disposable, real x86-64 Arch + Hyprland installation before merging: verify all package builds, the Folio chooser and theme watcher, Brave desktop ID, graphical login/logout, monitor scaling, battery/volume/network controls, lock/sleep/resume, screenshots and clipboard. An offscreen Qt preview only checks the visual components. It does not exercise live Quickshell services or a running Wayland compositor.

The old ISO-specific scripts, migration pipeline and third-party shell plugin framework remain excluded. The profile does not remove packages from an existing system.

## License

See [LICENSE](LICENSE). Upstream Omarchy code, themes and assets retain their original attribution. See [the font credits](shell/fonts/README.md) for individual marks. Folio retains its own MIT license in its package.
