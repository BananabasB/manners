---
name: manners-setup
description: Install and set up the manners skill on this machine. Use when the user wants to install manners, onboard to it, wire the session-start hooks for Claude Code, Codex or OpenCode, install optional companion skills, or answer and change their manners preferences (simulators, permissions, background processes, companions, spelling). Also use when someone says "set up manners", "install manners", "configure manners" or "change my manners preferences".
metadata:
  version: 1.0.0
---

# Manners setup

This skill installs the `manners` repo on this machine, wires a session-start
reminder into each agent harness the user has, and interviews the user for their
manners preferences. It is interactive: ask the questions in Step 3 in one
batch, then do the work.

Repository: `https://github.com/BananabasB/manners.git`

It contains three skills and the hook files:

```text
skills/manners/               baseline conventions for every session
skills/manners-setup/         this skill
skills/icon-bundle-authoring/ Liquid Glass .icon bundles via icon.json + ictool
hooks/session-start.sh        SessionStart reminder (Claude Code, Codex)
hooks/hooks.json              Claude Code plugin hook manifest
hooks/opencode-manners.ts     OpenCode plugin that adds the same reminder
```

This file is self-contained up to the point where the repo is cloned. After
Step 2, read the reference files from the clone (not from the skill folder you
were loaded from, unless that folder is already inside a clone):

- `skills/manners-setup/references/preferences-options.md` — exact sentences
  for the preferences file.
- `skills/manners-setup/references/hooks.md` — per-harness hook wiring, merge
  rules, verification.

## Conventions for this task

- Follow the `manners` skill if it is already loaded; otherwise the short
  version: ask before destructive actions, don't overwrite files you didn't
  make, keep personal data out of anything you write, back up before editing
  config files, and verify before claiming done.
- Only touch this machine's config. Do not change the repo's git history,
  commit, or push anything.
- If the user asked only for defaults ("use the defaults", "just install it"),
  skip the interview in Step 3 and use the default answer everywhere.

Let `HOME` be the user's home directory, shell-expanded. The preferred install
location is `$HOME/.local/share/manners`.

## Step 1 — Inspect what is already there

Do this before asking anything, so the questions and the handoff are accurate.
Report only what you find; do not change anything yet.

1. Which harnesses exist: `command -v claude codex opencode` and whether
   `~/.claude`, `~/.codex`, `~/.config/opencode` exist.
2. Whether a manners checkout already exists at `~/.local/share/manners`, and
   whether the folder this skill was loaded from is already inside a git clone
   of the manners repo (for example `~/.local/share/manners/skills/manners-setup`
   or a clone the user made elsewhere). If so, use that clone as the checkout
   and skip the clone in Step 2.
3. Existing per-user skill installs: is `~/.claude/skills/manners` (or
   `manners-setup`, `icon-bundle-authoring`) a symlink or a real folder? Same
   for `~/.agents/skills/`. Note any real folders so you don't silently replace
   them.
4. Whether the Claude Code plugin is installed: `claude plugin list` (if the
   CLI exists) or `~/.claude/plugins/installed_plugins.json` mentioning
   `manners@manners`. If it is, Claude Code needs no per-user skill links or
   hook (see `references/hooks.md`).
5. Existing manners wiring: a SessionStart hook in `~/.claude/settings.json`
   or `~/.codex/hooks.json` whose command mentions `manners` or
   `load the manners skill`, and `~/.config/opencode/plugins/manners.ts`.
6. Whether `~/.config/manners/preferences.md` (or `%APPDATA%\manners\preferences.md`)
   already exists. If it does, read it and use its answers as the defaults in
   the interview.
7. Which companion skills are already installed (check `~/.agents/skills/`,
   `~/.claude/skills/`, `~/.agents/.skill-lock.json`): `impeccable`,
   `modern-web-guidance`, and skills from `emilkowalski/skills`.
8. Whether `git` and `npx` are available. `npx` needs Node.js; if Node is
   missing, companion installation in Step 6 will be skipped with a note.

Give the user a two- or three-line summary of what you found before asking
questions.

## Step 2 — Get the checkout and link the skills

1. If there is no existing checkout (Step 1.2), clone it:

   ```sh
   mkdir -p "$HOME/.local/share"
   git clone https://github.com/BananabasB/manners.git "$HOME/.local/share/manners"
   ```

   Use `git pull --ff-only` only when the checkout already exists and is clean
   and the user asked to update. Never discard local changes in it.

2. Set `CHECKOUT` to the absolute path of the checkout. Read
   `$CHECKOUT/skills/manners-setup/references/hooks.md` and
   `preferences-options.md` now, before Step 3.

3. Link the skills. For each of `manners`, `manners-setup`,
   `icon-bundle-authoring`:

   - **Claude Code** (`~/.claude/skills/<name>`): skip entirely if the plugin
     is installed. Otherwise `mkdir -p ~/.claude/skills`, then
     `ln -sfn "$CHECKOUT/skills/<name>" "$HOME/.claude/skills/<name>"`.
   - **Codex and OpenCode** (`~/.agents/skills/<name>`): `mkdir -p
     ~/.agents/skills`, then the same `ln -sfn` into `~/.agents/skills/<name>`.

   A symlink is skipped by `ln -sfn` only if it is a symlink; if the
   destination is a real directory or a regular file, don't overwrite it
   without asking. Move it to `<name>.bak-manners-<YYYY-MM-DD>` and mention that
   in the handoff, then create the link.

   On Windows (Git Bash or PowerShell), copy the folders instead of symlinking
   if symlinks are not permitted, and say you copied them: updates then need
   the setup re-run or a manual copy.

## Step 3 — Ask the preferences questions

Ask everything in **one batch** so the user can answer in a single reply. Give
the default first for each and tell them they can reply "defaults" to accept
all. Skip a question if the existing preferences file already answers it and
the user did not ask to change it (show the current answer instead). If the
user asked for defaults up front, skip this step entirely.

Use the wording in `references/preferences-options.md` for each choice.

1. **Simulators, emulators and devices.** Starting a simulator, emulator or
   device session (Xcode previews, Simulator, Android emulator, physical
   devices).
   - Ask every time *(default)*
   - Ask once per task, then go ahead for that task
   - Never start them
   - Always allowed for specific named targets (ask which ones)

2. **Destructive and outward-facing actions.** Deleting files, force-push,
   resetting history, publishing, deploying, sending messages, spending money.
   - Ask every time *(default)*
   - Relaxed for local, reversible work
   - Strict (ask before overwriting any existing file too)

3. **Global tools and system configuration.** Global packages, shell profiles,
   launch agents, OS settings.
   - Ask every time *(default)*
   - Allow global CLI installs (still ask before shell profiles, launch agents
     or OS settings)

4. **Dev servers and background processes.**
   - Say when starting, and stop when done *(default)*
   - Ask before starting
   - Leave running for the user

5. **UI companion skills.** These are optional separate projects, installed in
   Step 6: `impeccable` (design craft, from `pbakaus/impeccable`),
   `modern-web-guidance` (current web platform docs, from
   `GoogleChrome/modern-web-guidance`), and Emil Kowalski's web and motion
   skills (from `emilkowalski/skills`). Which do they want? Multi-select:
   all three *(default)*, some, or none. Note that any missing companion is
   simply skipped at run time.

6. **Spelling.** Language variety for prose, comments, docs and UI copy.
   - Match the user and the codebase, falling back to British English
     *(default)*
   - British English
   - American English

If the user answers only some questions, use the default (or current value)
for the rest and say so.

## Step 4 — Write the preferences file

Path: `${XDG_CONFIG_HOME:-~/.config}/manners/preferences.md` on macOS and
Linux, `%APPDATA%\manners\preferences.md` on Windows. Create the `manners`
folder if needed. If the file exists, back it up to
`preferences.md.bak-manners-<YYYY-MM-DD>` and merge: update the sections the
user answered, keep anything they wrote by hand.

Use the skeleton and the exact sentences from
`references/preferences-options.md`, with today's date. Don't paraphrase the
option text in a way that changes its meaning. Read the file back afterwards
and confirm every chosen answer is present.

## Step 5 — Wire the hooks

Follow `references/hooks.md` exactly. In short:

- **Claude Code:** skip if the plugin is installed. Otherwise merge the
  `SessionStart` command into `~/.claude/settings.json` (back up, keep all
  other hooks, update an existing manners entry rather than adding a second).
  The command is the absolute path `$CHECKOUT/hooks/session-start.sh`.
- **Codex:** merge the same command into `~/.codex/hooks.json` under
  `hooks.SessionStart` (back up, keep everything else, `commandWindows` on
  Windows). Tell the user to run `/hooks` in Codex and trust the entry.
- **OpenCode:** copy `$CHECKOUT/hooks/opencode-manners.ts` to
  `~/.config/opencode/plugins/manners.ts`.
- Validate every JSON file you touched with `python3 -m json.tool` (or `jq
  empty`). Restore the backup if it fails to parse.

Confirm the hooks are wired before Step 6. If the user only wanted the skills
installed and declined hooks, skip this step and note it.

## Step 6 — Install the chosen companions

Only for the companions chosen in Step 3, and only if they are not already
installed. These go in user-wide via the `skills` CLI:

```sh
npx skills add pbakaus/impeccable -g -y
npx skills add GoogleChrome/modern-web-guidance -g -y
npx skills add emilkowalski/skills -g -y
```

Add `-a claude-code -a codex -a opencode` to install into only those agents'
folders if the default prompt asks about agents; with `-y` the CLI picks the
detected agents. If `npx` or Node is unavailable, don't improvise a different
package manager: report that the companions were skipped and that the user can
install them later with the commands above.

Installing a companion is a global change; it is fine here only because the
user chose it in Step 3. If `npx skills` fails, report the error, don't treat
it as fatal, and carry on: manners runs without the companions.

## Step 7 — Verify and hand off

Verify, with real output:

1. `$CHECKOUT/hooks/session-start.sh` exits 0 and prints the reminder plus the
   preferences path.
2. Every JSON file you changed parses.
3. Each symlink you created exists, resolves, and its target has a `SKILL.md`.
4. The preferences file exists and contains the chosen answers.
5. For OpenCode, `~/.config/opencode/plugins/manners.ts` exists and matches the
   checkout's copy.

Don't restart the user's running agent sessions or claim a live session picked
up the hook. In the final message, tell the user:

- Which harnesses were configured and which were skipped (not installed, plugin
  already provides it, user declined).
- What to do next: restart or open a new session in each configured harness;
  in Codex run `/hooks` and trust the manners entry.
- Where things live: checkout at `$CHECKOUT`, preferences file path, and the
  config files changed (with backups).
- How to change answers: edit the preferences file directly or re-run
  `manners-setup` (ask the agent to "change my manners preferences").
- How to update: `git -C "$CHECKOUT" pull --ff-only` and re-run this skill if
  the hook wiring changed.
- Any step that failed or was skipped, plainly.
