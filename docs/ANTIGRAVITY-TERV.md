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

## 2b. Teljes képernyős (480×270) közelik és ütközésmentes megjelenítés (v5)

- **Külön sávos teljes képernyős motor (`src/fullscreen.js`, `engine.fullscreenMode`):** fejléc `[ Vissza ]` gombbal (`y: 0..17`), tiszta interaktív tér (`y: 18..215`), szöveg-/párbeszédsáv (`y: 216..253`) és alsó vezérlési súgó (`y: 254..270`). A háttérbuborékok ütközésfeloldó algoritmussal (`_drawBubbles`) sosem fedik el egymást.
- **13 teljes képernyős interaktív közeli:** `POGGEL` póló + élő stream-chat (`@Jottment`), játszható 1 oktávos poros zongora (`1–8`/`A–K`), 2009-ben lejárt jogsi, `BOMIDO ↔ 1988 FLIDA` rövidlátó fókuszcsúszka integető 4 éves Bluemmel, esős táncstúdió-plakát letéphető számokkal, Marci osztott képernyős `inc_tool.html` + élő forráskódja (`TAMPERED WITH`), Nóra `DAY.AI` naptára és háromszög szendvicse, Klára hétfő vs. `NAPLEMENTE` / `PÁRIZS` / `CEO FÉNY` AI avatár stúdiója, Zsófi `Wuggle AI` chatje és átfordítható `30°` mosási címkéje, teljes képernyős 1988-as `FLIDA` pult anya kezével és az őr árnyékával, vitorlás óvodai szekrény, `1988 · OKTÓBER` falinaptár, valamint az 1987-es badacsonyi stégasztal (sült keszeg, kovászos uborka, sörhab).
- **Szócetlik (`src/timing.js`):** az óvodai és konyhai ritmusjátékban Bluem mondatfoszlányai külön alsó tálcán süllyednek/halványodnak a többiek hangja alatt, majd a szünetben arany kerettel emelkednek fel.
- **1988-as autóút hátsó ülés suttogásai:** `…határnál sor van…`, `…aludj még, Bluem…`, `…itt már látszik a tábla.`.

## 2c. Kézzel rajzolt sprite-ok, irodai deskek, Poggel-dilemma és 1988-as Dacia 1300 határátkelő (v6)

- **Egységes, kézzel rajzolt pixelfigurák (`tools/draw_sprites.py`):** színezett élárnyékolás fekete kontúr nélkül, vékony felnőtt (`55 px`) és gyerek (`38 px`) arányok, nyakba folyó gallér, lágy 1 px orrív, talpon álló súlypont és keretenként 1 összefüggő alak. `bluem_felnott` 12. képkockája (`frame 11`) a kimondatlan védekező/feszült válltartás.
- **Poggel / Terrence kapcsolat és néma nézői dilemma (`src/fullscreen.js`, `src/text.js`):** Terrence Bluem párja a közös konyhában (nem közvetítő vagy megbízó). A `POGGEL` stream-chat arany csillagos támogatói „család” hangulatot kapott (`lovag_07 · 5000 Ft`), alatta Bluem saját néma státuszával (`— bluem · 0 Ft · 0 üzenet`), visszatartott `[ Tag ]` csatlakozással és begépelve-visszatörölt chat-piszkozattal.
- **Kimondatlan szomatikus feszültség (`src/engine.js`, `src/audio.js`, `src/scenes.js`):** nullára szűrt szöveges magyarázat (sehol sem szerepel címke vagy erről szóló beszéd). Helyette viselkedésben jelenik meg: reggeli munkatelefon (`INC-4082 · 23:14`, elküldetlen felmondás-piszkozat, `Anyu · 1 olvasatlan`), ajtó dupla-ellenőrzés, redőny-összerezzenés, lágy palakék perem-vignetta (`tension`), rövid fényvibrálás (`flicker`), tompított környezeti hang (`setAmbientMuffle`) és halk kettős szívverés (`pulse`).
- **Iroda deskekkel (`iroda_fg.png`):** Marci, Nóra, Klára és Zsófi ülve dolgoznak saját asztaluk mögött személyes tárgyakkal; Bluem oldalra lép beszéd előtt, így a buborékok nem takarják egymást. Marci lezárása után felugrik a Quality-dicséret (`Köszi Marci, szuper gyors volt! — Quality`). A közeli képernyőkről lekerültek a szájbarágó feliratok (`[edit]`, `Ebéd?`, `VALÓSÁG`, `Címke megnézése`).
- **Kantin & 1988-as Dacia 1300 határátkelő:** sötét erezett márványasztal rézszegéllyel, bordázott diófa oszlopokkal és földhöz rögzített kőpulttal, 5 fokozatosan sűrűsödő falattal és fényvibrálással; az átcsúszásban pedig egy 3-fázisú, esőáztatta határátkelő (`auto_taj.png` + `dacia_1300.png` 5 családtag sziluettjével) piros lámpával, zseblámpás őrrel (`Reisepass.`, `Gepäck?`), pecsét-hanggal (`stamp`), zöld jelzéssel és felfelé nyíló sorompóval (`creak`).

## 3. Újraépítés

```bash
python3 tools/pixelize_scenes.py <raw_images_dir>
python3 tools/draw_sprites.py
python3 tools/build_singlefile.py
```

A kész, külső függőség nélküli játék: `dist/index.html`.
