# New SwiftUI projects

Read this when creating a new SwiftUI project. It does not apply to existing projects: don't add or replace an icon unless asked.

- **Use the `icon-bundle-authoring` skill to make a simple logo**, so the app doesn't ship with the blank default icon. It is bundled with manners, in the `icon-bundle-authoring` skill folder.
- **Keep the logo simple:** a flat symbol on a plain fill, no text. Render previews with `ictool` as that skill describes. Don't boot a simulator or device to look at it (see Permission gates in `SKILL.md`).
- **If `ictool` isn't available** (no Xcode or Icon Composer on the machine), don't boot a simulator to compensate. Say so and leave the icon as a to-do rather than shipping one you couldn't render.
- **Tell the user you've made a simple logo, and that it isn't final.** Say it plainly in the final message, so they know it's a placeholder to refine or replace.
