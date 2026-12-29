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
# Egy fájl legfeljebb 32 MiB lehet: a csomag két darabban megy ki, és az index.html a letöltéskor fűzi össze (2026-12-29).
python3 - "$OUT" <<'PY'
import os, sys
o = sys.argv[1]
b = open(o + "/data.pck.wasm", "rb").read()
k = 24 << 20
os.remove(o + "/data.pck.wasm")
open(o + "/data1.pck.wasm", "wb").write(b[:k])
open(o + "/data2.pck.wasm", "wb").write(b[k:])
PY
python3 - "$OUT/index.html" <<'PY'
import re, sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace('"fileSizes":{"index.pck"', '"mainPack":"data.pck.wasm","fileSizes":{"data.pck.wasm"', 1)
assert '"mainPack":"data.pck.wasm"' in s
s = s.replace('<script src="index.js"></script>', """<script>
(() => {
	const alap = window.fetch.bind(window);
	window.fetch = async (mit, opt) => {
		if (!String(mit && mit.url || mit).endsWith("data.pck.wasm")) return alap(mit, opt);
		const r = await Promise.all(["data1.pck.wasm", "data2.pck.wasm"].map((f) => alap(f, opt)));
		const rossz = r.find((x) => !x.ok);
		if (rossz) return rossz;
		let i = 0, o = r[0].body.getReader();
		return new Response(new ReadableStream({
			async pull(c) {
				for (;;) {
					const { done, value } = await o.read();
					if (!done) return c.enqueue(value);
					if (++i >= r.length) return c.close();
					o = r[i].body.getReader();
				}
			}
		}), { status: 200, headers: { "Content-Type": "application/octet-stream" } });
	};
})();
</script>
<script src="index.js"></script>""", 1)
assert "data1.pck.wasm" in s
s = re.sub(r'<title>.*?</title>', '<title>Sea Garden – 1. fejezet, demó</title>\n<meta name="claude:search" content="Egy készülő pixelart játék első fejezetének játszható demója. Címkép menüvel és beállításokkal, aztán egy céges étkezőből egy emlékbe csúszik a kép: egy osztrák drogéria 1988-ban, egy óvoda, egy esti konyha és egy mai pláza. Billentyűzettel, egérrel és kontrollerrel is irányítható.">', s, count=1)
open(p, "w", encoding="utf-8").write(s)
PY
ls -la "$OUT"
