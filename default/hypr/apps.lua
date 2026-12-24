-- App-specific tweaks (listed directly so Hyprland reloads avoid shelling out).
local modules = { "browser", "captive-portal", "omarchy-shell", "pip", "system", "terminals" }

for _, name in ipairs(modules) do
  require("default.hypr.apps." .. name)
end
