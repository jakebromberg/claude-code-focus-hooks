# Focus Hooks for Claude Code

A Claude Code plugin that helps you stay focused during coding sessions with gentle reminders to check your calendar, review your todo list, and take breaks.

## What it does

**Session start reminder** -- When you start a new Claude Code session, you'll get a nudge to check your calendar and todo list before diving into work.

**Periodic reminder** -- After a configurable interval (default: 25 minutes), Claude will remind you to:
- Check your calendar for upcoming meetings or deadlines
- Review your todo list to make sure you're working on the right thing
- Take a short break if you haven't had one

## Installation

```bash
curl -fsSL https://raw.githubusercontent.com/jakebromberg/claude-code-focus-hooks/main/scripts/install.sh | bash
```

Or clone and run locally:

```bash
git clone https://github.com/jakebromberg/claude-code-focus-hooks.git
cd claude-code-focus-hooks
./scripts/install.sh
```

Restart Claude Code after installing.

## Configuration

### Reminder interval

Set the `FOCUS_REMINDER_INTERVAL` environment variable to change the interval between periodic reminders (in minutes). The default is 25 minutes.

```bash
# In your shell profile (.zshrc, .bashrc, etc.)
export FOCUS_REMINDER_INTERVAL=30
```

## How it works

The plugin uses two Claude Code hook events:

- **SessionStart** -- The `session-start-reminder.sh` script runs when a session begins. Its stdout is injected into Claude's context as a system reminder, and it initializes a timer for the periodic reminder.
- **Stop** -- The `periodic-reminder.sh` script runs whenever Claude finishes a response. If enough time has passed since the last reminder, it exits with code 2 (which blocks the stop) and writes instructions to stderr that Claude uses to deliver the reminder. Otherwise it exits with code 0 and Claude stops normally.

Timer state is stored at `~/.claude/.focus-reminder-time`.

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/jakebromberg/claude-code-focus-hooks/main/scripts/uninstall.sh | bash
```

Or from a local clone:

```bash
./scripts/uninstall.sh
```

## License

MIT
