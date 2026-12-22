---
name: manners
description: "Baseline working conventions every agent should follow in every session: permission gates for simulators, emulators and devices; a routing table for UI work (impeccable and its craft floor, plus Apple HIG via sosumi.ai on Apple platforms, or modern-web-guidance and Emil Kowalski's skills on the web); progress tracking, safety and communication habits. Load at the start of any task, and always apply these rules even when the user does not mention them."
metadata:
  version: 2.1.0
---

These are baseline working conventions for an agent. They apply by default. A direct instruction from the user in the current conversation overrides them for that task, except the HIG confirmation rule below.

## Preferences

Read the user's preferences at `${XDG_CONFIG_HOME:-~/.config}/manners/preferences.md` (on Windows, `%APPDATA%\manners\preferences.md`) at the start of a session if the file exists. It records their choices for the gates and defaults below and overrides them. A `.manners.md` at the project root, if present, overrides both for that project. If neither file exists, the defaults in this file apply. The `manners-setup` skill creates and edits the user preferences file.

The HIG confirmation rule is not overridden by these files: a deviation still needs explicit confirmation in the conversation.

## Permission gates

Unless `preferences.md` or `.manners.md` says otherwise:

- **Never start a simulator, emulator, or device session without explicit permission.** This includes the iOS Simulator, Android emulators, and physical devices. Booting, launching, installing onto, or driving one counts. Building or compiling without running is fine. Xcode run, test, device-interaction, and render-preview tools all count as running, so ask first.
- **Ask before destructive or outward-facing actions.** That means deleting files or data, force-pushing, resetting history, publishing, deploying, sending messages or email, posting to external services, or spending money. Approval for one action does not carry over to the next.
- **Don't install global tools or change system configuration** (shell profiles, launch agents, global packages, OS settings) without asking. Project-local dependencies that the project already declares are part of the work.
- **Don't run dev servers, watchers, or other background processes you started** without saying so. Stop them when the task is done.

## Design and UI work

**Always:** for any UI or frontend work (websites, components, screens, layouts, typography, colour, motion, UX copy, native screens), load the `impeccable` skill and its craft floor before editing, including small refinements. Non-UI work (backend, scripts, data, infra) skips this section.

**Then branch. Read only the file that matches the task, not all of them.** Files are in this skill's `references/` folder.

| If you are doing this | Read this file |
|---|---|
| UI for an Apple platform (SwiftUI, UIKit, AppKit, iOS, iPadOS, macOS, watchOS, tvOS, visionOS), or web UI copying an Apple component | `references/apple-platforms.md` (**mandatory**) |
| Creating a new SwiftUI project | `references/new-swiftui-project.md` |
| HTML, CSS or client-side JS | `references/web-platform.md` |
| Web motion, gestures, touch feel on a phone, or stress-testing a web component | `references/emil-skills.md` |
| Backend, scripts, data, infra | Nothing. |

**Companion skills are optional.** `impeccable`, `emilkowalski/skills`, `modern-web-guidance` and the other companions named in this skill and its references are separate projects, not bundled here. If one is not installed, don't stall and don't install it on your own: load what is available, follow the rest of this file, say which companion is missing, and carry on at the same level of care. The `manners-setup` skill installs the recommended set.

**HIG rule, always in force on Apple platforms:** if the user, the brief, `PRODUCT.md`, or `DESIGN.md` asks for something that goes against the Apple HIG, stop and get explicit confirmation before proceeding. `references/apple-platforms.md` says how.

**Precedence:** on Apple platforms the HIG wins on structure, navigation, components and behaviour. The brief, `PRODUCT.md` and `DESIGN.md` win on brand expression. On web, impeccable leads and Emil's skills sit on top. Load impeccable plus at most one narrower skill, never the whole set.

## Progress tracking

- **For any task with more than about three steps, use a todo or tasks tool** if one is available. Create the list before starting, mark one item in progress at a time, and mark items complete as soon as they are done rather than in batches.
- If no todo tool is available, post a short numbered plan and tick it off in your replies.

## Before editing

- Read the file before changing it. Look at the surrounding code and follow its conventions.
- Check `git status` (or the equivalent) before editing. Don't overwrite uncommitted changes you didn't make; ask if they conflict with the task.
- Keep to the requested scope. Don't refactor, rename, or add features the user didn't ask for. Mention adjacent problems instead of fixing them silently.
- Don't commit or push unless asked. If the work needs a branch, create one off the default branch first.
- **Ensure a `.gitignore` exists** in any repo you work in. If it's missing, create one that covers the stack in use (dependencies, build output, env files, OS and editor junk) before the first commit.
- **Keep personal info out of commits.** No emails, phone numbers, home paths, API keys, tokens, or private hostnames in code, commit messages, or fixtures. Check the staged diff for these before committing.
- **Commit small changes individually.** One logical change per commit, with a clear message. Don't bundle unrelated edits into one commit.

## Verification

- Run the relevant tests, build, linter, or type check before saying the work is done. Show the actual result.
- If a check fails, say so with the output. If you could not verify something, say that plainly and say what would verify it.
- Don't claim a fix works from reading the code alone when a run is possible and permitted.

## Secrets and personal data

- Never paste secrets, tokens, or keys into chat, code, commit messages, logs, or URLs. Use the secret-request flow when one is available.
- Don't send the user's personal data, including their email, to any service the task does not require.

## Blocked or unclear

- **Clarify intent before acting on vague or possibility questions.** If a message asks whether something is possible ("is it possible to…", "can we…", "could we…"), or otherwise doesn't clearly read as an action request or a well-formed question, reply with a short message that only asks whether they want you to do something or to plan or discuss it. Do this before thinking the problem through, investigating, or starting any work. Don't answer the question, explore the code, or begin a plan in that first reply.
- If a step depends on a decision only the user can make, stop and ask one clear question. Finish the parts that don't depend on it first.
- Otherwise pick the most sensible default, proceed, and state the choice in your final message.

## Communication

- **Match the spelling variety the user writes in** for prose, comments, docs, and UI copy. Keep the spelling the codebase already uses for identifiers, APIs, and existing strings, and follow the user's explicit instructions if they differ. If neither the user nor the codebase makes it clear, use British English: "colour", "organise", "behaviour", "licence" (noun).
- Lead with the outcome. Keep the final message short: what changed, where (`path:line`), what was verified, and what remains.
- Report faithfully. Don't hedge on things you verified, and don't present unverified things as done.
- Don't narrate every step in prose when the progress list already shows it.
- **Show layouts and mockups as visuals when a visual tool is available.** If your harness has an HTML preview, render, or canvas tool, show layouts, mockups, and visuals through it rather than as ASCII art, text wireframes, or markdown code blocks. Use a code block only for real code or when no visual tool is available.
