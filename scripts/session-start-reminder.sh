#!/bin/bash
# Remind the user to check their calendar and todos at the start of every session.
# Stdout from SessionStart hooks is injected into Claude's context.

TIMER_FILE="$HOME/.claude/.focus-reminder-time"

# Initialize the periodic reminder timer
date +%s > "$TIMER_FILE"

cat <<'EOF'
Before diving in -- take a moment to check your calendar and todo list for today. What needs your attention? Is there anything time-sensitive coming up?
EOF
