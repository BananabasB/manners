# Apple platforms: the HIG is mandatory

Read this before any UI work targeting Apple platforms (SwiftUI, UIKit, AppKit; iOS, iPadOS, macOS, watchOS, tvOS, visionOS), and before web UI that deliberately copies an Apple component.

Skills named in code font in this file are companions listed in the project README. If one is not installed, carry on without it and say so (see "Companion skills are optional" in `SKILL.md`).

## Look up the HIG

- **Fetch the HIG page before building or reviewing any component or pattern** (sheets, tab bars, lists, buttons, alerts and so on). Never answer HIG questions from memory.
- **Use sosumi.ai:** swap `developer.apple.com` for `sosumi.ai` in the URL, e.g. `https://sosumi.ai/design/human-interface-guidelines/sheets`. API docs work the same way: `https://sosumi.ai/documentation/swiftui/...`.
- **Budget: at most two pages per task.** The component page, plus one foundations page if needed (typography, colour, layout, accessibility). Each page is around 16 KB. Never fetch the index or the whole guideline set. Reuse a page already fetched this session.
- **If sosumi.ai is unreachable,** fall back to your Apple documentation tool (for example Xcode's `DocumentationSearch`) or `developer.apple.com` directly, and say that you did.
- **Send only the HIG path to sosumi.ai.** No project names, file contents, or personal details.

## Confirm before deviating

If the user's instruction, the brief, `PRODUCT.md`, or `DESIGN.md` asks for something that goes against the HIG, **stop and ask before proceeding.** Examples: a custom replacement for a system component, a disabled back gesture, sub-44 pt targets, hard-coded type sizes, hover-dependent affordances.

1. Name the HIG page.
2. Say what the HIG recommends.
3. Say what the request does differently.
4. Ask for explicit confirmation.

This overrides the usual rule that direct instructions win. Once confirmed, proceed and don't re-ask for that same deviation. Brand expression in the layer the platform leaves open (tint, display type, content, motion character) is not a deviation.

## Who decides what

- **HIG:** structure, navigation, components, behaviour.
- **Brief, `PRODUCT.md`, `DESIGN.md`:** brand expression.
- **Impeccable:** taste, hierarchy, copy, craft floor. Its `ios.md` reference already defers to the HIG.
- **Emil's skills and `apple-design`:** motion feel, on top. They yield to the HIG on anything structural.
- **Don't load Emil's CSS and DOM skills** on native. His principles still carry over (don't animate high-frequency actions, give press feedback, keep motion interruptible), but his CSS techniques don't.

## Code and motion

- Use the `write-swift` skill (from `emilkowalski/skills`) for Swift code when it is installed.
- Use `apple-design` for spring and motion principles when motion is in scope.
- Don't load `apple-design` and `emil-design-eng` together.
