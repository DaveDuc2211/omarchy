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
mkdir -p "$XDG_DATA_HOME/oligarchy"
cp -r themes "$XDG_DATA_HOME/oligarchy/"
# Test theme generation against every shipped real palette.
for theme in themes/*; do
  bin/oligarchy-theme "${theme##*/}"
  python -m json.tool "$XDG_CONFIG_HOME/quickshell/oligarchy/palette.json" >/dev/null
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

if command -v luac >/dev/null; then luac -p config/hypr/hyprland.lua; fi
if command -v lua >/dev/null; then lua test/keybinds.lua
elif command -v luatex >/dev/null; then luatex --luaonly test/keybinds.lua
else echo 'Lua interpreter unavailable; skipping mock keybinding test.'; fi
if command -v qmllint >/dev/null && command -v quickshell >/dev/null; then qmllint shell/shell.qml; fi
