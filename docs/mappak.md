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

- `game/`: a Godot 4.8-projekt (`project.godot`, 480×270-es világ a képernyő valódi felbontásán rajzolva, Compatibility renderer).
  - `game/art/`: a játékba került képek (Virág rajzai az `art/referencia/`-ból másolva).
  - `game/art/szereplok/`: a figurák (`bluem_felnott.png` 32×64 Virág rajza, `bluem_felnott_2.png` 32×64 átrajzolva, `bluem_ovis.png` 24×40)
  - `game/art/kantin/`: a kantinjelenet (`kantin_uj.png`, `kantin_asztal.png`, `bluem_ul_0..2.png`)..
  - `game/scenes/`, `game/scripts/`, `game/shaders/`: jelenetek, scriptek, shaderek. Az átcsúszás a `game/scripts/ablak.gd` (kantin ablaka → szélvédő, ablaktörlő). A fő jelenet a `jatek.tscn`: címkép, menü és az 1. fejezet sorrendje. A `nyitany_01.tscn` a régi, önálló nyitány-előnézet.
  - `game/tools/export_web.sh`: böngészős export artifacthoz.
  - `game/art/fejezet1/`: az 1. fejezet hátterei (FLIDA, ovi, konyha, pláza két rétegben) és figuralapjai (`*.png` + `*.tres` SpriteFrames).
  - `game/art/auto/`: a FranChia belülről és kívülről (szélvédő tisztán és esőben, a család hátulról, oldalablak, esti táj, határ, kocsi). Forrás: `game/tools/kocsi_elol.py` (szélvédő, eső, oldalablak, táj); a határ: Pixelwright. A hűtőn lévő prospektus: `game/art/fejezet1/prospektus.png`.
  - A kocsi alakjai (2026-12-29 óta): `game/tools/kocsi_kozel.py` (papa, nagyi a tányérral és az őr közelről, Virág GPT-rajzairól; a lapok maguk nincsenek a repóban), `auto_tarko.py` (a család hátulról, a visszapillantó), `auto_feny.py` (a kinti fény maszkjai), `szorny_kozel.py` (szörny és őr az ablaknál). Hogy minden egy képpontméretű-e: `racs_mero.py`.
  - `game/hang/`: halk, szintetizált hangok; a forrásuk a `game/tools/hangok.py`.
  - `game/scripts/mondat.gd`: a félmondat-választás (kezdés, aztán befejezés; mások szavai kiszorítják a sajátot); `game/scripts/vitrin.gd`: a FLIDA krémes vitrinje közelről.
  - `game/scripts/szo.gd`: a hallott szavak papírfecnijei: gyűjtés, kimondás vagy lenyelés (a hatásuk a `haz.gd`-ben).
  - `game/tools/festo.py`: közös festőkészlet (anyag, tónus, fény, dither). `game/tools/konyha_fest.py`: az otthoni konyha.
  - `game/tools/fenyek.py`: fény és hangulat a háttereken, a `*_rajz.png` fájlokból.
  - Az 1. fejezet tíz figurája (`game/art/fejezet1/*.png`) kézi rajz a Pixelwrightban, a „Sea Garden” projekt „… (kézi)” karakterei. Exportálás png-frames-ként, a képkockák sorrendje: séta 11, állás 2, nyúlás 6 (őr és gyerekek: séta 11, állás 2).
  - `game/tools/figurak.py`: a régi csontváz-generátor, már csak mintának. Csak `--felulir` kapcsolóval ír, mert felülírná a kézi rajzokat. Az `atszinez.py`, a `formak.py` és a `fejek.py` sem kell már.
  - `game/tools/figura_lapok.py`: a Pixelwright `figurak_uj` lapjából kivágja a járó figurákat és az ülő Bluemet, és ellenőrzi, hogy semmi sem válik le a testről.
  - `game/tools/formak.py`: más sziluett a sablonfiguráknak (köpenyruha, hosszú kabát, kislányruha). `game/tools/kornyezet_javit.py`: konyhai függöny, plázaplakát.
  - `game/tools/fejek.py`: fejrészletek a sablonfigurákra (konty, sapka, kalap, copf), az `atszinez.py` után fut. `game/tools/flida_javit.py`, `game/tools/ovi_javit.py`: javítókör a hátereken, az `*_alap.png` eredetikből.
  - `game/tools/auto_esos.py`: az autós kép esős borúra festve; a naplementés eredeti: `*_naplemente.png`.
  - `game/tools/atszinez.py`: a meglévő figuralapokból átszínezéssel új szereplőket készít (felnőtt Bluem, óvónő, ovis gyerekek).
  - `game/tools/bluem_rajz.py`: az álló Bluem (az ülő képek forrása a Pixelwright `bluem_ul` sprite-ja), pixelenként és újragenerálhatóan rajzolva.
  - `game/art/kantin/`: a kantin háttere (`kantin_uj.png`) és Bluem asztala (`kantin_asztal.png`). A forrásuk a Pixelwright „Sea Garden” projektjének `kantin_uj` és `kantin_asztal_uj` sprite-ja.
  - `game/art/atcsuszas_pa/`: az átcsúszás pixelart képei (uborka, tavacska, szelvedo) és a hozzájuk tartozó `*_folt.png` és `*_sorrend.png` térképek. A tavacska és a szélvédő forrása a Pixelwright „Sea Garden” projektje (sprite-ok rétegekkel), innen PNG-ként exportálva.
  - `game/tools/kep_uborka.py`: az uborka-közelit rajzolja pixelartként, a kimenete a `game/art/atcsuszas_pa/uborka.png`.
  - `game/tools/rajzolasi_sorrend.py`: egy rajzból elkészíti az átcsúszás segédképeit (`*_sorrend.png`, `*_folt.png`), ezek a rajz mellett vannak a `game/art/`-ban.
  - A `game/.godot/` (Godot gyorsítótára) és az exportok nem kerülnek a repóba. Az exportok a scratchpadbe mennek.
- `docs/probak/`: képi próbák nézőképei Virágnak, nem a játék assetjei.
- `game/tools/talpra.py`: a figuralapok talpra állítása (minden képkocka alja egy sorba). `game/scripts/arnyek.gd`: árnyék a figurák talpa alatt.
- `game/tools/lagyit.py`: a fekete körvonalat a szomszédos szín sötétebb árnyalatára cseréli (minden új export után, a `talpra.py` után futtatandó).
- `game/tools/kontur_nelkul.py`: a `lagyit.py` után fut, és teljesen kiveszi a körvonalat.
- `game/art/dupla/` + `game/scripts/dupla.gd`: a kétszeres nagyítás külön megrajzolt képei, a kis képpel azonos néven. Ha egy kis kép változik, a párját is újra kell rajzolni: `tools/figura_dupla.py` (figurák), `haz_nagy.py`, `haz_nagy_kint.py` (ház, udvar, állatok), `szoba_nagy.py` (padlásszoba, Bécs, poszterek).
- `game/tools/kantin_fejek.py`: a kantin hátsó vendégeinek feje; utána `vendeg_fejek.py`.
- `game/tools/figurak.js` + `game/tools/figura_lapok.py`: az összes figura (kicsi, nagy, ülő, létrán mászó, démonból emberré váló) rajzolása és lapokra vágása (`node tools/figurak.js /tmp/f.json && python3 tools/figura_lapok.py /tmp/f.json`).
- `game/art/bolt/`, `game/scripts/bolt.gd`, `krem.gd`: a BOMIDO belül és a krém elkenése.
- `game/art/intermezzo/`, `game/scripts/lift.gd`, `halasbode.gd`, `folyoso.gd`: az 1987-es közjáték és a kerete. A lift belseje közelről `lift_bent.png`, a hozzá való nagy alakok `art/fejezet1/*_kozel.png` (`tools/figurak.js`).
- `docs/csaladi-dinamika-javaslat.md`: javaslat a családi dinamikához. `docs/kepi-irany.md`: a képi irány az egész játékhoz, Virág referenciái alapján. `game/shaders/ellenfeny.gdshader`: ellenfény a halasbódénál.
- `game/art/fejezet1/konyha_lampa.png`: a konyha háttere, `konyha_elol.png`: a sötét előtér. `game/shaders/falarnyek.gdshader`: a falra vetülő árnyék.
- `game/scripts/uborka.gd`: a tányér a konyhaasztalon. `game/scripts/tocsa.gd`: tócsák.
- Az autó közelképei: `game/art/auto/papa_kozel.png`, `nagyi_kozel.png`, `nagyi_kez.png`, `hatar_or_kozel.png` (Pixelwright, azonos vagy hasonló nevű sprite-ok), `hatar_arny.png` (régi, már nem használt). A közeli szarvas alak: `szorny_kozel.png` (`tools/figurak.js` + `tools/szorny_kozel.py`).
- `game/scripts/szocetli.gd`: a boltban szerzett szavak papírcetlijei a kép tetején.
- `game/scripts/neon.gd`: egy neoncégér derengése és tükröződése (jelenetenként legfeljebb egy).
- `game/scripts/villodzas.gd`: hibás fénycső baljós pillanatokra. `game/scripts/ovi_kint.gd`: út az oviba.
- `game/shaders/tukor.gdshader`: tükröződés a nedves aszfalton és a bolt padlóján.

- `game/scripts/jelzo.gd`: útmutató fénypontok, és segítség annak, aki elakad.
- `game/scripts/ceger.gd`: a címkép neoncégére; a cégér és az időfeliratok képei: `game/art/cim/` (`tools/felirat.py`).
- `game/scripts/kocka.gd`: vonal, kör, sokszög kész képpontokból. `game/art/auto/or_alak.png`, `or_szembol.png`: a szörnyből szemből álló őr (`shaders/para_mogott.gdshader`, `tools/szorny_kozel.py`).
- `game/shaders/legkor.gdshader`: közös sötét szél, köd, por. `game/shaders/falarnyek.gdshader`: falra vetülő árnyék, démonná nőhet.
- `game/scripts/kar.gd`: nagyi karja. `game/scripts/radio.gd` + `game/hang/radio.wav`: rádió az autóban és a konyhában.
- `game/art/auto/nagyi_kez*.png`: nagyi keze a szendviccsel (Pixelwright: `nagyi_kinal`, négy sáv egymás alatt: két kéz, megharapva, egy kéz, megharapva). A ruhaujjat a `scripts/kar.gd` rajzolja.
- `game/art/fejezet1/uborka_tal.png`, `uborka_szeletek.png`, `villa.png`: az uborkás tányér. `homoksuti.png`, `szendvics_asztalon.png`: apró tárgyak.
- `game/art/intermezzo/rantott_hus.png`, `hal_papiron.png`, `kovaszos.png`, `korso_felulrol.png`, `game/tools/hal.py`: a lift és a halasbódé ételei. `game/shaders/arany.gdshader`: az asztalt elöntő napfény.

- `game/scripts/homokvar.gd`: homokvár egyedül, belső nézetből. `game/art/intermezzo/homokvar.png`, `homok_targyak.png`: a strand és a szerszámok.
- `game/art/fejezet2/`: a nyaraló, a holmik, a kirakó és a kifestő képe, a puszta, a pónik (Pixelwright, azonos nevű sprite-ok).
- `game/scripts/level.gd`, `ora.gd`: a 3. fejezet eleje, a levél és az óra. Képek: `game/art/fejezet3/iroda_hatter.png`, `iroda_elol.png` (Pixelwright: `iroda_level`), `ablak_tenger.png`, `ora_terem.png`. Zene: `game/tools/torna_zene.py`.
- `game/tools/vendeg_fejek.py`: az étkező vendégeinek feje külön rétegen, hogy az autó mögöttük menjen el.
- `game/scripts/tabor.gd`: a tábor esős délutánjai, a színházteremből mozi. Képek a `game/art/fejezet3/` mappában: `mozi_film.png` (Pixelwright: `mozi_film`, két testtartás egymás mellett), `tabor_apro.png` (`video_film`: kézárnyékok, agyagfejek, kosár), `tabor_szekek_0/1.png` és `tabor_targyak.png` (`tabor_delutan`). Próba: `#tabor`, `#tabor=gyorsan` (rögtön a mozi), `#tabor=vissza` (2. délután).
- `game/scripts/vendeg.gd`: vendégségben a fiús háznál, és a hazaút. `kisjatek.gd`: a tévén futó kis játék, a pályák betűkkel; `game/tools/kispalya.py` ellenőrzi, hogy bejárhatók. Képek: `fius_szoba.png`, `fiuk_hatulrol.png` (Pixelwright, ugyanezen a néven). Próba: `#vendeg`, `#vendeg=gyorsan` (utolsó pálya), `#vendeg=vissza` (hazaút).
- `game/scripts/gep.gd`: az otthoni gép és a lemezek. `varazslo.gd`: a varázslós lemez (termek betűkkel), `rajzprog.gd`: a rajzprogram. Hangok: `game/tools/gep_hangok.py`. Képek: `otthoni_gep.png`, `lemezek.png`. Próba: `#gep`.
- `game/scripts/kor_lakas.gd`, `kor_lift.gd`, `kert.gd`, `ruha.gd`: a felnőtt hétfők köre (`docs/fejezetek/10-hetfok-kore.md`); a lakás és a lift az eredeti jelenetet bővíti.
- `game/scripts/csaladi.gd`: Terrence anyukájának családi fotói, a kép az átlagos arccal indul, és Bluem figyelme nagyítja föl a hibáit; ha Terrence nézi, marad, ami. Képek: `tools/csaladi.py`; a kereső ablaka: `tools/kereso.py`.
- `game/scripts/ketapp.gd`: a kétappos délelőtt Bluem gépén: Norbi számlálója és Bluemé, amit a segéd elsőre ugyanabból a sablonból ad (`_sablon`); a végén a „névtelen”, az esti utca, ahol minden ablakban külön állítható, mikor gyullad ki a villany.
- `game/scripts/panel.gd`, `noveny.gd`: Terrence szüleinek szűk terasza a lakótelepen, három látogatás (mindig kétszeres nagyításban), és a kapott növény két hete Bluem polcán. Kép: `tools/panel.py` → `art/panel/`.
- `game/scripts/robogo.gd`: a robogós fiú utcája, két séta (`resz` 1 és 2); a kettő közti telefon a `haz.gd`-ben. `jelek.gd`: a később visszatérő rossz érzés. Kép és hang: `tools/robogo.py` → `art/robogo/`, `hang/robogo*.wav`.
  A hosszú út, a kutya és a nappali ég: `tools/setaut.py` → `art/robogo/ut.png`, `argosz.png`, `eg.png`.
- `game/scripts/hazaut.gd`: autóút haza Ausztriából (1988), négy rétegben mozgó táj. Rétegek: `tools/hazaut.py` → `art/hazaut/`. `haz_feny.gd`: a családi ház esti fényei (hazaut, haza). A `tools/forras/utca_maszk.png`-t a `robogo.py` írja, ebből tudja a `hazaut.py`, mi az ég. Sorrend: `robogo.py`, `hazaut.py`, `setaut.py`; a lombrajzoló a `robogo.py`-ban van.
- `game/scripts/setalo.gd`: a sétálóutca a két toronnyal és a Seagarden Áruházzal; Bluem séta közben nő fel, az áruház vele öregszik. Rajz: `tools/setalo.py` → `art/setalo/` (alap, esti fények, mai állapot, takarás, cégér betűnként). Hang: `hang/harang.wav`.
- `game/scripts/panelbetu.gd`: a dialóguspanel betűje; a panel lapja: `Buborek.lap()`, bármelyik rajzból hívható, a színe a jelenethez igazodik (`Buborek.mer`).
- `game/scripts/pc.gd`: a windowsos gép. `sziget.gd`: kiszámolja a szigetet. `kvak.gd`: a többi ismerős beszélgetései és a böngészős szerepjáték, csomópontokból. Hangok és a CD zenéi: `game/tools/pc_hangok.py`. Képek: `pc_szoba.png`, `pc_targyak.png`, `apa_hatterkep.png`. Próba: `#pc`, `#pc=gyorsan` (éjszakától), `#pc=vissza` (a borítéktól). `haz.gd`: a ház három szintje; `szobam.gd`: Bluem szobája; `hazateres.gd`: ugyanaz a ház évtizedekkel később; `vonat.gd`: a hazaút 26 évesen (képei: `art/vonat/`); `telefon.gd`: a telefon, bármelyik jelenetre rátehető (`Telefon.ad`, `Telefon.setalva`), `menekules.gd`: a rendelések látványa; `hajido.gd`: átmenet két kor között, Bluem haja hátulról (`game/tools/hatulrol.py` -> `art/kozben/`, az életkorok: `jatek.gd` KORA); `berlin.gd` és `berlin_utca.gd`: Berlin, átrium és utca (képei: `game/tools/berlin.py` -> `art/berlin/`); próba: `#berlin`, `#berlin_utca`; `asztal.gd`: hétfő az irodában; `hivas.gd`: hétfői hívás a telefonfülkéből (`art/hivas/`); `lakas.gd`: Bluem lakása, ide érkeznek a rendelések (`art/lakas/`); képei az `art/haz/` mappában, hangjai: `tools/haz_hangok.py`.
- `game/tools/allomas.py`: a kisállomás képei (`art/vonat/allomas*.png`), a `vonat.gd` használja. A `robogo.py` és a `hazaut.py` fáit, a `cegres.py` betűit veszi át. Próba: `#vonat=allomas`.
- `game/tools/hanggyujtemeny.py <célmappa>`: az összes hang beszélő néven, a zenék sávokra bontva. Új hangnál a listába is bele kell írni. Beszéd ElevenLabsszel: `game/tools/beszed.py` (kreditbe kerül), a vonatos bemondó: `game/tools/bemondo_hang.py`. Az autórádió: `game/tools/vizallas_hang.py` (a nyers felvétel: `game/tools/forras/`). Zörejek: `game/tools/zorej.py` (készít, kreditbe kerül), `game/tools/flida_hang.py` (bolti rádió, alapzaj), `game/tools/eroter_hang.py` (szörnyek dübörgése), `game/tools/zorejek.py` (vág, tisztít; források: `game/tools/forras/zorej/`).
- `game/scripts/szolo.gd`: a szóló. `tancos.gd`: szögekből rajzolt, folyamatosan mozgó figurák és a koreográfia. `game/shaders/szolo.gdshader`: a lámpa fénye és az árnyék. `game/art/fejezet3/tabor_terem.png`: a terem (Pixelwright). `game/hang/szolo_1.ogg`, `szolo_2.ogg`: Virág dala (Ombre del Cuore), két részletben; a felhasználási jogát kiadás előtt tisztázni kell.
- `game/scripts/fules.gd`: Bluem fülhallgatója, jelenetről jelenetre. `game/tools/otthonzaj_hang.py`, `feszultseg_hang.py`: anyu körüli zaj, magasfeszültség. `game/tools/lanc_robot.gd`: az összes jelenetváltást végigjáró próba.
- `game/scripts/nyaralo.gd`, `puszta.gd`, `nemet.gd`: a 2. fejezet jelenetei. `kozeli.gd`: a nyaraló közelképei.
- `game/scripts/akado.gd`: az elakadó mondat. `game/scripts/tuske.gd`: a Bluemen maradó fehér pont.
- `game/scripts/targy.gd`, `rajz.gd`, `mutatvany.gd`, `piszka.gd`: megpiszkálható apróságok, sétálós és álló jelenetekben.
- `game/shaders/elfeny.gdshader`: élfény a fényforrás felőli szélen; a jelenetek a `fenyforras()` hívással adják meg a fényeket (`jelenet.gd`).
- `docs/fejezetek/04-otletek-kirakat.md`: közös ötletelés a 3. fejezethez.
- `docs/fejezetek/05-tancora.md`: a tánccsoport fejezete, ötletlap kérdésekkel.
- `game/scripts/oktatas.gd`: a Bleibe kötelező oktatása (compliance, adathalászat, tűzvédelem). `csocso.gd`: a játéksarok a folyosón.
- `game/scripts/ablak.gd`: meglepetések az ablakokban és a könyöklő határőr (`game/art/auto/hatar_or.png`). `leng.gd`: mozgó háttérrészek, ablakfények. `ragyogas.gd`: szirmok, reményfény.
- `game/scripts/etel.gd` + `game/art/etelek.png`, `game/art/fejezet1/franciasalata.png`: étel-közelképek. `game/tools/hal_foltok.py`: a fogyó hal; egyszer futott, ne futtasd újra.
- `game/art/fejezet1/szocreal_*.png`: az óvodáskor szocreál részletei. `*_strand.png`: fürdőruhás figurák.
- `game/shaders/lekopik.gdshader`: a színházterem átkopik tornateremmé (`ora.gd`).
- `game/tools/parbeszed.py`: két hang egyben felvett párbeszéde (ElevenLabs, kreditbe kerül). Az irodai hangok forrása: `game/tools/forras/iroda/`, ebből készít hangfájlt a `game/tools/iroda_hang.py` (`kn_*.wav`, a hosszabb foszlányok `game/hang/*_hu_*.ogg`, `*_en_*.ogg`).
- `game/tools/szohatar.py <felvétel.mp3> [nyelv]`: a sorok valódi határai. Új párbeszédnél mindig kell, a `parbeszed.py` idejei pontatlanok.
- `game/tools/flida_feny.py`: a világos FLIDA (`flida_fenyes`, `flida_pult`, `flida_vitrin_fenyes`). `game/tools/kantin_ruha.py`: a spórolósok kimosott pulcsija; egyszer futott, ne futtasd újra.
- `game/tools/bolt_hang.py`: a BOMIDO listája, a zenedoboz (`stille.ogg`), a krém csillanása és a tinderes beszélgetés. `game/tools/dal.py`: kitalált dal ElevenLabsszel, kreditbe kerül.
- `docs/fejezetek/08-otletek-nemetorszag.md`: későbbi terv, német rokonlátogatás és berlini kiküldetés.
- `docs/fejezetek/13-otletek-prod.md`: a játék utánra: anyu szemszöge, utóhang, a szülők. Addig nem épül belőle semmi.
- `game/scripts/lepcsohaz.gd`: a pesti ház udvara, a lakás előtt (`jatek.gd`, `_este`). Kép: `art/lepcsohaz/` (Pixelwright). A `lepcso_fal_*` hang ugyanaz az ajtón át, a lakásból.
- `game/tools/krampusz.py`: Krampusz négy képe. `game/tools/baba_hang.py`: a babák zenedoboza (`hang/babak.wav`), saját dallam.
- `game/scripts/krampirajz.gd`: anyu kérésére Krampusz lerajzolása (hazateres.gd utolsó látogatása). `game/tools/haz_rajzok.py`: a keretezett rajzok a falon. Próba: `#hazateres`.
- `game/scripts/utca.gd` (körúti séta), `rohanas.gd` (aluljáró), `nyel.gd` (lenyelt mondat). Rajz: `game/tools/korut.py` (a betűk: `aluljaro.py`); az aluljáró: Pixelwright `aluljaro_uj`, a peron: `peron_uj`. Hang: `game/tools/varos_hang.py` (utcazaj, villamos, csengő, sziréna), `game/tools/tini_zene.py`, `game/tools/anyu_hang.py felvesz|vag` (a felvétel kreditbe kerül). Fejhallgatós Bluem: `FULES` a `game/tools/figurak.js`-ben.
- Otthoni beszéd párbeszédként: `game/tools/csalad_hang.py felvesz|vag` (forrás: `tools/forras/csalad/`). Képek: `nyugat.py` (határ, táj, tábor ablaka), `papa_kep.py`, `anyu_tartas.py`, `huntazia.py`; az eredetik a `tools/forras/keptar/`-ban. A halasbódé rádiója: `halas_zene.py`. A záró képeslap: `koszono.py` (a sorok első tollvonásait kiírja, ezek a `koszono.gd` `IDO` listájában vannak). Véletlen nyomkodó próba: `game/tools/majom_robot.gd`.
- `game/scripts/levego.gd`, `game/shaders/levego.gdshader`: a jelenet közös levegője (nyugati fény, koromsötét, visszatéréskor szűkebb)
- `game/tools/to_hang.py`: a nyaraló hangjai és a visszafelé beszélő suttogás
- `game/tools/forras/radio/`: a rádiós hangjáték

**Újabb scriptek (2026-12-27):** `esotanc.gd` (tánc az esőben), `ikonok.gd` (súgóikonok), `level_olvas.gd` (levél és régi blog kézben). Rajzok: `tools/kathe_rajz.py`, `tools/blog_rajz.py`; betűk: `tools/forras/betu/`.

## Új fájlok (2026-12-29)

- `game/scripts/feny.gd` lámpaudvar és vetett árnyék (`shaders/udvar.gdshader`, `shaders/vetett.gdshader`); emlék: `shaders/emlek.gdshader`; vágás két hely között: `beall.gd` (`kimerevit`, `elvag`)
- `game/scripts/cselekves.gd` a mellékszereplők mozdulatai; a képek: `game/tools/tartasok.py` → `game/art/tartas/`, `game/scripts/tartas_adat.gd` (gép írja, kézzel ne)
- `game/tools/reszletek.py` rárajzolt részletek a kész hátterekre; `game/tools/csaladi.py` a családi fotók
- `game/tools/tetlen_robot.gd` hozzá sem nyúlva végigvárja a jelenetet
- `game/tools/portre.py`, `portre_hatter.py`, `portre_lap.py`: közeli portrék a poszterfiú nyelvén, a hátterük és a próbalap (`docs/kepek/portreproba.png`). A játékban a kamasz Bluem tükre van belőle (`art/haz/tini_tukor.png`, három kocka); papa, nagyi és a határőr még próba.
- `docs/kepek/figurak_uj.png`: áttekintő lap a figurákról az új formavilágban (`game/tools/figurak.js`, 2026-12-29). A próbalapok, amelyekből lett: `docs/kepek/figuraproba.png`, `docs/kepek/figuraproba_jelenet.png`.
- `game/scripts/jatek.gd` állomásai: a `haz` a péntek este, a `delelott` a két app, a `szobam` a kamaszszoba a robogós fiúval, a `haz41` a hazalátogatás Dorka ágyával; a demó után a `hazszombat`, a `hazevek` és a `hazateres` (30 és 37 évesen). A demó az `este` állomásnál ér véget.
- `game/shaders/szobafeny.gdshader`: lámpafoltok és sima sötétítés az esti lakásban (`lakas.gd`, `_estifeny`).
- `game/tools/flida_polc.py`: a FLIDA polcainak átfestése. Egyszer fut, az eredeti képekből.
- `game/tools/cimre_robot.gd`: minden állomásról visszalép a címképre a szünetmenüből (`-- uj flida ovi …`). Kiüríti a mentést, ezért külön felhasználói mappával kell futtatni (`XDG_DATA_HOME`).
- A webes export csomagja két darab: `data1.pck.wasm` és `data2.pck.wasm`.

**Kézírás, hívás, derengés (2026-12-29):** `kezuras.gd` (`tools/kezuras.py`), a könyvbe ragasztott képek `tools/konyv_kepek.py`; a hívás zenéje `tools/tavasz_zene.py`, nagy feliratai `tools/cegres.py`; az álom hangja `tools/alom_hang.py`, erőssége `beall.gd` (`DERENG`); fénylő pára `parafuggony.gd`; rádióadók `adok.gd`; motoros `chopper.gd`; lépcsőmérő `tools/lepcso_mero.py`.

**Séták, snittek, könyv (2026-12-29):** `game/scripts/seta.gd`, `haza.gd` (sétával összekötött helyek), `snitt.gd` (közeli snittek, 160×90 háromszorosan; rajz: `tools/snittek.py`), `reklam.gd` (Bleibe-reklám; betűk: `tools/cegres.py`), `konyv.gd` (a könyv; lapok: `tools/konyv.py`, hang: `tools/varo.py`), `hatizsak.gd`. Az utcai árnyak: `tools/arnyparos.py`. Hangok: `tools/tanyer.py`, `tools/busz_hang.py`. A FLIDA krémreklámja: `tabla88.gd`; két gondolat közti választás: `ketto.gd`. Főcím: `ceger.gd`, `tools/core_neon.py`, `tools/chopper.py`. A szövegkönyv-lap: `tools/parbeszed_lap/`, adatai: `tools/parbeszed_lap.py`.
**Mesetapéta, Flibs-könyv (2026-12-30):** `game/scripts/mesetapeta.gd` (`tools/mesetapeta.py`, `shaders/tapeta.gdshader`): bárhonnan hívható. `tools/konyv.py` és `tools/konyv_abra.py` rajzolja a könyvet, a bekezdések helye `scripts/konyv_adat.gd` (generált).
- A gang (külső folyosó a lakás előtt): `game/tools/gang.py`, benne a névtábla arcképei és az ablakban integető Terrence; a játékban `lakas.gd` `_gang*`.
- Terrence telefonja közelről: `game/tools/telefon_t.py`. A bécsi újság: `game/tools/magazin.py`. Pletyka az utcán: `pletyka_hang.py`. Német rádiólecke: `lecke_hang.py`. Régi filmzene: `regi_film_zene.py`. Meccs és tévé: `tv_foci.py`, `teve_hang.py`.
- Átmenet két hely között: `game/shaders/atvalt.gdshader` (pöttyös átsejlés). A `vetulet.gdshader` megszűnt.
- A könyvben az `x` végű kulcsok (`kv_…x`) a bekezdések második olvasatai (`konyv.gd`, `_latta`).
- `scripts/hangproba.gd`, `scripts/autosjatek.gd`, `tools/autos.py`, `tools/lakas_zene.py`: a lakás hangpróbája, Terrence autós játéka és a lakás két száma (2026-12-30).
- `tools/ovi_diszek.py`: az ovi plafonjáról lógó papírdíszek (`art/fejezet1/ovi_diszek.png`).
- `tools/ketapp_szamok.py`: a nagy számjegyek Bluem számlálójához (`art/fejezet1/ketapp_szamok.png`).
- `docs/iteraciok.md`: a vasárnap reggelig tartó körök terve, mércéje és naplója; `game/tools/probak/`: a hozzá való próbaeszközök (2026-12-31).
- `docs/megoldokulcs.md`, `game/tools/megoldokulcs.py`: a demó döntései: mit, hogyan, a nyom, a jó és a rossz hatás (2026-12-31). A lap artifactként is megvan.
