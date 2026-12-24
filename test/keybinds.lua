-- Exercise binding registration without starting a compositor or executing commands.
local dir = assert(os.getenv("XDG_CONFIG_HOME")) .. "/hypr/"
package.path = dir .. "?.lua"
local bindings = {}
local starts, commands, animations, curves, monitors = {}, {}, {}, {}, {}
local function noOp() end
local rules = {}
local function dispatcher(name)
  return function(value) return { name = name, value = value } end
end
hl = {
  monitor = function(m) table.insert(monitors, m) end, config = noOp, env = noOp,
  curve = function(name, curve) curves[name] = curve end,
  animation = function(a) animations[a.leaf] = a end,
  on = function(event, callback)
    assert(not starts[event], "Duplicate startup event")
    starts[event] = callback
  end,
  exec_cmd = function(command)
    assert(not commands[command], "Duplicate startup command")
    commands[command] = true
  end,
  dsp = {
    exec_cmd = dispatcher("exec"), focus = dispatcher("focus"),
    window = { kill = dispatcher("kill"), close = dispatcher("close"),
      float = dispatcher("float"), fullscreen = dispatcher("fullscreen"),
      move = dispatcher("move"), drag = dispatcher("drag"), resize = dispatcher("resize") },
    workspace = { toggle_special = dispatcher("special") }
  },
  window_rule = function(rule)
    assert(type(rule.match) == "table" and next(rule.match), "Rule without matcher")
    rules[#rules + 1] = rule
  end,
  bind = function(key, action, options)
    local normalized = key:lower():gsub("%s+", ""):gsub("control%+", "ctrl+")
    assert(not bindings[normalized], "Duplicate binding: " .. key)
    assert(type(action) == "table" and action.name, "Invalid action: " .. key)
    bindings[normalized] = { action = action, options = options }
  end,
}
dofile(dir .. "hyprland.lua")
assert(#monitors == 1 and monitors[1].mode == "preferred")
assert(curves.easeOutQuint and animations.windowsIn.style == "popin 87%")
assert(#rules == 10 and rules[1].match.class == "(kitty|folio)" and rules[1].opacity)
table.remove(rules, 1)
starts["hyprland.start"]()
local shells = 0
for cmd in pairs(commands) do
  if cmd:find("oligarchy-shell", 1, true) then shells = shells + 1 end
end
assert(shells == 1)
for _, name in ipairs({"envs","monitors","input","looknfeel","theme","workspaces","windows","binds","autostart"}) do
  assert(package.loaded[name], "Module missing: " .. name)
end
local function check(key, name, value)
  local b = assert(bindings[key], "Missing binding: " .. key)
  assert(b.action.name == name, "Wrong dispatcher: " .. key)
  if value ~= nil then assert(b.action.value == value, "Wrong value: " .. key) end
  return b
end
check("super+return", "exec", "kitty")
check("super+shift+f", "exec", "folio")
check("super+ctrl+b", "exec", "firefox")
assert(check("super+shift+b", "exec").action.value:match(" %-%-incognito$"))
assert(check("super+p", "exec").action.value:match(" %-%-clipboard$"))
assert(check("super+alt+p", "exec").action.value:match(" %-%-clipboard%-full$"))
check("super+alt+w", "kill")
check("super+delete", "close")
check("super+t", "float")
check("super+f", "fullscreen")
check("super+s", "special", "magic")
assert(check("super+shift+s", "move").action.value.workspace == "special:magic")
for n = 1, 10 do
  assert(check("super+" .. n % 10, "focus").action.value.workspace == n)
  assert(check("super+shift+" .. n % 10, "move").action.value.workspace == n)
end
for _, dir in ipairs({"left", "right", "up", "down"}) do
  assert(check("super+" .. dir, "focus").action.value.direction == dir)
  assert(check("super+shift+" .. dir, "move").action.value.direction == dir)
end
assert(check("super+mouse:272", "drag").options.mouse)
assert(check("super+mouse:273", "resize").options.mouse)
assert(check("xf86audioraisevolume", "exec").options.repeating)
assert(not check("xf86audiomute", "exec").options.repeating)
for key, url in pairs({
  ["super+shift+y"] = "https://youtube.com",
  ["super+shift+alt+y"] = "https://music.youtube.com",
  ["super+shift+a"] = "https://chatgpt.com",
  ["super+shift+i"] = "https://instagram.com",
  ["super+shift+w"] = "https://web.whatsapp.com/",
}) do
  local command = check(key, "exec").action.value
  assert(command:find("oligarchy-browser", 1, true))
  assert(command:find("--app=" .. url, 1, true))
  assert(not command:find("uwsm", 1, true))
end
assert(#rules == 9, "Expected nine application window rules")
assert(rules[1].match.class == "steam" and rules[1].float)
assert(rules[2].match.title == "Steam" and rules[2].size[1] == 1010 and rules[2].size[2] == 600)
assert(rules[3].match.title == "LocalSend" and rules[3].center and rules[3].size[2] == 200)
assert(rules[4].match.title == "fooyin" and rules[4].workspace == "special:magic")
assert(rules[4].float and rules[4].size[1] == 800 and rules[4].size[2] == 475)
assert(rules[5].match.class == "hyprland-share-picker" and rules[5].center and rules[5].size[1] == 700)
assert(rules[6].match.class == "xdg-desktop-portal-gtk" and rules[6].center and rules[6].size[2] == 450)
assert(rules[7].opacity == "1.0 override 1.0 override 1.0 override")
assert(rules[8].match.workspace == "special:magic" and rules[8].float and rules[8].size[2] == 1412)
assert(rules[8].move[1] == "monitor_w - window_w")
assert(rules[9].match.class == "mpv" and rules[9].fullscreen)
print(#rules .. " application window rules registered with mocked Hyprland.")
local count = 0
for _ in pairs(bindings) do count = count + 1 end
assert(count == 82, "Missing or unexpected bindings")
print(count .. " unique Hyprland bindings registered with mocked dispatchers.")
