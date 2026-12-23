# Seagarden Street — projektleírás

**Állapot (2026-12-23):** induló. Kód még nincs. Megvan a sztori alapanyaga, és Virág jegyzete alapján eldőlt a műfaj, a keret és a motor (lásd: Döntések).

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
  - *Mágikus realizmus*: a korok egymásba csúsznak. Ugyanaz a helyszín 1987-ben és a jelenben is létezik, más palettával. Rádió nincs (az az Oxenfree saját eszköze), glitch-effekt sincs.
  - *Mozgás*: könnyű platformozás (háztetők, vezetékek), nem metroidvania.
  - *Kimarad*: gyűjtögetés a gyűjtés kedvéért, pontszám, öncélú minijáték.
- **Hatások:** Oxenfree (a misztikuma), Twin Peaks, Gilmore Girls.
- **Főhős:** Bluem. A felnőtt Bluem már szerepel a Plum Street Elevenben, ő a referencia.
- **Időkeret:** 1987-ben indul, amikor Bluem kb. 3 éves és kiscsoportos az oviban, és a jelenig tart. Vannak jelenkori jelenetek is. Lehet fejezetekre bontani.
- **Nyelv:** két teljes értékű változat, angol (hiteles észak-amerikai angol) és magyar (élő, kortárs magyar). Mindkettőn végig lehet játszani. A magyar nem fordítás, hanem eleve így megírt szöveg.
- **Motor:** Godot.
- **Nem saját kártyák:** kimaradnak (Virág, 2026-12-23). A saját anyag a gerinc, és Virág még ír hozzá.
- **Rajzok:** Virág nem minden rajzot ad, hanem erős referenciát az egészhez (Asepriteban vagy REXPaintben, vegyes tempóban). A világ ezek alapján bővül, a többi grafika ehhez igazodik. A felnőtt Bluem referenciája a Plum Street repóban van: `godot-port/huntazia/assets/art/` (csak olvasható).

## Nyitott kérdések

1. **[Virág]** Mi csúszik át a korok között, és hol: melyik helyszín, mondat, illat, tárgy. Ezt nem találjuk ki helyetted.
2. **[Közös]** A sztori mely része hordozza a játékot, és hogyan oszlik fejezetekre 1987-től a jelenig.
3. **[Virág]** Mi érvényes a krindzs-mércéből erre a projektre (lásd `CLAUDE.md`). A mágikus realizmus és a misztikum miatt most fontosabb, mint eddig.
4. **[Közös]** Cím. A „Seagarden Street” a repó neve, lehet a játéké is.
5. **[Közös]** Godot-verzió: a Plum Street 4.7.2-je, vagy újabb.

## Kapcsolódó projektek

- **Plum Street Eleven:** `kveleo-web/PaprikaCombat-Repo`.
- **Fondit** (pixeles betűszerkesztő): `kveleo-web/fondit`. A Plum Street betűkészlete ezzel készült.
- **Suundz** (böngészős hangstúdió, a játékzenékhez): `kveleo-web/suundz`.
