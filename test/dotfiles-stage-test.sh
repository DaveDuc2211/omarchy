#!/bin/bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
"$root/install.sh" --plan >/dev/null
"$root/install.sh" --stage "$tmp/runtime"
python3 - "$tmp/runtime" <<'PY'
import json
import pathlib
import subprocess
import sys
r = pathlib.Path(sys.argv[1])
assert (r / ".oligarchy-dotfiles").is_file()
assert (r / "themes/tokyo-night/colors.toml").is_file()
assert list((r / "themes/tokyo-night/backgrounds").glob("*.webp"))
assert not (r / "default/hypr/bindings.lua").exists()
assert not (r / "shell/plugins/dock").exists()
assert not (r / "shell/plugins/agents").exists()
m = json.loads((r / "default/omarchy/omarchy-menu.jsonc").read_text())
assert "system.about" not in m
assert m["apps"]["provider"] == "apps" and "action" not in m["apps"]
for entry in ("setup.network", "setup.audio", "setup.bluetooth", "setup.monitor",
              "install.package", "install.aur", "install.webapp",
              "remove.package", "remove.aur", "remove.webapp"):
    assert entry in m
assert "/.config/themes" in (r / "shell/plugins/image-picker/ImagePicker.qml").read_text()
assert "AgentActionOverlay" not in (r / "shell/shell.qml").read_text()
for p in (r / "bin").iterdir():
    if p.read_bytes().startswith((b"#!/bin/bash", b"#!/usr/bin/env bash")):
        subprocess.run(["bash", "-n", str(p)], check=True)
print("Local desktop staging checks passed")
PY
