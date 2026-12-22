# Manners

Baseline working conventions for an AI coding agent, packaged as skills for
Claude Code, Codex and OpenCode. They apply in every session: ask before
booting a simulator, route UI work to the right design and platform guidance,
track progress, verify before claiming done, and keep secrets and personal data
out of everything.

Manners is opinionated and concrete. It is also yours to tune: a setup skill
interviews you once, writes your answers to a preferences file, and the skill
defers to it from then on.

## What's in the box

| Skill | What it does |
|---|---|
| `manners` | The conventions. Permission gates (simulators, destructive actions, global tools, background processes), a routing table for UI work, progress tracking, verification, communication. Includes references for Apple platforms, web platforms, new SwiftUI projects, and pairing design craft with motion skills. |
| `manners-setup` | Onboarding. Installs the skills, wires a session-start reminder into each harness you use, interviews you for preferences, and optionally installs the companion skills. |
| `icon-bundle-authoring` | Author Apple Liquid Glass app icons by writing the `.icon` bundle (`icon.json` plus SVG layers) and rendering previews with `ictool`. No GUI needed. |

Also in the repo:

- `hooks/session-start.sh` — prints the reminder and the preferences path at
  session start (Claude Code, Codex).
- `hooks/hooks.json` — Claude Code plugin hook manifest.
- `hooks/opencode-manners.ts` — OpenCode plugin that adds the same reminder to
  the system prompt.

## Quick start

Paste this into your agent:

```text
Read https://raw.githubusercontent.com/BananabasB/manners/main/skills/manners-setup/SKILL.md and follow it to install and set up the manners skill for me.
```

The agent clones the repo to `~/.local/share/manners`, links the skills into
each harness it finds, asks a short batch of questions, writes your
preferences, wires the hooks, and offers the companion skills. Nothing is
installed silently: you can answer "defaults" to take every default, or decline
any part.

## Install

### Claude Code plugin

```text
/plugin marketplace add BananabasB/manners
/plugin install manners@manners
```

The plugin supplies the three skills and the session-start hook in one step.
If the plugin is installed, `manners-setup` skips the per-user Claude Code
hook and symlinks so nothing runs twice.

### skills CLI

Works with any agent the [`skills`](https://github.com/vercel-labs/skills) CLI
supports (Claude Code, Codex, OpenCode and others):

```sh
npx skills add BananabasB/manners -g --skill manners --skill manners-setup --skill icon-bundle-authoring
```

This installs the skills only. The `skills` CLI does not carry the top-level
`hooks/` folder, so run `manners-setup` (or the quick-start prompt) if you want
the session-start reminder too.

### Manual

```sh
git clone https://github.com/BananabasB/manners.git ~/.local/share/manners
mkdir -p ~/.claude/skills ~/.agents/skills
for s in manners manners-setup icon-bundle-authoring; do
  ln -sfn ~/.local/share/manners/skills/$s ~/.claude/skills/$s
  ln -sfn ~/.local/share/manners/skills/$s ~/.agents/skills/$s
done
```

- **Claude Code** reads `~/.claude/skills/`.
- **Codex and OpenCode** read `~/.agents/skills/`. OpenCode also reads
  `~/.claude/skills/`.
- On Windows, copy the skill folders instead of symlinking.
- Then run `manners-setup` to write preferences and wire hooks.

## Preferences

`manners-setup` asks about the choices people usually want to make for
themselves and writes them to:

- macOS / Linux: `${XDG_CONFIG_HOME:-~/.config}/manners/preferences.md`
- Windows: `%APPDATA%\manners\preferences.md`

| Topic | Default | Other choices |
|---|---|---|
| Simulators, emulators and devices | Ask every time | Ask once per task, never start, pre-approved targets |
| Destructive and outward-facing actions | Ask every time | Relaxed for local reversible work, strict |
| Global tools and system configuration | Ask every time | Allow global CLI installs |
| Dev servers and background processes | Announce and stop when done | Ask first, leave running |
| UI companions | All three recommended | Some, or none |
| Spelling | Match the user and codebase, fall back to British English | British English, American English |

A `.manners.md` at a project's root overrides the user preferences for that
project. Preferences override the defaults in `manners`; they never override
the Apple HIG confirmation rule, which always needs an explicit yes in the
conversation.

Change answers any time by editing the file or asking your agent to "change my
manners preferences" (which re-runs `manners-setup`).

## Hooks

Skills load on demand, so manners adds a reminder at session start. The
reminder names the preferences file too.

| Harness | How the reminder is wired |
|---|---|
| Claude Code (plugin) | `hooks/hooks.json` runs `hooks/session-start.sh` on `SessionStart`. Nothing per-user. |
| Claude Code (no plugin) | A `SessionStart` command in `~/.claude/settings.json` runs `hooks/session-start.sh`. |
| Codex | A `SessionStart` command in `~/.codex/hooks.json` runs `hooks/session-start.sh`. Trust it once with `/hooks`. |
| OpenCode | `hooks/opencode-manners.ts` copied to `~/.config/opencode/plugins/manners.ts` adds the reminder to the system prompt. |

The setup skill merges into existing config, keeps your other hooks, and backs
up every file it changes (`<file>.bak-manners-<date>`). The exact snippets and
rules are in [`skills/manners-setup/references/hooks.md`](skills/manners-setup/references/hooks.md).

## Optional companion skills

Manners routes UI work to several well-known community skills. They are
separate projects, **not bundled here**. If one is not installed, manners
carries on without it and says which one is missing. `manners-setup` can
install the ones you pick.

| Companion | Repository | Used for |
|---|---|---|
| `impeccable` | [`pbakaus/impeccable`](https://github.com/pbakaus/impeccable) | Design direction, hierarchy, typography, colour, copy, accessibility, and the craft floor for all UI work. |
| `modern-web-guidance` | [`GoogleChrome/modern-web-guidance`](https://github.com/GoogleChrome/modern-web-guidance) | Current web platform best practices: dialogs, anchor positioning, container queries, view transitions, forms, accessibility, Core Web Vitals, and more. |
| Emil Kowalski's skills | [`emilkowalski/skills`](https://github.com/emilkowalski/skills) | Web motion, gestures, touch feel, stress-testing, Swift and Apple-style motion. Includes `animate`, `gestures`, `apple-design`, `write-swift`, `emil-design-eng` and others. |

Install them directly if you prefer:

```sh
npx skills add pbakaus/impeccable -g
npx skills add GoogleChrome/modern-web-guidance -g
npx skills add emilkowalski/skills -g
```

On Apple platforms, manners also points at the Apple Human Interface Guidelines
through [sosumi.ai](https://sosumi.ai) (a plain-Markdown mirror of
`developer.apple.com`). That is a website, not a skill to install.

## How a session uses it

1. The session-start hook (or OpenCode plugin) tells the agent to load the
   `manners` skill and read your preferences file.
2. The agent loads `manners` once per conversation.
3. If the task involves UI, the skill routes the agent to `impeccable`, plus at
   most one platform or topic reference: Apple HIG on Apple platforms, modern
   web guidance on the web, and a single narrower Emil Kowalski skill when the
   task clearly calls for it.
4. Permission gates from the skill and your preferences apply throughout.

## Updating

```sh
git -C ~/.local/share/manners pull --ff-only
```

Skills installed by symlink update with the checkout. If the hook wiring or
plugin manifest changed, re-run `manners-setup`. With the skills CLI, use
`npx skills update`.

## Icon bundle authoring

`icon-bundle-authoring` treats a `.icon` bundle as source code: write
`icon.json` and flat SVG layers, render every platform and rendition with
`ictool`, look at the PNGs, adjust one thing at a time. It ships a schema
reference (observed from real bundles, since Apple does not publish one) and
`render-previews.sh` to render previews or validate a bundle with `--check`.
Rendering needs macOS with Xcode installed, which provides Icon Composer and
`ictool`.

## Repository layout

```text
.claude-plugin/
  plugin.json               Claude Code plugin manifest
  marketplace.json          Claude Code marketplace listing
hooks/
  hooks.json                Claude Code plugin hook (SessionStart → session-start.sh)
  session-start.sh          reminder + preferences path
  opencode-manners.ts       OpenCode plugin
skills/
  manners/
    SKILL.md
    references/
      apple-platforms.md
      emil-skills.md
      new-swiftui-project.md
      web-platform.md
  manners-setup/
    SKILL.md
    references/
      hooks.md
      preferences-options.md
  icon-bundle-authoring/
    SKILL.md
    references/
      icon-json-schema.md
    scripts/
      render-previews.sh
```

## Contributing

Issues and pull requests are welcome. Keep changes small and concrete: these
skills are followed literally by agents, so vague advice does not survive.
If you change a hook or a manifest, run the checks in the PR description
(`claude plugin validate . --strict`, shell syntax check on the hook script,
JSON validation on manifests) and say what you ran.

## Credits

Manners builds on the work of the companion projects above, and on the public
Apple documentation for the Human Interface Guidelines and Icon Composer.

## Licence

[MIT](LICENSE)
