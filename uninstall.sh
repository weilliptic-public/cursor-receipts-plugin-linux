#!/bin/sh
# Removes the hooks install.sh added to ~/.cursor/hooks.json, keeping any
# other hooks in it (needs python3 when other hooks are present).

hooks="$HOME/.cursor/hooks.json"
[ -f "$hooks" ] || { echo "no $hooks"; exit 0; }
if ! command -v python3 >/dev/null 2>&1; then
    if grep -q '"command":' "$hooks" && ! grep '"command":' "$hooks" | grep -Evq '/cursor-(audit|pretooluse|session-start|session-end|stop|user-prompt-submit)-hook'; then
        rm -f "$hooks"
        echo "removed $hooks (it held only these hooks)"
        exit 0
    fi
    echo "$hooks has other hooks too and python3 is not installed: remove the entries naming cursor-…-hook by hand" >&2
    exit 1
fi
HOOKS="$hooks" python3 - <<'PY'
import json, os, re
ours_pattern = re.compile(r"/cursor-(audit|pretooluse|session-start|session-end|stop|user-prompt-submit)-hook\b")
path = os.environ["HOOKS"]
with open(path) as f:
    config = json.load(f)
hooks = config.get("hooks", {})
for event in list(hooks):
    others = [e for e in hooks[event] if not ours_pattern.search(e.get("command", ""))]
    if others:
        hooks[event] = others
    else:
        del hooks[event]
with open(path, "w") as f:
    json.dump(config, f, indent=2)
    f.write("\n")
PY
echo "removed the receipts hooks from $hooks"
