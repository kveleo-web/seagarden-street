#!/usr/bin/env bash
# Böngészős export artifacthoz.
# Használat: tools/export_web.sh <godot-binary> <kimeneti-mappa>
# Az artifact szervere nem szolgálja ki a .pck fájlt, ezért a csomag data.pck.wasm néven megy ki,
# és az index.html mainPack beállítása erre mutat. A tartalom nem változik.
set -euo pipefail
G="$1"; OUT="$2"
cd "$(dirname "$0")/.."
rm -rf "$OUT"; mkdir -p "$OUT"
"$G" --headless --import >/dev/null 2>&1 || true
"$G" --headless --export-release "Web" "$OUT/index.html"
mv "$OUT/index.pck" "$OUT/data.pck.wasm"
python3 - "$OUT/index.html" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace('"fileSizes":{"index.pck"', '"mainPack":"data.pck.wasm","fileSizes":{"data.pck.wasm"', 1)
assert '"mainPack":"data.pck.wasm"' in s
s = re.sub(r'<title>.*?</title>', '<title>Sea Garden – nyitány</title>\n<meta name="claude:search" content="Egy készülő pixelart játék nyitányának előnézete. Egy nő egyedül ebédel egy céges étkezőben, egyre gyorsabban eszik, aztán a kép a salátára vált, és három festői kép alakul egymásba: egy tál uborkasaláta, egy tavacska és egy esőáztatta autószélvédő, majd a kép elsötétül. Szöveg és irányítás nincs, a sor ismétlődik.">', s, count=1)
open(p, "w", encoding="utf-8").write(s)
PY
ls -la "$OUT"
