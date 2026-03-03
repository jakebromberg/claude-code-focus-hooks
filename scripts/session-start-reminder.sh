#!/bin/bash
# Remind the user to check their calendar and todos at the start of every session.
# Stdout from SessionStart hooks is injected into Claude's context.

TIMER_FILE="$HOME/.claude/.focus-reminder-time"

# Initialize the periodic reminder timer
date +%s > "$TIMER_FILE"

cat <<'EOF'
Before responding to the user's first message, gently remind them to:
1. Check their calendar -- any meetings or deadlines coming up?
2. Glance at their todo list -- are they working on the right thing?
Keep it brief and friendly. Then respond to whatever they asked.
EOF
