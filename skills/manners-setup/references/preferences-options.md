# Preferences file: skeleton and option text

`manners-setup` writes the user's choices to:

- macOS / Linux: `${XDG_CONFIG_HOME:-~/.config}/manners/preferences.md`
- Windows: `%APPDATA%\manners\preferences.md`

Create the folder if needed. If the file already exists, read it first, keep
any headings, answers or notes the user wrote by hand, and update only the
sections covered by the questions. Never drop a line the user added.

The file is plain Markdown. The skill and the session-start hooks only look for
the path; the agent reads the content. Use this skeleton and this exact wording
for the chosen option, so the meaning of each answer is unambiguous.

## Skeleton

```markdown
# Manners preferences

Written by `manners-setup` on YYYY-MM-DD. Edit by hand or re-run the
`manners-setup` skill. These override the defaults in the `manners` skill.
The Apple HIG confirmation rule is never overridden.

## Simulators, emulators and devices

<chosen sentence>

## Destructive and outward-facing actions

<chosen sentence>

## Global tools and system configuration

<chosen sentence>

## Dev servers and background processes

<chosen sentence>

## UI companions

<chosen sentences, one per companion, or the default line>

## Spelling

<chosen sentence>
```

Omit a section only if the user explicitly skipped that question; leaving the
default sentence in place is better than an empty section.

## Simulators, emulators and devices

| Answer | Sentence to write |
|---|---|
| Ask every time (default) | Never start a simulator, emulator or device session without explicit permission. Ask first every time, even if an earlier task was approved. Building or compiling without running is fine. |
| Ask once per task | Ask before the first simulator, emulator or device session in a task. Once the user approves, you may boot, launch, install onto and drive that simulator or device for the rest of the task without asking again. A new task needs a new approval. |
| Never start them | Do not start simulators, emulators or device sessions. Do not ask; if a task seems to need one, say so and stop there. |
| Pre-approved targets | Never start a simulator, emulator or device session without explicit permission, except these the user has pre-approved: <list the user gave>. Even for those, still report when you start one and shut it down when the task is done. |

## Destructive and outward-facing actions

| Answer | Sentence to write |
|---|---|
| Ask every time (default) | Ask before destructive or outward-facing actions: deleting files or data, force-pushing, resetting history, publishing, deploying, sending messages or email, posting to external services, or spending money. Approval for one action does not carry over to the next. |
| Relaxed for local, reversible work | Ask before outward-facing or hard-to-reverse actions (force-pushing, resetting history, publishing, deploying, sending messages or email, posting to external services, spending money, deleting data that is not recoverable). Routine local edits and deletions of files you created yourself in the working tree or scratch folders do not need asking. When in doubt, ask. |
| Strict | Ask before any destructive or outward-facing action, and also before deleting or overwriting any existing file, even one you created earlier in the task, unless the user asked for that exact change. Approval for one action does not carry over to the next. |

## Global tools and system configuration

| Answer | Sentence to write |
|---|---|
| Ask every time (default) | Do not install global tools or change system configuration (shell profiles, launch agents, global packages, OS settings) without asking. Project-local dependencies that the project already declares are part of the work. |
| Allow global CLI installs | Installing global CLI tools and packages the task needs (brew, npm -g, pipx, cargo install and similar) is fine without asking; mention what you installed in the final message. Still ask before changing shell profiles, launch agents or OS settings. |

## Dev servers and background processes

| Answer | Sentence to write |
|---|---|
| Announce and stop (default) | Say so when you start a dev server, watcher or other background process, and stop anything you started when the task is done. |
| Ask first | Ask before starting a dev server, watcher or other background process. Stop anything you started when the task is done. |
| Leave running | Starting a dev server, watcher or other long-running process does not need asking; say what you started and where it is listening in the final message. Leave it running for the user unless they ask you to stop it, and say that you left it running. |

## UI companions

These skills are separate projects and are not bundled with manners. The
setup skill installs the ones the user picks. Ways to phrase the answer:

- **All recommended:** `Use the recommended companions: impeccable, modern-web-guidance and Emil Kowalski's skills (github.com/emilkowalski/skills). If one is not installed, carry on without it and say so.`
- **Selected:** list each picked companion with its repository, for example `Use these companions when installed: impeccable (pbakaus/impeccable), modern-web-guidance (GoogleChrome/modern-web-guidance). Others in the skill are optional: if one is not installed, carry on without it and say so.`
- **None:** `No optional companion skills are installed. Follow the manners skill and its references without them, and do not install any on your own.`

## Spelling

| Answer | Sentence to write |
|---|---|
| Match the user and codebase (default) | Match the spelling variety the user writes in for prose, comments, docs and UI copy. Keep the spelling the codebase already uses for identifiers, APIs and existing strings. If neither the user nor the codebase makes it clear, use British English. |
| British English | Use British English in prose, comments, docs and UI copy ("colour", "organise", "behaviour", "licence" as a noun), unless the user asks otherwise in the moment. Keep existing identifiers, APIs and strings as they are. |
| American English | Use American English in prose, comments, docs and UI copy ("color", "organize", "behavior", "license" as a noun), unless the user asks otherwise in the moment. Keep existing identifiers, APIs and strings as they are. |

## Project overrides

A project can add a `.manners.md` at its root with any subset of these
sections. Its sentences override the user preferences and the skill defaults
for that project; the HIG confirmation rule still cannot be overridden. The
setup skill does not create `.manners.md` unless the user asks.
