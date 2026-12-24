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
  move = { "0", "0" },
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
  size = { 800, "1412" },
  float = true,
  move = { "monitor_w - window_w", "0" },
})
hl.window_rule({
  match = { class = "mpv" },
  fullscreen = true,
})
