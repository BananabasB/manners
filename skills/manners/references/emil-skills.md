# Pairing impeccable with Emil Kowalski's skills

Read this when a web UI task involves motion, gestures, touch feel, or stress-testing. These skills (`github.com/emilkowalski/skills`; install with `npx skills add emilkowalski/skills -g`, or let `manners-setup` install them) sit **on top of** impeccable and never replace it. Impeccable leads on direction, hierarchy, typography, colour, layout, copy, accessibility, and the craft floor. Load it first, then add **at most one** narrower Emil skill when the task clearly calls for it. Don't load the whole set.

If one of the two is not installed, use the one you have, say what is missing, and carry on. Don't install either unasked.

**These are web skills.** On native Apple platforms don't load the CSS and DOM ones (`animate`, `choreograph`, `animation-performance`, `gestures`, `mobile-native`, `break-ui`, `emil-design-eng`). Go to `references/apple-platforms.md` instead.

| Task | Use |
|---|---|
| Add motion or a transition to a web UI | `animate` |
| Several elements moving together (stagger, hero entrance, crossfade, view swap) | `choreograph` |
| Review motion code or a motion diff | `review-animations` |
| Audit a whole codebase's motion and plan fixes (read-only) | `improve-animations` |
| "What could be animated here?" (read-only) | `find-animation-opportunities` |
| App feels slow or over-animated | `remove-animations` (subtracts only) |
| Janky or frame-dropping animation | `animation-performance` |
| Drag, swipe, sheets, pull-to-refresh, hold-to-confirm | `gestures` |
| Web app on a phone: tap flashes, 100vh, input zoom, safe areas, PWA | `mobile-native` |
| Stress-test a component with worst-case data | `break-ui` |
| Press, hover, popover origin, tooltip timing, and no narrower skill fits | `emil-design-eng` |
| Spring and physical-motion principles, Apple-style feel on the web | `apple-design` |
| Expo or React Native motion | `animate-expo` |
| Sonner toasts | `ask-sonner` |
| Naming a motion effect the user can't name | `animation-vocabulary` |
| Several different versions of a UI piece to flip between | `prototype` |

## Where they overlap

- **Motion:** use Emil's `animate` (and its siblings). Use impeccable's `animate` only when the user types `/impeccable animate`.
- **Edge cases:** impeccable `harden` covers production readiness (errors, i18n, empty states). `break-ui` is the worst-case data stress test. Use `break-ui` when asked to stress-test or break something, and `harden` when asked to make it production-ready.
- **Whose style wins:** the user's brief, `PRODUCT.md`, and `DESIGN.md` outrank Emil's house style (his curves, durations, and what to leave unanimated). If they conflict, follow the project and mention the difference.
- **`DESIGN.md`:** impeccable owns it. Run `learn-taste` only when the user asks, and have it add to the existing structure rather than rewrite the file.
- **`pick-ui-library`:** use it only when choosing a library for a new task. Never use it to swap out the stack the project already uses.
- **`emil-design-eng`:** the fallback when no narrower Emil skill fits. Don't load it alongside a narrower one, or alongside `apple-design`.
- **Operate and Read surfaces:** keep motion minimal. Impeccable's mode guidance and Emil's "don't animate high-frequency actions" rule agree here, so don't add motion for its own sake.

## Permission gates still apply

`mobile-native` says to test on real hardware, but that does not authorise starting a simulator or device session. Ask first. Any dev server that `prototype` or `break-ui` needs counts as a background process, so say so and stop it afterwards.
