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
  - `game/art/szereplok/`: a figurák (`bluem_felnott.png` 32×64 Virág rajza, `bluem_felnott_2.png` 32×64 átrajzolva, `bluem_ovis.png` 24×40)
  - `game/art/kantin/`: a kantinjelenet (`hatter.png`, `asztal.png`, `bluem_ul_0..2.png`)..
  - `game/scenes/`, `game/scripts/`, `game/shaders/`: jelenetek, scriptek, shaderek. A fő jelenet a `jatek.tscn`: címkép, menü és az 1. fejezet sorrendje. A `nyitany_01.tscn` a régi, önálló nyitány-előnézet.
  - `game/tools/export_web.sh`: böngészős export artifacthoz.
  - `game/art/fejezet1/`: az 1. fejezet hátterei (FLIDA, ovi, konyha, pláza két rétegben, az autós kép tája és kocsija külön) és figuralapjai (`*.png` + `*.tres` SpriteFrames).
  - `game/hang/`: halk, szintetizált hangok; a forrásuk a `game/tools/hangok.py`.
  - `game/tools/atszinez.py`: a meglévő figuralapokból átszínezéssel új szereplőket készít (felnőtt Bluem, óvónő, ovis gyerekek).
  - `game/tools/bluem_rajz.py`: az álló Bluem (az ülő képek forrása a Pixelwright `bluem_ul` sprite-ja), pixelenként és újragenerálhatóan rajzolva.
  - `game/art/kantin/`: a kantin háttere (`hatter.png`) és Bluem asztala (`asztal.png`). A forrásuk a Pixelwright „Sea Garden” projektjének `kantin_hatter` és `kantin_asztal` sprite-ja, rétegekkel.
  - `game/art/atcsuszas_pa/`: az átcsúszás pixelart képei (uborka, tavacska, szelvedo) és a hozzájuk tartozó `*_folt.png` és `*_sorrend.png` térképek. A tavacska és a szélvédő forrása a Pixelwright „Sea Garden” projektje (sprite-ok rétegekkel), innen PNG-ként exportálva.
  - `game/tools/kep_uborka.py`: az uborka-közelit rajzolja pixelartként, a kimenete a `game/art/atcsuszas_pa/uborka.png`.
  - `game/tools/rajzolasi_sorrend.py`: egy rajzból elkészíti az átcsúszás segédképeit (`*_sorrend.png`, `*_folt.png`), ezek a rajz mellett vannak a `game/art/`-ban.
  - A `game/.godot/` (Godot gyorsítótára) és az exportok nem kerülnek a repóba. Az exportok a scratchpadbe mennek.
- `docs/probak/`: képi próbák nézőképei Virágnak, nem a játék assetjei.
