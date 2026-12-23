# Seagarden Street — projektleírás

**Állapot (2026-12-23):** induló. Kód még nincs, csak a sztori alapanyaga.

## Honnan jön

A Plum Street Eleven egy vallomásos, kártyás életút-játék Godotban (Reigns-szerű húzás: két gomb, két irány). Három életszakaszon át egy nő élete jelenik meg benne, egy kisvárosi tanárcsaládból Pestig. Minden döntés arról szól, hogy kimondod vagy lenyeled. A felnőttkor gerince a Bence-szál, nyolc kártyával és három befejezéssel.

Virág ugyanebből a sztoriból akar egy másik játékot csinálni, olyan játékmenettel, amilyet gyakran és szívesen játszik. A Plum Street Eleven közben megmarad.

- A sztori a kártyák alapján: `docs/sztori-a-kartyakbol.md`. Ebben szakaszonként vannak a jelenetek, a Bence-szál, a befejezések és a visszatérő motívumok, valamint az, hogy melyik kártya nem Virág saját története.
- A forrás: `kveleo-web/PaprikaCombat-Repo`, ág `main-m4dcec`. A kártyák a `godot-port/huntazia/data/cards.json` fájlban vannak, a Plum Street leírása a `docs/PROJEKT.md`-ben.

## Első lépések (nyitott)

1. **[Virág]** Mely játékmenet-irányok „feszítenek”? Milyen játékokat játszol gyakran? Nevezz meg pár konkrét címet és azt, mit szeretsz bennük.
2. **[Közös]** Ebből egy-két irány kiválasztása, és hogy a sztori mely része hordozza (például a teljes életút, csak egy szakasz, csak a Bence-szál, vagy a motívumok).
3. **[Közös]** Motor: maradjon-e Godot 4.7.2 (a Plum Streetből átvehető a tudás és néhány eszköz), vagy más.
4. **[Virág]** Mi érvényes a krindzs-mércéből erre a projektre (lásd `CLAUDE.md`).
5. **[Közös]** Cím. A „Seagarden Street” a repó neve, lehet a játéké is.

## Kapcsolódó projektek

- **Plum Street Eleven:** `kveleo-web/PaprikaCombat-Repo`.
- **Fondit** (pixeles betűszerkesztő): `kveleo-web/fondit`. A Plum Street betűkészlete ezzel készült.
- **Suundz** (böngészős hangstúdió, a játékzenékhez): `kveleo-web/suundz`.
