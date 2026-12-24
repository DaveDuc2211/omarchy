#!/bin/bash
set -euo pipefail
root=$(cd -- "$(dirname "$0")/.." && pwd)
cd "$root"
for f in install.sh install/*.sh bin/* packaging/folio/PKGBUILD; do bash -n "$f"; done
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME=$tmp
export XDG_CONFIG_HOME=$tmp/config
export XDG_DATA_HOME=$tmp/data
unset HYPRLAND_INSTANCE_SIGNATURE
mkdir -p "$XDG_CONFIG_HOME/hypr" "$XDG_CONFIG_HOME/kitty" "$XDG_CONFIG_HOME/quickshell"
printf 'old config\n' > "$XDG_CONFIG_HOME/hypr/hyprland.conf"
printf 'error("stock config loaded")\n' > "$XDG_CONFIG_HOME/hypr/bindings.lua"
printf 'preserve\n' > "$XDG_CONFIG_HOME/hypr/personal.lua"
printf 'old kitty\n' > "$XDG_CONFIG_HOME/kitty/theme.conf"
printf 'unrelated\n' > "$XDG_CONFIG_HOME/quickshell/shell.qml"
bash install/apply-profile.sh
backup=("$HOME"/.local/state/oligarchy/backups/*)
grep -qx 'old config' "${backup[0]}/config/hypr/hyprland.conf"
grep -qx 'old kitty' "${backup[0]}/config/kitty/theme.conf"
[[ ! -e $XDG_CONFIG_HOME/hypr/hyprland.conf && ! -e $XDG_CONFIG_HOME/hypr/bindings.lua ]]
grep -qx 'preserve' "$XDG_CONFIG_HOME/hypr/personal.lua"
grep -qx 'unrelated' "$XDG_CONFIG_HOME/quickshell/shell.qml"
for module in config/hypr/*.lua; do [[ -s $XDG_CONFIG_HOME/hypr/${module##*/} ]]; done
current="$HOME/.local/state/oligarchy/current"
[[ $(readlink "$current/background") == */0-liftoff.webp ]]
bin/oligarchy-wallpaper --next
[[ $(readlink "$current/background") == */1-winding-road.webp ]]
bin/oligarchy-wallpaper --default
[[ $(readlink "$current/background") == */0-liftoff.webp ]]
echo 'Profile installation, backup and wallpaper switching passed.'
# Test theme generation against every shipped real palette.
for theme in themes/*; do
  bin/oligarchy-theme "${theme##*/}"
  grep -q '^color15 #' "$XDG_CONFIG_HOME/kitty/theme.conf"
  grep -q 'border-color=#' "$XDG_CONFIG_HOME/mako/config"
  grep -q 'size = 381, 67' "$XDG_CONFIG_HOME/hypr/hyprlock.conf"
  grep -q 'background-color: #' "$XDG_CONFIG_HOME/rofi/oligarchy.rasi"
  python - "$theme" <<'PYTHON'
import json, os, sys, tomllib
from pathlib import Path
from xml.etree import ElementTree
theme = Path(sys.argv[1])
config = Path(os.environ["XDG_CONFIG_HOME"])
colors = tomllib.loads((theme/'colors.toml').read_text())
bar = json.loads((config/'quickshell/oligarchy/palette.json').read_text())
assert all(colors[key] == bar[key] for key in ('background','foreground','accent'))
for path in ('kitty/theme.conf','mako/config','rofi/oligarchy.rasi','hypr/hyprlock.conf'):
    assert '{{' not in (config/path).read_text()
icons = Path(os.environ["XDG_DATA_HOME"])/'icons/Oligarchy/scalable/apps'
for template in Path('appearance/papercraft').glob('*.svg.tpl'):
    icon = icons/template.stem
    assert '{{' not in icon.read_text()
    ElementTree.parse(icon)
PYTHON
  cmp "$theme/colors.toml" "$HOME/.local/state/oligarchy/current/theme/colors.toml"
done
if bin/oligarchy-theme '../bad' 2>/dev/null; then exit 1; fi
if bin/oligarchy-theme nonexistent 2>/dev/null; then exit 1; fi
echo 'Shell syntax and all palette generation tests passed.'
# Run the real launcher against isolated stub commands, not installed browsers.
mock="$tmp/browser-mocks"
mkdir -p "$mock"
cat > "$mock/brave-origin" <<'STUB'
#!/bin/bash
[[ $# == 1 ]] || exit 2
printf '%s\n' "$1"
STUB
cat > "$mock/pacman" <<'STUB'
#!/bin/bash
exit 1
STUB
cat > "$mock/notify-send" <<'STUB'
#!/bin/bash
exit 0
STUB
cat > "$mock/firefox" <<'STUB'
#!/bin/bash
echo 'Unexpected Firefox launch' >&2
exit 99
STUB
chmod +x "$mock/"*
[[ $(PATH="$mock" bin/oligarchy-browser --incognito) == --incognito ]]
for url in https://youtube.com https://music.youtube.com https://chatgpt.com https://instagram.com https://web.whatsapp.com/; do
  [[ $(PATH="$mock" bin/oligarchy-browser "--app=$url") == "--app=$url" ]]
done
rm "$mock/brave-origin"
rc=0
PATH="$mock" bin/oligarchy-browser --app=https://youtube.com || rc=$?
[[ $rc == 1 ]]
rc=0
PATH="$mock" bin/oligarchy-browser --not-supported || rc=$?
[[ $rc == 2 ]]
echo 'Mocked Brave Origin app/private launch and missing-browser tests passed.'

# Reapply after a local edit and verify both the backup and the selected theme.
printf 'old input\n' > "$XDG_CONFIG_HOME/hypr/input.lua"
bin/oligarchy-theme tokyo-night
bin/oligarchy-wallpaper --next
bash install/apply-profile.sh
grep -qx 'old input' "$HOME"/.local/state/oligarchy/backups/*/config/hypr/input.lua
[[ $(readlink "$current/background") == */1-winding-road.webp ]]
cmp config/hypr/input.lua "$XDG_CONFIG_HOME/hypr/input.lua"
echo 'Repeat profile deployment passed.'
if command -v luac >/dev/null; then
  for module in config/hypr/*.lua; do luac -p "$module"; done
fi
if command -v lua >/dev/null; then lua test/keybinds.lua
elif command -v luatex >/dev/null; then luatex --luaonly test/keybinds.lua
else echo 'Lua interpreter unavailable; skipping mock keybinding test.'; fi
if command -v qmllint >/dev/null && command -v quickshell >/dev/null; then qmllint shell/shell.qml; fi
