-- Exercise binding registration without starting a compositor or executing commands.
local bindings = {}
local function dispatcher(name)
  return function(value) return { name = name, value = value } end
end
hl = {
  monitor = function() end, config = function() end, on = function() end,
  dsp = {
    exec_cmd = dispatcher("exec"), focus = dispatcher("focus"),
    window = { kill = dispatcher("kill"), close = dispatcher("close"),
      float = dispatcher("float"), fullscreen = dispatcher("fullscreen"),
      move = dispatcher("move"), drag = dispatcher("drag"), resize = dispatcher("resize") },
    workspace = { toggle_special = dispatcher("special") }
  },
  bind = function(key, action, options)
    local normalized = key:lower():gsub("%s+", ""):gsub("control%+", "ctrl+")
    assert(not bindings[normalized], "Duplicate binding: " .. key)
    assert(type(action) == "table" and action.name, "Invalid action: " .. key)
    bindings[normalized] = { action = action, options = options }
  end,
}
dofile("config/hypr/hyprland.lua")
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
local count = 0
for _ in pairs(bindings) do count = count + 1 end
print(count .. " unique Hyprland bindings registered with mocked dispatchers.")
