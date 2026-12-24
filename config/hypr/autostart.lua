local home = os.getenv("HOME")
local bin = home .. "/.local/bin/"

hl.on("hyprland.start", function()
  hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
  hl.exec_cmd(string.format("%q", bin .. "oligarchy-shell"))
  hl.exec_cmd("mako")
  hl.exec_cmd("nm-applet --indicator")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")
  hl.exec_cmd(string.format("%q", bin .. "oligarchy-wallpaper") .. " --restore")
end)
