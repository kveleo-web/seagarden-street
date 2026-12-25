# Sea Garden — Antigravity pixelart változat (`antigravity/sea-garden`)

Ez az ág egy **önálló, böngészőben azonnal játszható 480×270 pixelart változatot** épít a `seagarden-street` alapanyagából, önálló látványvilággal és diegetikus játékmechanikákkal.

## 1. Alapelvek és mechanikák

1. **Szájbarágásmentes történetmesélés („ne mesélj, mutass”):**
   - A reggeli lakásban a zongora és a parfüm szöveg nélküli hang- és részecske-animáció, Terrence rasztákkal és szakállal kortyolja a gőzölgő bögréjét.
   - Az utcán a redőny megcsörren, a `BOMIDO` üvege rövidlátó fókusz-visszhangként villantja fel az 1988-as `FLIDA` tükröződését.
   - Az irodában 4 kolléga élő minianimációval: Marci (`inc_tool.html` szerkeszthető dátum + törölhető `© Marci` footer), Nóra (`12:00 → 12:17 → 12:24 → 12:26`), Klára (`SUNSET` / `PARIS` szelfiszűrő) és Zsófi (`> Hány fokon mossam a kék pulcsit? → 30°C.`), plusz lift-LED és `NE LOCSOLD` ficus-jegyzet.
2. **Játszható átcsúszás és `FLIDA` teszter-pult:**
   - **Kantin:** kattintható vizespohár és lombok + aktív falat-ritmus (`Space`/kattintás), majd a 4. falatból koncentrikus vízgyűrű-áttűnés nyílik az esős 1988-as autóútra.
   - **Autóút:** játszható menet (`→`/`Space` gáz, `↑` duda és fényszóró-villanás, `↓` ablaktörlő, `Ö3 · 89.2` rádiódallam, `OBERPULLENDORF` határtábla).
   - **`FLIDA` 1988:** 3 párás ablakrajz, ugró kosár, hajlakk-hapci, illatcsík-pohár, és interaktív 5-elemes teszter-pult (4 tégely + megvágott `Tester →` kártya).
   - **Óvoda & Konyha (1988):** fakocka-torony (összerakás/borítás), vitorlás óvodai jel, biciklis társ, csöpögő csap, ugró fazékfedő és `1988 · OKTÓBER 23 / AUSZTRIA` naptár.
3. **3-irányú beszélgetés-ritmus + légzés-jel (`src/timing.js`):**
   - Szünetben megszólalsz: meghallanak (diszkrét meleg elefántcsont pötty Bluem válla mellett).
   - Belevágsz beszéd közben: 4 évesen elnyomnak, 42 évesen éles kifakadás.
   - Elfordulsz (`←`/`→`) vagy csendben maradsz: lenyeled.
4. **Hangulatos színek, élénk akcentusok, organikus animáció:**
   - Mélyebb árnyalatú paletták célzott élénk fókuszpontokkal, `36×64` / `28×44` pixelfigurák 6 képkockás váltott sétával, haj-/kabát-késéssel, copfrugalózással, független pislogással, gyorsuló/lassuló séta-tehetetlenséggel és írásjel-szünetes szövegmegjelenéssel.
   - Számok, pontszám és XP nélküli **10 ikonos emlék-csík** a szünet- és záróképernyőn (`piano`, `cat_sketch`, `perfume`, `shutter_cat`, `glass_echo`, `footer`, `zsofi_ai`, `flida_jar`, `ovi_blocks`, `bada_foam`).

## 2. Intermezzo: hétfő 2, 1987 Badacsony

A zsúfolt palakék liftből (meleg arany rántotthúsos dobozzal) vízszintes arany napfény-áttűnés nyílik a játszható 1987-es badacsonyi halasbódé stégjére (3 éves Bluem, 3 váltakozó bódé-suttogás, sörhab-kóstolás `„Brrr!”`, kovászos uborka, nagypapa botkoppantása), majd a csendes sötétben egyetlen zöld-borostyán LED villanása és a belépőkártya csippanása zárja a fejezetet.

## 3. Újraépítés

```bash
python3 tools/pixelize_scenes.py <raw_images_dir>
python3 tools/extract_sprites.py <raw_images_dir>
python3 tools/build_singlefile.py
```

A kész, külső függőség nélküli játék: `dist/index.html`.
