---
name: icon-bundle-authoring
description: Author Apple Liquid Glass app icons by writing the .icon bundle (icon.json plus SVG layers) directly, then render previews with ictool and look at them. No Computer Use or Icon Composer GUI needed. Use when a task mentions .icon files, Liquid Glass app icons, icon.json, ictool renders, or building or tweaking an Apple app icon from the command line.
metadata:
  version: 1.1.0
---

# Icon Bundle Authoring

## Purpose

A `.icon` document is a plain folder: an `icon.json` plus an `Assets/` directory of SVG or PNG layers. This skill treats it as source code. You write it, render it, look at the render, and adjust it. The Icon Composer GUI is optional polish, not part of the loop.

## When To Use

- The user wants an app icon for iOS, iPadOS, macOS or watchOS and is happy for the agent to write the files.
- The user asks for variants, tweaks, batch changes or a colour-palette swap on an existing `.icon`.
- The user dislikes or cannot use Computer Use, or no GUI is available (for example a headless machine or CI).
- Do not use it for generic logo design, or for Xcode build, signing or asset-catalogue work once the icon is handed off.

## What Is And Is Not Needed

- **Authoring needs no tool.** `icon.json` is JSON and the layers are SVG. Any editor works.
- **Seeing the result needs `ictool`.** The glass, specular, refraction, blur and appearance behaviour is computed by Apple's renderer. Reading the JSON tells you what you asked for, not what it looks like. `ictool` is the headless way to get that renderer's output. Treat it as a viewer, not a design surface.
- **`ictool` ships inside Icon Composer in Xcode**, so rendering needs macOS with Xcode installed. Without it you can still write the bundle, but you cannot see the result; say so instead of claiming the icon looks right.
- **The GUI is for the last mile.** Open the finished `.icon` in Icon Composer when the user wants to eyeball it, or to discover a setting this skill does not yet document (see "Learning an unknown setting").

## Version Notes

Observed on 2026-11-21 with the following toolchain. Re-check on a different setup, because Icon Composer changes between Xcode releases.

- Icon Composer: `/Applications/Xcode.app/Contents/Applications/Icon Composer.app`, `short-bundle-version` 27.1, `bundle-version` 129. Beta Xcodes put it under `/Applications/Xcode-beta.app/...`, and `scripts/render-previews.sh` looks there too.
- `Contents/Executables/` holds `ictool` and `icrtool`. Only `ictool` is documented here.
- `ictool` platforms: `iOS`, `macOS`, `watchOS`.
- `ictool` renditions: `Default`, `Dark`, `TintedLight`, `TintedDark`, `ClearLight`, `ClearDark`.
- Optional flags: `--tint-color`, `--tint-strength`, `--design-generation 26|27`.
- A hand-written minimal `.icon` (one gradient fill, one SVG layer, glass on) rendered correctly in Default and Dark.
- Re-checked on 2026-12-22 with Icon Composer 27.3 (build 151): `scripts/render-previews.sh --check` passed for all platforms and renditions with the same minimal bundle.

Older notes quote Icon Composer 1.6 and 2.0. Those numbers are stale: the 27.1 bundle reports the new versioning scheme. Keep claims scoped to the bundle you inspected, and re-read `ictool --help` and `--version` before relying on any flag.

## Apple Documentation Gate

The `.icon` JSON schema is not published by Apple. The schema notes in `references/icon-json-schema.md` were read off real bundles and confirmed by rendering. They are observed, not official. Before making claims about platform requirements, appearance modes or Xcode integration, check the official sources:

- [Creating your app icon using Icon Composer](https://developer.apple.com/documentation/Xcode/creating-your-app-icon-using-icon-composer)
- [Human Interface Guidelines: App icons](https://developer.apple.com/design/human-interface-guidelines/app-icons/)
- [Create icons with Icon Composer (WWDC25)](https://developer.apple.com/videos/play/wwdc2025/361/)

If the docs and the live tool disagree, stop and report the conflict.

## Brief Intake

Ask only what you cannot infer:

- app name and target platforms
- the symbol, object or metaphor, and whether any text is allowed (default: none)
- brand colours or an existing logo, with source file paths
- tone: utility, playful, premium, developer-tool, creative, and so on
- whether the icon should read well in Dark, Tinted and Clear renditions (default: yes)

There is no house style. Do not impose retro-future, neon or any other look unless the user or their brand asks for it.

## Workflow

1. **Inspect the tools.** Locate Icon Composer and `ictool`, run `ictool --version` and `--help`, and note the version.
2. **Plan layers before writing.** A small stack: background fill, one primary symbol, an optional secondary detail, an optional accent. Fewer layers read better at small sizes.
3. **Make the artwork.** Flat, opaque SVG with a transparent background. Let the renderer add depth. Use PNG with alpha only for rasters or gradients SVG cannot express. Do not bake in shadows, bevels or highlights.
4. **Write the bundle** in a new working folder: `Name.icon/icon.json` and `Name.icon/Assets/*.svg`. Every `image-name` must match a file in `Assets/`.
5. **Render.** Run `scripts/render-previews.sh Name.icon out/`. It writes every platform and rendition, plus small sizes.
6. **Look at the PNGs.** Open them and judge them. Check the silhouette at about 60 px and 40 px, the Dark and Tinted renditions, and contrast between the symbol and its background. Do not claim an icon is good from the JSON alone.
7. **Adjust one thing, re-render, compare.** Change one variable per loop: layer scale, translucency, fill, shadow.
8. **Validate** with `scripts/render-previews.sh --check Name.icon`. It confirms the JSON parses, every layer file exists, and every rendition renders without error.
9. **Hand off.** Give the user the `.icon` folder, the preview PNGs and a short decision note. Adding the `.icon` to an Xcode project (asset catalogue, build settings, choosing it in the Project Editor and building) is separate Xcode work; do it only if it is in scope, and follow the project's existing conventions.

## Safety Rules

- **Never edit a user's existing `.icon` in place.** Copy it to a new name first and work on the copy.
- Keep generated bundles and previews in a working folder the user agreed to. Do not scatter them across the project.
- Do not touch a project's asset catalogue or `.xcodeproj` unless the task includes wiring the icon into the project.
- Do not invent `icon.json` keys. Use only keys listed in the reference, or ones learned from the GUI as below.
- Rendering with `ictool` is a normal command. Do not boot simulators or devices to look at an icon. Previews come from `ictool`. (If the project's manners preferences ask before running tools, `ictool` is a local CLI render, not a simulator or device session.)

## Learning An Unknown Setting

When the user wants a setting the reference does not cover:

1. Copy a known-good bundle.
2. Ask the user to open the copy in Icon Composer, change that one setting, and save.
3. Diff the two `icon.json` files. The change is the key and value to use.
4. Add it to `references/icon-json-schema.md` with the app version it was seen in.

This keeps the skill honest about what is observed and works without Computer Use.

## When To Say The Layered Model Is Wrong

If the artwork is complex, illustrative or photographic, the layered Liquid Glass model may fight it. Say so plainly and suggest a flat image-based app icon instead.

## Handoffs

- **GUI polish or coaching:** the user opens the finished `.icon` in Icon Composer themselves and makes the final tweak there; then diff and fold any new setting back in as above.
- **Xcode integration** (asset catalogue, Project Editor selection, build and run): separate Xcode work, not covered here.
- **A new Apple project with no icon yet:** manners' `new-swiftui-project` reference covers the placeholder-icon step.
