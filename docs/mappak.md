# Mapparend

- `CLAUDE.md`: munkaszabályok.
- `README.md`: rövid belépő.
- `docs/PROJEKT.md`: leírás, állapot, döntések, nyitott kérdések.
- `docs/sztori-a-kartyakbol.md`: a sztori alapanyaga a Plum Street kártyáiból.
- `docs/jegyzetek/`: Virág jegyzetei szó szerint, dátummal a fájlnévben (`ÉÉÉÉ-HH-NN-virag.md`). Ezekhez utólag nem nyúlunk, legfeljebb kiegészítés kerül a tetejükre.
- `docs/fejezetek/`: fejezetenként és intermezzónként egy lap, játékbeli sorrendben számozva (`01-ovi-1988.md`, `02-intermezzo-halasbode-1987.md` stb.): Virág anyaga, a feloldások, a következmények, a nyitott kérdések. A javaslatok jelölve vannak.
- `docs/szereplok.md`: a szereplők Virág anyagából (név, szerep, mit csinál). Munkajegyzet, nem játékszöveg.
- `docs/naplo.md`: minden változás egy bejegyzéssel (mit, miért, nyom, ellenőrzés).
- `docs/mappak.md`: ez a fájl. Új mappánál frissül.
- `art/referencia/`: Virág rajzai, dátummal a fájlnévben (`ÉÉÉÉ-HH-NN-tárgy.png`). Változatlanul tároljuk őket. Ami játékba kerül, annak a Godot-projektben lesz a helye.
- `.claude/skills/`: projekt-skillek (például a `krindzs-kritikus`).

- `game/`: a Godot 4.8-projekt (`project.godot`, 480×270, Compatibility renderer).
  - `game/art/`: a játékba került képek (Virág rajzai az `art/referencia/`-ból másolva).
  - `game/art/szereplok/`: a figurák (`bluem_felnott.png` 32×64, `bluem_ovis.png` 24×40).
  - `game/scenes/`, `game/scripts/`, `game/shaders/`: jelenetek, scriptek, shaderek.
  - `game/tools/export_web.sh`: böngészős export artifacthoz.
  - `game/tools/rajzolasi_sorrend.py`: egy rajzból elkészíti az átcsúszás segédképeit (`*_sorrend.png`, `*_folt.png`), ezek a rajz mellett vannak a `game/art/`-ban.
  - A `game/.godot/` (Godot gyorsítótára) és az exportok nem kerülnek a repóba. Az exportok a scratchpadbe mennek.
