#!/usr/bin/env bash
# Render preview PNGs for a .icon bundle with ictool, or validate it.
#
#   render-previews.sh Name.icon out-dir      render every platform x rendition, plus small sizes
#   render-previews.sh --check Name.icon      validate JSON, layer files and renders (writes to a temp dir)
#
# Override the tool with ICTOOL=/path/to/ictool.

set -euo pipefail

find_ictool() {
  if [[ -n "${ICTOOL:-}" && -x "$ICTOOL" ]]; then echo "$ICTOOL"; return; fi
  local p
  for p in \
    "/Applications/Xcode.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool" \
    "/Applications/Xcode-beta.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool" \
    "/Applications/Betas/Xcode-beta.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool"; do
    [[ -x "$p" ]] && { echo "$p"; return; }
  done
  echo "ictool not found. Set ICTOOL=/path/to/ictool." >&2
  exit 1
}

PLATFORMS=(iOS macOS watchOS)
RENDITIONS=(Default Dark TintedLight TintedDark ClearLight ClearDark)

check_bundle() {
  local icon="$1"
  [[ -d "$icon" ]] || { echo "not a directory: $icon" >&2; return 1; }
  [[ -f "$icon/icon.json" ]] || { echo "missing $icon/icon.json" >&2; return 1; }
  python3 -I - "$icon" <<'PY'
import json, os, sys
icon = sys.argv[1]
data = json.load(open(os.path.join(icon, "icon.json")))
names = set()
def walk(o):
    if isinstance(o, dict):
        for k, v in o.items():
            if k == "image-name" and isinstance(v, str):
                names.add(v)
            walk(v)
    elif isinstance(o, list):
        for i in o:
            walk(i)
walk(data)
missing = sorted(n for n in names if not os.path.isfile(os.path.join(icon, "Assets", n)))
if missing:
    print("missing layer files in Assets/:", ", ".join(missing), file=sys.stderr)
    sys.exit(1)
print(f"icon.json OK, {len(names)} layer file(s) found")
PY
}

render() { # icon out platform rendition size scale
  "$ICTOOL_BIN" "$1" --export-image --output-file "$2" \
    --platform "$3" --rendition "$4" --width "$5" --height "$5" --scale "$6" >/dev/null
}

if [[ "${1:-}" == "--check" ]]; then
  icon="${2:?usage: render-previews.sh --check Name.icon}"
  ICTOOL_BIN="$(find_ictool)"
  check_bundle "$icon"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  fail=0
  for p in "${PLATFORMS[@]}"; do
    for r in "${RENDITIONS[@]}"; do
      if render "$icon" "$tmp/$p-$r.png" "$p" "$r" 256 1 2>"$tmp/err"; then
        printf 'ok    %-8s %s\n' "$p" "$r"
      else
        printf 'FAIL  %-8s %s: %s\n' "$p" "$r" "$(tr '\n' ' ' <"$tmp/err")"
        fail=1
      fi
    done
  done
  exit "$fail"
fi

icon="${1:?usage: render-previews.sh Name.icon out-dir}"
out="${2:?usage: render-previews.sh Name.icon out-dir}"
ICTOOL_BIN="$(find_ictool)"
check_bundle "$icon"
mkdir -p "$out"
name="$(basename "$icon" .icon)"

for p in "${PLATFORMS[@]}"; do
  for r in "${RENDITIONS[@]}"; do
    render "$icon" "$out/$name-$p-$r-1024.png" "$p" "$r" 1024 1
  done
done

# Small sizes to judge the silhouette, iOS Default and Dark only.
for size in 120 60 40; do
  for r in Default Dark; do
    render "$icon" "$out/$name-iOS-$r-${size}.png" iOS "$r" "$size" 1
  done
done

echo "wrote $(find "$out" -name "$name-*.png" | wc -l | tr -d ' ') previews to $out"
