-- Minimal Hyprland desktop for current Lua-based Hyprland.
local home = os.getenv("HOME")
local config = os.getenv("XDG_CONFIG_HOME") or home .. "/.config"
local bin = home .. "/.local/bin/"
local function run(command) return hl.dsp.exec_cmd(command) end
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.config({
  general = { gaps_in = 5, gaps_out = 8, border_size = 2, layout = "dwindle" },
  decoration = { rounding = 6 },
  input = { kb_layout = "us", follow_mouse = 1, touchpad = { natural_scroll = true } },
})
local theme = config .. "/hypr/theme.lua"
local file = io.open(theme, "r")
if file then file:close(); dofile(theme) end
hl.on("hyprland.start", function()
  hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
  hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
  hl.exec_cmd("quickshell -p " .. string.format("%q", config .. "/quickshell/oligarchy"))
  hl.exec_cmd("mako")
  hl.exec_cmd("nm-applet --indicator")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")
  hl.exec_cmd(string.format("%q", bin .. "oligarchy-wallpaper") .. " --restore")
end)
local function bind(key, cmd) hl.bind(key, run(cmd)) end
bind("SUPER + Return", "kitty")
bind("SUPER + E", "folio")
bind("SUPER + B", string.format("%q", bin .. "oligarchy-browser"))
bind("SUPER + SHIFT + B", "firefox")
bind("SUPER + SPACE", "rofi -show drun")
bind("SUPER + V", 'cliphist list | rofi -dmenu -i -p Clipboard | cliphist decode | wl-copy')
bind("SUPER + L", "hyprlock")
bind("SUPER + SHIFT + S", string.format("%q", bin .. "oligarchy-screenshot"))
bind("Print", string.format("%q", bin .. "oligarchy-screenshot") .. " --full")
bind("SUPER + Escape", string.format("%q", bin .. "oligarchy-power"))
bind("SUPER + SHIFT + T", string.format("%q", bin .. "oligarchy-theme") .. " --choose")
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen())
hl.bind("SUPER + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))
for _, dir in ipairs({"left", "right", "up", "down"}) do
  hl.bind("SUPER + " .. dir, hl.dsp.focus({ direction = dir }))
end
for n = 1, 10 do
  local key = tostring(n % 10)
  hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = n }))
  hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = n }))
end
local keys = {
  XF86AudioRaiseVolume = "volume up", XF86AudioLowerVolume = "volume down",
  XF86AudioMute = "volume mute", XF86AudioMicMute = "volume mic",
  XF86MonBrightnessUp = "brightness up", XF86MonBrightnessDown = "brightness down"
}
for key, action in pairs(keys) do
  hl.bind(key, run(string.format("%q", bin .. "oligarchy-osd") .. " " .. action), { locked = true, repeating = action:find("mute") == nil and action:find("mic") == nil })
end
