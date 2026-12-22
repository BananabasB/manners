# Wiring the session-start hooks

The skills only load when an agent decides to load them. The hooks make every
new session start by loading `manners` and reading the preferences file.

The repository has three hook pieces:

| File | For | How it is installed |
|---|---|---|
| `hooks/hooks.json` + `hooks/session-start.sh` | Claude Code plugin | Ships with the plugin. Nothing to wire per user. |
| `hooks/session-start.sh` | Claude Code (per-user settings) and Codex | Called from the harness's `SessionStart` hook. |
| `hooks/opencode-manners.ts` | OpenCode | Copied to `~/.config/opencode/plugins/manners.ts`. |

`session-start.sh` is POSIX `sh`, prints two lines to stdout, has no side
effects and exits 0. Claude Code and Codex both add plain SessionStart stdout
to the model's context.

## Ground rules

- **Merge, never replace.** These files hold the user's own hooks and settings.
  Read the file, change only what manners needs, and keep every other key and
  hook.
- **Back up before editing.** Copy each file you change to
  `<file>.bak-manners-<YYYY-MM-DD>` (next to the original) before writing.
  Don't overwrite an existing backup from the same day; add `-2`, `-3`, and so
  on.
- **Validate after writing.** Run `python3 -m json.tool <file> >/dev/null` (or
  `jq empty <file>`) on every JSON file you changed. If it does not parse,
  restore the backup and try again.
- **Don't duplicate.** Before adding a manners hook, look for an existing one
  (a SessionStart hook whose command mentions `manners`, or OpenCode plugin
  file that already defines id `manners`). Update it in place instead of adding
  a second one.
- **Ask only if a file is invalid or a genuine conflict exists** (for example
  an existing hook that does something different under the same name). Don't
  silently delete someone else's hook.
- Use the **absolute path** of the checkout (`~/.local/share/manners`, expanded
  to the real home directory; on Windows use forward slashes or the native
  path) inside hook commands. Harnesses do not expand `~`.

## Detect what is installed

Check each harness before wiring it:

- Claude Code: `command -v claude` succeeds or `~/.claude/` exists.
- Codex: `command -v codex` succeeds or `~/.codex/` exists.
- OpenCode: `command -v opencode` succeeds or `~/.config/opencode/` exists.

Wire only the harnesses that are present. Report which ones were configured
and which were skipped because they are not installed.

## Claude Code

### If the manners plugin is installed

The plugin already provides the three skills and the SessionStart hook, so do
**not** add per-user symlinks or a per-user hook for Claude Code. Check with:

```sh
claude plugin list 2>/dev/null
```

or look for `"manners@manners"` in `~/.claude/plugins/installed_plugins.json`.
If the plugin is there, skip this section and say so in the handoff.

### Otherwise: skills

Symlink each of the three skill folders into `~/.claude/skills/` (see Step 2 of
`SKILL.md`).

### Otherwise: hook in `~/.claude/settings.json`

Read `~/.claude/settings.json` (create it as `{}` if it does not exist, and
`~/.claude/` if needed). Merge this object into the `hooks.SessionStart` array.
If an existing entry already runs the manners reminder (an inline `echo`
mentioning `load the manners skill`, or a command pointing at
`manners/hooks/session-start.sh`), replace that command with the one below
instead of adding another entry.

Replace `<CHECKOUT>` with the absolute path of the clone:

```json
{
  "hooks": [
    {
      "type": "command",
      "command": "<CHECKOUT>/hooks/session-start.sh",
      "timeout": 5,
      "statusMessage": "Loading manners"
    }
  ]
}
```

The full merge looks like:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "<CHECKOUT>/hooks/session-start.sh",
            "timeout": 5,
            "statusMessage": "Loading manners"
          }
        ]
      }
    ]
  }
}
```

Leave every other top-level key and every other SessionStart entry alone.
Make sure `session-start.sh` is executable (`chmod +x`).

**Windows:** if Claude Code runs hook commands through `cmd` rather than a
POSIX shell, use `"command": "sh \"C:/Users/<you>/.local/share/manners/hooks/session-start.sh\""`
instead, or add `"commandWindows"` with that value.

## Codex

### Skills

Symlink each of the three skill folders into `~/.agents/skills/`, which Codex
discovers. (Codex also reads `~/.codex/skills/`; use `~/.agents/skills/` so the
same link serves OpenCode.)

### Hook in `~/.codex/hooks.json`

The file has the shape `{ "hooks": { "SessionStart": [ { "hooks": [ ... ] } ] } }`.
Read it if it exists (otherwise start from `{}`), keep every other event and
hook, and append this object to `hooks.SessionStart` (or replace the command of
an existing manners reminder entry):

```json
{
  "hooks": [
    {
      "type": "command",
      "command": "<CHECKOUT>/hooks/session-start.sh",
      "timeout": 5,
      "statusMessage": "Loading manners"
    }
  ]
}
```

On Windows also set `"commandWindows"` to a command that runs the script, for
example `"sh \"C:/Users/<you>/.local/share/manners/hooks/session-start.sh\""`.

Codex will not run a new non-managed hook until the user trusts it. Tell the
user in the handoff: run `/hooks` in Codex, review the `manners` SessionStart
entry, and trust it. If hooks are disabled (`[features] hooks = false` in
`~/.codex/config.toml`), say that hooks are off and let the user decide whether
to enable them.

## OpenCode

OpenCode has no SessionStart hook; a small local plugin adds the reminder to the
system prompt on each model request instead.

- Copy `<CHECKOUT>/hooks/opencode-manners.ts` to
  `~/.config/opencode/plugins/manners.ts` (on Windows:
  `%USERPROFILE%\.config\opencode\plugins\manners.ts`). Create the folder if
  needed.
- If a file is already there, compare it: if it already defines the manners
  plugin, leave it or refresh it from the checkout; if it is a different file
  with the same name, back it up first.
- OpenCode discovers `.ts` files in that folder automatically. No entry in
  `opencode.json` is needed for a local plugin file.
- Skills come from `~/.agents/skills/` (and `~/.claude/skills/`), so the
  symlinks above cover OpenCode. Restart OpenCode, or start a new session, to
  pick up the plugin.

## Verify

1. Run `<CHECKOUT>/hooks/session-start.sh` directly. It must exit 0 and print
   the reminder plus a preferences path.
2. Run `python3 -m json.tool` on every JSON file you changed.
3. List the symlinks you created and confirm each target exists and contains
   `SKILL.md`.
4. Confirm the preferences file exists and is readable.
5. In the handoff, remind the user to restart Claude Code, Codex or OpenCode
   (and to trust the hook in Codex with `/hooks`). Say plainly that a live
   session was not restarted to test the hook unless the user asks you to.
