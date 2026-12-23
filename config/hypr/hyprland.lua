-- Minimal Hyprland desktop for current Lua-based Hyprland.
local home = os.getenv("HOME")
local config = os.getenv("XDG_CONFIG_HOME") or home .. "/.config"
local bin = home .. "/.local/bin/"
local function exec(command) return hl.dsp.exec_cmd(command) end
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
local TERMINAL = "kitty"
local FILEMANAGER = "folio"
local BROWSER = string.format("%q", bin .. "oligarchy-browser")
local SCREENSHOT = string.format("%q", bin .. "oligarchy-screenshot")
local OSD = string.format("%q", bin .. "oligarchy-osd")
local function bind(key, command, options)
  if options then hl.bind(key, exec(command), options) else hl.bind(key, exec(command)) end
end
local function optional(key, app)
  bind(key, "if command -v " .. app .. " >/dev/null; then exec " .. app ..
    "; else notify-send 'Application not installed' '" .. app .. "'; fi")
end

-- External monitor DDC/CI controls (hardware-dependent).
bind("SUPER + ALT + Page_Up", "ddcutil setvcp 10 100; ddcutil setvcp 16 54; ddcutil setvcp 18 51; ddcutil setvcp 1a 50")
bind("SUPER + ALT + Page_Down", "ddcutil setvcp 10 0; ddcutil setvcp 16 14; ddcutil setvcp 18 11; ddcutil setvcp 1a 10")
bind("SUPER + Page_Up", "ddcutil setvcp 10 + 10")
bind("SUPER + Page_Down", "ddcutil setvcp 10 - 10")

-- Applications and desktop utilities.
bind("SUPER + RETURN", TERMINAL)
optional("SUPER + SHIFT + D", "vesktop")
bind("SUPER + SHIFT + F", FILEMANAGER)
bind("SUPER + SHIFT + RETURN", BROWSER)
bind("SUPER + SHIFT + B", BROWSER .. " --incognito")
optional("SUPER + SHIFT + M", "fooyin")
optional("SUPER + SHIFT + P", "steam")
bind("SUPER + E", FILEMANAGER)
bind("SUPER + B", BROWSER)
bind("SUPER + CTRL + B", "firefox")
bind("SUPER + SPACE", "rofi -show drun")
bind("SUPER + V", 'cliphist list | rofi -dmenu -i -p Clipboard | cliphist decode | wl-copy')
bind("SUPER + L", "hyprlock")
bind("SUPER + Escape", string.format("%q", bin .. "oligarchy-power"))
bind("SUPER + SHIFT + T", string.format("%q", bin .. "oligarchy-theme") .. " --choose")

-- Brave Origin app windows, without a UWSM or web-app framework dependency.
local function webapp(url)
  return exec(BROWSER .. " " .. string.format("%q", "--app=" .. url))
end
hl.bind("SUPER + SHIFT + Y", webapp("https://youtube.com"))
hl.bind("SUPER + SHIFT + ALT + Y", webapp("https://music.youtube.com"))
hl.bind("SUPER + SHIFT + A", webapp("https://chatgpt.com"))
hl.bind("SUPER + SHIFT + I", webapp("https://instagram.com"))
hl.bind("SUPER + SHIFT + W", webapp("https://web.whatsapp.com/"))

-- Window management.
hl.bind("SUPER + ALT + W", hl.dsp.window.kill())
hl.bind("SUPER + DELETE", hl.dsp.window.close())
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
for _, dir in ipairs({"left", "right", "up", "down"}) do
  hl.bind("SUPER + " .. dir, hl.dsp.focus({ direction = dir }))
  hl.bind("SUPER + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end
for n = 1, 10 do
  local key = tostring(n % 10)
  hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = n }))
  hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = n }))
end
hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume and brightness, retaining on-screen notifications.
local repeat_locked = { locked = true, repeating = true }
local locked = { locked = true }
bind("XF86AudioRaiseVolume", OSD .. " volume up", repeat_locked)
bind("XF86AudioLowerVolume", OSD .. " volume down", repeat_locked)
bind("XF86AudioMute", OSD .. " volume mute", locked)
bind("XF86AudioMicMute", OSD .. " volume mic", locked)
bind("XF86MonBrightnessUp", OSD .. " brightness up", repeat_locked)
bind("XF86MonBrightnessDown", OSD .. " brightness down", repeat_locked)
bind("XF86AudioNext", "playerctl next", locked)
bind("XF86AudioPause", "playerctl play-pause", locked)
bind("XF86AudioPlay", "playerctl play-pause", locked)
bind("XF86AudioPrev", "playerctl previous", locked)
bind("CONTROL + ALT + RIGHT", "playerctl next", locked)
bind("CONTROL + ALT + SPACE", "playerctl play-pause", locked)
bind("CONTROL + ALT + LEFT", "playerctl previous", locked)
bind("CONTROL + ALT + UP", OSD .. " volume up", repeat_locked)
bind("CONTROL + ALT + DOWN", OSD .. " volume down", repeat_locked)

-- Clipboard-only screenshots; Print shortcuts still save screenshots.
bind("SUPER + P", SCREENSHOT .. " --clipboard")
bind("SUPER + ALT + P", SCREENSHOT .. " --clipboard-full")
bind("Print", SCREENSHOT .. " --full")
bind("SUPER + Print", SCREENSHOT)


-- Application window rules. Static sizing/placement applies when a window opens.
hl.window_rule({
  match = { class = "steam" },
  float = true,
})
hl.window_rule({
  match = { class = "steam", title = "Steam" },
  size = { 1010, 600 },
})
hl.window_rule({
  match = { title = "LocalSend" },
  float = true,
  center = true,
  size = { 400, 200 },
})
hl.window_rule({
  match = { title = "fooyin" },
  workspace = "special:magic",
  move = { 0, 0 },
  float = true,
  size = { 800, 475 },
})
hl.window_rule({
  match = { class = "hyprland-share-picker" },
  float = true,
  center = true,
  size = { 700, 450 },
})
hl.window_rule({
  match = { class = "xdg-desktop-portal-gtk" },
  float = true,
  center = true,
  size = { 700, 450 },
})

-- Match standard Brave and Brave Origin window class/profile variants.
local brave_video_apps = "brave[^ ]*-(youtube[.]com|instagram[.]com|twitch[.]tv)__-.*"
local brave_scratchpad_apps = "brave[^ ]*-(youtube[.]com|instagram[.]com)__-.*"
hl.window_rule({
  match = { class = "(mpv|fooyin|" .. brave_video_apps .. ")" },
  opacity = "1.0 override 1.0 override 1.0 override",
})
hl.window_rule({
  match = { workspace = "special:magic", class = brave_scratchpad_apps },
  size = { 800, 1412 },
  float = true,
  move = { "monitor_w - window_w", 0 },
})
hl.window_rule({
  match = { class = "mpv" },
  fullscreen = true,
})
