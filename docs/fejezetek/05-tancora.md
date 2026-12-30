# 3. fejezet: a tánccsoport

Virág, 2026-12-25: „Egy új fejezetben Bluem rosszul küld ki egy mailt, és eszébe jut, hogy csak az anyukája miatt tudott vidéken táncórákat tartani tinikorában, és csak az anyukája miatt látogatták az óráit azok a lányok. Ezek a »csoportok« fixen megvoltak kb. 25 éves koráig is, sőt, 26. Lol.”

Kártyák: „Anyukám szervezte a gyerek- és kamasz tánccsoportokat, és én vezettem őket a semmire való tudásommal. A csajok sosem mondták, hogy ciki. Persze, anyu kedvéért.” A csoport vége külön kártya: két hónap Németország 28 évesen, és mire hazaér, egy tanítványa vezeti a csoportot. A várost nem írjuk le.

Ami lent „javaslat”, az Claude ötlete, nem Virág élménye.

## Virág emlékei (2026-12-25, második üzenet)

- Moderntáncról, kortárstáncról van szó, de Bluem ezt huszonéves koráig nem látta át. Úgy hívták: színpadi tánc, művészi tánc.
- A mozdulatok anyu retró gyerektornaóráiról és a gyerekkori alkotótáborokból maradtak meg. Többrétegű visszaemlékezés.
- Az alkotótábor délelőttje: táncórák, készülés a táborvégi előadásra. Délután jó időben strand, közepes időben számháború, rossz időben videó: mindig a Reszkessetek, betörők! és még annál is többször a Több mint testőr.
- Bluem sosem volt túl ügyes, és nem volt hajlékony.
- Néhány nyáron át egy balettiskolás lány balettalapokat tartott, és hozta a spicc-cipőjét is. Néhány ügyes lány szerepelhetett vele egy balettos, akrobatikus koreográfiában. Bluem nem tartozott közéjük.
- Ez a lány akkor táncolt a legszívszorítóbban és leggyönyörűbben, amikor a Twin Peaks főcímdalára szólózott. Bluem akkor tudat alatt eldöntötte, hogy ő is LÁTSZANI szeretne, még ebben az életben. (Virág pontosította: látszani.) Ez a fejezet kulcsszava; a játékban nem hangzik el, a fény mutatja.

- Virág pontosította: absztrakt értelemben látszani, valamilyen különlegesebb képesség révén.
- Bluem ezután másfél évtizedet áldozott a balettnövendék aurájának utánzására, ahelyett hogy azt kereste volna, ő maga miben tud olyan mágikus csillogásban lebegni, mint az a lány a zenére. **Ez a fejezet íve.**

- Virág, 2026-12-26: délutánonként az alkotótáboros csoportok együtt voltak. A kézműves és a szobrásztáboros gyerekek kívülről fújták az Ovizsaru sorait. A színházterem mozivászonnal alakult mozivá.

- Virág, 2026-12-30: „sportcsarnok, itt is voltak táncpróbáink, meg kezdetleges pomponlánycsapatunk, sosem csináltunk semmi akrobatikusat, mert én sosem tudtam volna, és csak olyan lányok jöttek, akik szintén nem XD”
  - Miért fontos: itt senki nem tud többet a másiknál, senkihez nem kell fölnézni, és mégis működik. A balettos lány fényének ellenpontja, és Virág nevetve meséli. Ne legyen belőle kudarcjelenet.
  - *Javaslat (Claude), döntés nincs róla:* nagy, visszhangtalan sportcsarnok, kevés lány, házilag készült pomponok. A gúla sosem épül meg: ketten letérdelnek, a harmadik ránéz, és inkább pomponoznak tovább. Hány évesek voltak, mire léptek föl, milyen színű volt a pompon: nem tudjuk.

A játékban: a balettiskola városa nem hangzik el. Filmcím, filmkép és az eredeti zene nem kerül be; a szólóhoz saját, lassú zene készül.

## Szerkezet: visszafelé a rétegekben (javaslat)

1. **A mail (KÉSZ, `level.gd`).** Hétfő 9:41. A játékos írja a levelet mindenkinek. Négy félmondatból áll, mindegyikhez három közül választ, és a címzettet meg a mellékletet is ő állítja. Egy emlékeztető elviszi a kurzort, és az ugyanott lévő következő leütés már a Küldés: „Sziasztok! Sajnos fogalmam sincs”. Aki résen van, végigírja, de akkor a melléklet marad le. A paraván mögül egyenként feláll, aki elolvasta. Elküldés után visszavonhatja, küldhet még egyet, vagy várhat; mind a háromnak más a vége. A visszahívás is levél, attól mindenki egyszerre néz föl. A kollégák fejéből lesz a lányok sora.
2. **Bluem órát tart (KÉSZ, `ora.gd`).** A játékos mutatja a mozdulatokat (anyu retró gyerektornája). A mozdulat először az ajtóban álló anyun fut végig, aztán Bluemen, aztán a soron, és a lányok az ajtó felé néznek. „Ez milyen tánc?” „Színpadi.” Anyu kimegy: leülnek, beszélgetnek, rágóznak, a falióra megáll. Csak a legkisebb csinálja tovább. Bluem az ablakhoz fordul, és fölemeli a karját, ahogy a táborban látta. Mögötte dobbanás: áll a sor. Anyu jött vissza. A legkisebb karja még fönt van. Bluem fölemelt karja visz át a szólóba.
3. **Honnan van a mozdulat?** Bluem egy karkörzésnél megáll, és ugyanaz a karkörzés egy kisebb testben folytatódik: anyu gyerektornája, aztán a tábor. A mozdulat végig folyamatos, csak a terem, a ruha és a kor cserélődik körülötte. Ez az átmenet a fejezet nagy látványa.
   A táncóra után jön a **vendégség** a fiús háznál és az **otthoni gép** (`06-otletek-fius-haz.md`).
4. **A tábor délutánjai.** Az ég dönt, nem a játékos: strand, számháború (szám a homlokon) vagy videó. Esőben ugyanaz a kazetta megy újra; a gyerekek a szereplőkkel együtt mozgatják a szájukat. **Kész az esős délután (`tabor.gd`):** Bluem leengedi a vásznat és letakarja az ablakot, a színházteremből nézőtér lesz. Hogy ez a teendő, azt senki nem mondja meg, és a jelenet magától nem megy tovább (Virág, 2026-12-26). Két délután ugyanaz a film, a nézőtéren fiúk és lányok. A gyerekek mondják előre a sort, az óriás csak utánuk, filmfelirattal. Első nap csak Bluem nem ismeri a filmet (otthon nem néztek ilyet): megkérdezik, látta-e, és lekési a sort. Másodszorra Bluem is velük mondja, aztán elmegy a hang, és Bluem lesz az óriás hangja; bármelyik sort mondja, a terem arra felel. A színpad szélén naponta készül egy agyagfej. A végén kézárnyékok az üres vásznon, aztán a balettos lány árnyéka: innen jön a szóló. A filmnek nincs címe a játékban, a képei sajátok. A sorok rövid idézetek a magyar szinkronból, a Virág küldte lista szerint (2026-12-26), nevek nélkül. A nőgyógyászos mondatot egy fiú idő előtt kezdi el, és leintik. Nyilvános kiadás előtt az idézeteket újra át kell nézni. Hátra van: strand, számháború.
5. **Az ügyesek koreográfiája.** Bluem nyújt: az ujja mindig egy tenyérnyivel a lábujja előtt áll meg, akárhogy nyomja a játékos. Közben a többieket a lány mellé állítják.
6. **A szóló (KÉSZ, `game/scripts/szolo.gd`).** Elsötétül a terem, egyetlen fény marad, a széle Bluem cipője előtt van. Nincs súgó; ha a játékos mégis nyom valamit, Bluem lába a fénybe csúszik, a karja a lányét követi, és a mellette ülő gyerek odanéz. Amikor mindenki elment, Bluem beáll a fénybe. A falon az árnyéka átvált a lányéra. Bluem utánozza, késve és kisebben, és közben felnő: másfél évtized egyetlen szóló alatt. Az árnyék végig ugyanaz. Ha a lámpa elalszik, a lány árnyéka még egy pillanatig ott marad.
7. **Vissza az órára, évekig. (KÉSZ)** Ugyanaz a sor, Bluem egyre idősebb, huszonhatig. Egyszer anyu kint van, és Bluem a szóló egyik karmozdulatát csinálja. A sor vele mozdul. Ő háttal áll, nem látja; a játékos a tükörben igen. Ez a fejezet sikere.
8. **Vissza a mailhez.** Válasz jön, vagy nem.
9. **Bluem saját árnyéka (nyitott).** Egyszer valamiben, ami tényleg az övé, a saját árnyéka jelenik meg a falon, nem a lányé. Hogy mi ez, azt Virág mondja meg.

## Apróságok, amiket semmi nem magyaráz

- **Az asztalon:** a növényről levél hullik; a naptár letépett lapja alatt ugyanaz a hétfő van; a cetli leesik; a bögre gőzöl; a parfümtől az esős ablakban pár másodpercre tenger és pálma van, sirállyal.
- **Az órán:** anyu árnyéka végigfut a padlón, és tornázik; rágógumi; papírrepülő, ugyanaz, ami az irodából kirepült.
- **A szólónál:** lepke, papírcsillag, a gyerek, aki észreveszi Bluem lábát.

## Kérdések Virágnak

1. Miben lebegett Bluem először a saját csillogásában? Mit csinált épp?
2. Mi volt a rossz a mailben? (A félbemaradt mondat és a hiányzó melléklet Claude vázlata.)
3. ~~Anyu tényleg ott volt Bluem óráin?~~ Igen, ott volt (Virág, 2026-12-25).
4. Bluem felvette valaha a spicc-cipőt, vagy csak nézte?

## Frissítés (2026-12-25 este)

- A tábor kisvárosi színházteremben volt, fekete linóval. A teremből a valóságban is tornaterem lett; az évek jelenete két évad alatt kopik át, három színházi szék marad.
- Az iskolás Bluem idején már nincs szocializmus: angol és német hirdetés, szótárak, sötét őrbódé fölhúzott sorompóval az ablakban.
- A levelet háromszor szakítja félbe a Bleibe kötelező oktatása: Sonka Ottó, adathalászat, tűzvédelem. Az adathalászat előtt a cég próbalevele ugrik föl („Megérkezett a sonkája.”); az oktatás a jelentésért is jár.
