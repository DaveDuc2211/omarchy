# Standalone desktop development

This branch targets an existing x86-64 Arch Linux installation. Do not reintroduce Omarchy packages, commands, repositories, plugin-loader APIs or boot/install orchestration. Use stock Arch packages and upstream application interfaces. Preserve the MIT license and attribution.

Run `bash test/check.sh` before publishing. Any desktop-visible change requires visual verification in a disposable Arch/Hyprland session before merge; never take over a user's active session. Keep the installer non-root, ask before system changes, preserve existing drivers and boot settings, and back up changed user files.
