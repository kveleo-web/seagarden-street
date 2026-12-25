# Sea Garden — Antigravity pixelart változat (`antigravity/sea-garden`)

Ez az ág egy **önálló, böngészőben azonnal játszható 480×270 pixelart változatot** épít a `seagarden-street` alapanyagából, önálló látványvilággal és diegetikus játékmechanikákkal.

## 1. Alapelvek és mechanikák

1. **Szájbarágásmentes történetmesélés („ne mesélj, mutass”):**
   - A reggeli lakásban a zongora és a parfüm szöveg nélküli hang- és részecske-animáció, Terrence rasztákkal és szakállal kortyolja a gőzölgő bögréjét.
   - Az utcán a redőny megcsörren, a `BOMIDO` üvege rövidlátó fókusz-visszhangként villantja fel az 1988-as `FLIDA` tükröződését.
   - Az irodában Marci nem magyarázza el a footert: a képernyőjén az `inc_tool.html` aljáról törölhető `© Marci` sor azonnal `TAMPERED WITH / LOCKED` állapotba zárja a fájlt; Nóra fölött a `12:00 → 12:17 → 12:24` idősáv ugrál; Klára szelfivillanása és aranyórájú fotóbetétje ellenpontozza a neonfényes folyosót.
2. **Játszható átcsúszás és `FLIDA` teszter-pult:**
   - **Kantin:** aktív falat-ritmus (`Space`/kattintás) terjeszti az akvamarin vízfényt az asztalon, majd a 4. falatból koncentrikus vízgyűrű-áttűnés nyílik az esős 1988-as autóútra.
   - **Autóút:** játszható menet (`→`/`Space` gáz, dinamikus motorhang, parallax nyárfák, futó útcsíkok, ablaktörlő és `OBERPULLENDORF` határtábla).
   - **`FLIDA` 1988:** interaktív 4 tégelyes kozmetikai pult (`←/→` + `Space`/kattintás) egy enyhén ferde kupakú nyitott tégellyel és a jobb felső sarokban megvágott `Tester →` kártyával.
3. **3-irányú beszélgetés-ritmus + légzés-jel (`src/timing.js`):**
   - Szünetben megszólalsz: meghallanak (diszkrét meleg elefántcsont pötty Bluem válla mellett).
   - Belevágsz beszéd közben: 4 évesen elnyomnak, 42 évesen éles kifakadás.
   - Elfordulsz (`←`/`→`) vagy csendben maradsz: lenyeled.
4. **Hangulatos színek, élénk akcentusok, organikus animáció:**
   - Mélyebb árnyalatú paletták célzott élénk fókuszpontokkal (borostyán `BOMIDO`-fény és pocsolyatükröződés, smaragdzöld uborkasaláta és korall retek, okker szedán és korall hátsó lámpa, piros kisgyerek-ruha, kobalt esőablak vs. mézszínű lámpa, arany badacsonyi naplemente és zöld kovászos uborka).
   - `36×64` / `28×44` pixelfigurák 6 képkockás váltott sétával, haj-/kabát-késéssel, copfrugalózással, független pislogással, gyorsuló/lassuló séta-tehetetlenséggel és írásjel-szünetes szövegmegjelenéssel.
   - Számok, pontszám és XP nélküli 7 ikonos emlék-csík a szünet- és záróképernyőn (`piano`, `perfume`, `shutter`, `glass_echo`, `footer`, `flida_jar`, `cucumber_bite`).

## 2. Intermezzo: hétfő 2, 1987 Badacsony

A zsúfolt palakék liftből (meleg arany rántotthúsos dobozzal) vízszintes arany napfény-áttűnés nyílik a badacsonyi halasbódéhoz (`„…forma-1…”` suttogással és zöld kovászos uborkával), majd a csendes sötétben egyetlen zöld-borostyán LED villanása és a belépőkártya csippanása zárja a fejezetet.

## 3. Újraépítés

```bash
python3 tools/pixelize_scenes.py <raw_images_dir>
python3 tools/extract_sprites.py <raw_images_dir>
python3 tools/build_singlefile.py
```

A kész, külső függőség nélküli játék: `dist/index.html`.
