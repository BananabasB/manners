# Web platform guidance (modern-web-guidance)

Read this before HTML, CSS or client-side JS work. The `modern-web-guidance` skill (from `GoogleChrome/modern-web-guidance`; install with `npx skills add GoogleChrome/modern-web-guidance -g`, or let `manners-setup` install it) looks up current web platform best practices, so agents don't fall back on obsolete patterns from training data.

- **Use it for:** dialogs and popovers, anchor positioning, container queries, view transitions, scroll-driven effects, forms and validation, accessibility, Core Web Vitals (LCP, INP, CLS), image loading, security (passkeys, CSP, sanitisation), web components, dates and timezones. Also when modernising legacy patterns.
- **Skip it for:** backend, infra, scripts, tooling config, tests, copy changes, and third-party library docs.
- **Division of labour:** impeccable decides what the UI should be (direction, hierarchy, type, colour, copy). `modern-web-guidance` decides which platform feature implements it and what the browser support fallback is. Load both for UI implementation. Where they disagree on a design question, impeccable wins. Where they disagree on a platform API question, `modern-web-guidance` wins.
- **Load only the guide the task needs.** Don't pull in the whole catalogue.
- **The project's browser targets win.** If the project's stated targets, `PRODUCT.md`, or `DESIGN.md` rule out a recommended feature, follow the project and mention the difference.
- **If it isn't installed, carry on without it** and say so. Don't install it unasked; install is a global change (see Permission gates in `SKILL.md`).
