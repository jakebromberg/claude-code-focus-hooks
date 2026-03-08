#!/bin/bash
# Uninstall the focus-hooks plugin from Claude Code.
#
# Usage: ./scripts/uninstall.sh
#    or: curl -fsSL https://raw.githubusercontent.com/jakebromberg/claude-code-focus-hooks/main/scripts/uninstall.sh | bash

set -euo pipefail

PLUGIN_NAME="focus-hooks"
PLUGIN_AUTHOR="jakebromberg"
PLUGIN_KEY="${PLUGIN_NAME}@${PLUGIN_AUTHOR}"

CLAUDE_DIR="$HOME/.claude"
PLUGINS_DIR="$CLAUDE_DIR/plugins"
CACHE_DIR="$PLUGINS_DIR/cache/${PLUGIN_AUTHOR}/${PLUGIN_NAME}"
INSTALLED_PLUGINS="$PLUGINS_DIR/installed_plugins.json"
SETTINGS="$CLAUDE_DIR/settings.json"
TIMER_FILE="$CLAUDE_DIR/.focus-reminder-time"

log() { printf '%s\n' "$@"; }

# --- Remove from installed_plugins.json ---

if [ -f "$INSTALLED_PLUGINS" ]; then
    python3 - "$INSTALLED_PLUGINS" "$PLUGIN_KEY" <<'PYEOF'
import json, sys

path, key = sys.argv[1:]

with open(path, "r") as f:
    data = json.load(f)

if key in data.get("plugins", {}):
    del data["plugins"][key]
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    print(f"Removed {key} from {path}")
else:
    print(f"{key} not found in {path}")
PYEOF
fi

# --- Remove from enabledPlugins ---

if [ -f "$SETTINGS" ]; then
    python3 - "$SETTINGS" "$PLUGIN_KEY" <<'PYEOF'
import json, sys

path, key = sys.argv[1:]

with open(path, "r") as f:
    data = json.load(f)

if key in data.get("enabledPlugins", {}):
    del data["enabledPlugins"][key]
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    print(f"Disabled {key} in {path}")
PYEOF
fi

# --- Remove cached files ---

if [ -d "$CACHE_DIR" ]; then
    rm -rf "$CACHE_DIR"
    log "Removed $CACHE_DIR"
fi

# --- Remove timer state ---

if [ -f "$TIMER_FILE" ]; then
    rm "$TIMER_FILE"
    log "Removed timer state file"
fi

log ""
log "Uninstalled ${PLUGIN_KEY}."
log "Restart Claude Code to complete removal."
