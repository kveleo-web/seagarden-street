# Sea Garden — Antigravity pixelart változat (`antigravity/sea-garden`)

Ez az ág egy **önálló, böngészőben azonnal játszható 480×270 pixelart változatot** épít a `seagarden-street` alapanyagából és Virág referenciaképeiből (`art/referencia/`), négy alapelv köré szervezve:

## 1. A négy tervezési irány

1. **Visszatérő „hétfői kör” mikro-hub:**
   `Lakás (reggel)` → `Utca · BOMIDO kirakat` (finom 1988-as `FLIDA` tükörképpel) → `Irodai folyosó` (átírt kollégák: `Marci`, `Nóra`, `Klára`) → `Kantin` (gyorsuló falatok + vízfény az asztalon).
   A korok egymásba csúszása nem rádióval vagy glitch-effekttel történik, hanem érzékszervi átszivárgással és ködön át vezető Bayer-ditherelt átmenettel (`uborka → tavacska → szélvédő → okker FranChia`).
2. **3-irányú beszélgetés-ritmus (`src/timing.js`):**
   - **Szünetben megszólalsz** (`Space`/`Enter`/`E`/kattintás/A): meghallanak.
   - **Belevágsz, míg más beszél:** 4 évesen elnyomnak (`"Nem, mi…"` / `"De…"`), 42 évesen viszont éles kifakadás (`Marci` és a `BOMIDO` eladója esetén is valódi súrlódás).
   - **Elfordulsz (`←`/`→`) vagy csendben maradsz:** lenyeled, aktív testtartásként.
   Nincs visszaszámláló csík, nincs pontszám, nincs „jó/rossz” munkafüzet-gomb.
3. **Vízszintes következmények, mindhárom ágnak valódi súllyal:**
   - **1. feloldás (ovi):** Bluem nyugodtan bemegy a `BOMIDO`-ba az üvegfal mögé, kipróbálja a tesztert — de ott az eladó megszólítja, így felnőttként is állnia kell a helyzetet.
   - **2. feloldás (konyha):** Bluem bemegy, alig néz körül, gyorsan lekap valamit és sietve távozik.
   - **3. feloldás (Virág eredeti útja):** Bluem megáll a küszöbön, visszafordul — és hazaér korábban egy csendes, lámpafényes esti jelenetbe Terrence-szel (`lakas_este`). Ugyanolyan sűrű, végigjátszható út, nem „vesztő ág”.
4. **Kis figurák + tárgy/időjárás közelik + Hangulat-mérce:**
   A játszható jelenetekben 37–62 px-es, éles, egymásba kapcsolódó pixelfigurák sétálnak lépcsőzött, ködös 480×270 hátterek előtt (`art/scenes/`), egy-egy visszafogott kiemeléssel. A közelik tárgyak/felületek (Virág eredeti uborka-, tavacska- és szélvédő-rajzai, valamint az 1987-es badacsonyi halasbódé).

## 2. Intermezzo: hétfő 2, 1987 Badacsony

A túlzsúfolt irodai liftből (szöveg nélkül, egy apró rántotthúsos doboz kiemeléssel) meleg ködön át csúszik vissza a kép az 1987-es badacsonyi halasbódéhoz: hullámzó vízfény, nagypapa sziluettje a stégen, sült hal és kovászos uborka, tompa háttérmormogásból csak egyetlen szó üt át halkan (`„…forma-1…”`). Visszaúton a lift csilingelése és a belépőkártya `*csipp*` hangja zárja a fejezetet.

## 3. Krindzs-kritikus ellenőrzés

- **Nyelv:** kétnyelvű (HU/EN), élő magyar szövegek, tükörfordítás, terapeuta-hang és a tiltott `„pár/párja”` kifejezés nélkül.
- **Vázlat-jel:** a `draft: true` buborékok jobb felső sarkában egy apró tompa sárga pötty (`#c9a65a`) jelzi azokat a mondatokat, amelyeket Virág a saját hangjára írhat át.
- **Anonimizálás:** kitalált márkák (`FLIDA`, `BOMIDO`, `FranChia`), átírt irodai nevek (`Marci`, `Nóra`, `Klára`), Mounjaro nélkül.
- **Látvány:** nincs neon, nincs glow, nincs glitch, nincs pontszám, nincs kiírt tanulság — a következmény cselekvésben látszik.

## 4. Újraépítés

```bash
python3 tools/pixelize_scenes.py <raw_images_dir>
python3 tools/make_sprites.py
python3 tools/build_singlefile.py
```

A kész, külső függőség nélküli játék: `dist/index.html` (duplakattintással vagy tetszőleges statikus szerverről fut).
