#!/bin/bash
# Periodic reminder to check calendar, todos, and take a break.
# Used as a Stop hook. Exit 2 blocks the stop and feeds stderr to Claude,
# which forces Claude to deliver the reminder before finishing.

TIMER_FILE="$HOME/.claude/.focus-reminder-time"
INTERVAL_MINUTES=${FOCUS_REMINDER_INTERVAL:-25}

# If no timer file exists (e.g. session started without the SessionStart hook),
# initialize it and let Claude stop normally.
if [ ! -f "$TIMER_FILE" ]; then
    date +%s > "$TIMER_FILE"
    exit 0
fi

last_reminder=$(cat "$TIMER_FILE")
now=$(date +%s)
elapsed_seconds=$(( now - last_reminder ))
elapsed_minutes=$(( elapsed_seconds / 60 ))

if [ "$elapsed_minutes" -ge "$INTERVAL_MINUTES" ]; then
    # Reset the timer
    date +%s > "$TIMER_FILE"
    # Exit 2 blocks the stop; stderr is fed back to Claude as context
    cat >&2 <<EOF
It's been about ${elapsed_minutes} minutes of active work. Please gently remind the user to:
1. Check their calendar -- any meetings or deadlines coming up?
2. Glance at their todo list -- are they working on the right thing?
3. Consider a short break if they haven't taken one.
Keep it brief and friendly. Don't apologize for interrupting.
EOF
    exit 2
fi

exit 0
