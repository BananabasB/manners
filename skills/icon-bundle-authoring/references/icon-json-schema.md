# icon.json schema (observed)

Apple does not publish this format. Everything here was read from real `.icon` bundles made by Icon Composer 27.1 (build 129) and confirmed by rendering. Treat it as observed, not official. Add new keys with the app version they were seen in, using the process in `SKILL.md`.

## Bundle layout

```
Name.icon/
  icon.json
  Assets/
    layer-one.svg
    layer-two.svg
```

`image-name` in `icon.json` is the file name inside `Assets/`.

## Top level

| Key | Meaning |
|---|---|
| `fill` | Background fill for the whole icon. One of `solid`, `automatic-gradient`, `linear-gradient`. |
| `groups` | Array of groups, drawn in order. Each holds layers. |
| `supported-platforms` | `{ "squares": "shared", "circles": ["watchOS"] }` is the common value. |
| `features` | Array of feature names. Seen: `["refractivity"]`. Only present when that group effect is used. |

## Colour strings

`colourspace:components`, comma separated, four decimal places.

- `srgb:r,g,b,a`
- `display-p3:r,g,b,a`
- `gray:white,alpha`
- `extended-gray:white,alpha`

## Fill values

- `{ "solid": "srgb:0.1,0.2,0.3,1.00000" }`
- `{ "automatic-gradient": "srgb:..." }` (Icon Composer derives the gradient from one colour)
- `{ "linear-gradient": ["colour-top", "colour-bottom"] }`
- A layer `fill` may also carry `orientation`: `{ "start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": 1} }`.

## Group keys

| Key | Seen values |
|---|---|
| `layers` | Array of layers. |
| `shadow` | `{ "kind": "neutral" \| "layer-color", "opacity": 0.5 }` |
| `translucency` | `{ "enabled": true, "value": 0.2 }` |
| `specular` | `true` |
| `lighting` | `"individual"` |
| `blur-material` | number such as `0.06`, or `null` |
| `refractivity` | `{ "enabled": true, "strength": 0.6, "depth": 0.018 }` (needs `"features": ["refractivity"]` at the top level) |
| `opacity` | number from 0 to 1 |
| `hidden` | `false` |
| `position` | `{ "scale": 1, "translation-in-points": [0, 0] }` |
| `translucency-specializations` | Per-appearance overrides, see below. |

## Layer keys

| Key | Meaning |
|---|---|
| `name` | Display name. |
| `image-name` | File in `Assets/`. |
| `glass` | `true` or `false`. Whether the layer gets the glass treatment. |
| `fill` | Colour override for a flat symbol, for example `{ "solid": "srgb:..." }`. |
| `opacity` | 0 to 1. |
| `blend-mode` | Seen: `normal`, `darken`. |
| `position` | `{ "scale": number, "translation-in-points": [x, y] }`. Scale is a multiplier; seen from about 1 up to about 27 depending on the SVG's own size. |

## Specialisations (per-appearance overrides)

Any of `fill`, `opacity`, `position`, `image-name`, `hidden`, `translucency` can have a `-specializations` array. Each entry is `{ "appearance": "...", "value": ... }`. An entry with no `appearance` is the default value.

- Seen appearances: `dark`, `tinted`.
- `position-specializations` entries can also carry `idiom`.

Example, from a real bundle:

```json
"fill-specializations": [
  { "value": { "automatic-gradient": "srgb:0.10520,0.10520,0.10520,1.00000" } },
  { "appearance": "dark",   "value": { "automatic-gradient": "srgb:1.00000,1.00000,1.00000,1.00000" } },
  { "appearance": "tinted", "value": { "linear-gradient": ["display-p3:0.93646,0.93646,0.93646,1.00000", "gray:1.00000,1.00000"] } }
]
```

## Minimal working bundle

Verified on 2026-11-21 with `ictool` (iOS, Default and Dark):

```json
{
  "fill": { "linear-gradient": ["srgb:0.10000,0.15000,0.45000,1.00000", "srgb:0.02000,0.03000,0.15000,1.00000"] },
  "groups": [
    {
      "layers": [
        { "glass": true, "image-name": "mark.svg", "name": "mark",
          "position": { "scale": 1, "translation-in-points": [0, 0] } }
      ],
      "shadow": { "kind": "neutral", "opacity": 0.5 },
      "translucency": { "enabled": true, "value": 0.4 }
    }
  ],
  "supported-platforms": { "squares": "shared" }
}
```

## Not yet confirmed

- The full list of `appearance` values (Clear renditions may have their own).
- Valid ranges for `refractivity`, `blur-material` and `specular`.
- Whether `supported-platforms` accepts other values.

Use "Learning An Unknown Setting" in `SKILL.md` to fill these in rather than guessing.
