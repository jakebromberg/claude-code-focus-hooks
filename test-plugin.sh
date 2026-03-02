#!/bin/bash
# Test the plugin locally in non-interactive mode with hook debug output.
# Must be run from OUTSIDE a Claude Code session (not from within claude).

set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Testing plugin at: $PLUGIN_DIR"
echo "---"

# Unset CLAUDECODE so we can launch from within a terminal that might
# have it set (e.g. a Claude Code integrated terminal).
unset CLAUDECODE 2>/dev/null || true

exec claude \
  --plugin-dir "$PLUGIN_DIR" \
  -d hooks \
  -p "Say hello"
