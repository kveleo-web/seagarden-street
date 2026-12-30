# Seagarden Street — projektleírás

**Mi ez a játék (Virág, 2026-12-25):** izgalmas point and click adventure egy egyszerű élet nehéz lelki kalandjairól. Egy egyke, vidéki, a rendszerváltás előtt született lány felnő, és Budapesten él: szerelmi, szociális és munkahelyi kudarcokkal és sikerekkel. Az élmények mögött cPTSD és autizmus áll, de a játék ezt sosem mondja ki: nincs rá szó, célzás, magyarázat. Az érzékelés és a helyzetek mondják el (mit hall, mi túl hangos vagy túl színes, mit nem ért a többiek közt, mi marad benne).

**Állapot (2026-12-23):** a Godot 4.8-projekt elindult (`game/`). Az első darab az 1. fejezet átcsúszása (uborka, tavacska, szélvédő, elbóbiskolás) Virág három rajzából. Előnézet artifactként: https://claude.ai/artifact/3QDuxAraezcAvh6zptaEVb

## Honnan jön

A Plum Street Eleven egy vallomásos, kártyás életút-játék Godotban (Reigns-szerű húzás: két gomb, két irány). Három életszakaszon át egy nő élete jelenik meg benne, egy kisvárosi tanárcsaládból Pestig. Minden döntés arról szól, hogy kimondod vagy lenyeled. A felnőttkor gerince a Bence-szál, nyolc kártyával és három befejezéssel.

Virág ugyanebből a sztoriból akar egy másik játékot csinálni, olyan játékmenettel, amilyet gyakran és szívesen játszik. A Plum Street Eleven közben megmarad.

- A sztori a kártyák alapján: `docs/sztori-a-kartyakbol.md`. Ebben szakaszonként vannak a jelenetek, a Bence-szál, a befejezések és a visszatérő motívumok, valamint az, hogy melyik kártya nem Virág saját története.
- A forrás: `kveleo-web/PaprikaCombat-Repo`, ág `main-m4dcec`. A kártyák a `godot-port/huntazia/data/cards.json` fájlban vannak, a Plum Street leírása a `docs/PROJEKT.md`-ben.

## Döntések

Forrás: Virág jegyzete, `docs/jegyzetek/2026-12-23-virag.md`.

- **Műfaj:** sétálós-nyomozós pixelart játék, jó adag mágikus realizmussal és festőiséggel.
- **Haladás:** a szabad haladás érzetét adja, de nem lehet nagyon hely- és erőforrásigényes. Lehet platformer jellegű (mint a Magical Delicacy), vagy csak platformer-szerű (mint a Night in the Woods vagy a Janitor Bleeds). Semmit nem másolunk.
- **Játékmenet-alap (kiindulás, 2026-12-23):**
  - *Szerkezet* a Night in the Woods mintájára: oldalnézet, kevés helyszín, fejezetek napokra bontva. Minden nap mások érhetők el, mindenkivel nem lehet találkozni.
  - *Párbeszéd* az Oxenfree mintájára: séta közben beszélgetsz, a válaszok időre jelennek meg. Ha nem választasz, lenyelted. A játék csendben gyűjti, nem számol látványosan és nem ítél (a Plum Street „kimondod vagy lenyeled” logikája).
  - *Mágikus realizmus*: a korok egymásba csúsznak. Ugyanaz a helyszín 1988-ban és a jelenben is létezik, más palettával. Rádió nincs (az az Oxenfree saját eszköze), glitch-effekt sincs.
  - *Mozgás*: könnyű platformozás (háztetők, vezetékek), nem metroidvania.
  - *Kimarad*: gyűjtögetés a gyűjtés kedvéért, pontszám, öncélú minijáték.
- **Fejezetszerkezet (2026-12-23):** a jelen a keret: Bluem 42 évesen, a munka napjai (lásd: Jelenkori vonal). Minden fejezet egy jelenkori nap, és ezen belül egy visszaemlékezés egy korábbi korba. A fejezet választásokkal oldódik fel. Ezek határozzák meg, mi lehetséges a következő jelenkori napon és a következő visszaemlékezés feloldásában.
  - Fejezetek (kb. időrendben): 1988, ovi (FLIDA, Oberpullendorf) → gyerekkor a rendszerváltás körül → kamaszkor → a tánc és vége, aztán a grafika → jelen, a jelenkori vonal végével és Virág új befejezéseivel.
  - A választások hatása abban látszik, mi lehetséges (ki van ott, melyik válasz érhető el), nem pontszámban vagy kimondott tanulságban. A jelenkori Bluem nem kommentálja a múltat.
  - A múlt változhat (Virág, 2026-12-23): ha egy visszaemlékezésben kimondod, amit akkor lenyeltél, attól másképp alakul a jelen. A változás nem javít meg mindent, ára van, és az eredeti változat (Virág saját története) is ott marad lejátszható útként.
  - **Minden jelenkori nap hétfő (Virág, 2026-12-23).** Az eddigiek őszi hétfők.
  - **Intermezzók (Virág, 2026-12-23):** a fejezetek között lehetnek választás nélküli, animált emlékképek, amelyek a játékost „bealtatják”. Az első: a badacsonyi halasbódé, 1987, egy túlzsúfolt liftből indítva (`docs/fejezetek/02-intermezzo-halasbode-1987.md`).
  - **Megmutatjuk, nem meséljük el (Virág, 2026-12-23):** a választások következménye mindig a szereplők cselekvésében látszik, soha nem kiírt szövegben. Például az 1. fejezet után a jelenkori drogériában Bluem vagy nyugodtan kipróbálja a tesztert, vagy hozzá sem nyúl, és gyorsan kimegy.
  - A fejezetek nem ágaznak szét teljesen. A választások állapotként mennek tovább, hogy a munka kezelhető maradjon.
- **Jelenkori vonal (Virág, 2026-12-23):** a keret az AI, nem a kollégák. Az AI mindenki munkáját veszélyezteti, nem a „Bencék” és a „vak menedzserek” miatt, hanem mert a fejlődést nem lehet megállítani, és senki nem akar visszamenni a startmezőre.
  - Nincs egy ellenfél. Több kolléga-figura van (átnevezve, felismerhetetlenül), mindegyik máshogy reagál a változásra.
  - Kiindulás (Virág, 2026-12-23): a Plum Street figurái (Viki, Asztrid, Edit és a többiek; a Plum Street Dórája és Editje egy személy), a felismerhető részleteik átírva. Bluem barátja Jöttment (a saját grafikusi márkaneve). Poggel, a streamer, Jöttment ismerőse. Neki készült a középkori macskás mörcs, ami a grafikus éveket idézi vissza. A figurák részletei: `docs/szereplok.md`.
  - Bluem maga is használja az AI-t. Ez nem tanulság, csak látszik, mit csinál.
  - A Plum Street három befejezése (Partner, Kilépés, Pszichiátria) nem jön át. Virág újakat ír.
  - Kiselőadás az AI-ról, „gonosz AI” vagy „gonosz cég” nincs (krindzs-szűrő).
- **Hatások:** Oxenfree (a misztikuma), Twin Peaks, Gilmore Girls.
- **Főhős:** Bluem. A felnőtt Bluem már szerepel a Plum Street Elevenben, ő a referencia.
- **Időkeret:** 1988-ban indul, ovis korban, és a jelenig tart. (Virág eredeti jegyzetében 1987 állt. 2026-12-23-án úgy döntött, hogy 1988, mert akkor már jobban a tudatánál volt.) Vannak jelenkori jelenetek is. Lehet fejezetekre bontani.
- **Nyelv:** két teljes értékű változat, angol (hiteles észak-amerikai angol) és magyar (élő, kortárs magyar). Mindkettőn végig lehet játszani. A magyar nem fordítás, hanem eleve így megírt szöveg.
- **Cím (Virág, 2026-12-23):** Sea Garden, a magyar változatban is. A repó neve marad `seagarden-street`. A cím abból jön, hogy Virág szereti a tengert. Lesz benne sok víz, uborka, és kék meg zöld színek, de ezek nem vezérmotívumok: ott vannak, de nem viszik a történetet, és nem kell mindenhol jelenteniük valamit.
- **Képernyő (Virág, 2026-12-23):** teljes, normál asztali képernyő, 16:9.
- **Alapfelbontás (Virág, 2026-12-23):** 480×270, egész számú nagyítással (1080p-n 4x, 1440p-n 6x, 4K-n 8x). Figuramagasság Virág rajzai szerint (2026-12-24): felnőtt Bluem 62 px (32×64-es vásznon), ovis Bluem 37 px (24×40-es vásznon). Az érzés a testtartásban és a mozdulatban látszik, nem az arcon. A kulcspillanatokban lehetnek egész képernyős közeli képek ugyanebben a rácsban. A Plum Street felnőtt Bluemje (277×562) referencia, a Seagardenben kisebbre kell újrarajzolni. Méretezési lap Virágnak (artifact): https://claude.ai/artifact/8LJvQoYE2EjHmUZv1frxF2
- **Motor (Virág, 2026-12-23):** Godot 4.8 (stabil: 2026-12-10), Compatibility rendererrel, mert ez a legkönnyebb, és a pixelartos 2D-hez elég. Ha kijön a 4.8.1, átállunk rá. A Plum Street 4.7.2-es kódja és eszközei átvehetők, kisebb igazítással.
- **Látvány, rövidlátás (Virág, 2026-12-23):** Bluem rövidlátó, és ezt nem mondjuk ki, hanem látszik: a távoli dolgok elmosódnak, kevesebb rajtuk a részlet és a szín, pixelartosan, blur-szűrő nélkül. Ez felnőttkorig megmarad, és ez adja a játék festőiségét. A jelenben is így van: Virág lézeres szemműtétje (2003 körül, kb. 19 évesen) óta a szeme megint romlott. Nyitott: legyen-e a játékban éles látású szakasz a műtét után.
- **Előnézet (Virág, 2026-12-23):** a Godot-projekt elindulása után Claude böngészős exportot készít, és artifactként teszi ki, hogy Virág itt, a chatben nézhesse. Előtte külön webes előnézet nem készül, és párhuzamos webes változat sem.
- **Kitalált nevek:** FLIDA (drogérialánc), BOMIDO, Möblus és AMPHLEURA (parfüm- és kozmetikumboltok; az AMPHLEURA későbbi utazásoknál kap szerepet, a FLIDA tábláján ezért FLIDA áll, Virág, 2026-12-30), FranChia (autómárka, a család régi autója), Wuggle (keresőmotor). Valódi cégnév nem kerül a repóba.
- **Krindzs-mérce:** Virág döntései a `CLAUDE.md`-ben (színek, humor, mágikus jelenségek, nyelv).
- **Nem saját kártyák:** kimaradnak (Virág, 2026-12-23). A saját anyag a gerinc, és Virág még ír hozzá.
- **Rajzok (Virág, 2026-12-24):** Virág csak stílusreferenciát ad: a felnőtt és az ovis Bluemet, meg az átcsúszás három képét (uborka, tavacska, szélvédő). Ezek a játékba is bekerülnek. Minden más grafikát Claude készít ebben a stílusban, Virág legfeljebb később belenyúl. Virág nem akar elakadni a rajzolásban. Virág engedélyével (2026-12-24) Claude a referenciafigurákat is átrajzolhatja, ha kell („nyugodtan rajzold át a figurát, a ruháját is”). A felnőtt Bluem így átrajzolva normális arányokkal: `game/art/szereplok/bluem_felnott_2.png`. Virág rajza referenciaként megmarad. A rövidlátás-lágyítás egyelőre nincs a képekbe égetve, mert a tárgyaknak élesnek kell lenniük. Claude javaslata: legyen külön, fölé tehető réteg, jelenetenként adagolva. Erről Virág még nem döntött.
- **Testek a nagy képeken (Virág, 2026-12-24):** a teljes felbontású (480×270-es) képeken a testek mindig arányosak, a pixelart keretein belül életszerűek és anatómiailag elfogadhatók. A fej, a fül, az orr és a nyak egy formát alkot: semmi sem lebeg külön. Ami a valóságban takarásban van (például az első ülés mögött a test), az a képen is takarásban marad. A formák fényt és árnyékot kapnak, nem lapos foltok.
- **Hangulat-mérce (Virág, 2026-12-24):** a szélvédős kép hangulata „rásülhetne az egész játékra”, de nem a színei, hanem a hangulata. Virág referenciája egy másik játék koncepcióképe volt. Abból csak a módszert vesszük át, a képet, a figurákat és a kompozíciót nem. A mérce: (1) légperspektíva lépcsőkben: a távol két-három lapos, egyre halványabb sziluettréteg, elmosás nélkül; (2) szűk értéktartomány, a sötét csak elöl; (3) egy kiemelés képenként (a szélvédőn a féklámpa, a kantinban az uborka zöldje); (4) kicsi figura, sok csendes tér; (5) részlet csak az előtérben; (6) ahol víz vagy vizes felület van, halk, megtört tükröződés. Minden kép a saját színeivel marad. A „miszticizáló” körben minden képet ehhez mérünk.
- **Claude feladata a látványban (Virág, 2026-12-23):** Virág rajzai köré olyan környezetet építeni, amely egy átlagos játékosnak is élvezhető és érthető, mégis művészi és festői, és nem nagyon erőforrásigényes. Ehhez: a közel mindig olvasható (tiszta sziluett, egyértelmű, mivel lehet kezdeni valamit), a festőiség a távolban és a hangulatban él (lásd rövidlátás), UI-villogás és felugró ablak nélkül. A felnőtt Bluem referenciája a Plum Street repóban van: `godot-port/huntazia/assets/art/` (csak olvasható).

## Nyitott kérdések

1. **[Virág]** Mi csúszik át a korok között, és hol: melyik helyszín, mondat, illat, tárgy. Ezt nem találjuk ki helyetted. (Az 1. fejezetnél megvan: stressz, uborkasaláta, lásd `docs/fejezetek/01-ovi-1988.md`.)
2. **[Virág]** Hiányzó anyag a fejezetekhez: a Pestre költözés és a germanisztika évei, a grafika öt éve. (Az 1. fejezethez van anyag: `docs/jegyzetek/2026-12-23-virag-2.md`.)
3. **[Virág]** A jelenkori vonal anyaga: a többi hétfő és az új befejezések. (A kolléga-figurák megvannak: `docs/szereplok.md`.)

## Kapcsolódó projektek

- **Plum Street Eleven:** `kveleo-web/PaprikaCombat-Repo`.
- **Fondit** (pixeles betűszerkesztő): `kveleo-web/fondit`. A Plum Street betűkészlete ezzel készült.
- **Suundz** (böngészős hangstúdió, a játékzenékhez): `kveleo-web/suundz`.
