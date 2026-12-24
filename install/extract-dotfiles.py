#!/usr/bin/env python3
"""Stage only the audited desktop assets; never read the invoking user's home."""
import argparse
import pathlib
import re
import shutil
import stat

ROOT = pathlib.Path(__file__).resolve().parents[1]
CONFIG = "/quickshell/oligarchy-settings"
RUNTIME = "/.config/quickshell/oligarchy"

def relocate(text, path):
    text = text.replace("/.config/omarchy/themes", "/.config/themes")
    text = text.replace("/.config/omarchy", "/.config" + CONFIG)
    text = re.sub(r'(\$\{XDG_CONFIG_HOME[^}\n]*\}|\$config_home)/omarchy/themes', r'\1/themes', text)
    text = re.sub(r'(\$\{XDG_CONFIG_HOME[^}\n]*\}|\$config_home)/omarchy\b', r'\1' + CONFIG, text)
    text = re.sub(r'((?:configHome|config_home)\s*(?:\+|\.\.)\s*")/omarchy/themes', r'\1/themes', text)
    text = re.sub(r'((?:configHome|config_home)\s*(?:\+|\.\.)\s*")/omarchy\b', r'\1' + CONFIG, text)
    if path.suffix == ".lua":
        text = text.replace('"/usr/share/omarchy"', '(os.getenv("HOME") .. "' + RUNTIME + '")')
    elif path.parts[0] == "bin":
        text = re.sub(r'/usr/share/omarchy(?![-\w])', '$HOME' + RUNTIME, text)
    if path == pathlib.Path("shell/shell.qml"):
        text = text.replace("//@ pragma OmarchyLoadPatch\n", "").replace("  AgentActionOverlay { }\n", "")
    if path == pathlib.Path("config/hypr/hyprland.lua"):
        text = text.replace("-- omarchy_default_gestures = false", "omarchy_default_gestures = false")
    return text

def stage(source, dest):
    if dest.exists() or dest.is_symlink():
        raise SystemExit("Destination must not exist: " + str(dest))
    paths = (source / "install/dotfiles.manifest").read_text().splitlines()
    # Preflight the entire manifest before writing anything.
    for name in paths:
        rel = pathlib.PurePosixPath(name)
        if rel.is_absolute() or ".." in rel.parts or not name:
            raise SystemExit("Invalid manifest entry: " + name)
        p = source / name
        if not p.is_file() or p.is_symlink() or not p.resolve().is_relative_to(source.resolve()):
            raise SystemExit("Missing or nonregular source: " + name)
    dest.mkdir(parents=True)
    for name in paths:
        rel = pathlib.Path(name)
        src, out = source / rel, dest / rel
        out.parent.mkdir(parents=True, exist_ok=True)
        executable = rel.parts[0] == "bin"
        try:
            content = src.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            shutil.copy2(src, out)
        else:
            out.write_text(relocate(content, rel), encoding="utf-8")
            shutil.copymode(src, out)
        if executable:
            out.chmod(out.stat().st_mode | stat.S_IXUSR)
    (dest / ".oligarchy-dotfiles").write_text("1\n")
    print(f"Staged {len(paths)} allowlisted files at {dest}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=pathlib.Path)
    args = parser.parse_args()
    stage(ROOT, args.destination)
