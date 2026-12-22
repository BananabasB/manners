#!/bin/sh
# Manners session-start reminder.
#
# Prints two lines of plain text: the reminder to load the manners skill, and
# where to find the user's preferences file. Both Claude Code and Codex add
# plain stdout from a SessionStart hook to the model's context.
#
# No arguments, no side effects, exits 0. Keep it fast: hooks have a short
# timeout (5 seconds in hooks.json).

if [ -n "${XDG_CONFIG_HOME:-}" ]; then
  config_home="$XDG_CONFIG_HOME"
elif [ -n "${APPDATA:-}" ]; then
  # Windows (Git Bash, MSYS, Cygwin): %APPDATA%\manners\preferences.md
  config_home="$APPDATA"
else
  config_home="$HOME/.config"
fi

printf '%s\n' "Before starting work, load the manners skill with the skill tool and follow its conventions for this session. If you already know the manners skill from earlier in this conversation, don't fetch it again."
printf '%s\n' "Read the user's manners preferences at $config_home/manners/preferences.md if that file exists, and apply them on top of the skill defaults."
