# Seagarden Street — `antigravity/sea-garden`

A Plum Street Eleven sztorijából induló **Sea Garden** játék Antigravity-féle, böngészőben azonnal játszható **480×270 pixelart** változata.

- **Játék:** [`dist/index.html`](dist/index.html) (egyfájlos, külső függőség nélküli HTML5 Canvas + WebAudio build)
- **Tervezési jegyzet:** [`docs/ANTIGRAVITY-TERV.md`](docs/ANTIGRAVITY-TERV.md)
- **Sztori alapanyag:** [`docs/sztori-a-kartyakbol.md`](docs/sztori-a-kartyakbol.md)
- **Munkaszabályok és krindzs-szűrő:** [`CLAUDE.md`](CLAUDE.md)

## Irányítás

- **Séta / elfordulás:** `←` / `→`, `A` / `D`, kattintás a képernyőn, vagy kontroller D-pad / bal kar
- **Interakció / megszólalás / tovább:** `Space`, `Enter`, `E`, kattintás, vagy kontroller `A`
- **Szünet / Beállítások (HU / EN, hangerő, szövegtempó):** `Esc`, vagy kontroller `Start` / `B`

A címképen a `Jelenetek` menüből bármelyik helyszínre (beleértve a esti lakást és az 1987-es badacsonyi intermezzót) közvetlenül is be lehet ugrani. A buborékok jobb felső sarkában látható apró tompa sárga pötty vázlatszöveget jelöl Virág saját átírásához.

## Mappák

- `src/` — moduláris JS motor (`text.js`, `audio.js`, `engine.js`, `timing.js`, `scenes.js`, `main.js`, `index.html`)
- `art/referencia/` — Virág 5 eredeti referenciaképe
- `art/scenes/` — 480×270 palettázott háttér- és előtérképek (valamint a 3 átcsúszási referencia kompakt változata)
- `art/sprites/` — pixelfigura sprite sheetek (automatikus 1-komponensű összefüggőség-ellenőrzéssel)
- `tools/` — `pixelize_scenes.py`, `make_sprites.py`, `build_singlefile.py`, `verify_playthrough.py`
- `dist/index.html` — önálló, egyfájlos build (`python3 tools/build_singlefile.py`)
