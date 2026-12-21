#!/bin/sh
# Adds the Linux Cursor hooks in this folder to ~/.cursor/hooks.json, like
# install.sh does on macOS: other hooks in that file are kept, and an earlier
# install of these hooks, from this folder or another, is replaced. This
# folder and this machine's architecture (x86_64 or aarch64) are filled in.
# The old file is kept as hooks.json.receipts-backup; uninstall.sh removes
# these hooks again.
#
#   sh install.sh
#
# Merging an existing hooks.json needs python3; without it, install.sh only
# writes a new file when there is none.

set -e
dir=$(cd "$(dirname "$0")" && pwd)
arch=$(uname -m)
if [ ! -f "$dir/bin/$arch/cursor-audit-hook" ]; then
    echo "No bin/$arch/cursor-audit-hook next to this script: in the receipts repo, run tools/linux/build-plugins.sh first" >&2
    exit 1
fi
chmod +x "$dir/bin/$arch/"* 2>/dev/null || true

mkdir -p "$HOME/.cursor"
hooks="$HOME/.cursor/hooks.json"
ours=$(sed -e "s|__PLUGIN_DIR__|$dir|g" -e "s|__ARCH__|$arch|g" "$dir/hooks.json")

if [ ! -s "$hooks" ]; then
    printf '%s\n' "$ours" > "$hooks"
    echo "wrote $hooks"
elif ! command -v python3 >/dev/null 2>&1; then
    echo "$hooks already exists and python3 is not installed to merge into it: install python3, or add the entries from $dir/hooks.json by hand" >&2
    exit 1
else
    [ -f "$hooks.receipts-backup" ] || { cp "$hooks" "$hooks.receipts-backup"; echo "kept the old file as $hooks.receipts-backup"; }
    OURS="$ours" HOOKS="$hooks" python3 - <<'PY'
import json, os, re
ours_pattern = re.compile(r"/cursor-(audit|pretooluse|session-start|session-end|stop|user-prompt-submit)-hook\b")
path = os.environ["HOOKS"]
ours = json.loads(os.environ["OURS"])
try:
    with open(path) as f:
        config = json.load(f)
except json.JSONDecodeError:
    config = {}
config.setdefault("version", 1)
config.setdefault("hooks", {})
for event, entries in ours["hooks"].items():
    others = [e for e in config["hooks"].get(event, []) if not ours_pattern.search(e.get("command", ""))]
    config["hooks"][event] = others + entries
with open(path, "w") as f:
    json.dump(config, f, indent=2)
    f.write("\n")
PY
    echo "added the receipts hooks to $hooks"
fi
echo "Cursor reloads hooks.json on save; start a new Agent chat so sessionStart installs the git hooks."
