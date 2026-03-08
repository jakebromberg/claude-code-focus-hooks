#!/bin/bash
# Install the focus-hooks plugin for Claude Code.
#
# Usage:
#   Local:  ./scripts/install.sh
#   Remote: curl -fsSL https://raw.githubusercontent.com/jakebromberg/claude-code-focus-hooks/main/scripts/install.sh | bash

set -euo pipefail

REPO_URL="https://github.com/jakebromberg/claude-code-focus-hooks.git"
PLUGIN_NAME="focus-hooks"
PLUGIN_AUTHOR="jakebromberg"
PLUGIN_KEY="${PLUGIN_NAME}@${PLUGIN_AUTHOR}"
PLUGIN_VERSION="1.0.0"

CLAUDE_DIR="$HOME/.claude"
PLUGINS_DIR="$CLAUDE_DIR/plugins"
CACHE_DIR="$PLUGINS_DIR/cache/${PLUGIN_AUTHOR}/${PLUGIN_NAME}/${PLUGIN_VERSION}"
INSTALLED_PLUGINS="$PLUGINS_DIR/installed_plugins.json"
SETTINGS="$CLAUDE_DIR/settings.json"

log() { printf '%s\n' "$@"; }
err() { printf 'Error: %s\n' "$@" >&2; exit 1; }

# --- Preflight checks ---

command -v git >/dev/null 2>&1 || err "git is not installed."
command -v python3 >/dev/null 2>&1 || err "python3 is required for JSON manipulation."

[ -d "$CLAUDE_DIR" ] || err "$CLAUDE_DIR does not exist. Is Claude Code installed?"
[ -d "$PLUGINS_DIR" ] || mkdir -p "$PLUGINS_DIR"

# --- Clone or update ---

if [ -d "$CACHE_DIR/.git" ]; then
    log "Updating existing installation..."
    git -C "$CACHE_DIR" pull --ff-only origin main 2>/dev/null || {
        log "Pull failed; removing and re-cloning..."
        rm -rf "$CACHE_DIR"
        git clone --depth 1 "$REPO_URL" "$CACHE_DIR"
    }
else
    [ -d "$CACHE_DIR" ] && rm -rf "$CACHE_DIR"
    log "Cloning $REPO_URL..."
    git clone --depth 1 "$REPO_URL" "$CACHE_DIR"
fi

chmod +x "$CACHE_DIR"/scripts/*.sh

# --- Register in installed_plugins.json ---

NOW=$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")
SHA=$(git -C "$CACHE_DIR" rev-parse HEAD)

# Ensure the file exists with valid structure
if [ ! -f "$INSTALLED_PLUGINS" ]; then
    printf '{"version":2,"plugins":{}}\n' > "$INSTALLED_PLUGINS"
fi

python3 - "$INSTALLED_PLUGINS" "$PLUGIN_KEY" "$CACHE_DIR" "$PLUGIN_VERSION" "$NOW" "$SHA" <<'PYEOF'
import json, sys

path, key, install_path, version, now, sha = sys.argv[1:]

with open(path, "r") as f:
    data = json.load(f)

data.setdefault("version", 2)
data.setdefault("plugins", {})

entry = {
    "scope": "user",
    "installPath": install_path,
    "version": version,
    "installedAt": now,
    "lastUpdated": now,
    "gitCommitSha": sha,
}

# Replace any existing entries for this plugin
data["plugins"][key] = [entry]

with open(path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")

print(f"Registered {key} in {path}")
PYEOF

# --- Enable in settings.json ---

if [ -f "$SETTINGS" ]; then
    python3 - "$SETTINGS" "$PLUGIN_KEY" <<'PYEOF'
import json, sys

path, key = sys.argv[1:]

with open(path, "r") as f:
    data = json.load(f)

enabled = data.setdefault("enabledPlugins", {})
if enabled.get(key) is True:
    print(f"{key} already enabled in {path}")
else:
    enabled[key] = True
    with open(path, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    print(f"Enabled {key} in {path}")
PYEOF
else
    log "Warning: $SETTINGS not found. Plugin installed but not enabled."
    log "Enable it manually or restart Claude Code."
fi

log ""
log "Installed ${PLUGIN_KEY} (${SHA:0:7})"
log "Restart Claude Code to activate the hooks."
