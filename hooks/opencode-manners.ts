/**
 * Manners plugin for OpenCode.
 *
 * OpenCode equivalent of the Claude Code / Codex SessionStart hook: adds a
 * reminder to the system prompt on every model request so each session loads
 * the manners skill, without re-fetching it once it is already in context.
 *
 * Install: copy this file to ~/.config/opencode/plugins/manners.ts (or
 * %USERPROFILE%\.config\opencode\plugins\manners.ts on Windows) and restart
 * OpenCode. OpenCode discovers .ts files in that folder automatically.
 */

import { homedir } from "node:os"
import { join } from "node:path"
import { Plugin } from "@opencode/plugin"

const REMINDER =
  "Before starting work, load the manners skill with the skill tool and follow its conventions for this session. If you already know the manners skill from earlier in this conversation, don't fetch it again."

function preferencesPath(): string {
  // Same lookup as hooks/session-start.sh: XDG_CONFIG_HOME, then APPDATA on
  // Windows, then ~/.config. An empty XDG_CONFIG_HOME is treated as unset.
  const home = homedir()
  const configHome =
    process.env.XDG_CONFIG_HOME || process.env.APPDATA || join(home, ".config")
  return join(configHome, "manners", "preferences.md")
}

function reminderText(): string {
  return `${REMINDER} Read the user's manners preferences at ${preferencesPath()} if that file exists, and apply them on top of the skill defaults.`
}

const MannersPlugin = Plugin.define({
  id: "manners",
  async setup(ctx) {
    const text = reminderText()
    await ctx.session.hook("context", (event) => {
      const alreadyPresent = event.system.some(
        (part) => part.type === "text" && part.text.includes("load the manners skill"),
      )
      if (!alreadyPresent) event.system.push({ type: "text", text })
    })
  },
})

export default MannersPlugin
