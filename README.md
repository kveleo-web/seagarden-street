# Seagarden Street — `antigravity/sea-garden`

A Plum Street Eleven sztorijából induló **Sea Garden** játék Antigravity-féle, böngészőben azonnal játszható **480×270 pixelart** változata.

- **Játék:** [`dist/index.html`](dist/index.html) (egyfájlos, külső függőség nélküli HTML5 Canvas + WebAudio build)
- **Tervezési jegyzet:** [`docs/ANTIGRAVITY-TERV.md`](docs/ANTIGRAVITY-TERV.md)
- **Sztori alapanyag:** [`docs/sztori-a-kartyakbol.md`](docs/sztori-a-kartyakbol.md)
- **Munkaszabályok és krindzs-szűrő:** [`CLAUDE.md`](CLAUDE.md)

## Irányítás

- **Séta / elfordulás:** `←` / `→`, `A` / `D`, kattintás a képernyőn, vagy kontroller D-pad / bal kar
- **Interakció / megszólalás / falat / gáz:** `Space`, `Enter`, `E`, kattintás, vagy kontroller `A`
- **Szünet / Beállítások (HU / EN, hangerő, szövegtempó):** `Esc`, vagy kontroller `Start` / `B`

A címképen a `Jelenetek` menüből bármelyik helyszínre közvetlenül be lehet ugrani. A szövegbuborékok jobb felső sarkában látható apró tompa sárga pötty vázlatszöveget jelöl Virág saját átírásához.

## Mappák

- `src/` — moduláris JS motor (`text.js`, `audio.js`, `engine.js`, `timing.js`, `scenes.js`, `main.js`, `index.html`)
- `art/referencia/` — Virág 5 eredeti referenciaképe (archiválva)
- `art/scenes/` — 480×270 hangulatosított, élénk akcentusos palettázott hátterek és előtér-maszkok
- `art/sprites/` — sweet-spot (`36×64` / `28×44`) pixelfigura sprite sheetek 6 képkockás sétaciklusokkal, pislogással és másodlagos mozgással
- `tools/` — `pixelize_scenes.py`, `extract_sprites.py`, `build_singlefile.py`, `verify_playthrough.py`
- `dist/index.html` — önálló, egyfájlos build (`python3 tools/build_singlefile.py`)
