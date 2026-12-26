#!/usr/bin/env python3
"""Bundle Sea Garden ES modules and all 480x270 pixel-art PNGs into dist/index.html.

Zero external dependencies: embeds base64 PNG data URIs into window.__SG_ASSETS__.
"""
from __future__ import annotations

import base64
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src")
OUT_DIR = os.path.join(ROOT, "dist")

SCENES = [
    "title_street", "lakas", "lakas_este", "utca_plaza", "utca_plaza_fg",
    "utca_flida_echo", "iroda", "iroda_fg", "kantin", "kantin_asztal", "dacia_belul", "auto_taj", "dacia_1300",
    "flida", "ovi_kint", "ovi", "konyha", "bomido_belul", "lift", "badacsony",
    "nappali_1994", "kisvaros_1994", "tancstudio", "masik_varos", "feher_szoba",
]
SPRITES = [
    "bluem_felnott", "bluem_ul", "bluem_ovis", "bluem_kamasz", "anyu", "or", "or_arny",
    "ovono", "ovisok", "kollegak", "terrence",
]
MODULES = [
    "text.js", "audio.js", "engine.js", "timing.js",
    "fullscreen.js", "minigames.js", "scenes.js", "chapters23.js", "main.js",
]


def strip_esm(code: str) -> str:
    # Remove import statements (single-line and multi-line)
    code = re.sub(r"^\s*import\s+[\s\S]*?from\s+[\"'][^\"']+[\"'];?\s*$", "", code, flags=re.MULTILINE)
    # Remove leading export keywords
    code = re.sub(r"^\s*export\s+(?=(?:const|let|var|function|async\s+function|class)\b)", "", code, flags=re.MULTILINE)
    return code


def encode_png(path: str) -> str:
    with open(path, "rb") as f:
        return "data:image/png;base64," + base64.b64encode(f.read()).decode("ascii")


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    assets: dict[str, str] = {}
    for k in SCENES:
        assets[k] = encode_png(os.path.join(ROOT, "art", "scenes", f"{k}.png"))
    for k in SPRITES:
        assets[k] = encode_png(os.path.join(ROOT, "art", "sprites", f"{k}.png"))

    js_parts = [f"// Bundled Sea Garden ({len(assets)} PNG assets)"]
    js_parts.append("window.__SG_ASSETS__ = " + json.dumps(assets, separators=(",", ":")) + ";")
    js_parts.append("(function() {\n'use strict';")
    for mod in MODULES:
        with open(os.path.join(SRC, mod), "r", encoding="utf-8") as f:
            raw = f.read()
        js_parts.append(f"// --- {mod} ---\n" + strip_esm(raw))
    js_parts.append("})();")
    bundle_js = "\n\n".join(js_parts)

    with open(os.path.join(SRC, "index.html"), "r", encoding="utf-8") as f:
        html = f.read()
    # Inline script safely (replace function avoids backslash interpretation)
    html = re.sub(
        r'<script\s+type="module"\s+src="\./main\.js"></script>',
        lambda _: "<script>\n" + bundle_js + "\n</script>",
        html,
        count=1,
    )
    out_path = os.path.join(OUT_DIR, "index.html")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(html)
    kb = os.path.getsize(out_path) / 1024
    print(f"Built {out_path} ({kb:.1f} KB)")


if __name__ == "__main__":
    main()
