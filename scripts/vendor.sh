#!/usr/bin/env bash
# Downloads the JavaScript libraries bundled into the Quick Look extension (Resources/vendor).
#   MERMAID_VERSION=11.17.2 KATEX_VERSION=0.16.47 scripts/vendor.sh
set -euo pipefail
cd "$(dirname "$0")/.."
MERMAID_VERSION="${MERMAID_VERSION:-11.17.2}"
KATEX_VERSION="${KATEX_VERSION:-0.16.47}"
OUT=Resources/vendor
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$OUT"

echo "==> mermaid@$MERMAID_VERSION"
curl -fsSL -o "$OUT/mermaid.min.js" "https://cdn.jsdelivr.net/npm/mermaid@$MERMAID_VERSION/dist/mermaid.min.js"
curl -fsSL -o "$OUT/mermaid.LICENSE" "https://cdn.jsdelivr.net/npm/mermaid@$MERMAID_VERSION/LICENSE"

echo "==> katex@$KATEX_VERSION"
base="https://cdn.jsdelivr.net/npm/katex@$KATEX_VERSION/dist"
curl -fsSL -o "$OUT/katex.min.js" "$base/katex.min.js"
curl -fsSL -o "$OUT/katex.LICENSE" "https://cdn.jsdelivr.net/npm/katex@$KATEX_VERSION/LICENSE"
curl -fsSL -o "$WORK/katex.min.css" "$base/katex.min.css"
# Inline the woff2 fonts as data: URIs so the stylesheet is self-contained.
mkdir -p "$WORK/fonts"
for font in $(grep -oE 'fonts/[A-Za-z0-9_-]+\.woff2' "$WORK/katex.min.css" | sort -u); do
  curl -fsSL -o "$WORK/$font" "$base/$font"
done
python3 -I - "$WORK" "$OUT/katex.inline.css" <<'PY'
import base64, re, sys, pathlib
work, out = pathlib.Path(sys.argv[1]), sys.argv[2]
css = (work / "katex.min.css").read_text()
def src(m):
    font = re.search(r'url\((fonts/[^)]+\.woff2)\)', m.group(0)).group(1)
    data = base64.b64encode((work / font).read_bytes()).decode()
    return f'src:url(data:font/woff2;base64,{data}) format("woff2")'
css = re.sub(r'src:url\(fonts/[^;}]+', src, css)
pathlib.Path(out).write_text(css)
PY
ls -la "$OUT"
