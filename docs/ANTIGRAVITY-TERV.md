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

## 2d. Gamifikáció, 2. és 3. fejezet, 3 befejezés (v7)

- **Fizika, lendület és képernyő-visszajelzés (`src/engine.js`, `src/scenes.js`, `src/audio.js`):** gyorsabb alap-séta, `Shift` futás por-/fröccsenés-szikrákkal, `↑`/`W` parabolikus ugrás dinamikus talajárnyékkal (`hop`/`land` hanggal), finom ütközés-rázkódás (`shake`), `hitstop`, rövid fényvillanás (`flash`) és lebegő arany nyíl az aktív tárgyak fölött.
- **Kinetikus ritmus-párbaj (`src/timing.js`):** alul futó hullámforma-sáv izzó elefántcsont szünet-ablakkal és `[ Space ]` lüktetéssel, közvetlenül kattintható szócetlikkel, `combo` / `miss` visszajelzéssel.
- **Gazdagított 1. fejezet:**
  - **Zongora:** 4 hangos `C–E–G–A` fényvezető dallam akkord-jutalommal.
  - **`BOMIDO` kirakat:** arany fókusz-zárolási gyűrű (`focus >= 0.84`).
  - **Nóra telefonja:** 4. optimalizálási lépés (`12:29 Ebéd (1p)`), miközben az érintetlen szendvics tovább csúszik az asztal szélére.
  - **Kantin:** zsugorodó smaragd uborka-hullámgyűrű ritmusra vett falatokhoz.
  - **Dacia 1300 határátkelő:** lágy megállási zóna (`168..184`), mozdulatlanság-jel a zseblámpa alatt és kerék-esőpermet a zöldnél.
- **2. és 3. fejezet (`src/minigames.js`, `src/chapters23.js`, `bluem_kamasz.png`):**
  - **Esti ügyelet (`23:14`):** 16 mp-es `INC-4082` P1 javítás hűlő vacsora mellett, vagy azonnali `[ Laptop lecsukása ]`.
  - **Kisváros, 1994:** új szemüveges kamasz Bluem sprite, rebbenő függönyök köszönési ritmus-ablakkal, sarok-jelenet (`A kacsintós néni a sarkon`) és rajzolható vendég-karikatúra vázlatfüzet (3 arany pötty vs. macska).
  - **Táncstúdió, Pest:** élő fali tükörkép a mozgással és ugrással szinkronban, valamint 4-sávos, 12 ütemes ritmusjáték (`← ↑ ↓ →` / kattintás) és a tanári értékelés.
  - **3. fejezet (iroda, piszkozat):** Marci 6 háttér-ügynöke, toborzó levél, és 1,6 mp-es **hold-to-send** ellenállás-sáv a felmondás gombján.
- **3 befejezés és 14 emlék-ikon:**
  - **Kilépés (`masik_varos.png`):** elküldött felmondás → tiszta reggel, üres parkolóhely (`Szabad hely.`).
  - **Partner (`lakas_este.png`):** ha nem küldte el és többnyire kimondta (`swallowed < 4`) → Terrence marad, a lámpa égve marad.
  - **Csend (`feher_szoba.png`):** ha nem küldte el és többször lenyelte (`swallowed >= 4`) → világos csendes szoba, egyedül egy gőzölgő teásbögre az éjjeliszekrényen.
  - A számok és pontszám nélküli emlék-csík 14 ikonra bővült (`hotfix`, `caricature`, `dance`, `letter`).

## 2e. Egységes látvány, akció, dinamika és kimondatlan démon-árnyak (v8)

- **Egységes festői 480×270 hátterek (`tools/pixelize_scenes.py`):** 5 új, szöveg és alak nélküli generált alaplemez egységesítette a korai és késői fejezeteket (`ovi_kint.png`, `kisvaros_1994.png`, `tancstudio.png`, `masik_varos.png`, `feher_szoba.png`) — fekete kontúr és gömb-lombú fák nélkül, sötét indigó árnyalatokkal és egyfényforrásos megvilágítással.
- **Kinetikus mozgás, kamera és jelzők (`src/engine.js`, `src/audio.js`, `src/scenes.js`):**
  - `Shift` koppintás / `C` / dupla `← →` **dash** kitörés (`2,8×` sebesség, `0,18 mp`, `dash` hang, 3 elhalványuló szellem-utóképpel).
  - Sima **kamera-közelítés** (`setCamera`) a feszült ritmus-párbajoknál és a rakéta tetején.
  - Sárga zárójelek helyett éles, tiszta fehér **csillagfény-jelzők** (`_drawStarGlint`) minden aktív tárgyon, sötét alátámasztással.
  - Új szintetizált hangok: `dash`, `electric`, `climb`, `demonLow`.
- **Kimondatlan szarvas démon-árnyak és környezeti gegek (`src/engine.js`, `src/scenes.js`, `src/fullscreen.js`, `src/chapters23.js`):**
  - **Utcai lámpa (`utca_plaza`):** berúgható öntöttvas lámpaoszlop (`x=140`) `electric` szikrával, rövid utcai áramszünettel és visszavillanó fénnyel, valamint a redőnyből kirohanó kóbor macskával.
  - **Iroda, Óvoda, Konyha, Kisváros, Táncstúdió:** a ritmus-párbajok alatt Marci, az óvónő, anya, a kacsintós néni és a tánctanár falárnyéka mély indigóban szarvas és hosszú ujjas démon-alakká nő (`_drawWallShadows`, `onPulse`), szünetben visszahúzódik.
  - **Dacia 1300 határátkelő:** a viharban közeledő határőr (`border_or`) magasodó szarvas árnyéka (`demonLow`) a lámpa alá érve emberi alakká szelídül.
  - **`FLIDA` 1988:** működő, kattintható cián **CCTV monitor** a pult fölött (élő Bluem/Anyu sziluettekkel), a pult közeli nézet felső tükrében pedig lassan közeledő őr-árnyék. A leolvasott polcfeliratok (`flidaWords`) halkan visszhangzanak az óvodában és a konyhában.
  - **Új jelenet — Panelovi udvar (`ovi_kint`):** esős udvar mászható vas **rakétával** (`↑/↓`, `climb`, a tetején `rocket` emlék-ikon és 2,5 mp után kiszaladó, karját nyújtó anya), 3 kisüthető homoktortával és köszönős sarok-nénivel.
  - **1987 Badacsony:** a stég alatt lassan átsikló, Bayer-ditherelt óriási halárnyék és az asztallátogatás után eltűnő bódé-sarok árny.
- **Erősebb ritmusjátékok és minijátékok (`src/timing.js`, `src/minigames.js`):**
  - **Ritmus-párbaj:** a szünet-ablakon ide-oda futó arany cél-kurzor, beszéd közben vöröses-palakék zavaró jelek, találatnál `hitstop` + `shake` + villanás.
  - **Esti ügyelet (`23:14`):** 3-hullámos `INC-4082` P1 tűzoltás (`18 mp`, `1/3 izolálás` → `2/3 javítás` → `3/3 élesítés`), futó vörös stacktrace háttérrel, 3 státusz-LED-del és megkülönböztetett opciókkal.
  - **Karikatúra vázlatfüzet:** `3 px` vastag grafitceruza és halvány bácsi-sziluett segédvonal.
  - **Táncstúdió (`16 ütem`):** valódi `bluem_felnott` sprite + fa rúd mögötti tükörkép, dob/basszus groove és kombó-fénycsóvák.
  - **Felmondás hold-to-send (`1,8 mp`):** 35%-nál és 70%-nál betörő munkahelyi pingek (`INC-4099 · P1?`, `Marci: ráérsz 2 percre?`), amelyek tovább nyomva tartva arany szikrákká törnek.
- **15 emlék-ikon:** az ikon-csík kiegészült a `rocket` jelképpel.

## 2b. v9 — Egységes `MaterialCanvas` pixelart, valódi belső terek, tiszta sztori és Bleibe-akadémia

Virág visszajelzései és a `docs/kepi-irany.md` vizuális elvei alapján a teljes grafikai motor és az interaktív jelenetek alapjaiban átépültek:

- **Egységes `MaterialCanvas` háttérfestő (`tools/paint_scenes.py`):** mind a 25 jelenet-/rétegfájl 6–8 lépcsős, mély indigó/ibolyától meleg fényig futó anyagpalettával, külön `(material, tone)` pufferekkel, szigorú `clip()` ablakmaszkkal, perspektivikus padlókkal, szegélyes bútorokkal és **egyetlen** egységes 4×4 Bayer fényréteggel készül (nincsenek AI JPEG-ek, fekete körvonalak vagy pöttyös fénysávok).
- **3 új fő belső tér:**
  - `dacia_belul.png` — a hátsó ülésről előrenézve az esős szélvédőre (ablaktörlőkkel, a festett tokban ülő piros/zöld lámpával, a sorompó mögött közeledő és emberré szelídülő `or_arny` démon-őrrel, Mama/Papa belső soraival és tisztán egymás után futó suttogásokkal).
  - `bomido_belul.png` — a drogéria belseje a tévesen riasztó lopásgátló kapuval (`PÍP · PÍP`), `TESTER` polccal és a pult mögött megjelenő eladóval (mindhárom kimeneti ág odabent játszódik).
  - `nappali_1994.png` — az 1994-es nappali a bal ablak előtt elsétáló, kacsintó nénivel, a fotelben ülő bácsival és a dohányzóasztali vázlatfüzettel.
- **Élő belső terekben zajló közeli nézetek (`keepRoomBehind`):** a `src/fullscreen.js` levehető/áttetsző keretei és a `tancstudio` reflektorfényes élő táncjelenete mögött folyamatosan látható marad a félhomályos szoba (dupla figura nélkül).
- **Átdolgozott sprite-ok és hátulnézeti mászás (`tools/draw_sprites.py`):** természetesebb anatómia, 4 új hátulnézeti rakétamászó fázis (`bluem_ovis.png` `9..12`), valamint a 10 fázisú `or_arny.png` (szarvas őrárny → emberi határőr).
- **Érthetőbb történetvezetés és hangulat (`src/engine.js`, `src/scenes.js`, `src/chapters23.js`, `src/text.js`):**
  - Bal felső helyszín-/időcímke (`showBanner`) minden jelenetnél, egységes színes rim-light és Bayer-köd.
  - Javított jelenetsorrend: `flida → ovi → konyha → bomido_este` (a konyha mindig lejátszódik, és megőrzi az óvodában szerzett `resolution === 1` ágat).
  - Apró környezeti történetkapcsok: elázott, kikötött kóbor kutya a `FLIDA` ablak előtt; magányos gyerek-sziluett és pára-tenyérnyom az óvodai ablakban; Badacsonyban ellenfényes naplemente és szóló homokvár katicával.
- **Bleibe vállalati humor és 16. emlék-ikon (`src/minigames.js`):** `BLEIBE VERBUNDEN` poszter, `BLEIBE SATT` kantin, magától játszó `BLEIBE KIND` csocsószoba, és játszható **Bleibe Akadémia** kötelező oktatás (Sonka Ottó & Compli Andi → `b1eibe.hu` adathalászat / Horgász Huba → Lángos Lajos tűzvédelem → **Bubi** oklevél a `ham` emlék-ikonnal).

## 2c. v10 — Alapjaiból újragondolt natív 320×180 változat

A v9 elutasítása után teljes újragondolás készült a főág jegyzeteihez (`origin/claude/jegyzet-dontesek-naplo`, `docs/PROJEKT.md`, `docs/kepi-irany.md`, `docs/fejezetek/00..06`, `docs/csaladi-dinamika-javaslat.md`, `.claude/skills/krindzs-kritikus/SKILL.md`) igazítva, saját hangon és két új összekötő mechanikával:

- **Natív `320×180` festői pixelart (`tools/render_art.py`):** 25 jelenet-/előtérréteg és 12 `3/4`-es sprite lap, fekete kontúr és globális zajpöttyök nélkül, mély indigó/szilva árnyékokkal, egyfényforrásos meleg ragyogással (`warm_pool`), ágas fákkal, lapos felhősávokkal és szigorúan ablakba vágott felhőkkel/esővel.
- **Anti-cringe (`krindzs-kritikus`):** nulla állandó HUD-sáv, nulla `+` célkereszt, nulla emlék-csík, nulla pontszám/XP/szikra/kombó. A konfetti, a „Szintet léptél” és **Bubi** kizárólag a Bleibe Akadémia halottkomoly céges tananyagaiban él (`src/bleibe.js`, *we beliBE in you*).
- **Két saját összekötő mechanika:**
  1. **`A fogyó félmondatok` (`state.swallowed`):** a gyerekkori elhallgatott pillanatok később láthatóan elhalványítják, összehúzzák vagy eltüntetik a határozott félmondat-válaszokat a `nyaralo`, a `nemet` és a `level` jelenetekben.
  2. **`A saját árnyék` (`state.drawing`):** a használt holland gép 3 lemeze közül a `RAJZ.PRG` valódi `32×24`-es 5 színű rajzprogram; a játékos pontos rajza bekeretezve lóg a záró `este_otthon.png` falán, miközben Terrence teát tölt, és Bluem saját, szarvtalan árnyéka szinkronban mozog vele.
- **Teljes ív (`src/ch1.js`, `src/intermezzo.js`, `src/ch2.js`, `src/ch3.js`, `src/dancer.js`, `src/bleibe.js`, `src/audio.js`, `src/engine.js`):** Kantin (előtéri asztal + kerek uborkaszeletek + FranChia match-cut) → `FranChia` hátul (←/→ nézelődés, letörölhető párás bal ablak, Kossuth rádió, szendvics) → görgethető `FLIDA` (`480×180`, ázott kóbor kutya, Szócetlik, 6 egyforma tégely, őr) → Óvoda udvar (hátulnézeti rakétamászás, ablakban álló gyerek, sarki néni) + Óvoda + Konyha (mindig lejátszódik, falhoz állított szarvas anyaárnyék) → `BOMIDO` (pult mögötti eladó, krém-eldörzsölés) → Lift + ellenfényes `halasbode` (hosszú stégárnyékok, kóstoló) + cellás `homokvar` (200 oszlopos homok + katica) + `folyoso` (tükörkép) → `nyaralo` (fogyó félmondat) → `puszta` (ugrós póni + fekete puli) → `nemet` hívás → `level` (3× Bleibe Akadémia, `ablak_tenger` délibáb, 6 felálló kolléga) → `tanc` (csontváz-táncosok, vágott tükörkép, Anyu az ajtóban) → `fius` (valódi `80×52` 5 színű CRT platformer → éjszakai kocsiablak háztetőkkel) → `tabor` & `szolo` (szöveges hint nélküli sötétítés, filmkép, 10→26 éves Bluem hajszín-idővonal a balett-árnyék előtt) → `gep` & `este_otthon`.
- **Tipográfia és buborékok (`src/engine.js`):** pont nélküli `ı` az `í`-hez, lejjebb húzott magyar ékezetek, 2 px magas dupla ékezet (`ő`/`ű`), `&`/`_` karakterek, a beszélő feje fölé rögzített szövegbuborékok és az ablakkeretre vágott eső.
- **14 pontos jelenetválasztó és kétnyelvűség (`src/main.js`, `src/text.js`):** `HU / EN` váltó, szünetmenü (`Esc`), eljárási `torna` és `szolo` WebAudio zene.

## 2d. v11 — 480×270 részletgazdag festői környezetek és 1,5× artikulált sprite-ok

A v10 visszajelzése alapján mind a környezetek, mind a karakterek jelentősen részletesebb rajzolatot kaptak, a teljes játékmenet, a hitboxok és a `krindzs-kritikus` visszafogottság változatlanul hagyása mellett:

- **`480×270` fizikai vászon a `320×180` logikai világ felett (`src/engine.js`, `src/index.html`):** a hátterek, az előterek, az árnyékok, a táncosok (`src/dancer.js`) és a szövegek natív `480×270`-es 1:1 pixelekben rajzolódnak (`PW = 480, PH = 270, S = 1.5`), miközben a mozgás, a kattintási zónák és a logika továbbra is `320×180`-ban élnek.
- **Gazdagabb festői környezetek (`tools/render_art.py`):** 26 `480×270`-es jelenet-/előtérréteg (köztük az új `kantin_table_fg.png` szalvétával, villával és vizespohárral, amely mögött Bluem természetesen ül), finomított téglafalak, redőzött függönyök, csemperácsok, faerek, cserepes növények, ágas fák, nedves perspektivikus járda kőszegéllyel és ablak-visszatükröződéssel a `FLIDA` előtt, valamint részletesebb háttérvendégek a kantinban és strandolók a homokvárnál.
- **1,5× artikulált `SpriteBuf` karakterek (`tools/render_art.py`):** 12 `1.5×` felbontású sprite lap testrészenkénti árnyékolással (4 tónusú lépcsők, belső takarás, hajlított végtagok, gallérok, hajtincsek, lágy profil, cipők, fekete külső körvonal nélkül).
- **Natív `5×7` pixel betűtípus és fényjavítások (`src/engine.js`, `src/ch1.js`):** külön lebegő ékezetű `ü`/`ö`/`ä` és `í` karakterek, a fejtetőhöz horgonyzott démon-árny szarvak (`_getSil` felső pixel keresés), a felső testrészre vágott finomabb szobai élfény, a `konyha` felső ablaküvegére vágott eső, az `ÓVODA` felirat ékezete és a folyamatos `272×128`-as ablakpára-törlés a `FranChia` bal ablakában.

## 3. Újraépítés

```bash
python3 tools/render_art.py
python3 tools/build_singlefile.py
```

A kész, külső függőség nélküli játék: `dist/index.html` (`672,8 KB`). A vizuális ellenőrző szkript: `tools/verify_v10.py`.
