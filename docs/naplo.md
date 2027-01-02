# Napló

Minden változásról egy bejegyzés, a legújabb felül. Mezők: mit, miért, nyom, ellenőrzés.

## 2027-01-02 – 8. kör: az este, amin látszik a nap

- **Szándék:** a nap döntései az esti lakás képén is látsszanak. Részletesen: `iteraciok.md`.
- **Megvalósítva:** `lakas.gd` (`_fuzer_fenye`, `KEPHELY`, a kereső gyors becsukása), `hazateres.gd` (apu gombot kér). Próbák: `tools/probak/haz41_utak.gd`, `este_ket_nap.gd`. A megoldókulcs frissült.
- **Futó játékban ellenőrizve:** két este egymás mellett, a levél négy útja, várakozás, robotok, betöltés, ikonok, rács.
- **Kívülálló:** nem tudjuk.

## 2027-01-02 – 7. kör: a kátyú, amit a mese sem takar be

- **Szándék:** látsszon a képből, mit ért félre Bluem. Részletesen: `iteraciok.md`.
- **Megvalósítva:** `robogo.gd` (`_loccsan`, `_godor_rajz`, `_katyunal`, a találkozás helye). Próba: `tools/probak/robogo_utak.gd`. A megoldókulcs frissült.
- **Futó játékban ellenőrizve:** mindkét séta, mindkét vég, várakozás, robotok, betöltés, ikonok, rács.
- **Kívülálló:** nem tudjuk.

## 2027-01-02 – 6. kör: lábak az ajtó előtt, égősor a falon

- **Szándék:** a kamaszszobában lássa a játékos, mikor jönnek, és mi maradt meg a gondolataiból. Részletesen: `iteraciok.md`.
- **Megvalósítva:** `szobam.gd` (`_res_rajz`, `_labak`, `_fuzer_rajz`, a címkék elrejtése), `haz.gd` (Bluem kezdőhelye). Próba: `tools/probak/haz_szoba.gd`. A megoldókulcs frissült.
- **Futó játékban ellenőrizve:** antenna, gondolatok, este, várakozás, robotok, betöltés, ikonok, rács.
- **Kívülálló:** nem tudjuk.

## 2027-01-01 – 5. kör: a hívás tempója

- **Szándék:** kevesebb üres várakozás, változatlan poénok. Részletesen: `iteraciok.md`.
- **Megvalósítva:** `hivas.gd` (átkötések, integetés, kijelölés, értesítés helye), `mondat.gd` és `jelenet.gd` (`valasz_y`). Mérő: `tools/probak/hivas_ido.gd`. A megoldókulcs a székről pontosítva.
- **Futó játékban ellenőrizve:** négy út, várakozás, robotok, betöltés, ikonok, rács.
- **Kívülálló:** nem tudjuk.

## 2027-01-01 – 4. kör: apu hazaér

- **Szándék:** látsszon a konyhában, hogy ez egy család, és hogy mi lett a mondatból. Részletesen: `iteraciok.md`.
- **Megvalósítva:** `otthon.gd` (`_apu_haza`, `_kimehet`), `mondat.gd` (kiférő választék), új figuralap: `apu_nagy` (`tools/figurak.js`). A megoldókulcs frissült.
- **Futó játékban ellenőrizve:** három út, várakozás, robotok, a gép végig, betöltés, ikonok, rács.
- **Kívülálló:** nem tudjuk.

## 2027-01-01 – 3. kör: a mondatrakás az oviban

- **Szándék:** lásd, ki veszi el Bluem szavait, és utána lásd, mi lett belőle. Részletesen: `iteraciok.md`.
- **Megvalósítva:** `mondat.gd` (`_ropit`, `_papirja`), `ovi.gd` (`valasz_x`, `_megvarja`, `_kerulik`), `mutatvany.gd` (a dömper megvárja a fiút). A megoldókulcs frissült.
- **Futó játékban ellenőrizve:** jó, rossz és tétovázó út, várakozás, robotok, betöltés, ikonok, rács.
- **Kívülálló:** nem tudjuk.

## 2026-12-31 – 2. kör: az őr a vitrinnél

- **Szándék:** az őr fenyegessen, de ne döntsön a játékos helyett, és a jó megoldást ne a képernyő mondja be. Részletesen: `iteraciok.md`.
- **Megvalósítva:** `vitrin.gd` (`_ott`, `_kiirva`, `messze`), `flida.gd` (`_vitrin`), új nagy rajz: `art/dupla/or.png` (`tools/figura_dupla.py`). A megoldókulcs frissült.
- **Futó játékban ellenőrizve:** mindkét út, várakozás, visszalépés, tétlen és véletlen robot, betöltés, ikonok, rács.
- **Kívülálló:** nem tudjuk.

## 2026-12-31 – 1. kör: a kantin

- **Szándék:** egy idegen is lássa, min múlik a visszatartott mondat, és a gombok ikonja ne vezesse félre. Részletesen: `iteraciok.md`.
- **Megvalósítva:** a férfi a döntés alatt a támlánál fogja a széket (`_elviszi`); a súgó a kiválasztott dolgot követi (`_gombja`); a visszaszámláló tábla sötét, és csak a férfi távozása után jön (`_kijelzon`).
- **Futó játékban ellenőrizve:** kimondja és lenyeli ág képen, végigehető nyíl után is, betöltés, ikonok, rács.
- **Kívülálló:** nem tudjuk.

## 2026-12-31 – A szerzői mondat

- **Szándék:** legyen egyértelmű, hogy ez Virág története, név és magyarázat nélkül. Virág jóváhagyta: „Mehet a szerzői mondat”.
- **Megvalósítva:** a záró képeslap utáni nyilatkozat ezzel kezdődik: „Az én emlékeimből készült. Pár dolgot átírtam, hogy másnak is legyen hely benne.” Angolul is. Virág korábbi nyilatkozata (AI, kikívánkozik, látszani akarok) szó szerint maradt utána. Új képernyő nincs; ugyanez fut a demó és a teljes játék végén (`koszono.gd`, `ko_ai`).
- **Ellenőrizve:** lásd a kör próbáit: magyar és angol nyilatkozat a futó játékban, betöltés.
- **Kívülálló:** nem tudjuk.

## 2026-12-31: a játék megvár, a döntéseknek súlya van
- **Szándék (Virág):** ne haladjon tovább a sztori kattintás nélkül; minden döntésnek legyen jó vagy rossz hatása, nehéz, de megtalálható; az oviban körül lehessen nézni; kontroller és tapintás; ne legyen animált képeskönyv, de új dolgot se találjunk ki.
- **Megvalósítva:**
  - Semmi nem dől el magától (`Beall.magatol_be` csak a próbarobotoké). A `Mondat`-ban külön sor a hallgatás („…”). A lenyelés (`nyel.gd`): a mondat a nyelve hegyén megáll; röviden nyomva kimondja, tartva vagy RT-vel lenyeli.
  - Új összefüggések meglévő dolgokból: az őr arca a párás ablakban → a FLIDA kérdése; tízórai tej → második esély; homoksütik → a hazaút; lenyelt mondatok → az esti mesélés; megmaradt gondolatok → a füzér; paplan alatti két ellenőrzés → a bécsi fa fényei; kátyú → a téves jelek; saját számláló → a lakás zenéje.
  - Az ovi a kör előtt és után végig bejárható. A két esti fénynél az ágy is választható.
  - Rezgés (`Beall.rezeg`), kapcsolója a beállításokban; ravasz a lenyeléshez és az autózáshoz.
  - A megoldókulcs: `docs/megoldokulcs.md`, `tools/megoldokulcs.py`.
- **Futó játékban ellenőrizve:** tizennyolc demójelenet 200 mp-ig érintetlenül megvár (az autóút és a hazaút utazás, az folyik; a kantint és az estét külön néztük); a robot minden döntéses jelenet végére eljut; három hatás (füzér be és ki, homoksütik, lenyelés számlálója) külön próbán. Valódi Xbox-kontrollerrel nem próbáltuk.
- **Kívülálló:** nem tudjuk.

## 2026-12-31: CYBERCHEM RALLY és a frissítős humor
- **Szándék (Virág):** Terrence játéka „kitalált kemikáliákkal tankolós álomszerű gta” legyen; ő átgondolt, tervezős ember, a játéka legyen az egésznek a kontrasztja. A kétappos délelőtt frissítős, buta humora több helyen legyen jelen, de az ő játékában ne.
- **Megvalósítva (`autosjatek.gd`, `tools/autos.py`):** három párhuzamos út, köztük átjárható szántó; gáz, fék; négy szer, mindegyiknek oka van; a hatás a kocsitól a látóhatárig fut végig. A hibaviccek (lebegő fa, rózsaszín doboz) kikerültek, a készületlen rész kitűzött vázlat.
- **A frissítés:** a kantin mennyezeti kijelzőjén Norbi számlálója, a hívás várójában („A szervező éppen frissít.”), a hívás visszacserélődő gombjainál, este Bluem telefonján. A telefon este most már este hetet mutat, nem reggel 8.47-et.
- **Futó játékban ellenőrizve:** valódi megállás és tankolás a kútnál, tizenegy kép a négy szerről; a kantin és a telefon képe.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: a percek az égen
- **Szándék (Virág):** Bluem appjában is látszódjon, hány perc van hátra, de legyen „sophisticated”. Eddig a szám eltűnt, amint az esti kép látszott.
- **Megvalósítva (`ketapp.gd`, `_egen`; `tools/ketapp_szamok.py`):** nagy, talpas számjegyek az égen, a háztetők mögött, az ég színéből világosítva. Mindig a valódi időt mutatja, akárhová húzzuk az estét, és ahogy telik a délelőtt, lassan ereszkedik a tetők felé.
- **Futó játékban ellenőrizve:** hat napszakban, magyarul és angolul.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: a két app elsőre ugyanaz
- **Szándék (Virág):** a két számláló nem ugyanazt csinálta; látszódjon, hogy Bluem AI-jal, vibe codinggal készíti a magáét, és a segéd elsőre pontosan Norbi sablonját dobja.
- **Megvalósítva (`ketapp.gd`, `_sablon`, `_seged`, `_kod`):** az első kérésre ugyanaz az app jelenik meg Norbié mellett: keret, fülek, gomb, „4.2”. Egy szó különbözik: „Készítette: [név]”. Ugyanaz a kód rajzolja mindkettőt, ezért nem is térhet el. Senki nem mondja ki. Utána Bluem öt kérésben jut el a saját esti utcájáig; közben a házak először a kártya mögé kerülnek. A segéd külön sávban válaszol, és amíg dolgozik, fut a kód.
- Norbi buboréka a monitor alá került, hogy ne takarja az egyezést.
- **Futó játékban ellenőrizve:** magyarul és angolul képenként, billentyűvel végig, és hozzá sem nyúlva.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: csiszolás és két ajándék a lakásban
- **Szándék (Virág):** „az eddigieket folyamatosan imprúvold, lepj meg jól”. Új jelenet nem készült, csak a meglévők javultak.
- **Meglepetés, a játékból senki nem beszél róla:**
  - *KUMOROM GT* (`autosjatek.gd`): a rácsos, félkész részen egyetlen lámpa ég, és alatta egyetlen készen megrajzolt alak áll: Bluem. Terrence kocsija fölveszi. Onnantól ketten ülnek benne, Bluem átteszi az adót, és Libibest végre fogyni kezd (12, 11, 10…).
  - *A triphop* (`lakas.gd`, `_belekever`): amit Bluem a hangpróbán megszólaltatott, az utána ott szól a hangfalból a dob között (az utolsó négy hang, ütemre). Hogy ki tette bele, nem derül ki.
- **Javítva:**
  - A saját pixelbetűben a kettőspont pontosvesszőnek látszott („8;47”), a pont a sor fölött lebegett, az angol aposztróf és nyitó idézőjel helyén kérdőjel állt. Az egész játékban jó (`betuk.gd`, `panelbetu.gd`).
  - A kamera, ha mást kezd követni, lassan indul és lassan ér oda. A robogós fiúnál eddig egy kockában 2700 képpont/mp sebességre rándult. Megálláskor a kép ott marad, nem csúszik vissza (`jelenet.gd`; minden kamerás jelenetre érvényes).
  - Ovi: a plafon üres, sötét sávjában őszi papírdíszek lógnak madzagon (levél, makk, gomba, sárkány, gesztenyefigura), és mozognak a huzatban (`tools/ovi_diszek.py`).
  - Főmenü: a virágok és a WIEN tábla nem olvadnak a feliratokba (`menu.gd`).
- **Futó játékban ellenőrizve:** a fölvétel minden mozzanata képenként; a kamera sebessége mérve, előtte és utána; tizenkét jelenet próbajátékossal, elakadás nélkül; a lakás, a gang és a sétálóutca magától is végigmegy.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: a lakás zenéje, hangpróba a gépen, Terrence autós játéka
- **Szándék (Virág):** progmetál és triphop szóljon a lakásban, legyen autós játék; Bluem ennek a játéknak a hangjait próbálgatja a gépén, Terrence a saját autós játékát („ez megint lehet nagyon meta”).
- **Megvalósítva:**
  - *Zene:* két saját szám (`tools/lakas_zene.py`: `lakas_triphop`, `lakas_progmetal`) a szekrény melletti hangfalból; megérintve triphop, progmetál, csend. A gangon az ajtón át hallani. Beszéd közben halkul, fülessel és ágyban elhallgat. Hogy melyik kié, nem derül ki.
  - *Hangpróba* (`hangproba.gd`): amikor Bluem először ül a géphez, tizenkét valódi hang a játékból, a valódi hullámformájukkal. A lakás néha felel: a „huschika 3”-ra Terrence a szobából visszaszól, anyu mondatára elhallgat az eső és a zene, a „?” (a morajlás) pedig akkor sem áll le, ha a felvétel véget ért.
  - *KUMOROM GT* (`autosjatek.gd`, `tools/autos.py`): vacsora után Terrence a laptopján a saját, félkész játékát csinálja; ha Bluem visszaül mellé, kipróbálhatja. Nincs cél, pont, vége. Van két rádióadó, kátyú, traktor, buszmegállóban váró zsiráf, víztorony, ami sosem jön közelebb, és egy szakasz, ahol még csak rács és üres doboz van. Libibest mindig 12.
- **Futó játékban ellenőrizve:** a képek végignézve, a lakás beavatkozás nélkül is végigmegy, a próbajátékosok nem akadtak el. A zene füllel nem ítélhető meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: anyu új hangja mindenhol
- **Szándék (Virág):** „legyen ez anyué mindenhol”.
- **Megvalósítva:** mind a 137 magyar és német mondata az új hangon szól (`csalad_hang.py`, `may*`), az idős anyué mélyebben. A sötét változatok (`_d`) magyarul először kaptak hangot. Az angol anyu marad. A régi felvételek a `tools/forras/anyu/` mappában vannak, de semmi nem vágja be őket újra.
- **Ellenőrizve:** a visszahallgató gép mind a 137-et szó szerint érti. Füllel nem ítélhető meg.

## 2026-12-30: otthoni állatnyelv
- **Szándék (Virág):** a nyávogásuk sokkal hülyébb: fejhangú állatnyelv, papagájvideót utánozva („Huschikaaa? Mindjárt jön Mónika!”).
- **Megvalósítva:** így köszönnek, így szólnak le a galériáról (három váltás forog, a harmadikra Terrence emberül felel: „Nem jön.”), és ez az utolsó szavuk a sötétben. Magyarul és angolul fölvéve (`torz_fej`); Terrence magyarul jákópapagájként, vidékiesen (`torz_pap`). A dorombolás maradt.
- **Futó játékban ellenőrizve:** a sorok sorban lefutnak; a hang füllel nem ítélhető meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: Bluem végleges magyar hangja
- **Szándék (Virág):** „ez hasonlít a leginkább az én hangomra”: Bluem minden magyar mondata ezen a hangon szóljon.
- **Megvalósítva:** minden magyar mondata, a rímek és a nyávogás is ezen a hangon szól, emelés nélkül, kb. 208 Hz (`magb*`, `torz_magb`).
- **Futó játékban ellenőrizve:** a hangok betöltődnek, a gépi leirat érti őket; füllel nem ítélhető meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: nagyi hangja
- **Szándék (Virág):** talált nagyihoz egy hangot; eddig „Fake Nagyi”, Virág saját helyettesítő hangja szólt.
- **Megvalósítva:** nagyi mind a tizenöt magyar mondata az új hangon szól, a házban és a halasbódé asztalánál is (`csalad_hang.py`, `magn_*`). Az angol nagyi maradt.
- **Futó játékban ellenőrizve:** a hangok betöltődnek, a gépi leirat érti őket; füllel nem ítélhető meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: Bluem új magyar hangja
- **Szándék (Virág):** „az új hang legyen Bluem”.
- **Megvalósítva:** minden magyar mondata, a rímek és a nyávogás is az új hangon szól, emelés nélkül, kb. 193 Hz (az angol 195). A csoportok: `magb*`, `torz_magb` (`csalad_hang.py`).
- **Futó játékban ellenőrizve:** a hangok betöltődnek, a gépi leirat érti őket; füllel nem ítélhető meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: Bluem magyar hangja följebb
- **Szándék (Virág):** a hangja magasabb legyen, közelebb a „mikorra tervezitek a másodikat” nőhöz, de ne annyira; az angol jobban hasonlít. Terrence angolul túl mély és túl színészes.
- **Megvalósítva:** Bluem magyar mondatai 150 helyett kb. 190 Hz-en szólnak (az angol 195, a kantinos nő 208), új fölvétel nélkül (`csalad_hang.py`, `MAG['B']`). Az elváltoztatott rímek és a nyávogás maradt. Terrence minden angol mondata új hangon szól, játékmód nélkül (Virág a 2-es jelöltet választotta; `angt*`); 125 helyett kb. 150 Hz. A tetkós, vapelős nő öt magyar mondata a Virág választotta új hangon szól (`utca3`); Bluemre Vica a jelölt, minta ment.
- **Futó játékban ellenőrizve:** a hangok betöltődnek; füllel nem ítélhető meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30: a lakás ötöse (beszélgetés, dobozok, telefon, fotók, fülhallgató)
- **Szándék (Virág):** a kanapés beszélgetés legyen tartalmasabb; értse a játékos a dobozokat, a bizalmatlanságot és azt, kié a telefon; elő lehessen hívni a fotókat; legyen ok fölvenni a fülhallgatót.
- **Megvalósítva:**
  - Vacsora közben elmondják a napjukat (`_mesel`, `va_*`): Bluem a babát vagy a harminc kikapcsolt kamerát, Terrence a kéket. A végén szóba kerülnek a képek a lépcső alatt, és onnantól a képkeret hív. Eddig a jobb szélét a lépcső nyelte el.
  - Dobozok: eddig minden új doboz a teljes hosszon indult. Most az este folyamán egyre rövidebb (9, 4,5, 1,8 mp, aztán semmi), a fedél alól egyre kevesebb fény jön, közben elhallgat az eső, és Bluem ott áll a tájban. A másodiknál Terrence megkérdezi, mi jött; Bluem már nem emlékszik.
  - Telefon: narancs tok, a hátán ugyanaz az arckép, mint a névtáblán (`telefon_t.py`, `snitt.gd`). A demóban is megnyílik a régi blog (M., kék pulóver), rögtön utána villan föl a telefon: „M. Megnéznéd ma a ké…”. Terrence munkája is egy kék, úgyhogy mindkettő lehet; nem dől el. A „T” gombjel „Q” lett, mert Terrence telefonjának látszott (a T továbbra is működik).
  - Fülhallgató: vacsora után átszűrődik a gangról a két szomszéd, sűrűsödik tőlük a levegő; ha fölveszi, elhallgatnak. A lépcsők nyila a demóban csak lefekvéskor hív.
- **Futó játékban ellenőrizve:** mindegyik végigjátszva, képen megnézve. A vacsora és a két dobozos mondat magyarul és angolul is hangos. A szomszédok hangerejét füllel nem ellenőriztem.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – 121 a babával, FLIDA, gang és lakás hanggal, elszabaduló könyv

- **Szándék:** Virág: legyen érthető, minek mi az értelme a szobákban, hol vagyunk, mit lehet csinálni; Bluem és Terrence szólaljon meg otthon; a könyv legyen szürreálisabb és játékosabb.
- **Hívás, FLIDA, határ:** a babás megbeszélés neve 121; a FLIDA-ban anyu megvárja Bluemet, elcsitul a bolt, és világos a kérése; a határnál csak német lecke szól, hazaérve magyar nyolcvanas évek.
- **Szoba, bécsi vásár:** egyértelmű a jóéjt, a takaró ugyanaz Bluemmel és nélküle; az újság bal oldalán egy kitalált francia színész, „Vaudry”.
- **Bécsi újság:** a parfüm neve ENGEL, az üvege dőlt, szárnyasan megnyúlt kék csillag, a kupakján glóriával (Virág kérésére, átalakítva).
- **Ovi, utcák:** kacsa vezet; a néni előbb kedves, aztán kibeszél (angolul is hallani); a sétálóutca kirakatai megmozdulnak, billentyűvel is.
- **Gang (`tools/gang.py`):** a lakásba a folyosóról érkezünk. Névtábla fekete-fehér arcképekkel, „Player One: B / Player Two: T” (Virág ötlete; kicsi, rá lehet nagyítani), csengő, bekopogható ablak, Terrence visszainteget.
- **Lakás:** vacsora az első dolog, utána az ágy; szekrény, hűtő, tea, zuhany, csomag halandzsanémet rímeket hoz. Bluem és Terrence hangja: `tools/csalad_hang.py` (lakas_*).
- **Otthoni hülyéskedés:** a rímek németje szándékosan rossz („…hat Harmonika gespielen”), elváltoztatott hangon; nyávogással köszönnek, a teáért Terrence dorombol, a kisszoba emeletéről Bluem lenyávoghat, és a sötétben is ez az utolsó szavuk.
- **A könyv:** hét új bekezdés (kacsa, D. kisasszony és S. úr, értekezlet, Günther, bontás…), és tizenkettő, amely második megnyitásra mást ír (`…x` kulcsok). Günther a következő jelenetben tényleg előkerül.
- **Hol nem tudtam volna, mi a dolgom:** az oviban, az ovi előtt, a konyhában és a telefonfülkéknél sosem jelent meg a hívogató nyíl, mert csak ikonos helyre rajzolódott. Most hét másodperc után mindenhol látszik.
- **Ellenőrizve:** 137 jelenet hibátlanul betölt, ikonok, képpontrács, magára hagyott játék hatféle szakaszon és a gangon (38 mp), próbajátékosok a lakásban és az utcán. A hangok géppel visszaírva; füllel nem hallgattam meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Huntázia rádió, Libibest

- **Szándék:** Virág: Budapest a játékban Libibest, és a rádió hazai helynevei is huntáziaiak legyenek („Patyvamos – Nagymaros, stb.”).
- **Vízállásjelentés (`tools/vizallas_hang.py`, `radio.gd`):** újra fölvéve ugyanazzal a hanggal, Andriséval, ugyanazon a kopott kazettán át: „Itt a Huntázia Rádió, Libibest.”; Dunyha, Ticska, Kumorom, Eszterpom, Patyvamos, Dömpös, Szottyok, Szöszöd. A felirat az új sorokkal együtt vált.
- **Anyu hazatéréskor:** „Na, mi újság Libibesten?” / „So, what's new in Libibest?”, mindkét nyelven újra fölvéve.
- **Ellenőrizve:** beszédfelismerővel visszaíratva, hangerő a régihez mérve. Füllel nem ellenőriztem.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – „Áruház” neonból, és választási plakátok

- **Szándék:** Virág: legyen fantasztikus „Áruház” neon, az Á a régi városi cégér kezdőbetűjére hajazzon; és legyenek 1990-es választási plakátok, „Huntázia 1990”, az átjáró falán.
- **Cégér (`tools/setalo.py`):** a tömbbetűs ÁRUHÁZ helyett rózsaszín kézírás: szív alakú hurok, benne egyenes szár, lent hegyben futnak össze. A Seagarden maradt. A betűk ugyanúgy, egyenként alszanak ki, ahogy Bluem felnő.
- **Plakátok:** bajszos „DR” zöld alapon, „HUNTÁZIA 1990” magas betűkkel, narancs fametszet (valaki széket emel), daueros jelölt kék alapon. Az átjáró pillérén, az ív alatt és a tér új hirdetőoszlopán vannak. Az utca végén, a redőnyön a zöldnek egy kifakult, letépett darabja maradt.
- **Átjáró pillére:** kőlábazatot kapott, mert a lába kilátszott, amikor Bluem mögé ért.
- **Libibest = Budapest:** a világ szabálya, kiírva nincs.
- **Ellenőrizve a futó játékban:** négy ponton megnézve, este és nappal.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – A tér régi aszfaltja

- **Szándék:** Virág: kiskorában a tér repedezett, toldozott aszfalt volt, a térkő később jött.
- **Megvalósítva (`tools/setalo.py`):** a templomtól az átjáró végéig aszfalt van: foltok, repedések, két gödör, egy betemetett árok. A kő az átjáró túlsó küszöbénél kezdődik. A kislány a pillérnél lesz kamasz, és már így lép ki a kőre; vágás nem kell. A küszöb melletti sárga szilánk is eltűnt.
- **Fölírva későbbre:** `docs/fejezetek/13-otletek-prod.md` (anyu szemszöge, utóhang, a szülők).
- **Ellenőrizve a futó játékban:** négy ponton megnézve, esti fényben.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Sétálóutca és kutyaséta: ki hol megy, ki merre néz

- **Szándék:** a GPT mozgásnaplójának két megfigyelése (Virág: „Mehet az utca és a kutya”). Új rajz és hang nincs.
- **Sétálóutca (`setalo.gd`):** anyu nyolc képponttal beljebb, a házak felőli sávban megy, a kislány előtte fut el, a lábuk nem ér össze. A tempó koronként egy kicsit lassul: a futás csúcsa eddig 110-ről 59-re esett egyetlen oszlopnál, most 120, 112, 102, 91, 80, és onnan áll be 68-ra (képpont/másodperc).
- **Kutyaséta (`robogo.gd`):** Argosz azon az oldalon marad, amerre sétálnak. Ha Bluem csak hátranéz, a helyén marad (eddig átszaladt a túloldalra); ha tényleg visszafordulnak, vele fordul. A póráz abból a kezéből indul, amelyik a kutya felé esik.
- **Ellenőrizve a futó játékban:** régi és új egymás mellett, lemérve.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – GPT mozgásnaplója: az első három pont

- **Szándék:** a b738c70-es változathoz írt mozgáskritika első három pontja; a többi megfigyelés, azokhoz most nem nyúltunk.
- **1. Felállás a tévé elől (`haz.gd`):** a követőpont nulláról indult, a kamera egy kockában 152 képpontot ugrott a padlásra. Amíg más mozgatja a képet, a követőpont vele tart. A legnagyobb lépés most 3,6 képpont, mindkét szinten, az első és a második felálláskor is.
- **2. Visszavillanás a haj után:** az előző körben javítva (`kimerevit(true)`); most az óvodánál, a gépcserénél és a könyv–konyha váltásnál is lemérve, normál és átugrott lejátszással: nulla régi kocka. Az időfelirat megvárja az új képet. A két appnál a „Hétfő” az ablak szövegére esett, most a monitor alatt van.
- **3. Futási hibák:** a vonaton a két néni ciklusa a várakozás után újra ellenőrzi a lejátszót, és rendesen takarít (`vonat.gd`). A recept fénye gyenge hivatkozással figyeli a képet (`otthon.gd`): 470 hibasorból nulla lett.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Az ebédlő és a vonat új felvételei

- **Szándék (Virág):** „Vedd föl mindet”: a hangok is a javított szöveget mondják.
- **Megvalósítva:** öt ebédlői és két vonatos beszélgetés, ugyanazokkal a hangokkal (3529 kredit; a magyar szomszéd asztal háromszor készült, az „Apgarja” miatt). A férfi megint kimondja, hogy „Vagy keressen mást.” A palatábla szlogenjei az új időkhöz és szöveghez igazodnak, a két néni mozgása is (`vonat.gd`: SOROK).
- **Ellenőrizve:** a felvételeket gépi leirat vetette össze a szöveggel; emberi fül még nem hallotta. A két jelenet lefut.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – A mesetapéta kontúr nélkül szivárog be

- **Szándék (Virág):** az áttűnés „ne ilyen kontúros legyen, hanem pixelartosabb”.
- **Megvalósítva:** a tépett papír fehér széle elmaradt. A tapéta Bluem mellől kifelé képpontonként, pöttyösen sűrűsödik be az utcába, és ugyanígy ritkul ki (`shaders/tapeta.gdshader`).
- **Futó játékban ellenőrizve:** nyílás és csukódás.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – A háztartási bolt kirakodása a járdán

- **Szándék (Virág):** a mosógép és a dobozok lógjanak rá a járdára.
- **Megvalósítva:** a mosógép, a dobozok és a rajta ülő bácsi öt képponttal lejjebb, a járdán állnak, a járda után rajzolva; a tűzcsap eléjük került. Az árnyékuk a talpuktól indul.
- **Futó játékban ellenőrizve:** Bluem előttük megy el.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Családi fotók: új fejek a poszterfiú rácsán

- **Szándék (Virág):** „ezek még mindig durva fejek a poszterfiúhoz képest”.
- **Megvalósítva:** a sablonfej helyett négy külön, sorról sorra megadott fej (`ember`, `arcuj`), a poszterfiú méreteivel: az arc az arccsonttól az állig szűkül, a szem öt képpont fehérje nélkül, az orr ék alakú árnyék, az árnyék egy darabban fut a nyakba. A fejek egymás felé fordulnak, a gallér a nyak elé fekszik. A festmény dombja nem lóg a keretre. Az üveg tükörképe ugyanebből az alakból van.
- **Tanulság:** kis fejet nem nagyítunk tört számmal, mert a vonásai szétesnek.
- **Futó játékban ellenőrizve:** az első és a harmadik fotó, mindkét végállapotban.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Külső kritika négy felvételről: visszavillanó könyv, kátyú, uborka, lapozás

- **Szándék:** a GPT-kritika hibáit javítani, a jól működő részekhez nem nyúlni (kantin → autó átmenet, két alkalmazás, a tapéta gazdagsága, a könyv firkái).
- **Visszavillanó könyv:** a haj alatt a korábbi hely állóképe maradt fönn. Most a hajból készül az új állókép (`kimerevit(true)`). Mérve képkockánként, előre, visszafelé és átugorva: régen 9 kocka villant vissza, most egy sem.
- **Robogós fiú:** a tapéta akkor kezd csukódni, amikor a fiú 80 képponttal elhagyta Bluemet; ez minden útvonalon megtörténik. A zökkenés az első, majd a hátsó keréknél van. A motor rezgése folyamatosan lép.
- **Fakulás (Virág: „pixeles átsejlés blur helyett, a bluröket a fényudvaroknak hagynám”):** négy fokozat, köztük pöttyös átmenet. A törpék előbb dudorásznak, aztán indulnak.
- **Lapozás:** a forduló lapon rajta van a saját nyomata.
- **Uborka:** hét szelet tizenhárom helyett, kerek, magházzal, háromféle dőléssel.
- **Kívülálló:** a kritika néma részletekből és a kódból készült, nem a teljes demóból. Hogy rájönnek-e a könyv nagyítására, nem tudjuk.

## 2026-12-30 – Berlini, vonatos és hazatérős szövegek; kerek fejtetők

- **Szándék (Virág):** új szövegek a berlini jeleneteknek, a vonatos néniknek és anyu üzeneteinek; a családi fotókon senki ne legyen csúcsfejű.
- **Megvalósítva:** a szövegek bent vannak. A berlini kollégák tegeznek, a képernyőn lévő német is. A kérdőív első magyar válasza „Nem.”, hogy illjen a „Zavarná…?” kérdéshez. A fotókon a haj kerek boltozatra ül (`kobak`).
- **Még nem:** a vonatos nénik felvétele a régi szöveget mondja.
- **Mesetapéta (Virág: „azért váljak el a mesetapétától”):** aki előtte áll (Bluem, a kutya, a fiú, a mosógépen ülő), a körül a minta kifakul. Új jelenetben az `elottuk` listába kell tenni az alakokat.
- **Szövegkönyv lapja:** az átvezetett sorok eltűnnek az átírtak közül.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Mesetapéta a poszterfiú szabályai szerint; családi fotók; könyvszövegek

- **Szándék (Virág):** az arcok és az épületek kövessék a poszterfiú szabályait, az árnyék vetületes legyen, a növények olyanok, „mint az életben”. A felhőházban Holle anyó lakik, a lánnyal rázza a dunyhát, abból hull a hó. A törpék dudorásznak, állva föl-le ringanak. Hófehérke haja ébenfekete. A ludak lúdszerűek. A hósapka a hegy része, a csúcsok szögletesek. Ahol máshol bábuszerű vagy rajzos a kép, ott is eszerint javítunk.
- **Tapéta:** nincs körvonal; a fejek, a tornyok, a vár, a rózsás udvar, a malom és a kuglófház soronként szerkesztett rajz, egy alappal és egy árnyékkal. A nap jobbról süt, minden a saját körvonalának vetületét kapja. A fenyők a határéi, a lomb a sétáé, a rózsa szárról nő, a rét foltokban virágzik. Hét törpe van. A dudorászás saját dallam, gépi hangból (`tools/torpek_hang.py`).
- **Családi fotók:** új arcok ugyanezekkel a szabályokkal; Bluem öt állapota megmaradt.
- **Könyv:** Virág új szövegei bent vannak; az első oldalon a bejegyzés K.-é, nem G.-é.
- **Futó játékban ellenőrizve:** képek a tapétáról és a könyvről magyarul és angolul; a séta érintetlenül végigér; minden betölt; egyforma képpontok. A dudorászást nem hallgattuk meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Sűrűbb mesetapéta, Virág szövegjavításai

- **Szándék (Virág):** a tapéta „ennél legyen komplexebb”; és 24 átírt sor a párbeszédlapról.
- **Tapéta:** a minta 240 helyett 360 képpont széles. Új lakói: vár és lovas, felhőház létrával, malom, odvas tölgy bagollyal, tó hattyúval és csónakkal, hálóinges medve, egymás hátán álló állatok, tökhintó, két gyerek, juhok, gombaházak, kút. Az elöl látszó példány él.
- **Szövegek:** bekerültek az ebédlő kijelzőjére, palatáblájára, Terrence üzenetébe és a hallott beszélgetések szövegébe. Négy angol mondatot a jelentését megtartva simítottunk, mert szó szerint nem angolos. A duo3 vége nem szól a játékban, ezért a javításai a zsolti2-be is átkerültek, a párbeszédlapról pedig lekerültek a nem hallható sorok.
- **Még a régi szól:** a hallott beszélgetések hangja; új fölvétel kell hozzájuk.
- **Futó játékban ellenőrizve:** képek a tapétáról és a kijelzőről, érintetlenül végigér, betöltés 135/0, egyforma képpontok.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Mesetapéta: amikor beindul a képzelete

- **Szándék (Virág):** a gyerekszobájának német mesetapétája „mehetne teljes képernyős akárhova, pixelesen szépen átdolgozva, szimbolizálva a fantáziám triggerelődését”; a helye még nyitott.
- **Megvalósítva:** saját alakokkal rajzolt, ismétlődő minta (`tools/mesetapeta.py`), és egy bármelyik jelenetből hívható darab (`scripts/mesetapeta.gd`). A világ Bluem körül tépett szélű papírként nyílik föl. A minta egyik példánya életre kel (ágy, ludak, törpék, varkocs, macska, sün, füst), a mellette lévő nyomtatott marad. Az alakok, akik ott voltak, elöl maradnak.
- **Első helye:** a második kutyaséta, amikor a robogós fiú közeledik. Mire a fiú a kátyúhoz ér, megint csak egy utca van.
- **Futó játékban ellenőrizve:** képek nyílás, mozgás és csukódás közben; érintetlenül végigér; véletlen nyomkodás elakadás nélkül; betöltés 135/0; egyforma képpontok. A hangját nem hallgattuk meg.
- **Nyitott:** hol jöjjön még elő, és legyen-e jelenet a gyerekszobában, ahol sima tapétaként látszik.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – A Flibs-könyv újra

- **Szándék (Virág):** a könyv „tartalma és kinézete nekem nem elég menő”; írjak „jó sok kamu pszichoszöveget”, lehessen belenagyítani, a szöveg a szokásos szövegdobozban jelenjen meg, lehessen jelenetekhez kötni, és félre is vezethessen. Hozzá régi könyvek képei.
- **Megvalósítva:** zöld vászonkötésű antikváriumi példány. Elöl a védőborító füle, szemben a régi gazda ceruzás sora, alatta valakié, aki utána jött. Három műtermi fénykép (`tools/konyv_abra.py`), 25 bekezdés, három fejezetnyitó tartalomjegyzékkel. Bármelyik bekezdésbe bele lehet nagyítani egérrel vagy a föl-le gombbal: a lap kétszeres lesz, a szöveg a szokásos dobozban olvasható.
- **Melyik mire illik, és melyik visz félre:** a nyomozólapon áll, a játékban sehol.
- **Nem változott:** a két ismeretlen levelezése a margón, és Bluem kézírásos lapjai a végén.
- **Futó játékban ellenőrizve:** képek magyarul és angolul, nagyítás, lapozás, érintetlenül végigér (63 mp), véletlen nyomkodás hiba nélkül, betöltés 134/0.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Szabályos árnyékok

- **Szándék (Virág):** „az árnyékok legyenek matematikailag szabályosak az egész játékban, ne esetlegesek”, „álomszerűvé váláskor hullámosodhatnak”, „ez a vetületező ma az egész játékon menjen át”.
- **Megvalósítva:** `tools/vetulet.py`: a házak, fák, kerítések, oszlopok körvonala elfektetve, ugyanazzal a dőléssel, amit a házfalak árnyékhatára is követ. Kész a kutyaséta teljes utcája. A figurák árnyéka ott a naptól esik (eddig lámpapontokból számolt, ezért házanként másfelé dőlt). A halasbódénál a nap a képen van: az asztalok, a bódé és az emberek árnyéka tőle elfelé, legyezőben esik (`tools/halas_arny.py`); a két senkihez nem tartozó folt kikerült. A családi ház esti utcáján (hazaút, séta haza) nincs többé napárnyék (`utca_este.png`). A szörnyárnyék képpontja kétszer akkora volt, mint a figuráé, most egyforma.
- **Hullámzás:** a kutyaséta második felében, ahogy Bluem egyre inkább figyelve érzi magát, az utca árnyékainak széle lassan hullámozni kezd.
- **Nem változott:** ahol a lámpák vetnek árnyékot (konyha, óvoda, bolt, iroda), ott ez eddig is a lámpából számolt; a homokvárnál is; a sétálóutca este és borult időben játszódik.
- **Futó játékban ellenőrizve:** képek az érintett jelenetekről, betöltés 133/0, rácsmérés tiszta.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – A kutyaséta a hosszú, egyenes utcában

- **Szándék (Virág, „Mehet a kutyaséta”):** „robogós köcsög vhol itt lakott, néha itt mentem el tehát a kutyával”, „a betonépületek, társasházak egyikében”. A játék ezt nem mondja ki.
- **Megvalósítva:** a barackszínű ház után egy új, 1500 képpontos szakasz (`tools/setaut.py`, `N`; `robogo.gd`, `UTCA`): háztartási bolt, előtte a járdán mosógép, rajta egy ember szotyizik és lógatja a lábát (`tartasok.py`, `mosogepes`); tűzcsap, KÉSÉLEZÉS molinó, óriási kék fenyő; három háromemeletes társasház üveg lépcsőházzal, terméskő kerítéssel, kőoszlopos kiskapuval; egyforma sorházak; bölcsi sövénnyel, fedett homokozókkal, óriásplatánnal. Utána jön a videotéka és a park, ahogy eddig. A kátyú és a robogós jelenet a társasházak elé került.
- **Ablakok:** hat ablakon le- és fölhúzható a redőny. A második sétán, amikor Bluem egy ház elé ér, megmozdul egy függöny. Bárkié lehet.
- **Nem változott:** a mondatok, a jelek, a robogós jelenet menete, a park, a hazaút.
- **Eltérés:** a valóságban a sorházak a társasházakkal szemben állnak, itt utánuk jönnek. Az ember a mosógépen Virág képén is ott ül, a szotyi Claude-é.
- **Futó játékban ellenőrizve:** képek mindkét sétáról, betöltés 133/0, rácsmérés tiszta, véletlen nyomkodás hiba nélkül, érintetlenül mindkét séta végigér (75 és 47 mp), böngészőben elindul. A hangot nem hallgattuk meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – A kisállomás

- **Szándék (Virág, „Mehet az állomás”):** a 26 éves Bluem vonatos hazaérkezése a képei alapján készüljön el újra. Név nem kerül be.
- **Megvalósítva:** új, hosszabb hely (1200 képpont, `tools/allomas.py` → `art/vonat/allomas*.png`, `vonat.gd` `_allomas`). Balról sorompó égnek állva, ütközőbak a fűben, magányos motorkocsi, rozsdás vízdaru, fehér őrház piros erkéllyel és SEAGARDEN táblával. Középen az épület: téglás sarkok, mélyvörös eresz, lépcsős téglatömb kerek ablakkal, kék VASÚTÁLLOMÁS tábla, óra, világos váróterem, sötét, üres büfé ép tábla alatt. Jobbra hársfa, hullámos betonkerítés, apu kocsija. A távolban panelek, hagymatornyos templom és a ferdén levágott fehér torony. Bluem leszáll, a vonat az épület mögött továbbmegy, ő végigsétál apuig.
- **Megpiszkálható, magyarázat nélkül:** vízdaru, motorkocsi, őrház, bicikli, az avar.
- **Ha későn ér haza:** csak a tér lámpája ég, az őrház és a váró sötét, a levelekkel borított kocsi ott áll.
- **Nem változott:** a párbeszéd, apu kocsija, a két befejezés.
- **Kikerült:** a fenyők (ott nincsenek) és a szentjánosbogarak (késő ősz van).
- **Eltérés:** a valódi állomáson a vágányok az épület túloldalán vannak, itt egy sétában látszik mindkét oldal. A „Büfé, Étterem” táblából BÜFÉ lett. A sündisznó Claude-é.
- **Javítva közben:** ha a játékos nem nyúlt hozzá, Bluem a peronon ragadt volna; most magától elindul, és a jelenet végigér.
- **Futó játékban ellenőrizve:** képek mindkét változatról, a régi mellé téve; betöltés 133/0, rácsmérés tiszta, véletlen nyomkodás hiba nélkül, böngészőben is elindul. A hangot nem hallgattuk meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – A családi ház és a patak

- **Szándék (Virág, „ha tudod :)”):** a játékbeli ház hasonlítson a valódira, és folyjon mellette a patak. Név, cím, házszám nem kerül be.
- **Megvalósítva:** bézs, kétszintes ház barna kontytetővel, üvegtéglás lépcsőházzal, félig leengedett fa redőnyökkel, terméskő lábazattal, garázskapuval; fehér kovácsoltvas kerítés és kapu; balra patak a két fás part között, csőkorláttal (`tools/robogo.py`). Jobbra fehér kerítésfal és egy kis vegyesbolt (Virág: „régen kis furaszagú mindenesbolt”), odébb hosszú, fehér sarokház sárga párkánnyal és barackszínű ház (`tools/setaut.py`). A kapu a helyén maradt, a séta és a párbeszédek nem változtak.
- **Este:** az üvegtégla mögött ég a villany, és ha valaki fölmegy, csak kockákra esett folt látszik belőle (`haz_feny.gd`, közös a hazasétának és az autóútnak). Az autóút végén a kocsi úgy áll meg, hogy a kapu és a ház egyszerre látszik.
- **Víztorony (Virág: „ettől szabályosan rettegtem kiskoromban”, „lehet még brutálisabb”, „magasabb és szabályosabb”, „geometriailag stabil ovális legyen az alja, a teteje is íveljen”):** az autóút távoli kis tornya helyett óriási betontorony, külön képen (`tools/hazaut.py`, `torony()` → `art/hazaut/torony.png`). Szabályos henger, minden íve ugyanabból a szemmagasságból van szerkesztve; a szár eltakarja az alsó ovális közepét. Magasabb a képernyőnél, ezért a kép fölnéz rá, ahogy odaérnek, aztán vissza (`_fel`). Az antennák Virág emléke miatt vannak rajta („mintha mindig ott lettek volna”), nem az évszám szerint. Claude tette hozzá: a fölnézést, a lassan villogó piros lámpát, a távoli morajlást, és hogy a rádió mellette recseg és elhalkul (`Radio.zavar`). Semmi nem magyarázza. Felnőttként ugyanott kisebb és unalmas lehetne, ez még nincs meg. A hangokat nem hallgattuk meg.
- **Eltérés:** a ház belseje nem változott. A kirakat árui, a bolt táblája és légyfüggönye Claude-é. Virág szerint a képek arra valók, hogy megismerjük, nem történelmi hűségre.
- **Futó játékban ellenőrizve:** képek mindhárom jelenetről nappal és este, betöltés 133/0, véletlen nyomkodás elakadás nélkül.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – A sétálóutca és a Seagarden Áruház

- **Szándék:** „mehet a főutca az áruházzal és a két toronnyal”; az áruház a sétálóutcán volt, „de mindegy, mert nem valós várost építünk, hanem core memoryt”. A `haza.gd` fordítottja: ott a felnőttből lesz kislány, itt a kislányból felnőtt.
- **Megvalósítva:** új jelenet (`setalo.gd`, `tools/setalo.py`), a kamaszszoba és a 41 évesen tett látogatás között. Tér két egyforma toronnyal és kúttal, boltíves átjáró, bolti utca (minden cégérnek saját betűje van), Seagarden ÁRUHÁZ. Anyu elöl megy, az átjáró pillére mögül nem jön elő. Bluem a pillér és az oszlopok takarásában öt lépésben felnő. Vele megy az idő: este helyett borult nappal; az áruházban öblönként kialszik a fény, és a mostani üzletsor lesz ott, a cégér betűnként alszik ki. Saját harangszó.
- **Eltérés az ajánlattól:** nem az átjáró után van egyből a mai áruház. Így az esti, kivilágított állapotot is látni, és a kettő nem külön kép.
- **Ugyanaznap javítva, új fotók alapján:** a templom karcsúbb lett, sötét sisakkal, a tetején szoborral; a kút korsós lánya tálon áll, a korsó a csípőjénél.
- **A templom esti díszvilágítása** fotó alapján: a saját képpontjai kapnak meleg színt, fölfelé fogyva; a régi mellé téve néztük meg. Nappalra elfogy.
- **Futó játékban ellenőrizve:** képek az egész útról, betöltés 132/0, véletlen nyomkodás elakadás nélkül, magától is végigér. A hangot nem hallgattuk meg.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Kisváros, park, videotéka, új betűk

- **Szándék (Virág):** „ez egy kisváros”, nem falu; „park van mellettünk”, és a park később fontos helyszín lehet; videotéka neonos-csemegés vagy a „congratulations” betűjével, Bleibe nélkül, dőlten; nagyobb súly a tipográfiára az egész játékban; szebb dialóguspanel.
- **Megvalósítva:** a gólya, a tyúkok, a parasztház, a kőkereszt és a bálák kikerültek. Helyettük emeletes ház videotékával, garázssor, galambok, park (fasor, korlát, kapu, hinta, betonpad, focikapu, telefonfülke, megálló), a távolban panelek, ezek az autóút végén is. A park a `PARK` vonaltól jobbra van (`setaut.py`, `robogo.gd`), hogy önálló hely lehessen belőle. A cégér betűje: `cegres.py`, `ceger()`. A robogós fiú buboréka vele megy.
- **Dialóguspanel (Virág a sötétet választotta, a színe enyhén igazodjon a környezethez):** `Buborek.lap()` és `panelbetu.gd`. A lap és a perem árnyalata a beszélő körüli képből jön (`Buborek.mer`), helyenként legfeljebb 12 mp-enként mérve. Ugyanez a panel van a választógombokon (`ketto.gd`), a lenyelős mondaton (`nyel.gd`) és Terrence telefonüzenetén (`kantin.gd`).
- **Referencia (Virág, „SEAGARDEN original”):** két képsor a valódi kisvárosról; ami belőlük a játékra érvényes, a `kepi-irany.md` végén van. Rajz még nem készült belőlük.
- **FLIDA-tábla (Virág):** az illatpolc izzós tábláján AMPHLEURA helyett FLIDA áll; az AMPHLEURA későbbi utazásokhoz van eltéve.
- **Futó játékban ellenőrizve:** képsorok az egész sétáról és az autóút végéről, a panel az utcán, a FLIDA-ban és az ebédlőben.
- **Kívülálló:** nem tudjuk.

## 2026-12-30 – Autóút haza, hosszú kutyasétáltatás, élő fák

- **Szándék (Virág):** a helyek közt maga az út legyen az átmenet; „mehet az autóút haza a határról”; a kutyasétáltatás legyen „kevésbé gagyi”, nagyobb besétálható távval; a GRENZE és a FLIDA táblája nyíl legyen; a fa és a bokor „nem elég természetes”.
- **Megvalósítva:**
  - `hazaut.gd`, új jelenet a FLIDA és a másnap reggeli ovi közé, mert az zárja le az 1988-as napot. A kocsi áll a képen, négy réteg megy mögötte: fenyves és hegyek, határ, jegenyék és akácok, falu, a családi ház. Közben besötétedik. A végén kiszállnak a túloldalon, bemennek a kapun, és kigyúlnak az ablakok. Balra gyorsít, jobbra lassít, Space: a rádió. Magától is hazaér, kb. 38 mp.
  - `robogo.gd`: 880 helyett 2620 képpontos út (először falusi volt, lásd a fölötte lévő bejegyzést), mögötte rétegekben mozduló táj. A haver nem áll végig a képben. A fiúk után tovább lehet sétálni, és a végén el lehet ereszteni Argoszt. A második sétán a jelek messzebb vannak egymástól, és hazáig végig kell menni.
  - Argosz új rajza skótjuhász, külön ügetés, vágta, szimatolás, ülés.
  - Lomb: ágvégeken ülő levélcsomók, lyukak, látszó ágak, az egyforma gombócok helyett.
- **Futó játékban ellenőrizve:** képsorok mindkét jelenetről (tartott gombbal, tétlenül, a házból indulva), a fényesség fél másodpercenként mérve: 96-ról 62-re, a legnagyobb lépés 6; minden jelenet betölt, böngészős futás hiba nélkül.
- **Nyitva:** a házban (`haz.gd`) Argosz még a régi, kisebb rajz. Ez az autóút a minta: ha Virágnak jó, a vonat és az ovi → konyha is így készül.
- **Kívülálló:** nem tudjuk.

## 2026-12-29 – Nyelvi lektorálás, új felvételek

**Szándék (Virág):** a könyvbe tűzött emlékek és az egész szöveg szigorú lektorálása (döccenők, nyelvi rétegek, erőltetett magyar), és a jóváhagyott mondatok fölvétele.

**Megvalósítva:**
- Végigolvasva a teljes `szovegek.gd` magyarul és angolul, meg a hallott foszlányok jegyzete. Ami működött, az maradt (a hívás poénjai, Flibs, a Bleibe-oktatások, a foszlányok).
- Könyv: tizenegy emlék újraírva. Kikerült a két betörő és a leszólt autó, mert keresettek voltak; a helyükön olyasmi áll, ami a jelenetben is megtörténik (puha maradt a kéz, papa a többiekről nem szól).
- Réteg: a kicsi Bluem mindenütt „anyut” mond (eddig hol anya, hol anyu), apu is „apuként” írja alá a levelét.
- Döccenők: félmondatok („megint oktatásom lesz”), a lasagnét nem főzik, rádiós mondatok, Terrence régi bejegyzésének angolja megint ugyanazt mondja, mint a magyar.
- Fölvéve: `uj_1`, `mt_1–4` magyarul és angolul; csak magyarul, mert a szövege változott: `uj_3`, `haz_k6`, `hr_masanya`, `i_v4`. A motoros nő saját hangot kapott; kiabál, és ahogy elhúznak, halkul (`Chopper.odaszol`). Összesen kb. 470 kredit a felvétel.

**Futó játékban ellenőrizve:** mind a hat könyvoldalpár (magyar, angol), a címkép három mondata hanggal és felirattal, a jelenetek betöltése, böngészős futás. A felvételeket leiratozóval is visszaellenőriztem a felirattal szemben. **Nem hallgattam meg füllel**, a hanglejtést Virágnak kell.

**Kívülálló:** nem tudjuk.

## 2026-12-29 – Kevesebb trágárság

- **Szándék (Virág):** indokolatlanul ne legyen trágárság; ami marad, legyen természetes és kedélyes.
- **Megvalósítva:** a motoros nő négy mondata, két könyvbejegyzés és egy rádiómondat átírva mindkét nyelven (`mt_1`–`mt_4`, `hk_2b`, `hk_3b`, `ra_q2`). A „cickók” marad.
- **Futó játékban ellenőrizve:** könyv és séta képről.
- **Kívülálló:** nem tudjuk.

## 2026-12-29 – Elakadások, fényes pára, Bluem kézírása, Tavasz ébredése projekt, álmosabb levegő

- **Szándék (Virág):** ne fagyjon be a ház; a séták átmenete legyen fokozatos és egyértelmű irányú; a könyvbe Bluem magától írja az emlékeit; a hívás legyen érthető, „corporate művi happiness”, látványos átszervezési ábrával és hülye projektnévvel; minden más álomszerűbb; lassabban jöjjön az este; több rádióadó szöveggel; mondogató nő a motoros mögött; a takaró ugyanolyan lépcsős legyen, mint a többi rajz.
- **Megvalósítva:**
  - Ház: a tétlen játékos helyett Bluem magától odamegy a fő dologhoz, a cél körül futófény jelzi az utat.
  - Séták: fénylő esőpára (`parafuggony.gd`), Bluem a párában lesz idősebb vagy fiatalabb. Este: lassú, folyamatos sötétedés.
  - Könyv: a végén üres lapok, ide ír Bluem saját kézírással (`tools/kezuras.py`, `kezuras.gd`), ragasztott képekkel (`tools/konyv_kepek.py`). A képek közelről nézhetők, a régebbi bejegyzések visszalapozhatók. Csak olyan van benne, ami a játékban megtörtént.
  - Hívás: Tavasz ébredése projekt, a tavalyi a Pirkadat 2.0. Napirend, címdia, „Laposabb” dia hat szinttel, színes, olvasható ábra (péntek, ma, január), saját céges zene (`tools/tavasz_zene.py`). A lámpa érzékelőjén fogy a fénysor, a falon tábla mutatja, hogy integetni kell; a program kiírja, ha jelentkezésnek veszi.
  - Levegő: `emlek.gdshader` derengése: puha udvar a világos dolgok körül, lilás árnyék, lassan úszó fény, és egy nagyon halk akkord (`tools/alom_hang.py`). A hívás, a gépek, a bolt és a kantin józan marad (`beall.gd`, `DERENG`).
  - Rádiók: öt adó az autóban, négy új a magnón (`adok.gd`). Motoros nő: `tools/chopper.py`. Takaró és apróságok finom rácson, mérő: `tools/lepcso_mero.py`.
- **Futó játékban ellenőrizve:** a ház és a hazatérés tétlen játékossal is végigér; a hívás gombnyomás nélkül végigmegy (146 mp); könyv mindhárom része, angolul is a harmadik; az új levegő az eredeti mellé téve öt helyszínen; az autórádió mind az öt adója.
- **Mit értett meg egy kívülálló:** nem tudjuk, még senki nem játszotta.

## 2026-12-29: Core Memories a főcímen, krémreklám 1988-ból, választás az őrrel

- **Szándék (Virág):** legyen egyértelmű, hogy az őrt is meg lehet kérdezni; a két nő beszélgetése a magyar szomszédokról kerüljön ki egy kiforgatott parfümhirdetésre, 1988-as technikával; a „Core Memories” az egész játék alcíme; az első időfelirat „random hétfő. > egy <” (angolul „a Monday. > one <”), és ne vesszen el a világos háttéren; a címlapon egy motoros árnyképe száguldjon át.
- **Megvalósítva:** `ketto.gd`: anyu kérése után két gondolat közül választ („Megkeresem” / „Megkérdezem a bácsit”), a vitrinnél az utóbbi állandó gomb. `tabla88.gd`: fehér izzós mátrixtábla a DUFT-polcon (elsőre piros volt, de ütötte a magentát) (egy pont egy képpont), közelről hatszoros rácson. Krémreklámként indul, a szlogenek átcsúsznak a két nő mondataiba, a pontok egyik képből a másikba vándorolnak (tégely, flakon, házsor, autó, pék, ablak a gyerekkel, márkanév). A hang ugyanaz a felvétel, a táblából szól (`flida_duft`). A főcímen folyóírásos, zöldes cső bádogtesten (`tools/core_neon.py`, régi budapesti cégérek nyomán), motoros (`tools/chopper.py`), és a hétfős felirat sötét sávon (`tools/felirat.py`).
- **Futó játékban ellenőrizve:** mindkét választás és a vitrin gombja az őrhöz visz; a tábla megnyílik és becsukható; címlap és kantin eleje képről.
- **Kívülálló:** nem tudjuk, a tábla németjéből mennyi jön át annak, aki nem tud németül.

## 2026-12-29 – Séták az emlékek között, mozisabb snittek, a könyv, és hogy Bluem ügyes is lehet

- **Szándék (Virág):** egyértelmű elalvás az autóban; az őrt meg lehessen kérdezni, és Bluem megtapasztalja, milyen ügyesnek lenni; az óvónő ne faggasson; az emlékeket séta kösse össze, ne vágás; mozisabb snittek.
- **Megvalósítva:**
  - Autó: az őr után Bluem szeme magától nehezedik el. Aki rajzol, ébren tartja, gombra rögtön lecsukódik.
  - FLIDA: anyu kérdése után az őr megszólítható (a vitrinből a tükörképe is), és a tesztert egyedül is meg lehet találni. Mindkettő `Beall.ugyes`: az oviban, a konyhában, a boltban és este is számít.
  - Ovi: az őr csak akkor kerül szóba, ha Bluem említi. Ha nem, a néni hozza szóba kint, másképp, ha Bluem reggel köszönt neki. Ezért az `ovi_kint` visszakerült a demóba, az ovi elé.
  - `seta.gd`: az ovitól a körútig egy séta, Bluem egy oszlop mögött kamasz, egy plakát mögött felnőtt lesz. `haza.gd`: ugyanez visszafelé, egy elhúzó busz mögött lesz újra kislány, és a családi ház ablakaiban már a két tévé villog.
  - Kantin: Bleibe-reklám nyitósnittben és a mennyezeti kijelzőn (`reklam.gd`), több tányércsörgés, közelebbi Apgar-beszélgetés, hátizsák a szék mellett.
  - Könyv (`konyv.gd`): három dupla oldal, pecsét, két ismeretlen levelezése a margón, és egy húszas évekbeli váró hangja (`tools/varo.py`).
  - Szerkeszthető kétnyelvű szövegkönyv artifactként (`tools/parbeszed_lap.py`).
- **Futó játékban ellenőrizve (robot):** FLIDA őrrel és egyedül; ovi mindkét ága, a néni köszönéssel és anélkül; a két séta; a kantin végig; a demó szakaszai a képeslapig. Az utcai pár és anyu új kérdése föl van véve magyarul és angolul (`tools/csalad_hang.py`, `utca_par`, `konyha4`; 328 kredit); a pár hangja a távolsággal halkul. A néni mondatai még hang nélkül vannak.
- **Mit értett meg egy kívülálló:** nem tudjuk, még senki nem játszotta.

## 2026-12-29 – Új demósorrend, és Dorka üres ágya a régi szobában

- **Szándék:** a negyvenes Bluem legyen a gerinc, és a játék ne legyen feladatsor. A sorrendet Virág hagyta jóvá.
- **Megvalósítva:**
  - Demó: kantin, autó, FLIDA, ovi, konyha, hívás, régi gép (10), két app (42), péntek a házban (5), kamaszszoba és robogós fiú, hazalátogatás (41), este. A 30 és 37 éves látogatás, meg a ház szombatja a demó utánra került.
  - A két app önálló állomás (`delelott.gd`), a gyerekkori gép sötét üvege után. Norbi közben beszél, a gép használható. Az irodai asztalnál már nincs.
  - Negyvenegy évesen be lehet menni a régi szobába (`szobam.gd`, `_most`): ugyanaz a kép, és Dorka üres ágya az ajtó és a szoba többi része között. Dorka a nappaliban fekszik. Anyu mondata („Oda ne menj be…”) kikerült a jelenetből. Az ágy akkor is ott van, ha állatok nélkül megy a játék.
  - Kantin: amerre a játékos néz, azt hallja jobban; a fülest vissza lehet venni. FLIDA: beszéd közben is lehet sétálni.
  - Rövidítés: az oviból kikerült a kockatorony, a konyhában egy mondatrakás maradt, este egy kör a gépnél.
  - Közelképeknél a játékos kattintása is számít tevékenységnek, így nem lép ki a keze alól a jelenet.
- **Helyesbítés:** a szerkesztési táblázat szerint az ovit két mondatrakásra, a hívást egy keresésre kellett volna húzni. Mindkettő már korábban ennyi volt, ott nem változott semmi.
- **Futó játékban ellenőrizve:** a sorrend robottal végigment a képeslapig; a szobában az asztalra, az ablakra és az ágyra kattintva is az ágy pereménél áll meg; tétlenül 29 mp után kijön.
- **Mit értett meg egy kívülálló:** nem tudjuk, még senki nem játszotta.

## 2026-12-29 – A kétappos délelőtt, első játszható változat

- **Szándék:** Bluem azért maradjon a gép előtt, mert élvezi. Ne feladat legyen, és ne következzen belőle sérülés.
- **Megvalósítva (`ketapp.gd`):**
  - Norbi appja használható: ötig, ebédig és ovizárásig számol, délután már a másnapi ebédig. A „Ne módosítsd!” kikerült.
  - Bluem a céges segéddel csinál egyet, ha a játékos megnyitja az üres lapot. A számláló az első üzenetre kész. A további három üzenet egy esti utcát tesz mögé.
  - A kép ideje húzható, minden ablakban külön állítható, mikor gyullad ki a villany. Minden ablaknak hangja van, az este lejátszható.
  - Bármikor el lehet jönni, bezárni és újra megnyitni is. Közben megy az óra a tálcán.
- **Futó játékban ellenőrizve (robot):** egérrel és billentyűvel végig, magyarul és angolul. Ha a játékos nem nyúl hozzá, 36 mp után megy tovább.
- **Mellékesen:** a közelképek elnyelik a kattintást a tétlenségmérő elől, így kattintgatás közben is letelhet a 35 mp. Itt és a kantinban javítva, a többi közelképnél még nem.
- **Mit értett meg belőle valaki, aki nem ismeri a játékot:** nem tudjuk, még senki nem próbálta.

## 2026-12-29 – Film, telefon, falat

- **Mit (csak `lakas.gd` és `kantin.gd`):**
  - **Film:** ha Bluem nem választ, nincs több mondat, a vetítés indul. A „negyedszer is?” és a „Jó.” csak válasz után hangzik el. Az „Azt nélküled fejeztem be.” után nincs rendezős kitérő.
  - **Telefon:** a rajz, a jelző és a 40×36-os találati terület ugyanabból a pontból számol (`TEL`). Az egérrel keresgélés nem tolja ki a kivárást.
  - **Falat:** a kéz és a kattintás ugyanazt az engedélyt kérdezi (`_ehet`). Rágás közbeni kattintás nem lesz falat.
- **Miért:** Codex/GPT kritikája, 1–3. pont, Virág küldte.
- **Megfigyelve robottal:**
  - A választás megjelenésétől a filmig: hallgatva 14 mp, a két válasszal 16 és 12 mp. Az első javítás után a hallgatás még 28 mp volt, mert a türelem-beállítás alapból duplázza az időt.
  - A film indulásából annyi látszik, hogy az asztalon kigyullad a laptop. A várakozás alatt senki nem mozdul láthatóan.
  - (299,117), (299,107) és (288,117) talál, (375,130) nem, 960×540-es és 1920×1080-as ablakban is. Téves kattintás és keresgélés mellett a kijelző kb. 20 mp után elalszik.
  - Rágás közbeni két kattintás után a következő falat megvárta az új kattintást, és a kéz visszajött, megszakítással és anélkül is.
  - Mellékesen: a kantin elnyelte a kattintást a tétlenségmérő elől, ezért 35 mp után evés közben is magától lépett. Ez javítva.
- **Nem próbáltuk:** emberrel egyiket sem.

## 2026-12-29 – Ovi, konyha, kamaszszoba: amíg mások beszélnek, a játékosnak is van dolga

- **Mit:**
  - **Ovi:** a mesekör alatt Bluem kockatornyot rak ugyanazzal a gombbal, amely a mondatokat továbbviszi. Rossz válasz után a hátizsákos lány átmegy a tornyon, jó válasz után a kisautós fiú is rárak egyet.
  - **Konyha:** anyu három hosszabb beszéde alatt Bluem járkálhat. A legelső beszélgetés végén a játékos megy ki az ajtón.
  - **Kamaszszoba:** nincs bejátszott eleje, rögtön irányítható. A paplan alatt a zseblámpa le- és felkapcsolható: ha ég, anyu megáll az ajtóban, ha nem, továbbmegy.
- **Miért:** Virág: „abszolút semmi játékérzésem nincs”, „Mehet az ovi, aztán a konyha és a kamaszszoba”.
- **Nyom:** `ovi.gd`, `otthon.gd`, `szobam.gd`, `ikonok.gd`, `szovegek.gd`, `tools/demo_naplo.gd`.
- **Megfigyelve robottal:** az oviban 13 helyett 4 mp a leghosszabb szakasz, amikor csak nézni lehet; a szobában 10 helyett 6 mp. A konyhát az utolsó módosítás után nem mértük újra. Emberrel nem próbáltuk.

## 2026-12-29 – A GPT forráskritikája nyomán

- **Mit:**
  - A köszönés következménye eddig sosem szólalt meg (a konyha előbb jön, mint a sarki néni). Átkerült a nyaralásra: „Otthon a sarki néninek se köszön.”
  - A hétfőket a megtalált levél már nem rövidíti, csak az, ha Bluem megmutatta, vagy van kihez fordulnia (Zsolti, Kati).
  - Aki otthon hallgat Terrence-ről, az is hallja: „Abba a lakásba már annyi mindent vettünk.” A veszekedés továbbra is csak a kimondás után jön.
  - Ha a levél eltéve marad, az orgona a kapuból akkor is szóba kerül (tüsszögött tőle, mégis kitette).
  - A demó végén a telefon a párnán van (eddig a lábuknál világított). Ha hozzányúl, Bluem lefelé fordítja; ha kivár, a kijelző magától alszik el, és senki nem mozdul.
  - Nagyi kétszer kínál, nem négyszer, és a kezét egyszerre csak egy mozgás viszi; a „kidobom” mondat kikerült.
  - A hívásban az is megkapja a „jó így, ugye?” kérdést, aki addig semmit nem nyelt le; a választ nem várják meg.
  - A kétappos résznél a játékos zárja be Bluem ablakát, vagy hagyja nyitva. A kolléga szövege szerényebb lett, a „Ja.” kikerült.
  - A filmes estén Terrence arra felel, amit a játékos választott; ha hallgat, elindítja a filmet. *(Helyesbítés: ebben az állapotban a hallgatás után Terrence még rákérdezett, és Bluem igent mondott. Javítva a „Film, telefon, falat” bejegyzésben.)*
  - A kantinban a súgókéz csak akkor van kint, amikor enni lehet *(helyesbítés: két falat között eltűnhetett; javítva ugyanott)*; a harmadik falat a másodikkal együtt megy.
  - Angol és magyar szövegjavítások (nagyi, szék, kontrollersúgó).
- **Nem vettük át:** a hívás vicceinek megritkítását (Virág: „a hívásos rész geci jó”), és a medencében ülős mondatot (Virág döntése: az élményről Bluemnek sosem mesélnek).
- **Anyu mondata:** „Az a lakás a miénk is.” helyett „Azt a lakást mi vettük.” (Virág választotta), magyarul és angolul újra fölvéve (53 kredit, `tools/anyu_hang.py`, `vettuk`).
- **Nyom:** `beall.gd` (`van_kivel`), `jatek.gd`, `otthon.gd`, `nyaralo.gd`, `hazateres.gd`, `lakas.gd`, `hatul.gd`, `kar.gd`, `hivas.gd`, `asztal.gd`, `kantin.gd`, `kor_lakas.gd`, `szovegek.gd`.
- **Ellenőrzés:** a hazatérés mindkét útja és a hívás robottal végigjátszva, a mondatok kiírva; nagyi elutasítása három időpontban, képkockánként legfeljebb egy állás; a telefonos zárás képekről.

## 2026-12-29 – Vágás az átúszás helyett, és egy ajtó, amin a játékos megy át

- **Mit:** Két hely között nincs többé hullámzó elmosódás és elsötétülés: a régi kép 0,4 másodpercig áll, alatta már a következő hely szól, aztán egy kockában ott vagyunk. Ugyanez a házon, a szobán, a gépen, a táboron, a vendégségen, a vonaton és a híváson belül is. A hétfők képszéli hullámzása is megszűnt, csak a hűvösebb szín maradt.
- **Próba (ovi → otthon):** Bluem az ovi ajtajához ér, az kinyílik, mögötte az otthoni konyha, már hallani a csapot. A játékos átviszi rajta, és megállás nélkül a konyhaajtón lép ki.
- **Miért:** Virág: „az átúszások nagyon gázosak”, „ez a hullámos izé”, „mint egy slideshow, abszolút semmi játékérzésem nincs”.
- **Nyom:** `scripts/beall.gd` (`kimerevit`, `elvag`, `takar`, `atlep`), `jatek.gd`, `ovi.gd` (`_ajto`), `otthon.gd`, `hajido.gd`, `haz.gd`, `szobam.gd`, `pc.gd`, `tabor.gd`, `vendeg.gd`, `robogo.gd`, `vonat.gd`, `hivas.gd`, `shaders/emlek.gdshader`; az `atmenet.gdshader` törölve.
- **Hol nézi csak a játékos (robottal mérve, a leghosszabb egybefüggő szakasz):** határ kívülről 8 mp (végig), ovi 13 és 8 mp, otthon 12 és 7 mp, saját szoba 10, 9 és 8 mp, ház eleje 6 mp. A hívás 55 és 37 mp-es szakaszában van mit nyomkodni, a robot ezt nem látja. Az autós rész és a kantin nincs ebben a mérésben.
- **Ellenőrzés:** a demó állomásai kirajzolva végigfutottak, az ajtó képkockánként átnézve.

## 2026-12-29 – Négy hiányzó angol mondat a házban

- **Mit:** Anyu három és nagyi egy mondata (`haz_b2_d`, `haz_b4`, `haz_b6`, `haz_b3`) angolul is megszólal, a meglévő hangjukon.
- **Miért:** angolul némák voltak; Virág kérte a pótlásukat.
- **Nyom:** `tools/csalad_hang.py` (`baba_en`), `hang/sz_haz_b*_en.ogg`.
- **Ellenőrzés:** gépi leirattal szó szerint a szöveg, a hangerejük a magyaréhoz igazodik.

## 2026-12-29 – Apu új angol hangja

- **Mit:** Apu 14 angol mondata új hangon szól (Chuck, a négy minta közül a 4-es). A „Nézed még?” angolul eddig néma volt, most megszólal.
- **Miért:** Virág választotta, hogy angolul se legyen színészkedő.
- **Nyom:** `tools/csalad_hang.py` (az `apu_` csoportok angolul is), `hang/sz_*_en.ogg`. A hang mögötti alapzajt a script kiszűri, az elmotyogott sorokat följebb húzza.
- **Ellenőrzés:** gépi leirattal minden mondat a szöveg szerint hangzik el.

## 2026-12-29 – Apu új magyar hangja

- **Mit:** Apu mind a 20 magyar mondata új hangon szól (Tamás, a négy minta közül a 2-es).
- **Miért:** Virág: az előző túl színészes volt, nem elég kishitű kisvárosi tesitanár. A 2-es mintát Virág választotta.
- **Nyom:** `tools/csalad_hang.py` (`apu_haz`, `apu_tev`, `apu_rud`), `tools/anyu_hang.py` (`asztal_apu`), `hang/sz_*.ogg`.
- **Ellenőrzés:** gépi leirattal visszahallgatva minden mondat a szöveg szerint hangzik el, a vágás nem csonkít. Az angol mondatok még a régi hangon vannak, ahhoz Virág választ.

## 2026-12-29 – A kocsi egyetlen képpontmérettel („MIXEL!”)

- **Mit:** Az egész kocsijelenet egy rácson van (240×135, kétszeres képpont): nagyi, papa, az őr, a szörnyárnyék, a tarkók, a szélvédő, az oldalablak, a táj, a pára, az eső, az ablaktörlő és a fények. Nagyi Virág GPT-képe szerint készült, papa ugyanabban a kocsiban ül. A tányér közeledése 24 (oldalról 10) külön megrajzolt állás.
- **Miért:** Virág: „folt, pixelek fura lépcsőzetessége… léptékének ÁLLANDÓ különbségei (MIXEL!)”. Az ok az volt, hogy a GPT-rajz kockáit tört arányban mintáztuk át, a tányért tört számmal nagyítottuk, a szélvédő pedig fele akkora képpontokból állt, mint az alakok.
- **Nyom:** `tools/kocsi_kozel.py` (a körvonal egyszer, simítva kerül a rácsra; a gpt_kozel.py és az auto_kozel.py helyett), `tools/kocsi_elol.py` (a szelvedo_eso.py helyett), `tools/racs_mero.py`, `scripts/kar.gd`, `scripts/para.gd`, `scripts/szelvedo.gd`, `scripts/vendeg.gd` (a hazaút tája), `shaders/ablaktorlo.gdshader`, `shaders/para_mogott.gdshader`.
- **Ellenőrzés:** a mérő minden képen 0 vegyes kockát talál; élő képernyőképen álló jelenetben a feliratokon kívül szintén nincs eltérés. A szörny lépés közben simán csúszik, ott a rácshoz képest elmozdul, a megállásnál visszaül.

## 2026-12-29 (GPT közelképei a kocsiban, kockás szörnyárnyék)

- **Mit:** Papa, nagyi és a határőr közelképe a Virág által küldött GPT-lapról került be: ugyanazok a formák, színek és vonások, a játék képpontrácsán, kétszeres képponttal. A szülők, papa és nagyi hátulról ugyanebben a nyelvben készült el újra, a visszapillantóban apu szemével együtt. Nagyi felsőteste ép: a karjai a vállából indulnak, előtte enyhén rövidülő tányér, a tenyere alul tartja, a hüvelykujja a peremen. A szendvics néhány lapos folt. A kinti fény bejön a kocsiba: a lámpák hidegen végigfutnak a sziluettek szélén, a féklámpa pirosa fékezéskor és állva erősödik. A szörny az ablaknál és a falra vetülő árnyékok szabályos, lépcsős képpontokból állnak.
- **Miért:** Virág: „a kocsiban pls vedd át gpt közelijeit teljesen”; „szörnyárnyékok már nem pixelartok, hanem elkerekítettek, ez gigagáz”; „szülőknek is ilyen stílusú tarkót”; „a szendó sem kell, hogy részletes legyen”; „a külső világ fényviszonyai az autóbelsőben jöjjenek át”; „miért esett szét így a nagyi?”.
- **Nyom:** `tools/gpt_kozel.py`, `auto_tarko.py`, `auto_kozel.py`, `auto_feny.py`, `szorny_kozel.py`; `scripts/kar.gd`, `hatul.gd`, `szelvedo.gd`; `shaders/falarnyek.gdshader`, `para_mogott.gdshader`; `art/auto/`.
- **Ellenőrzés:** nagyi tányér nélkül is kirajzolva; régi és új árnyék egymás mellett; robot a hatul, otthon, ovi, bolt, halasbode, nyaralo jeleneten. Apu új hangja még nincs felvéve, Virág választ a minták közül.

## 2026-12-29 – Fagyás a címképre visszalépéskor, a robogós rész hangja

- **Mit:** A „Vissza a címképhez” előbb teljesen felszabadítja a jelenetet, és csak utána tölti be a címképet (`beall.gd`, `cimre`). Az átrendezés előtti mentést a játék félreteszi (`allas.cfg.regi`), és tiszta kezdést kínál. Az utcán a zeneválasztó alatt is megnyílik a szünetmenü. A robogós rész 16 mondata megszólal magyarul és angolul. A webes csomag két fájl, az `index.html` fűzi össze.
- **Miért:** Virág: „idefagytam”, „meg régi állapotom maradt itt még”. A fából kivett, de még élő jelenet várakozó ciklusai végtelen körbe estek. A hangokat Virág jóváhagyta (773 kredit lett). A csomag elérte az egy fájlra szabott 32 MiB-ot.
- **Nyom:** `jatek.gd`, `beall.gd`, `utca.gd`, `tools/export_web.sh`, `tools/csalad_hang.py` (`robogos_*`), `hang/sz_rb_*`.
- **Ellenőrzés:** `tools/cimre_robot.gd` valódi gombnyomással minden állomásról visszalép a címképre; böngészőben az étkezőből, az autóból és a robogós részből is. A hangokat csak hosszra ellenőriztem, füllel nem.

## 2026-12-29 – Önkritika: rövidebb, átrendezett demó

- **Mit:** Az új sorrend: étkező, autó, FLIDA, ovi, konyha és családi ház, hívás, régi gép, kamaszszoba a robogós fiúval, két hazatérés, este Terrence-szel, képeslap. A lift, a német hívás, a BOMIDO, a kert, a tánc, Berlin és a harmadik hazatérés a demó után jön. A hívásban egy keresés maradt, a hétvégén két válasz után továbbmegy a játék. A vacsora a filmsorokkal mindenkinek a fő útra került. Az esti lakásban egy meleg fény uralkodik (`shaders/szobafeny.gdshader`), a sötét végén csak a gép és a telefon világít. Egyféle jelölőpont van, és sosem ül Bluemre. A FLIDA polcai hátrébb húzódtak, a fejlécekben felirat van az üres téglalap helyett (`tools/flida_polc.py`).
- **Miért:** Virág: „ne unjam, mert már nagyon unom”, „a gpt javaslatai alapján lehetne sorrendátrendezés”, és kemény önkritikát kért. A demó 32 perc volt, és a legfontosabb este a legtöbb játékosnak kimaradt.
- **Nyom:** `jatek.gd` (SORREND, KORA, `_lepes`), `haz.gd` (`csak`), `hazateres.gd` (`rovid`), `hivas.gd`, `szobam.gd`, `lakas.gd`, `jelzo.gd`. A nyomozótábla tetején ott az új út.
- **Ellenőrzés:** a tapogatózó robot 24,5 perc alatt ér a képeslapig, a tétlen is végigjut; véletlen kattintgatás a házban, a kamaszszobában, a hazatérésben, a hívásban és a lakásban beragadás nélkül; mentés, ikonok, angol kör rendben. Két régi hiba javítva: a hívás örökké tarthatott, és a robogós rész után leállt a magától továbblépés.
- **Még gyenge:** a hazatérés hat perc, ez a leghosszabb egyben. Az ovi homályos. A közelképek (tányér, szendvics, levél) más kézből valónak látszanak.

## 2026-12-29 – A kamasz Bluem új tükörképe, frufru nélkül

- **Mit:** A tükörben Bluem oldalról áll oda (B portré), egy pillanat alatt szembefordul magával (A portré), és amikor elmegy, elfordul. Szemből néha pislog. A haja hosszú, oldalra csúszott copf a háta közepéig. A pattanások a portré képpontrácsán ülnek. A 14 éves kis figura tupírozott frufruja is kikerült, ugyanezt a copfot kapta.
- **Miért:** Virág az A-t és a B-t választotta, és: „sosem volt tupírozott frufrum”. A C portré csak a fordulás köztes kockája, hogy a kép ne ugorjon.
- **Nyom:** `tools/portre.py` (`tukor`, `_copf`), `scripts/tini_tukor.gd`, `tools/figurak.js` (`oldalcopf`), `art/haz/tini_tukor.png`. A régi `tools/tini_tukor.py` kikerült.
- **Ellenőrzés:** a fordulás, a nyomkodás, a pislogás és a bezárás képen és futás közben; 115 szkript betölt; lapgyártó: nincs hiba; a szoba robotpróbája.

## 2026-12-29 – Minden figura az új formavilágban

- **Mit:** A jóváhagyott próbalap módján újrarajzolva mind a 115 figuralap (álló, járó, ülő, guggoló, a kétszeres nagyítás és a mellékszereplők mozdulatai). Az árnyék színt vált (zöldből kékeszöld, pirosból bordó, kékből ultramarin), a közelebbi kar világosabb a törzsnél, a ruha nagyobb nyugodt folt. A kabátos felnőtt Bluemnek gallérja, zsebe, szegélye van; a galléros-árnyékos vonalak a csípőre tett kéznél egyszerűbbek lettek. A hajszínek életkoronként maradtak. A kis figuráknak továbbra sincs arca. A démonárnyékok változatlanok.
- **Miért:** Virág: „Mehet az összes figura”, „gpt formavilágát viszont pls kövesd”.
- **Közben javítva:** a gyerek Bluem két ülő lapja (`bluem_nyar_ul`, `bluem_polo_ul`) felnőtt székhez való lábszárat kapott, most gyerekarányú (Virág vette észre; jelenleg egyik jelenet sem használja őket). A boltban vett sárga kabát (`ruha.gd`) az új zöldeket festi át. A böngészős csomagból kimaradnak a háttérképek használaton kívüli munkafájljai (`export_presets.cfg`), mert a csomag átlépte a feltöltési határt.
- **Nyom:** `tools/figurak.js` (`KEZI`, `HAJ`, `sorra`), `scripts/ruha.gd`, `export_presets.cfg`; a próbafájl (`tools/figurak_proba.js`) beolvadt és kikerült.
- **Ellenőrzés:** régi–új összevető lap minden alakról; lapgyártó: nincs hiba, talpcsúszás 0; 115 szkript betölt; 14 jelenet képen; ház, hazatérés, lakás robotpróbája elakadás nélkül; böngészőben kantin, lakás, ház, óvoda hibátlanul indul.

## 2026-12-29 – Figurapróba: színes árnyékok, teltebb formák

- **Mit:** próbalap négy alakról a mostaniak mellett, és ugyanez a játék három jelenetében. A játék figurái nem változtak.
- **Miért:** Virág kérte a próbalapot, és hogy a formák a GPT-féle csomagot kövessék.
- **Nyom:** `game/tools/figurak_proba.js`, `docs/kepek/figuraproba.png`, `docs/kepek/figuraproba_jelenet.png`.
- **Ellenőrzés:** a próbafigurák minden kockája egyben van, a talpuk a helyén; a kantinban, a lakásban és az óvodánál egymás mellett megnézve. A lakás meleg fényében a haj túl narancs volt, ezért sötétebb lett.

## 2026-12-29 – Két idegen figuracsomag tanulságai

- **Mit:** a mostani figurák két átdolgozott változatát egymás mellé tettem, és a tanulságokat leírtam. A játékban semmi nem változott.
- **Miért:** Virág küldte őket, azzal, hogy a másodikból még semmit ne vegyünk át, csak tanuljunk belőle.
- **Nyom:** `docs/kepi-irany.md`, utolsó szakasz.
- **Ellenőrzés:** a fő figurák egymás mellett, állva és járás közben, a színeik megszámolva.

## 2026-12-29 – A Krampusz-rajz nem akad meg

- **Mit:** Ha a játékos 20 másodpercig nem nyúl a rajzlaphoz, Bluem magától satírozni kezd, és befejezi a rajzot.
- **Miért:** a tétlen próbán a hazalátogatás ezen a ponton örökre megállt; a szabály szerint legfeljebb 35 mp után tovább kell lépnie.
- **Nyom:** `scripts/krampirajz.gd` (`_maga`).
- **Ellenőrzés:** tétlen robot, `hazateres` a végéig.

## 2026-12-29 – A ház közelről, saját ülő tartások, egészséges alakok, portrépróba

- **Mit:** A ház és a hazalátogatás az első másodpercek után közelről követi Bluemet; a teljes metszet csak érkezéskor, az antennánál, az évek alatt és kézi kicsinyítéskor látszik. Amelyik szinten nem vagyunk, félhomályba húzódik, a szobák sarka felé fogy a fény. Nappal a földszinti ablakban nappal van. Nagyítás-váltásnál rövid elsötétülés van, két kép sosem látszik egymáson.
  Figurák: a tévé előtt mindenki másképp ül (anyu előrehajol, apu hátradől, papa besüpped, nagyi a kezére néz); ülve a kisgyerek felsője már egybefüggő (a törzse eddig kifordult önmagából); a nők mellkasa és háta oldalról különbözik; a nyári felső nem pánt nélküli.
  Portrépróba: `docs/kepek/portreproba.png` (papa, nagyi, határőr, Bluem A/B/C) a szobai szőke poszterfiú nyelvén. **A játékban még a régi közelképek vannak.**
- **Miért:** Gemini: a demó 44%-a ugyanaz a metszet, a nagyítás kettős expozíciónak látszik. Virág: a kisgyerek felsője áttetsző, a hát ugyanolyan, mint a mell; a közeli arcok torzak, a minta a poszterfiú. A próbára: „na ez már valami, csak figyelj az arányokra”.
- **Nyom:** `scripts/haz.gd` (`_nagyitas`, `_tavol`, `_figyel`, `_nappal`), `scripts/hazateres.gd`, `scripts/jelenet.gd` (`ugrik`), `shaders/haz_feny.gdshader`, `tools/figurak.js` (`ULT`), `tools/portre.py`, `tools/portre_hatter.py`, `tools/portre_lap.py`.
- **Ellenőrzés:** robotjátékos képei a házról és a hazalátogatásról, minden script betölt. Böngészőben és exportálva még nem néztem.

## 2026-12-29: két app az irodában, és átnéző csomag

**Mit:** az asztalos hétfőn egy kolléga nagy dologként mutatja be az appját. Bluem egy délelőtt alatt megcsinálja ugyanazt (a frissítés gombot is odateszi, aztán rájön, hogy a szám magától számol, és kitörli), egymás mellé teszi a kettőt, annyit mond: „Ja.”, és bezárja a sajátját. Az első változat (a cég a babának írja jóvá) kikerült: közhelyesebb volt, mint ami tényleg történt. A demóról képes átnéző csomag készül.

**Miért:** Virág: egy kolléga agyonértékelt appjához hasonlót bárki csinálhat, Bluem is. Új jelenet nem lett belőle.

**Nyom:** `asztal.gd` `_ketapp`; `game/tools/demo_naplo.gd`, `game/tools/atnezo_csomag.py`.

A jelenet tétlenül elakadt a saját asztal első megnézése után; javítva.

Két egymás utáni beágyazott jelenet (szoba, robogó) után a ház nem kapta vissza a légkörét és a 35 mp-es továbblépést; javítva (`beall.gd`). A ház késői éveiben a magától lépés csak újraindította a várakozást, ezért ott a jelenet saját órája visz tovább (`haz.gd`); 12 és 30 fps-en érintés nélkül végigmegy.

Lassú gépen (kb. 12 képkocka/mp alatt) Bluem ide-oda járt a célpont körül, és ott ragadt; javítva (`jelenet.gd`).

**Ellenőrzés:** a jelenet tétlenül végigér, a két felirat elfér. Tíz képkocka/mp-cel is végigér.

## 2026-12-29: a harmadik GPT-átnézés hibái, és egy saját poén

**Mit:**
- A hazalátogatás látogatásonként ment.
- Ha a gyerek Bluemből nem jön ki a mondat, az külön eset: anyu már viszi is a rajzot.
- Karl neve a gombok közt is ott van annak, aki a kabátnál nem vette észre; apu a papa kabátjának gombját kéri.
- Aki szó nélkül hajolt oda Terrence telefonjához, annak Terrence a sötétben magától mondja, ki írt.
- Az éjszakai rajzolásból csak három perc tétlenség léptet ki; a két fénynél a mozgó egér is gondolkodásnak számít.
- Lefekvés után leesik a fülhallgató, és a határőr mondata a kettejük belső poénja lesz.

**Miért:** a felnőtt Bluemről keveset látni, amikor semmi baj nincs. Virág válaszai a `docs/szereplok.md` elején.

**Nyom:** `hazateres.gd` `honnan`, `gep.gd` `_vendegek`, `lakas.gd` `_sotetben`.

**Ellenőrzés:** a két fény mindhárom ága, a befejezetlen mondat, a hazalátogatás mentésből és tétlenül, a mentés, a képek és a böngésző rendben.

## 2026-12-29: Bluem nem irigy

**Mit:** a kantinban a hitelnél, az Apgarnál, a futásnál és a konyhaszigetnél tiszta marad a levegő, Bluem unottan tologatja az uborkát. A gyerekszobánál, Katinál, a „keressen mást”-nál és az éjszakáknál sűrűsödik.

**Miért:** Virág: a játékban megkeseredettnek látszott, aki irigy mások boldogságára.

**Nyom:** `CLAUDE.md`, a nyomasztás szabályai; `kantin.gd` `UNALMAS`.

**Ellenőrzés:** a jelenet végigér; a sűrűség a két fajta résznél lemérve.

## 2026-12-29: terv a kíváncsiságról

**Mit:** egy jelenet terve, a játék nem változott.

**Miért:** Virág: „tök fontos, de káosz ne legyen belőle”.

**Nyom:** `docs/fejezetek/11-fokusz.md`, utolsó rész.

**Ellenőrzés:** nincs mit futtatni.

## 2026-12-29: a demó új íve, rövidítések, két fény a végén

**Mit:**
- *A demó:* kantin, az út, FLIDA, ovi, otthon, a gyerekkori gép, a ház, a hazalátogatás, aztán az az este (`SORREND`, `DEMO_VEGE` a `jatek.gd`-ben). Ami kimaradt, az a képeslap „Játszom tovább” gombja után jön, törölve semmi nincs. A panel a lakás elé került.
- *A demó vége:* a sötétben két fény ég, Terrence telefonja és Bluem gépe, rajta a gyerekkori rajzával. Folytathatja; amit rajzol, a képeslapra kerül.
- *Terrence telefonja:* amíg világít, a játékos kérdezhet, odahajolhat, vagy csinálja tovább, amit addig. A kérdés nem indul el magától; a konyhából hallani, hogy visszaír.
- *Hazalátogatás:* két kitérés után apu fölhangosítja a tévét. Legközelebb Terrence szó nélkül ott áll, és csend lesz. Apu gombot kér a dobozból, így Käthe levele nem marad ki.
- *Hétfők köre:* a rendelés nem dobja vissza az elejére. Amit megvett, az első nap tényleg jó, aztán megszokják.
- *Rövidebb:* az ovi és a konyha egy-egy mondattal, a táncóra és az évek harmadára, a hívás egy kereséssel.
- *Kantin:* minden kattintás egy falat. Ez eltér a 2026-12-27-i döntéstől, hogy a beszélgetés nem veszhet el.
- *Terrence anyukája:* a három családi mondata egyszerűbb, aforizma nélkül.
- *Technika:* jelenetvégi jelzés nem veszhet el kivilágosodás közben; a fejezetválasztás sosem ír mentést.

**Miért:** Virág továbbküldte a második külső átnézést.

**Nyom:** `docs/fejezetek/11-fokusz.md`, `docs/szereplok.md`.

**Ellenőrzés:** minden érintett jelenet végigér hozzányúlás nélkül is; a két fény mindhárom ága és a gomb útja robottal kipróbálva.

## 2026-12-29: Terrence anyukája, csattanó nélkül

**Mit:** a három mondata a családi képeknél új (`cs_m0`–`cs_m2`, hang nem volt hozzájuk). A teraszon felvett mondatai még a régiek.

**Miért:** Virág: „egyszerű ember konzervatív szarkazmusa legyen”.

**Nyom:** `docs/szereplok.md`, Terrence anyukája.

**Ellenőrzés:** a képek magyarul és angolul megnézve.

## 2026-12-29: külső átnézések (Codex, Gemini) hibái javítva

**Mit:**
- *Mentés:* a fejezetválasztás nem ír a rendes mentésbe, és tiszta lappal indul. Sérült mentésről másolat készül (`allas.cfg.hibas`).
- *Demó vége:* a képeslap utáni kilépőn „Játszom tovább” is van.
- *Hétfők köre:* mindig véget ér. Két letett este elég, ha van kibe kapaszkodni, különben három. Magára hagyva leteszi a telefont. A kert ajtaja nem érintésre visz ki.
- *Hazalátogatás:* ha Bluem nem mondta ki, hogy Terrence-szel él, nem vesznek össze rajta.
- *Ház:* aki sétál, annak több ideje van, mielőtt az idő továbbmegy. A robogós fiúnak adott válasz látszik.
- *Kantin:* működik a szünet ikon, és lenyelés közben nem ér véget a jelenet.
- *Berlin:* kabát nélkül a kijáratnál összehúzza magát, és kijelölődik a hely, ahol a kabátja van. A currywurstnál nem ugrik.
- *Homokvár, tábor:* magára hagyva a vár nem merít percekig vizet; a tábori vászon nem indul el magától.
- *Kisebb:* az óra és a panel életkora, bent maradt növényes kép, a szájharmonika hangja a kertben és a záró liftben.
- *Szöveg:* összeillő félmondatok, hibátlan német tankönyvi mondatok, természetesebb angol, a blogon látszik a szerző és az év, két sötét módú mondat bújtatottabb.

**Miért:** Virág két külső átnézést kért.

**Nyom:** ami döntést kér (vágás, sorrend, hangnem): `docs/fejezetek/11-fokusz.md`, „Külső átnézések”.

**Ellenőrzés:** mentés, sérült mentés, fejezetválasztás és a demó határa robottal; a hétfők köre hozzányúlás nélkül végigér.

## 2026-12-29: átnézés (részletek, emberek, légkör, várakozás)

**Mit:** Virág nagy átnézési kérése.
- *Emberek:* a mellékszereplőknek saját tartásuk és mozdulatuk van (`tools/tartasok.py`, `cselekves.gd`); a BOMIDO őre a pultnak dőlve mutogatja a telefonját az eladónak. Állatok a városban: krokodil, galamb, zsiráf.
- *Terrence családja:* az anyuka szárazabb, magán is nevet (11 mondat, magyar és angol hanggal). A családi képeken Bluem nem ráncos.
- *Légkör:* lámpaudvar és vetett árnyék (`feny.gd`), nosztalgikus gyerekkor, álomszerű hétfők, hosszabb átmenetek, a hang is átúszik. A strandon rap szól.
- *Részletek:* a hívás előtere és a berlini utca (óra, cetlik, ottfelejtett telefon, kesztyű; bicikli, hirdetőoszlop, currywurst).
- *Német:* a telefonnál nem a nyelvtana romlik el, hanem betanult tankönyvi mondatok jönnek ki belőle, hibátlanul és rossz helyen.
- *Homokvár:* nehezebb (a vizes homok is csak előre meglocsolt helyen marad állva). Ha megvan, anyu azt kérdezi: „Ezt egyedül csináltad?” Később több idő jut Bluem mondataira, és a zászló ott áll a szobájában, a polcon.
- *Várakozás:* legkésőbb 35 mp után a játék magától lép (`Beall.MAGATOL`, jelenetenként `magatol()`). Kivétel a tábori színház.
- *Hiba:* beágyazott jelenet után a külső nem kapta vissza a légkörét; javítva (`Beall.levegoje`).

**Miért:** „jöjjön le, hogy mit csinál a karakter”; „max. 35 mp idle után vidd tovább”; „ez a siker hasson ki későbbre”.

**Nyom:** `docs/szereplok.md` (Teljes emberek), `docs/fejezetek/11-fokusz.md` (Újranézés), a táblán új rész.

**Ellenőrzés:** `tools/tetlen_robot.gd` minden jelenetet végigvár úgy, hogy hozzá sem nyúl; a homokvár négy sorrenddel kipróbálva (rossz sorrendben sosem áll meg, jóban igen).

## 2026-12-28 — Simább karmozdulat és vágta, könnyebb kirakó és kifestő

- **Mit (animáció):** a nyúló mozdulat 6 helyett 12 kocka minden generált figurán (a nagyban rajzoltakon is), és fürgébb. A séta egy árnyalattal gyorsabb, a közelképek hamarabb nyílnak. A lift kézzel rajzolt népe változatlan.
- **Mit (Balaton):** nincs rugós ágy és nincs szandál; a fal és a padló a helyükön végigfut. Az `agyrugo` hang törölve.
- **Mit (lovaglás):** a póni 32 lépésképből vágtat (eddig 8), a gyorsulás lendületes, az ugrás íve hosszabb, a táj és a kocsi nem ugrik képpontonként. A bokornál nem torpan meg: ha Bluem nem ugrat, a póni magától átviszi. Balra tartva megáll. A hibátlan végigugratás titka megmaradt.
- **Mit (kirakó, kifestő):** az asztalon két széles hely, a képükre kattintva is nyílnak. A család nem indul el rögtön a harmadik holmi után, 14 másodpercig vár az asztalra. A kirakó mindig négy darabbal indul, húzni is lehet, a darab a saját helyéhez húz, a nyilak csak üres helyekre lépnek. A kifestőben egy mozdulat minden azonos számú foltot befest (12 szín, nem 25 folt), a kijelölt szám foltjai halványan előre látszanak, lenyomva végighúzva is fest. Mindkettő ott folytatódik, ahol abbamaradt, és nem kell befejezni.
- **Mit (hang):** minden kimondott mondat ogg, emiatt a webes csomag 32 987 376 bájt (kb. 567 kB tartalék).
- **Miért:** Virág: „simítsd az animációkon”, „ahol lehet kicsit gyorsítani, de finomat”, „a Balatonról vegyük ki a rugós ágyat” és a szandált, „legyen kevésbé döcögős az a lovas jelenet, a puzzle-özés és a színekkel festés legyen elérhetőbb”. Pista marad.
- **Nyom:** `figurak.js` (`KOZTES`), `figura_lapok.py`, `art/fejezet2/poni.png` (Pixelwright: `poni_32`), `nyaralo.png`, `puszta.gd`, `kozeli.gd`, `nyaralo.gd`, `jelenet.gd`, `hang_tomorit.py`.
- **Ellenőrzés:** a kirakó és a kifestő billentyűvel és egérrel is végigjátszva; véletlen gombnyomásos próba 10 jeleneten script-hiba nélkül (négy nem ért véget a próbaidő alatt: lépcsőház, lakás, körút, ház); 762 mondat és 112 script betölt; böngészőben a nyaraló és a lépcsőház elindul. A mozgást élőben ember még nem látta.

## 2026-12-28 — A terasz megszólal

- **Mit:** Terrence anyukája (Mária, angolul Eryn) és Pista az alattuk lévő teraszról (V.Balu, angolul W.L. Oxley) magyarul és angolul beszél. Bluem néma, csak felirata van.
- **Mit (méret):** a terasz, a ház és a `ht_` jelenet mondatai ogg-ban vannak, mert a webes csomag túllépte a 33 554 432 bájtos határt. Most 33 262 440 bájt, kb. 290 kB a tartalék: a következő hangok előtt újra tömöríteni kell.
- **Miért:** Virág: „Megemeltem, vedd fel”.
- **Nyom:** `game/hang/sz_pn_*.ogg`, `game/tools/forras/csalad/terasz*`, `csalad_hang.py`, `hang_tomorit.py`, `beall.gd` (a `sz_` hang ogg is lehet). ElevenLabs: 1003 kredit.
- **Ellenőrzés:** a terasz két nyelven végigjátszva, mind a 762 kimondott mondat betölt, 112 script betölt, böngészőben a jelenet elindul. Füllel még senki nem hallgatta meg; a vágások hossza a szöveghez illik.

## 2026-12-28 — A terasz hangjai előkészítve, felvételre várnak

- **Mit:** a teraszjelenet felvételi listája kész (`terasz1`–`terasz3`, `terasz_lent`, `terasz_le`), magyarul és angolul. Terrence anyukája: Mária, angolul Eryn; Pista az alattuk lévő teraszról: V.Balu, angolul W.L. Oxley, tompán. Elsőre lelkes, a harmadik látogatásra csak a dolgát mondja.
- **Bluem néma marad:** felnőttként eddig sehol nincs hangja, a teraszon is csak felirata van.
- **Miért:** Virág: „Terasz hangjai”.
- **Nyom:** `game/tools/csalad_hang.py` (`felvesz terasz`, aztán `vag terasz`).
- **Ellenőrzés:** a próbafelvételt a szolgáltató elutasította, mert a kulcs saját kerete (23 000) elfogyott, 27 kredit van rajta. Hang nem készült, kredit nem ment el. A hangválasztást még senki nem hallotta.

## 2026-12-28 — Simább mozgás mindenhol, a csíkok ki, a határőr szemből olvad elő

- **Mit (elakadás):** a robogós jelenetben Bluem a haver robogójáig is elsétálhatott, ahová a fiú sosem ért utána. Most nem jut túl a kátyún, és a várakozás akkor is véget ér, ha a fiú már megállt.
- **Mit (mozgás):** a játék a képernyő valódi felbontásán rajzol, nem 480×270-ben; a figurák, a kocsi, a vonat, a kamera nem ugrik képpontonként. A nyúló kar visszahúzódik, nem ugrik vissza. A vonalakat, köröket, sokszögeket a `kocka.gd` rakja ki képpontból.
- **Mit (árnyalás):** az emlékjelenetek tévésorai kikerültek. A hátterek saját pöttyözése maradt. A rátett effektek (sötét szél, köd, falárnyék, fényfoltok, gőz, füst, a jelenetváltás) sima átmenetek. A sötét mód csík és szemcse nélkül sötétedik.
- **Mit (határőr):** a szörny háromszor annyi képkockából mozog, a körvonala folyamatosan olvad át a szemből álló őrébe, aztán gyullad a lámpa. A végén hátralép a sötétbe; oldalról sosem látszik.
- **Mit (rétegek):** a bécsi vásáron a járókelők igazi lépő alakok, a pultok előtt mennek. A robogós utcában a fa a fal mögött áll, a vezeték a házak mögött fut.
- **Mit (régi hiba):** az utcai esőtánc rétege túlélte a saját jelenetét; most eltűnik vele.
- **Miért:** Virág: „itt elakad”, „a csíkos árnyalás nem jön be”, „ezerszer smoothabb legyen”, „az őr nem muszáj, hogy oldalról legyen ever”, „ez jó raszter”, „ilyen hiba ne legyen” (a fa törzse a falon).
- **Nyom:** `game/project.godot` (canvas_items), `game/scripts/kocka.gd`, `jelenet.gd`, `hatul.gd`, `robogo.gd`, `szobam.gd`, `rajz.gd`; `game/shaders/*`; `game/tools/szorny_kozel.py`, `figurak.js`, `robogo.py`.
- **Ellenőrzés:** 112 script betölt, ikonpróba rossz=0. A robogós rész úgy is végigfut, ha Bluem végig jobbra tart. Véletlen gombnyomásos próba 14 jeleneten script-hiba nélkül; öt közülük (étkezőasztal, berlini átrium, vonat, lépcsőház, hazatérés) nem ért véget a próbaidő alatt. 22 jelenet képe átnézve. Böngészőben három jelenet betölt; valódi gépen a mozgás simaságát még nem látta ember.

## 2026-12-28 — A terasz szűk lett, és három év telik el rajta

- **Mit (hely):** a terasz valódi méretű, a figurák kétszer akkorák, mint máshol. Alacsony födém, közeli falak, befőttes polc, törülköző a kötélen, növények elöl-hátul. Minden látogatásra több a növény és kevesebb a hely. A kilátás arrébb tolódik, ahogy Bluem lép.
- **Mit (kilátás), Virág fotói szerint:** barna erkélyes ház térben, házszámmal és lila sávval; mentazöld torony, tűzfalán árnyalatnyi, rézsútos lapokkal; pasztell ház piros-sárga kockákkal; tölcséres víztorony; piros sávos bolt, parkoló, csuklós busz. Cégfelirat nincs.
- **Mit (történet):** három látogatás, Bluem 37, 39 (szőke) és 42 éves. Elsőre az anyukája hosszan magyaráz a növényekről és a lecsóról, Bluemnek közben az jut eszébe, hogy a muskátlinak arckrémszaga van. Másodszorra két mondat és egy kaktusz, aminek nem kell semmi; a cserepe végül ecsettartó. Harmadszorra belekezd, aztán „Na. Kész az ebéd.”, és dobozban ad lecsót. Bluem parfümös üvegei ott gyűlnek a korláton, és mindegyikben virágzik valami.
- **Miért:** Virág: „sokkal klausztrofóbabb legyen a terasz”, „a növényekről és főzésről magyarázás király, pár év alatt fel is adták”. Hogy föladták, azt senki nem mondja ki.
- **Kitalált:** az összes mondat, a kaktusz, a dobozos lecsó, az életkorok.
- **Nyom:** `game/scripts/panel.gd`, `noveny.gd` (`kaktusz`), `tools/panel.py`, `tools/figurak.js` (`bluem_39`).
- **Ellenőrzés:** magyarul és angolul végigjátszva, három véletlen gombnyomásos próba, 111 script betölt. Hang nincs hozzá; ember még nem játszotta.

## 2026-12-28 — A terasz a lakótelepen, két hét a polcon, és Bluem frufruja

- **Mit (terasz):** új jelenet Bluem lakása után. Terrence szülei egy panel ötödik emeletén laknak, a teraszuk tele növénnyel. Felülről látni a játszós dombot gyerekekkel és kutyákkal, mögötte az óvodát, az iskolát, a rendelőt, a kisboltot és a mászókákat. A panelek oldala látszik, középen lépcsőházi ablaksorral, egyetlen nagy, rézsútos, szögletes színmezővel, nagy antennákkal. Bluem parfümöt visz, növényt kap.
- **Mit (polc):** a növény tizennégy nap alatt elszárad Bluem krémjei és parfümjei között, amelyek naponta szaporodnak. A végén az anyuka telefonál. Az elszáradt növény ezután a lakásban, a krémes polcon marad.
- **Mit (frufru):** 2013-tól, vagyis 29 éves korától minden felnőtt Bluemnek frufruja van, és mindig másképp áll rosszul: túl rövid és ferde, kettévált, fölcsapódott, a füles alatt letapadt. A családi fotókon is.
- **Mit (családi fotók):** az állkapocsról lekerült a dudor. A fejforma rendes, csak az orr, a száj melletti árok és a szigorúránc erősödik föl.
- **Miért:** Virág kérései. A település neve nem szerepel a játékban.
- **Kitalált:** a terasz összes mondata, Pista a negyediken, a kis barna kutya, a telefonbeszélgetés, a kérdés, hogy „ennek olyan szaga van, mint az arckrémemnek”.
- **Nyom:** `game/scripts/panel.gd`, `noveny.gd`, `lakas.gd` (`_leveles`), `tools/panel.py`, `tools/figurak.js` (`frufru` 1–5, `terianyu`), `tools/csaladi.py`; mentett: `Beall.noveny`; közvetlen link: `#panel`.
- **Ellenőrzés:** 111 script betölt, a terasz magyarul és angolul végigjátszva, véletlen gombnyomásos próba a teraszon, a lakásban és a házban. A mondatoknak még nincs hangjuk; ember még nem játszotta végig.

## 2026-12-28 — Käthe levele: hová megy vele Bluem; a családi fotók átrajzolva

- **Mit (a ház, 37 és 41 évesen):** miután elolvasta, a levél Bluem kezében marad. Nincs kérdés és nincs választólap: ha így megy ki a kapun, hazaviszi; ha visszamegy a dobozhoz, visszateszi; ha fölmegy anyuhoz, megmutatja.
- **Hazavitte:** 41 évesen üres a hely a gombok közt („Gombot keresel?”). A lakásban a párnája alatt van; ha előveszi, Terrence megkérdezi, mit olvas. „Semmit.”
- **Visszatette:** 41 évesen valaki masnira kötötte a szalagot. A végén a doboz a szatyorral együtt Bluemé lesz, otthon a polcon áll. Terrence gombot kér belőle, Bluem ledobja neki.
- **Megmutatta:** anyu már tudja, hol volt, és mi van még benne. Hogy ki volt Käthe, arra nem felel. Az orgonaágat Bluemnek adja (otthon bekeretezve lóg), a levél 41 évesen a mindig félrecsúszó kép mögül lóg ki. Bluem ezután a szoba túlsó végéből már nem fordul oda, ha Terrence telefonja felvillan.
- **Családi fotók (Virág, 2026-12-28):** Terrence anyukája rövid, hullámos, féloldalt elválasztott szőke. A kép mindig a valódi, átlagos arccal indul; Bluem figyelme nagyítja föl a kisebb hibáit, és közben a többiek elhalványulnak. Ha elnéz róla, visszahúzódik. A tortán számgyertya: 40, és épp rosszul esik rá a fény. Az anyuka mondatai csak akkor jelennek meg, ha Bluem nézi.
- **Miért:** Virág kérése. A levélnél Bluem eldöntheti, hogy nagyi lesz-e belőle; egyik út sem jobb.
- **Kitalált:** anyu, apu és Terrence mondatai a levélről, az orgona és a tüsszögés; az anyuka hosszú hajas mondata.
- **Nyom:** `game/scripts/hazateres.gd` (`_doboz_nyit`, `_mutatja`), `lakas.gd` (`_parnaalatt`, `_gombos`, `_orgona`), `csaladi.gd`, `tools/kathe_rajz.py`, `tools/csaladi.py`; mentett: `Beall.levele`.
- **Ellenőrzés:** mindhárom út végigjátszva robottal, a háztól a lakásig. Hang még nincs hozzá.

## 2026-12-28 — Terrence rakodik, és fölállítja Bluemet a gép mellől

- **Mit (lakás, este):** amíg Bluem másfelé jár, Terrence konyharuhába tekerve eltesz pár dolgot; estéről estére kevesebb van a helyén. Ha Bluem közel megy, becsuk egy fiókot, és teát kínál. A gépnél először teát visz, másodszor a vállára teszi a kezét, harmadszor lekapcsolja a monitort: „Gyere, kihűl a vacsora.” Aznap este nincs több nyomozás. Ettől kezdve a következő estéken hamarabb jön.
- **A kanapén** filmből idéz. Bluem sem a filmre, sem a rendezőre nem emlékszik, és Terrence ezt szereti benne. Csak a melegebb fényből látszik.
- **Családi fotók:** Terrence anyukájának három képe. Ha Bluem nézi, a saját arca csúnyára rajzolódik; ha Terrence, akkor ugyanazon a képen rendes. Az üvegen a néző tükörképe látszik.
- **Miért:** Virág kérése. A nyomozás megfordul: Bluem titkot lát abban, hogy Terrence dug előle valamit, pedig vigyáz rá. Hogy a telefonján ki ír, továbbra sem derül ki.
- **Határ:** hogy mit és miért tesz el, senki nem mondja ki; nincs hozzá közelkép, és nem lehet megkeresni. Ez nem lehet feladvány.
- **Kitalált:** a mondatok, a film, a keresések, a fotók és rajtuk Terrence anyukájának külseje, a kisfiú.
- **Nyom:** `game/scripts/lakas.gd` (`_pakol`, `_gep`, `_filmes`, `_fotok`), `csaladi.gd`, `level_olvas.gd`, `tools/csaladi.py`, `tools/kereso.py`; mentett: `Beall.elrakta`, `Beall.felallt`.
- **Ellenőrzés:** az este végigjátszva magyarul, a hétfők körében angolul is; reggel Terrence nem rakodik. Hang még nincs a mondatokhoz.

## 2026-12-28 — A robogós fiú, és a rossz érzés, ami később bármikor visszajön

- **Mit:** új rész a házban, a gyerekszoba és papa halála között. Nyár, Bluem tizenöt, Argoszt sétáltatja: szőkésbarna haj, top, pattanásos váll, rózsaszín napszemüveg. A hosszú rasztás robogós fiú egyszer odaszól neki, aztán a haverjával nevet. Egy este brahiból fölhívja a vezetékest. Anyu nagy feneket kerít neki. A második sétán minden jelnek látszik, a fiú mégis oda se néz, a haverjának dudál, a kátyú miatt lassít. Bluem körül kialszanak a színek.
- **Később:** `jelek.gd`. Aki végigment ezen, annál a felnőtt jelenetekben jelenetenként legfeljebb egyszer távoli robogó közeledik, a fénye végigsöpör, pár dolog fölcsillan, megsűrűsödik a levegő, aztán elmegy. A csillanások mögött nincs semmi. Terrence megvillanó telefonjánál és Käthe levelénél is előjön. Két alkalom közt legalább hetven másodperc telik el.
- **Miért:** Virág: „a jelek tévesek, és ezt később bármikor rossz érzésként újból érezni”. A történet az ő emléke; kitalált benne a párbeszéd, a kátyú és a haver.
- **Napszemüveg:** Virág kérése, hogy Bluem fölvehesse, amikor mentoráltnak érzi magát. A felnőtt figura kész (`bluem_felnott_napsz`), a mentoros jelenet még nincs meg, ezért még sehol nem vehető föl.
- **Fekete póló:** a robogós fiú és Terrence is ebben jár, minden rajzán (Virág).
- **Nyom:** `game/scripts/robogo.gd`, `jelek.gd`, `haz.gd` (`_robogos`), `jatek.gd` (`GYEREK`), `lakas.gd`, `hazateres.gd`, `tools/robogo.py`, `tools/figurak.js`. Menü: „A robogós fiú”; közvetlenül: `#haz=robogos`.
- **Ellenőrzés:** végigjátszva magyarul és tétlenül angolul is lemegy magától; véletlen nyomkodásra nem akad el. A rossz érzést a folyosón és a lakásban az eredeti mellé téve néztem. Hang még nincs a mondatokhoz.

## 2026-12-28 — Három javítás kívülálló szemmel

- **Mit:** 1. Az étkezőben Terrence üzen, a kolléga pedig a nevén szólítja Bluemet. 2. A ház magától továbbmegy, ha a játékos elakad (kb. fél perc tétlenség), a gyerekszoba reggele és a bécsi vásár is. 3. Két kor között Bluem hátulról látszik, és a hajszínei végigfutnak a haján: előre a tövétől lefelé, vissza a végétől fölfelé; a válla és a ruhája vele nő.
- **Miért:** Virág: „az időrendre kellene valami smart solution”. A hajszínek sorát ő adta meg, így évszám és felirat nem kell. A jelenetek sorrendje nem változott.
- **Utána:** Virág: „Legyen gyorsabb a haj”. Fele annyi idő: 1,5–2,3 másodperc.
- **Nyom:** `scripts/hajido.gd`, `shaders/hajido.gdshader`, `tools/hatulrol.py`, `art/kozben/`, `scripts/jatek.gd` (KORA: hány éves a jelenet elején és végén), `scripts/kantin.gd`, `scripts/haz.gd`, `scripts/szobam.gd`.
- **Ellenőrzés:** a ház érintés nélkül végigér, az étkező végigjátszva, a lánc átmenetei kilistázva, képernyőképek. A nyitány uborkás átmenete megmaradt, ott nincs hajkép. Terrence mondata és a pontos életkorok Claude-tól vannak.

## 2026-12-28 — Berlin: az átrium és az utca

- **Mit:** új jelenet a táncóra évei és a vonat között: hotel üvegtetős átriuma kínai étteremmel, híddal, szusizóval, divatbolttal; vendéggép a kiírással és a nyilvános kvízzel; utána havas utca a toronnyal. Bluem sötétbarna, frufruval. Ezen kívül: a hívás legfeljebb hat másodpercet vár a kinti beszélgetésre, és a mondatválasztó súgója is ikonos lett.
- **Miért:** Virág: „Mehet az átrium”, „berlinben barna/fekete haja volt, és akkor vágott magának frufrut”, „nézd át, hogy kívülálló szemmel hol érthetetlen a sztori és hol túl lassú és akadós”.
- **Nyom:** `scripts/berlin.gd`, `scripts/berlin_utca.gd`, `tools/berlin.py`, `tools/figurak.js`, `tools/felirat.py`, `scripts/hivas.gd`, `scripts/mondat.gd`, `scripts/akado.gd`, `docs/fejezetek/08`, `12-kivulallo-szem.md`.
- **Ellenőrzés:** két végigjátszó próba (magyarul szólva, angolul lenyelve), majompróba elakadás nélkül, képernyőképek, 105 script betölt, ikonpróba 0 hiba, böngészős betöltés. A német mondatoknak nincs hangja; élő ember még nem játszotta.

## 2026-12-28 — A robogós fiú előrébb, és „látszani valakinek”

- **Mit:** Virág döntése a fókuszlapon és a CLAUDE.md-ben: a robogós fiú a minta kezdete, ebből nő ki, hogy Bluem csak ott marad meg valaminél, ahol figyelik; van olyan vég, ahol magáért csinálja. Második üzenete: szivárványos aura és szupererő, amíg figyelik; kiszürkülés és átérő démonok, amikor kiderül, hogy a mentor azt sem tudja, kicsoda; nem didaktikus. A játékban még nincs megépítve.
- **Miért:** Virág üzenete.
- **Nyom:** `docs/fejezetek/11-fokusz.md`, `CLAUDE.md`, detektívtábla.
- **Ellenőrzés:** jegyzet, nincs mit futtatni.

## 2026-12-28 — Berlin: a kvíz nyilvános volt

- **Mit:** a jegyzetekben és a táblán javítva: a kvíz a támogatott cég nyilvános honlapján volt, senki nem szólt rá Bluemre; az érzés belülről jött. Terrence blogja kikerült a berlini részből.
- **Miért:** Virág pontosította a saját történetét.
- **Nyom:** `docs/fejezetek/08-otletek-nemetorszag.md`, `11-fokusz.md`, `10-hetfok-kore.md`.
- **Ellenőrzés:** a kvíz minden említése átnézve a `docs/` lapjain.

## 2026-12-28 — A pesti lány naplója: gyöngyvér

- **Mit:** a kitalált naplóíró neve pötyi helyett gyöngyvér (fül és fejléc). A rajz fájlneve (`potyi_rajz`) maradt.
- **Miért:** Virág kérése.
- **Nyom:** `game/scripts/pc.gd`, `szovegek.gd`.
- **Ellenőrzés:** képernyőképen a fül és a fejléc.

## 2026-12-28 — Fókuszjavaslat: ami öröklődik

- **Mit:** az összes fejezetlap és a kártyák átnézése; javaslat, hogyan álljon középre a Käthe–Gréti–Terrence-szál. A játékban semmi nem változott. A berlini átrium rajza erre vár.
- **Miért:** Virág kérése (féltékenység, továbbvitt minták, belső szorongás; kint a mosolygós marás, Berlinben is).
- **Nyom:** `docs/fejezetek/11-fokusz.md`, a detektívtábla felső sávja.
- **Virág döntése:** a macskás minta befejezés, a gigapozitív és a kompromisszumos között. A baba-szál a „mennyire veszik komolyan” kérdésé.
- **Ellenőrzés:** a kész nyomok összevetve a kóddal (`lakas.gd`, `hazateres.gd`, `pc.gd`, `haz.gd`).

## 2026-12-28 – Hely a webes csomagban; miért hétfő

**Mit:** 13 hosszú háttérhang wav helyett ogg, a csomag 1,7 MB-tal kisebb. Beírva, hogy a hétfő Bluem heti egy irodai napja.
**Miért:** A berlini átriumhoz hely kell; a hétfőt Virág magyarázta meg.
**Nyom:** `tools/hang_tomorit.py`, `beall.gd` (`hangut`, `koros`), `pc.gd`, `ora.gd`, `hangolo.gd`, `CLAUDE.md`, `docs/fejezetek/10-hetfok-kore.md`.
**Ellenőrzés:** 103 szkript betölt, a hívás és a lakás robotja végigér, négy hangnál a minták száma egyezik. Füllel nincs meghallgatva.

## 2026-12-28 – A Márk-szál kimarad

**Mit:** Kikerült a tervből és a tábláról. A gyűjteményben (`docs/sztori-a-kartyakbol.md`) megmarad.
**Miért:** Virág döntése.
**Nyom:** `docs/fejezetek/10-hetfok-kore.md`, detektívtábla.
**Ellenőrzés:** nincs mit futtatni, a játékban nem szerepelt.

## 2026-12-28 – Krampi rajza, rajzok a falon, urna

**Mit:** Keretezett állatok és családtagok a szülői ház falán, látogatásról látogatásra több. Az utolsó látogatáson anyu megkéri Bluemet, hogy rajzolja le Krampuszt. A kertből kikerült Krampusz halma, az urnája a szekrény tetején áll.
**Miért:** Virág: így volt, „és ick”; „nem sírja, urnája van”; a rajzok egész állatok, színes háttérrel.
**Nyom:** `hazateres.gd` (`_lerajzolja`, `_rajzok_fal`), `krampirajz.gd`, `beall.gd` (`krampi`, mentve), `tools/haz_rajzok.py`, `szovegek.gd` (`ht_r*`, `sug_krampi_*`).
**Ellenőrzés:** robot rajzzal, rajz nélkül és állatok nélkül is végigjut; 103 szkript betölt; képeken megnézve magyarul. Egérrel, angolul és hanggal nincs kipróbálva.

## 2026-12-28 – Terv: amit rajzolnia kellett

**Mit:** Háziállatok és családtagok, Krampusz a halála után is; a saját, elvont rajza senkit nem érdekel.
**Miért:** Virág saját története.
**Nyom:** `docs/fejezetek/10-hetfok-kore.md`, detektívtábla.
**Ellenőrzés:** nincs mit futtatni, ez terv.

## 2026-12-28 – Két külön nagypapa

**Mit:** A festő nagypapa apu apukája; Karcsi, vagyis Käthe Karlja anyu apukája.
**Miért:** Virág pontosította.
**Nyom:** `docs/fejezetek/09-kathe-greta.md`, `docs/szereplok.md`, detektívtábla.
**Ellenőrzés:** nincs mit futtatni, jegyzet.

## 2026-12-28 – Terv: a berlini iroda helyszíne

**Mit:** Tömeghotel épületében lévő iroda, fedett átrium kínai étteremmel, sushizóval és bolttal, a metró felé menet a torony.
**Miért:** Virág leírása a kiküldetésről.
**Nyom:** `docs/fejezetek/08-otletek-nemetorszag.md`, detektívtábla (Berlin-sáv).
**Ellenőrzés:** nincs mit futtatni, ez terv.

## 2026-12-28 – Terv: a baba, akit nem kell betanítani

**Mit:** Későbbi szál: Bluem előbb látja meg az intraneten, hogy készül egy baba az ő munkájára; mosolyogva legyintenek, aztán jön a bejelentés.
**Miért:** Virág: „legyen ilyen vonal később is”.
**Nyom:** detektívtábla, `docs/fejezetek/10-hetfok-kore.md`. A játékban még nincs kész.
**Ellenőrzés:** nincs mit futtatni, ez terv.

## 2026-12-28 – A hétfők első köre, és a rejtély a tábla közepén

**Mit:** Négy új jelenet egy körben: reggel ruhát választ, lift, ovi kertje, este telefon. Két kiút, visszaeséssel. A liftben ruhánként két bújtatott beszólás, magyarul és angolul. Öt gyerekkori döntés hat rá. A detektívtábla közepén a Käthe–Gréti-nyomozás áll, nyom és ellennyom párokkal; felkerült Berlin, a csúszó karrier és a történetgyűjtemény.
**Miért:** Virág: „találjon örömet az ovi kertjében egyedül játszva, és akkor megszakad a loop”; „a gyerekkori dolgok felnőtt hétfőkre hatása nem elég erős”; „ne legyen egyenes út a megbékélés”; „mindenébe legyen beleszólva”; „ezek a dolgok mindig bújtatottan”.
**Nyom:** `kor_lakas.gd`, `kor_lift.gd`, `kert.gd`, `ruha.gd`, `jatek.gd` (`_kor`), `beall.gd` (`koszont`, `homok`, `zsolti`, `kor`), `docs/fejezetek/10-hetfok-kore.md`, `08-otletek-nemetorszag.md`.
**Ellenőrzés:** robot végigjátszotta mindhárom úton (kert, letette, mindig rendel); közben elakadt az új játék indítása, javítva. Képek mind a négy jelenetről. A beszólásoknak nincs hangjuk. A webes csomagban már csak kb. 40 KB hely maradt.

## 2026-12-28 – Terv: a felnőtt hétfők köre

**Mit:** A detektívtáblán: lift (elhúzódnak) → ovi (nem veszik be a játékba) → este rendel → megjön, másnap azt használja → lift. Zsolti, Kati vagy Käthe levele kinyitja a kiutat, de a megbékélés a játékos döntése: este megrendeli vagy leteszi. Külön szál: 32 évesen Terrence-t másolja, grafikát tanul.
**Miért:** Virág rajzolta a táblára, és: „a megbékélés döntés kérdése legyen”.
**Nyom:** detektívtábla; a játékban még nincs kész.
**Ellenőrzés:** nincs mit futtatni, ez terv.

## 2026-12-28 – Detektívtábla a játék építéséhez

**Mit:** Külön tábla: mi történik a játékban, és hol tér vissza; alatta hely az ötleteknek. https://claude.ai/artifact/967CUuRyNNoaJRRMAySyH3
**Miért:** Virág: „fel kellene rajzolni egy ilyen detektívtáblát csak a játéképítéshez”.
**Nyom:** a tábla a `beall.gd` döntéseiből készült. Ha új következmény épül, ide is felkerül. A játékban nem jelenik meg.
**Ellenőrzés:** a szálak a kódból vannak kikeresve; a tábla képét nem néztem meg.

## 2026-12-28 – Krumpli, nyúl, kolbász a téeszelnöktől

**Mit:** Anyunál marad a krumpli; nagyi: „Tegnap hozott nyulat.”; a padlásgerendán két pár kolbász lóg, felirat nélkül.
**Miért:** Virág: „a krumpli jó, vagy hozott nyulat (nyúlhúst), vagy kolbászt”.
**Nyom:** `szovegek.gd` (`szv_teesz_nagyi2`), `haz.gd` (`_kolbasz`).
**Ellenőrzés:** képek közelről és messziről, robot mindkét nyelven.

## 2026-12-28 – A vidrás szombat már a rendszerváltás után

**Mit:** Papa mondatában a tanácselnökből volt téeszelnök lett (magyarul és angolul újra felvéve, 39 kredit), a rá adott válaszok is ehhez igazodnak. A lépcső mellett ott az iskolatáska.
**Miért:** Virág: „a vidrás időkben már meglehet volt tsz-elnököt kéne említenünk”, „már demokrácia lehetett, már sulis voltam, amikor állataink lettek”. A házban csak ettől a résztől vannak állatok; az ovis rész kutyája idegen, az maradt.
**Nyom:** `szovegek.gd` (`haz_v1`, `szv_teesz_…`), `haz.gd` (`_taska`), `tools/csalad_hang.py` (`haz_teesz`).
**Ellenőrzés:** robot mindkét nyelven, képek közelről és messziről. A hang füllel nem ellenőrzött.

## 2026-12-28 – Hallott szavak a házban (szópróba)

**Mit:** A gyerekkori szombaton Bluem szavakat gyűjt: „Hollómagas” (képeslap a telefonnál), „Karl” (névcímke a nagykabát bélésében), „tanácselnök” (papa a vidra előtt), „Gréti” (nagyi ejti el, ha Hollómagasról kérdezik). Papírfecniként a kép bal alsó sarkában vannak. Anyunál, apunál, papánál, nagyinál kimondhatja vagy lenyelheti őket; van, ami ott marad, és van, amit tovább lehet vinni. Utóélet: a képeslap eltűnik (apu) vagy a kék váza mellé kerül (anyu); papa Karl nevére csak játszani kezd; ha nagyitól kérdezte, a névcímke évekkel később ott van a gombos dobozban Käthe levele mellett; ami a zsebében maradt, az a párnája alatt van. Mellé: a földszinti ablakban nappal már nappal van, és az új súgósor azonnal felváltja a régit.
**Miért:** Virág: „nézzük, mitől lenne játékszerűbb?”, majd „Jöhet a szópróba”. A hallott szó a tárgy; hogy mi a jó válasz, azt semmi nem jelzi.
**Nyom:** `scripts/szo.gd`, `haz.gd` (`_szolit`, `_felel`, `_szavas`, `_kepeslap`), `szobam.gd`, `hazateres.gd` (`_nevcimke`), `beall.gd` (`szavak`), `tools/haz_ablak_nappal.py`.
**Ellenőrzés:** robot végigjátszotta az ágakat magyarul és angolul, képek közelről. Hangja még nincs ezeknek a mondatoknak (elfogyott a keret), füllel nem ellenőrzött.

## 2026-12-28 – A ház és a padlásszoba nagyban is megépítve, egyenes profilok, a poszter fiúja

- **Mit:**
  - Átnéztem mind a 293 képet, keveredik-e bennük a képpontméret. A rajzok maguk rendben vannak (két képen akad néhány apró folt). A keveredést a kétszeres kameranagyítás okozta: a felnagyított háttér raszterén éles feliratok és fények álltak.
  - Nagyításkor a ház (`haz.gd`, `hazateres.gd`) és a padlásszoba (`szobam.gd`, mindig közelről látszik) külön, nagyban megrajzolt képre vált: ház, udvar, ég, szoba, a három gondolatkép, poszterek, bécsi álom, fenyő, 25 figuralap. Raszter egyikben sincs. A háziállatok, babák és kacatok a kis rajzból finomodtak, nem új rajzok.
  - A háromszoros nagyítás megszűnt. A lámpafény, a tévé, a gondolat széle, a fényfoltok, az árnyék, az antenna és a samli közelről finom. A távoli házképről is lekerült a raszter, az udvar kis képe a nagyból készül.
  - Fejek (Virág: „az egyenes profil jobb, mint a gömb”): a közös fejrajzban a homlok, az orr és az áll egy vonalba került, laposabb a fejtető és a tarkó. Minden járó és ülő figura új lapot kapott. Kézzel átrajzolva: anyu köntösben, a kantin hátsó vendégei, a bécsi árusok és járókelők.
  - A poszter az ágy fölött egyértelműen fiú, mellé ragasztva jegy és újságkivágás. Bluem odaáll elé, nézi, a fiú visszanéz és elmosolyodik; minden puszi nyoma megmarad. Ha benyitnak, a kép megint csak papír.
  - A kijelölés fénye nem égeti ki a telített színeket (`derites.gdshader`).
- **Miért:** Virág: „nagytíásra a nagyban felépített szoba jöjjön, és ne a ditheres mixeles káosz”; „anyának itt ne legyen gömbfeje”; „ezt mindenkinél ellenőrizd”; a poszternél „vmi rajongást jobban lehetne mutatni”.
- **Nyom:** `scripts/dupla.gd`, `art/dupla/`, `tools/haz_nagy.py`, `haz_nagy_kint.py`, `szoba_nagy.py`, `figura_dupla.py`, `haz_simit.py`, `kantin_fejek.py`, `figurak.js` (`LAPOS`, `DUPLA=1`).
- **Ellenőrzés:** 97 script betölt, ház- és jelenetrobotok végigérnek, véletlen kattintás négy jelenetben hiba nélkül, képek közelről és távolról megnézve.
- **Maradt:** a földszinti ablakban nappal is éjszaka van; a liftes képnagyításnál (`lakas.gd` ugrás) és a nagyított árnyékoknál még van kétféle képpontméret.

## 2026-12-28 – Fagyás a szendvicsnél, képeslap az első refrénnel, kilépő a főcímre, virágos Wien-út, zene a halasnál, homokvár apa nélkül

**Mit**
- **Hiba (Virág találta):** aki nem fogadta el nagyi szendvicsét, annál a játék megállt annál a résznél, ahol a szörny-őr jön. Az ablakhoz fordulás előtti fél másodpercben még meg lehetett szólítani valakit; erre nagyi újra kínált, de az ablaknál már nem lehetett neki felelni. Most abban a szünetben nem indul új beszéd. Az őr után, ha a játékos nem rajzol és nem nyom semmit, Bluem 14 mp múlva magától elalszik.
- **Másik fagyás:** a homokvárnál a vízmerítés örökké várhatott, ha a gép akadozott (a mozgás előbb ért véget, mint a várakozás kezdete). Ugyanez a minta a nyaraló végén is megelőzve; a többi jelenetben nincs ilyen.
- **Képeslap:** a szám első refrénje szól (61,0 mp-től, hat mp alatt úszik be), a toll az énekkel együtt ír. Utána lefut a nyilatkozat az AI-segítségről, Virág szavaival, majd a képeslap fölött a kilépő: vissza a főcímhez, vagy újra a képeslap. A zene végig megy.
- **Wien felé:** a kék tábla türkiz lett sárga nyíllal, virágokkal a két sarkán; virágládák a fal tövében, festett virágok az úton, nyugat felé egyre több. Az „útság” szót útként és útjelző táblaként értettük.
- **Halas:** a bódé rádiójából kitalált, kilencvenes évek eleji rapes-poénos szám szól; beszéd alatt halkul, papa szájharmonikájánál elhallgat.
- **Homokvár:** apa nélkül is fölépül. Vizes, teli vödör kell; az első jó torony még leomlik, de átáztatja a helyét, a második megáll. Két torony után fal, kapu, ablakok és cukorkapapír zászló. Víz nélkül továbbra sem sikerül.

**Miért:** Virág kérése és hibajelentése, 2026-12-28.

**Nyom:** `scripts/hatul.gd`, `homokvar.gd`, `nyaralo.gd`, `koszono.gd`, `jatek.gd` (`_vege`), `halasbode.gd`; `tools/koszono.py`, `nyugat.py`, `halas_zene.py` (forrás: `tools/forras/zene/halas.mp3`).

**Ellenőrzés:** a szendvics visszautasítása 12 véletlen időzítéssel végigér (előtte 8-ból 3 beragadt). Homokvár: 12 lépésben fölépül, víz nélkül nyolcszor omlik. Képeslap és kilépő képpel és bemenettel próbálva. A zene és az ének-toll időzítés füllel nincs ellenőrizve.

## 2026-12-28 · Képeslap a demó végén, ékezetek az utcán, „FOGVA TART A LÉ”

- **Mit:**
  - A demó végén képeslap fekszik ferdén az asztalon (`scripts/koszono.gd`, kép: `tools/koszono.py`). Elöl a körút, „Üdvözlet Huntáziából”; hátul kézírással köszönet anyunak, apunak, F-nek és a nagyszülőknek, alatta a Huntázia Parkplacc balsorsos refrénje. Oda-vissza forgatható. Pecsét: 2027 JAN 01, bélyeg: orgona. A szöveg angol játékban is magyar marad.
  - Alatta a szám vége szól (`hang/koszono_dal.ogg`, 195,6 mp-től): a csendes részen úszik be, 12 mp-nél robban be a refrén, a toll akkor kezdi írni.
  - „FOGVA TART A LÉ”: nagy, kopott falra festett gyorskölcsön-reklám a megálló fölött, bankjegyekkel és érmékkel (`tools/huntazia.py`). A lé pénz; először üdítőnek olvastam, Virág javította.
  - Ékezetek a körút cégérein (`tools/korut.py`): ZÁLOG, KÖNYV, KIADÓ, SÜRGŐS, CIPÉSZ, MASSZÁZS, HASZNÁLT, LÁNGOS, IMPRÚVSZOL, RÓZSA, PRESSZÓ. A script a `forras/keptar/korut_regi.png`-t is írja, utána `huntazia.py` kell.
- **Miért:** Virág: „az én kis béna szépségkirálynővilágbékebeszédem a demó végén”; a kedvenc sora a lé.
- **Nyom:** a refrén helyét a szám ismétlődéséből és hangképéből határoztam meg, a szövege a hangfájl adataiból való.
- **Ellenőrzés:** fordítás gombbal és kattintással, továbblépés, záró kép; 96 script rossz=0, ikon rossz=0. Füllel nem ellenőrizve.

## 2026-12-28 · Otthoni hangok, 2. kör, javított vágással

- **Mit:** új felvétel: `haz_rud`, `haz_egy`, `haz_film` magyarul és angolul, `haz_hiv` (behívás a tévéhez) magyarul. A vágást át kellett írni (`tools/csalad_hang.py` `hatarok`), és minden korábbi konyhai és házi mondat újra lett vágva.
- **Miért:** Virág: „mehetnek a hangok, ami még belefér”. A kapott időbélyegek fokozatosan lemaradnak a hangtól, ezért több mondat eleje vagy vége a szomszédjába csúszott.
- **Ellenőrzés:** minden vágás valódi csendbe esik, a beszédtempó és a hangmagasság mondatonként egyezik a beszélővel. Füllel senki nem ellenőrizte.
- **Nincs kész:** a kulcs kerete (21 000) megint betelt, 19 kredit maradt. Hátravan: `konyha3` angolul (550), `haz_sor` angolul (461), `haz_baba` angolul (308), `haz_hiv` angolul és a többi `haz_hetv` mindkét nyelven (kb. 250).

## 2026-12-28 · Nyugat, antenna, papa képe, anyu tartása, Huntázia a falakon

- **Mit:**
  - Határ: nagy, kivilágított WIEN-tábla nyíllal, a GRENZE nyila is a menetirányba mutat, nyíl az úton, a túloldalon meleg horizont fenyőkkel és templommal (`tools/nyugat.py`; ugyanaz a kép a címlapon és 1988-ban).
  - Fenyők helyett keleten jegenye, kopasz akác, bokor, szalmabála (táj a kocsiból, a határ bal oldala); az alkotótábor ablakában lombos fák és nyírfa. Fenyő csak nyugat felé maradt.
  - Antenna: lendülettel fordul, egérrel húzni lehet, a három jó állás megfogja és ott tartja; nagyobb, jobban látszik a fordulása (`haz.gd` `_antenna`).
  - Papa: fekete-fehér portré, urna, kalap, szájharmonika, orgona közelről (`tools/papa_kep.py`, `_papahoz`), a falon kicsiben is; a ház záró képe is ez, a harmonika alatt.
  - Anyu: a babák számával egyre ziláltabb: kócos haj, félregombolt kardigán, a végén köntös, felemás zokni, körülötte bögrék és ledobott ruha (`tools/anyu_tartas.py`), a virág a szekrényen elhervad, a végén baba ül az ölében, és annak mondja, hogy maradjon. Szöveg nem magyarázza.
  - Hang: a konyha magyarul és (a rákérdezés kivételével) angolul, a ház két jelenete (sorozat a kanapén, babák) magyarul újra felvéve, párbeszédként; apu és nagyi itt is a saját hangján szól (`tools/csalad_hang.py`).
  - Huntázia: P-táblák és rongyos zászló a körúton, koncertplakát az aluljáróban, 20.34-es vonat a kijelzőn, cetli a lépcsőházban, matrica az automatán; a szám egy csukott ablak mögül szól a lépcsőházban (`tools/huntazia.py`).
  - Terrence UI/UX-es: a párbeszéd a gombról szól, a gép fölött három képernyőterve lóg, a gomb kékje mindháromon más.
  - A hangok csak akkor töltődnek be, amikor először kellenek (`beall.gd` `hangja`).
- **Miért:** Virág üzenetei (2026-12-28). A „sisshevrledseg” jelentése: dishevelled-ség, ziláltság (Virág javította; először levertségnek olvastam).
- **Nyom:** a dalszöveg Virág száma, a hangfájl adataiból (`huntazia-parkplacc.mp3`, csak olvasva).
- **Ellenőrzés:** új `tools/majom_robot.gd` véletlenül nyomkod minden jelenetet, és méri az akadást: 60 ms-nál hosszabb képkocka egyikben sincs, beragadás nem volt; teljes lánc 0–9 VÉGIG; antenna nyíllal és húzással mindhárom állásba eljut. Böngészőben az indulás 2–3 mp-ig áll (szoftveres rajzolással mérve), ez a motor indulása, a hangok átírása nem rövidítette.
- **Nincs kész:** a kulcs havi kerete betelt (20 000). Hátravan: `konyha3` angolul, `haz_rud`, `haz_egy`, `haz_film`, `haz_hetv` mindkét nyelven, `haz_sor` és `haz_baba` angolul (`python3 tools/csalad_hang.py felvesz`, aztán `vag`).

## 2026-12-28: letölthető demó

**Mit:** windowsos zip készült a mostani állapotból (nincs a repóban). Az export sablonja a Godot 4.8 hivatalos `windows_release_x86_64.exe` fájlja, beágyazás nélkül.

**Miért:** Virág kérése.

**Ellenőrzés:** a csomag tartalma Linuxon hiba nélkül elindul; Windowson nem próbálta senki. Böngészőben a mentés akkor is megmarad, ha a játék saját tárát törlöm.

## 2026-12-28: a lift népe, a morajlás

**Mit:**
- Új liftes figurák: nagy, tömör, festői foltok, lehajtott vagy elfordított fejek. Multis típusok: kapucnis pulóver, kopasz fej, fekete garbó, pocakra feszülő kockás ing, a nőkön hátul rövid, elöl hosszú, melírozott haj. A tükörben ugyanők látszanak, a gömbfejek eltűntek. A jelenet rögtön a közeli képpel nyit.
- A morajlás hullámokban jön, néha elhallgat, a mélysége változik, és rendszertelenül búg, reccsen, sistergésbe fullad.

**Miért:** Virág: „a figurák nem elég artsy-jellegtelen creepyk”, „kikerekedett gömbfejek vannak”; „mintha egy erőmű lenne a település határában, vagy kezdődő migrén”. Az új képre: „ez a festőiség elég király, máshol is lehet rá példa”.

**Nyom:** `tools/liftesek.py`, `lift.gd`, `eroter.gd` (`_morajlik`), `tools/eroter_hang.py`.

**Ellenőrzés:** a régi mellé téve megnézve; a lift, az ebédlő és a hívás végigfut. A morajlást füllel nem ellenőrizte senki.

## 2026-12-28: mentés a hosszú jeleneteken belül, ikonok a súgófeliratok helyett

**Mit:**
- A ház, a nyaraló és az 1987-es rész közben is van mentési pont, nem csak a jelenetek elején. Böngészőben a mentés a localStorage-ba is bekerül, mert az azonnal ír. A szünetmenüben egy halk sor mondja, hogy a játék magától ment.
- A súgósorokban és a tárgyak címkéin nincs szó, csak gomb és ikon (`ikonok.gd`). A lenyelésé egy pirossal áthúzott száj. Az egér, a kar és a „tartsd nyomva” is rajz.

**Miért:** Virág: „a mentést valahogyan még meg kellene oldani”, „feliratok nuku, inkább ikonok”.

**Nyom:** `beall.gd` (`pont`, `_masolat`), `jatek.gd`, `haz.gd` (`innen`), `ikonok.gd`, `iras.gd`, `szovegek.gd`, `tools/ikon_proba.gd`.

**Ellenőrzés:** tíz mentési pontról indítva mindegyik jó helyen folytatódik; minden súgóhoz van ikon (`ikon rossz=0`).

## 2026-12-28: papa halála előrébb, a robogós fiú feljegyezve

**Mit:** papa a házban rögtön a gyerekszobai álom és a tükör után hiányzik, nem egy évvel később. A robogós fiú jelenete csak jegyzet (`docs/fejezetek/07-otletek-haromszintes-haz.md`), a demó után épül meg, a kettő közé.

**Miért:** Virág kérése.

**Nyom:** `haz.gd` (`_kesobb`).

**Ellenőrzés:** a ház későbbi évei végigfutottak, a visszatérés képen megnézve.

## 2026-12-28: hosszabb demó, a ház a vége

**Mit:** a demó nem a folyosónál, hanem a ház végén áll meg. Bekerült: német telefon, nyaraló, puszta, ház (a gyerekszobával). A folyosó fejezetzárás, szünet nélkül megy tovább. A házban papa halála után a kalapja mellett ott a szájharmonika; Bluem az első két hangot tudja rajta. Amikor kiköltözött és a tévék kialudtak, a harmonika az üres házban még két sort játszik.

**Miért:** Virág: „mehetne több jelenet a demóba, ami egymás mögé illene”. A keringő a halasbódétól a házig ér körbe.

**Nyom:** `jatek.gd` (`_innentol`), `haz.gd` (`_fujja`, `_elmegy`).

**Ellenőrzés:** a lánc az elejétől a házig, és onnan a Folytatással a végéig végigfut; a zárás képen megnézve.

## 2026-12-28: papa szájharmonikázik, itt ér véget a demó

**Mit:** a halasbódénál papa a gróf keringőjét játssza szájharmonikán, amikor nem a korsót nézi; ha visszanéz, elhallgat, és a harmonika az asztalon fekszik. Alkonyatkor még két sort játszik, a lift csengése vágja el. A folyosón Bluem a háta mögötti csevegés közepén felveszi a fülest, a saját dala átúszik a recsegő keringőbe, valaki szájharmonikázik mellé, a lámpák kialszanak fölötte. Utána a „demó vége” lap jön. A Folytatás a német telefonnál viszi tovább.

**Miért:** Virág: „Legyen dúdolás”, aztán: „nagypapa a szájharmonikát szerette”. Ugyanez a keringő szól később a házban a tévéből és a rádióban (89.0). Szöveg nem magyarázza.

**Nyom:** `tools/harmonika_hang.py` (valódi szájharmonika mintáiból, FluidR3, MIT-licenc: `tools/forras/harmonika/LICENC.txt`), `tools/harmonika_rajz.py`, `halasbode.gd` (`_harmonikazik`, `_szajhoz`), `folyoso.gd` (`_dal`), `fules.gd` (`halkul`), `jatek.gd` (`_innentol`).

**Ellenőrzés:** a harmonika hangonként a dallamon van, a két változat egyforma hosszú; a jelenetek és a folytatás végigfutottak. Füllel nem hallgatta senki.

## 2026-12-28: levelező, incidens-rejtvény, üresjáratok

**Mit:** az otthoni gépen külön „Levelek” program van két fiókkal (Bluem, Apa). Apuéhoz be kell ütni a jelszót: 19840607, Bluem kitalált születésnapja. Az emlékeztető annyi: „kislányom”. A Grétának írt piszkozat (`greti.msg`) ide került. A számpárok a folyosói automatánál jönnek elő, összekeverve: 07 84 a gépen, 19 06 a hirdetőtáblán. Egy kolléga mosolyogva kimondja a többit (nyolcvannyolc, négyéves, Ikrek, nyári gyerek). Nem kötelező, a továbbjutást nem állítja meg. Rövidebb a várakozás a peronon, és az irodában az első üzenet alatt már lehet járni.

**Miért:** Virág ötlete; a valódi dátuma nem kerül be sehova.

**Nyom:** `szamok.gd`, `automata.gd`, `folyoso.gd`, `pc.gd` (`_posta`, `_fiok`), `vonat.gd`, `asztal.gd`, `szobam.gd`.

**Ellenőrzés:** jó és rossz számmal is végigpróbálva, képen megnézve; a jelenetpróbák végigfutottak. A betöltés mindenhol 0,1 mp alatt van.

## 2026-12-28: lendület, lift

**Mit:** gyorsabb szövegkiírás, rövidebb jelenetváltás (kb. 2,2 mp helyett 1,2), gyorsabb séta (a szándékosan lassú marad), rövidebb szünetek; a nem felolvasott önjáró mondat továbbnyomható. Apu ablakai az X-re is bezárulnak. A liftben a sóhaj néma lett, és emeletenként csengés szól.

**Miért:** Virág: „tedd lendületessé”, a sóhaj lihegésnek hallatszott, „mintha tényleg emeletről emeletre érnénk”.

**Nyom:** `beall.gd` (`TEMPOK`), `jelenet.gd` (`var_`, `iranyit`, `setal`), `buborek.gd`, `jatek.gd`, `lift.gd` (`_szam`).

**Ellenőrzés:** minden jelenet próbája végigfutott. Füllel nem hallgatta senki.

## 2026-12-28: apu postafiókja, egérke

**Mit:** apu tortája helyett egérkét süt, az „ide ne írj” kimaradt. Új: `leveleim.exe`, jelszóval, benne három levél.

**Miért:** Virág: apunak külön fiókja van, a jelszó Bluem születésnapja, amit csak ő tud.

**Nyom:** `pc.gd`, `_posta`; `docs/fejezetek/09-kathe-greta.md`.

**Ellenőrzés:** a próba beírta a jelszót, megnyitotta mind a három levelet, képen megnézve magyarul; a `greti.msg` angolul is.

## 2026-12-27: Käthe, Gréta, Terrence

**Mit:** Käthe levele nagyi kekszesdobozában (`level_olvas.gd`, `tools/kathe_rajz.py`), apu `greti.msg`-ja, Terrence régi blogja (`tools/blog_rajz.py`) és felvillanó telefonja.

**Miért:** kellett egy végighúzódó kérdés; Virág adta a történetet, a betűtípust, a „Karl” megszólítást és az orgonát.

**Nyom:** `docs/fejezetek/09-kathe-greta.md`.

**Ellenőrzés:** mindhárom nyomot végigkattintotta egy próba, képen megnézve. A betűk (La Belle Aurore, Petit Formal Script) szabad, OFL-licencűek. Hollómagas nevű településre a kereső sem talált.

## 2026-12-27: asztali hangok, három új döntés és öröm, mentés, ikonok, sötét mód

**Mit**
- A lakásbeli asztal négy hangja (nagyi, papa, apu, anyu) megszólal. A `beall.gd` minden `sz_*.wav` fájlt magától betölt, nincs többé kézi lista.
- **Rajz** (`gep.gd`): vendégek jönnek, Bluem megmutatja vagy megtartja. Megmutatva a szülei falán lóg, megtartva a sajátján, és ha megáll előtte, megszólal a régi lemez dallama.
- **Zsolti** (`asztal.gd` → `lakas.gd`): kiáll érte vagy nem. Ha igen, este üzenetet kap tőle. Ha nem, csend van.
- **Tánc az esőben** (`esotanc.gd`, a HASZNÁLT előtti lámpánál, fülhallgatóval): minden iránynak saját mozdulata van, a sötét ablakok sorra kigyulladnak. Nincs pont.
- **Mentés:** minden jelenet elején (`Beall.allas_ki`), a döntésekkel együtt; a címképen „Folytatás”. A jelenetek sorrendje egyetlen lista (`jatek.gd`, `SORREND`). Új játéknál a régi döntések törlődnek.
- **Ikonok** a súgósorok szavai helyett (`ikonok.gd`); szó csak ott maradt, ahol nincs egyértelmű kép.
- **Koromsötét:** a sarkokból és a homályos részekből kúszik be, a lámpák, ablakok és Bluem körül megmarad a szín. A háromszögek helyett szivárgó neonköd. A szemcsés szétesés Virágnak tetszik, marad.
- **Emlékek:** alig látható képernyőcsíkozás és ritka rebbenés (`levego.gd`, `EMLEK`). **Iroda:** hibás fénycsövek a folyosón, a liftben, az asztaloknál és a hívásnál (`Villodzas.iroda`), és bántóbb, de mosolygós mondatok.

**Miért:** Virág: „kevés az igazi döntés”, „kevés az öröm”, „az oxenfree-jellegű háromszögek ne legyenek”, „ne az egész sötétedjen be”, „minimál crt-csíkozás”, „kis ikonok lennének”.

**Nyom:** `rajza`, `kiallt` és a többi döntés: `beall.gd`, `DONTES`.

**Ellenőrzés:** a teljes lánc végigfut elejétől és mentésből is, mind a két döntés mindkét ága lefut, 92 fájl betölt, böngészőben hiba nélkül indul. Füllel senki nem hallgatta végig.

## 2026-12-27: Fülhallgató, magasfeszültség, anyu körüli zaj, lélegző figurák

**Mit:**
- A kék fülhallgatót (F, RB, kis ikon) a folyosón, az irodában, a boltban és a lépcsőházban is fel lehet venni. Szól a Huntázia Parkplacc, a világ letompul, a nyomás alig éri el Bluemet. Amit közben beszélnek, azt nem hallja; ha hozzá szólnak, leveszi.
- Magasfeszültségű feszülés a sűrű levegőjű helyeken, a sötét módban és a levélírás alatt. A levél elküldésekor azonnal megszűnik.
- Anyu hangja a helyiségben szól (csempe, autó, bolt), és konyhai vagy szobai zaj van körülötte, ami beszéd közben közelebb jön.
- A felnőtt figurák olykor a másik lábukra állnak.
- A BOMIDO-ban a másik vevő előbb kipróbál egy krémet, aztán odébb áll. A bolt széle sötétebb.
- A szóló alatt Virág dala szól (Ombre del Cuore).
- Javaslat a demóról és a családi titokról: `docs/demo-es-titok-javaslat.md`.

**Miért:** Virág észrevételei: „bűvös tárgy és biztonságos zóna”, „tompán feszíti a fejemet”, „nincs fölötte atmoszférikus zaj”, „jobb animációk”, „bomidóban még nem vili”.

**Nyom:** `fules.gd`, `beall.gd` (Vilag és Fej hangsáv), `eroter.gd`, `levego.gd`, `level.gd`, `jelenet.gd` (`anyuzaj`), `bolt.gd`, `szolo.gd`, `tools/otthonzaj_hang.py`, `tools/feszultseg_hang.py`, `tools/figurak.js`.

**Ellenőrzés:** külön próbajátékosok, és az új `tools/lanc_robot.gd`, amely a valódi játékban az összes jelenetváltást végigjárja (étkezőtől a lakásig hiba nélkül). A fülhallgató képen megnézve. A hangokat füllel senki nem ellenőrizte.

## 2026-12-27: Az asztalnál mindenki a maga helyéről szól (előkészítve)

**Mit:** aki nem látszik, annak a hangja onnan jön, ahol a buboréka van. Apu, papa és anyu asztali mondatai fel vannak véve a felvételi listára; nagyi hangja még nincs kiválasztva. A felvétel az API-kulcs keretére vár.

**Miért:** Virág: „halljam, mikor melyikük beszél”.

**Nyom:** `jelenet.gd` (`_oldalrol`), `beall.gd`, `tools/anyu_hang.py`.

**Ellenőrzés:** próbajátékosok (betöltés, halasbódé, homokvár, ház); hang még nincs.

## 2026-12-27: A három leggyengébb kép újrarajzolva

**Mit:** a 28 jelenetet egymás mellé téve a peron, az aluljáró és az asztalos iroda volt a leglaposabb. A peronon alkonyi ég, íves vasoszlopok, a túloldalon meleg fényű váró. Az aluljáróban lángosos, újságos, zárt bodega, fényképautomata, lépcsők, nedves kő; a harmadik vágány feljárata ugyanilyen lépcső. Az irodában hajnali város, a cég tornya, falpanelek, szőnyeglapok, beeső fény.

**Miért:** Virág: „ez is menjen” (a leggyengébbek a legjobbak szintjére).

**Nyom:** Pixelwright: `peron_uj`, `aluljaro_uj`, `iroda_ter`; `art/vonat/vonat.png` első képe, `art/vonat/aluljaro.png`, `art/fejezet3/iroda_ter.png`; `scripts/rohanas.gd`. A `tools/aluljaro.py` már csak a pixelbetűket tartja a `korut.py`-nak.

**Ellenőrzés:** próbajátékosok (betöltés 88/0, vonat, asztal), képek, böngésző.

## 2026-12-27: Nyitány, homokvár, nyugalomszigete, samli

**Mit:** az étkezőben Bluem fülesben eszik, szól a Huntázia-dal; egy kolléga megszólítja, le kell vennie, és elkéri a széket. Ha lenyeli a választ, viszik; ha szól, a szék ott marad üresen. A szomszéd asztal csak ezután kezd beszélni, hogy a dal alatt ne vesszen el; az utolsó falathoz a beszélgetés 85 százaléka kell. Az autóban nagyi két kínálás után hagyja az ablakot, a határőr lámpája egyszer megy végig, a kinti jelenet kb. feleannyi. A homokvárnál a tó külön kattintható, felirat és nyíl mutatja a sorrendet, a vizes homok sötét; a kéz és apu ásója kikerült (`tools/homok_targyak.py`). A lakásban a füles a fogason lóg: fülessel csak a dal szól, nem csöngetnek, a fényfüzér lassan hullámzik; a szomszédok beszéde az ajtón át kikerült. A samlin a gyerek Bluem lába gyerekláb, a felnőtt nem lebeg.

**Miért:** Virág kérései (2026-12-27).

**Nyom:** `kantin.gd`, `hatul.gd`, `auto.gd`, `homokvar.gd`, `lakas.gd`, `tools/figurak.js`.

**Ellenőrzés:** próbajátékosok és képek; hangot ember nem ellenőrzött.

**Hangok (nyitott):** a halasbódé asztalánál mindenki a saját hangján szóljon. Nagyi: kedves női hang, mélyítés nélkül, enyhén vidékies. Papa: művelt, cinikus, de hétköznapi, nem színész. Apu: férfias, ráhagyós („igeeen, jól van, mucikám, peersze”), közben bizonytalan, panaszkodós és cinikus, alapvetően jó fej. A kész minták nem döntenek; saját mondaton kell próbafelvétel.

## 2026-12-27: Ritkítás, nehezedő lenyelés, anyu új hangjai

**Mit:** a tea, a zuhany, a porolás, a postaláda és a jegyautomata megint sima mozdulat. A lenyelésnek súlya van (`Nyel.fut` utolsó paramétere): 0 az ebédlőben és a liftben, 1 a hívásban (`hv_egy_b`), 2 az első látogatáskor anyunál (`ht_k4b`), ahol hiába tartja. A képszél csak annak szűkül visszatéréskor, aki lenyelte a mondatait. A samli látogatásonként távolabb áll a kanapétól, a konyhai és a tévés döntés szerint. Aki elhitte a tévé előtti ítéletet, annak a gyerekkori két mondat visszajön, és egy válasza hiányzik. Anyu hangja: haz_en, szoba_en, oreg hu/en, konyha hu/en, dallas hu/en elkészült.

**Miért:** Virág: „semmiképpen ne legyen gyakorlatsor”.

**Nyom:** `nyel.gd`, `hivas.gd`, `hazateres.gd`, `levego.gd`, `tools/forras/anyu/`.

**Ellenőrzés:** próbajátékosok végigmentek (látogatás, hívás, lépcsőház, lakás, vonat), 88 jelenet és script betölt. A hangok hossza és hangereje mérve, füllel nem ellenőrizve.

**Nyitva:** a koromsötét fokozat mondatai (`sotet` hu/en, kb. 1350 kredit): a kulcs 18 000-es kerete is elfogyott.

## 2026-12-27: A nyugati fény visszavéve

**Mit:** a `levego.gdshader` világosítása töredékére csökkent; a legvilágosabb és legsötétebb színekhez alig nyúl, az elszürkülés is enyhébb.

**Miért:** Virág: „pixelartnak kell maradnia”.

**Nyom:** `game/shaders/levego.gdshader`, `CLAUDE.md`.

**Ellenőrzés:** nyaraló és puszta az eredetivel egymás mellett: átlagos eltérés 3 a 255-ből, kiégett terület nem nőtt.

## 2026-12-27: Lenyelés, amerikai angol, nyugati fény, koromsötét, konyha, ház, gyerekszoba, ítélet

**Mit:** a szobaajtóban álló alakok csak a nyílásban látszanak; a bécsi vásáron minden bódé csinál valamit. A lenyelt mondat a gombbal együtt jelenik meg (`nyel.gd`). Az angol szöveg végig észak-amerikai. Az angol beszélgetések és anyu angol mondatainak egy része amerikai hangokkal (`parbeszed.py`, `anyu_hang.py`). A nyaralóban víz, tücsök, árboc, csap, sirály. Ahol nyugatiak vannak, világosabb és élénkebb a kép, utánuk szürkébb (`levego.gd`). Új hangulatfokozat: koromsötét, keményebb mondatokkal (`_d` végű kulcsok). A konyhában három kör a Pusztafahrtról; amit ott mond vagy elhallgat, azt anyu a nyaralóban felhasználja (`Beall.otthon`). A lenyelt mondat a hívásban beleegyezés, és kevesebb kérdés marad. Tartani vagy ütni kell: porolás, postaláda, köszönés, tea, zuhany, automata (`tartva`, `utve`). A házban és a gyerekszobában felirat mutatja, mit fog csinálni, nyíl azt, ami továbbvisz (`Jelzo.cimke`, `nyil`). A nagyítás csak egész számú, áttűnéssel (`ugrik`). A tévé előtti „ki hogy néz ki” beszélgetés a képernyőről Bluemre csúszik (`Beall.itelet`), ezután felnőttként is kihúzza magát. A rádióban új hangjáték 103,2-nél, minden mondata visszajön később (`harmadik_*`).

**Miért:** Virág kérései (2026-12-27).

**Nyom:** `docs/irodai-foszlanyok.md`, `tools/to_hang.py`, `tools/forras/radio/`.

**Ellenőrzés:** próbajátékosok végigmentek, képek átnézve; a hangokat fül nem ellenőrizte.

**Nyitva:** az ElevenLabs-kulcs kerete (15 000) elfogyott. Hátravan: `python3 tools/anyu_hang.py felvesz`, majd `vag`: haz_en, szoba_en, oreg_en, konyha, dallas, sotet (kb. 4400 kredit). Az oreg_hu régi, visszafogottabb felvétel. Addig ezek csak felirattal mennek.

## 2026-12-27: Gyors jelenetek, saját mozdulatok, körúti séta, térbeli hangok, anyu új hangja
**Mit:**
- `rohanas.gd`: a vonatos jelenetben a harmadik vágányra kell átérni az aluljárón át. Fel-le kikerül, jobbra siet; aki nekimegy valakinek, megtorpan. Ha lekési, a következőre ugyanígy fut, sötétebben. Harmadszorra mindenképp eléri.
- Tánc a kamaszszobában (`szobam.gd`, `_tancol`): a plakáton megmozdulnak, ő utánozza. Ha lépés hallatszik, mozdulatlanul kell állni, különben anyu benyit. Saját zene (`only4you.wav`).
- `nyel.gd`: lenyelt mondat. Ebédlőben három („Nekem is pont ilyen van.”, „Kérdezd meg őt.”, „Katinak is.”); ha kimondja, a szomszéd asztal elhallgat. Minden lenyelt mondattól nehezebb a következő, kiírva nincs.
- Lift: helyet kell találni, aztán az apuka megmutatja a kicsit. Aki az ebédlőben odafigyelt, tudja, hogy tízes lett. A folyosón annak biccent, aki Kati felől kérdezett.
- Folyosó: a játékos megy, és a telefonjába nézhet, hogy ne kelljen köszönni. A túl korai is feltűnik.
- Ebédlő: a három étlap helyén palatábla, a szomszéd beszélgetés krétával, céges szlogenként.
- `utca.gd`: hazafelé a körúton, a villamosig. Bluemnek nincs autója. Saját, nagy fejhallgatóit hordja (öt szín, ő választ), a céges mikrofonosat nem; a hívásban is ez van rajta. Benne Virág száma, a Huntázia Parkplacc szól, mögötte a város. Ha leveszi, rászakad a zaj.
- Térbeli hang (`jelenet.gd`: `tergi`, `fuleles`, `TERHANG`): a tárgyak a helyükről szólnak, a távolság és az oldal Bluem helyétől függ.
- Anyu minden felolvasott mondata új hangon (Vera), magyarul, angolul, németül.
**Miért:** Virág kérése: tempó, saját mozdulatok, térbeli zaj, budapesti utcazaj, saját fejhallgató.
**Nyom:** Virág válaszai és üzenetei. A szám forrása `PaprikaCombat-Repo`, `design-canvas/game/music/huntazia-parkplacc.mp3` (csak olvasva). „Renewed” nevű változat ott nincs.
**Ellenőrzés:** robotok: minden érintett jelenet végigmegy, a lift, a nyaraló angolul is. A képek átnézve. A hangokat fül nem hallgatta. A 0,5-ös beállítással felvett anyu-mondatok (flida, nyár, otthon angolul; ház, szoba; öreg magyarul) visszafogottabbak, mint a többi.

## 2026-12-27: A szoba nem ejt foglyul, bécsi álom, kamaszreggel, rádió, liftneszek
**Mit:** Virág listája a kipróbálás után.
- `szobam.gd`: egy végiggondolt gondolat, három látogató vagy 75 másodperc után este lesz. Eddig mindhárom gondolat kellett, és a látogató általában előbb ért oda. Az ágy is továbbvisz magától 40 másodperc után.
- Álom: bécsi karácsonyi vásár. Az egyik bódén fahéjas csillag van, felviszi a fa tetejére, a fa kigyúl. Utána tizennégy éves: tupír, apu inge, pattanások, kitalált együttesek (ONLY 4 YOU, MEADOWS) a falon.
- `tini_tukor.gd`: a tükörben ki lehet nyomni a pattanásokat, attól pirosabbak. `hangolo.gd`: a magnó rádiója; a skála szélén az évtizedekkel későbbi ebédlői beszélgetés szól, közben a felnőtt Bluem árnyéka megy el a falon.
- Ház és hazatérés: Z, görgő vagy LB: kétszeres, háromszoros közelítés, Bluemet követi.
- Súgó: gombszerű és kattintható (`Iras.sugo_talal`).
- Óvoda: hosszabb idő a mondatokra, és a végén addig marad, ameddig akar.
- Pusztafahrt: a válasznak következménye van. Ha örül, választhat; ha a pénzt félti vagy mindegy neki, fogat jut; ha lemond róla vagy nem szól, indulnak, és kilenc másodperce van utánuk menni, különben otthon marad.
- Zimtsterne: meleg aura és keringő csillagok, a könyv becsukása után még Bluemmel marad.
- BOMIDO: a pletyka végighallgatható (a teszternél szünet, utána folytatják). Négy fújás után túlfújta magát (`Beall.illat`): az őr hátralép, a liftben elhúzódnak, a folyosón is vele megy a felhő.
- Lift: dzseki, táska, papírzacskó, sóhaj, belépőkártyán doboló ujjak (`tools/lift_nesz.py`, saját szintézis).
- Ebédlő: a szomszéd asztal beszélgetését nem lehet átkattintani; aki előreszalad, annál Bluem csak piszkálja az ételt.
**Miért:** Virág kipróbálta, és a gyerekszobából nem jutott ki.
**Nyom:** `scripts/szobam.gd`, `tini_tukor.gd`, `hangolo.gd`, `lift.gd`, `kantin.gd`, `nyaralo.gd`, `tools/kamaszszoba.py`, `tools/tini_tukor.py`.
**Ellenőrzés:** robot csak az ajtót nyitogatta, az álomban semmit nem csinált: így is kijutott. Képek a főbb jelenetekről. Hangot füllel senki nem ellenőrzött.
**Nyitva:** anyu újrafelvétele, rádiós hangjátékok, az ebédlőben hallott adat mint feladvány, magyaros internetes kínosság.

## 2026-12-27 – Neoncégér a címképen, időfeliratok, gombkupakos súgó
- **Mit:**
  - **Címkép:** a SEA GARDEN neoncégér a határállomás tetején, saját, egy vonalból hajlított betűkkel. Betűnként gyullad ki, a GARDEN E betűjének rossz a csöve. Eső, vizes úton elnyúló fény. A menü bal oldalt, az úton. A végén ugyanez a cégér.
  - **Időfelirat** a jelenetek elején, ugyanilyen betűkkel: a jelenben mindig HÉTFŐ; a múltban 1988, MÁSNAP, NYÁR, PÉNTEK. A tábornál szándékosan nincs. Ahol a jegyzetek nem mondanak időt, ott sincs.
  - **Súgó:** a gombok kupakként látszanak, a tennivaló mellettük.
  - **Aki elakad:** öt másodperc után kis sárga nyíl a kép szélén, ha a továbbvivő dolog a képen kívül van; tizenkettő után halvány gyűrű a továbbvivő ponton.
  - **Mozgás:** a kamera menet közben kicsit előrenéz; forduláskor, megálláskor por; a buborék a farkától nyílik; a jelenetváltás pöttyönként, középről nyílik.
- **Miért:** Virág: „nézd át, hol nem elég érthető a játékmenet”, „legyen dinamikusabb”, „a főcím lehet moodybb, a tipográfia catchybb”.
- **Nyom:** `ceger.gd`, `tools/felirat.py`, `art/cim/`, `jatek.gd` (`MIKOR`, `_idofelirat`), `iras.gd` (`sugosor`), `jelzo.gd` (`_all`), `jelenet.gd` (`_labpor`, `_kam_elore`), `buborek.gd`.
- **Ellenőrzés:** 24 jelenet képe, végigjátszó próbák, 82 script betöltése, címkép és egy jelenet böngészőben.

## 2026-12-27 – Új hangok: német család, a baba vezetője, Ági lapja
- **Mit:** Heidi gyerekesebb, Ingrid emelt hangon szól (a „Papa! Wann geht's los?” a régi). Uwe új hangja és mondatai: „Na, die Damen? Die Pferde warten schon, und ich auch.” Anyu németje folyékony, enyhe akcentussal. A pusztai mondatok is hallhatók; a „Kommst du, Heidi?”-t már Ingrid mondja. A babát a fehér pulcsis nő a sárkány hangján köszönti. Az Ági lapjáról szóló beszélgetés nője más hangon szól. „Nekem ilyenkor szekunder szégyenem van.”
- **Miért:** Virág kérte és jóváhagyta.
- **Nyom:** `nyaralo_hang.py`, `iroda_hang.py` (`tapsolos`), `puszta.gd`, `beall.gd`, `tools/forras/nyaralo/OLVASS.md`.
- **Ellenőrzés:** beszédfelismerővel a szavak, végigjátszó próbák. Füllel nem ellenőriztem.

## 2026-12-27 – Érthetőbb játékmenet, szándékosan szemét hívás, német család
- **Mit:**
  - Ami továbbviszi a történetet, azon nagyobb, meleg fényű pont van; a mellékes apróság kicsi, fehér, és messziről alig látszik. A tábori moziban szándékosan egyforma minden. A lépcsőház súgót kapott.
  - Hívás: mire a kijelölés a némításhoz ér, a kéz gombja csúszik a helyére („Frissítettünk! A gombok új helyre kerültek.”). A fölemelt kezet nem lehet letenni, a gomb szívecskét küld. Mielőtt szólítják, mindenki elhallgat, és Bluemet nézi.
  - Uwe, Ingrid, Heidi és Ute új rajza. A fogszabályzón saját tervezésű, kerek hasú meselény ül. Az ágy rugózik, nem kattan.
  - Kigyomlálva: két használaton kívüli script (`idozites.gd`, `fenykeve.gd`) és egy sosem látszó szöveg.
- **Miért:** Virág: „ellenőrizd, hogy érthető-e a játékmenet, és gyomlálj”; a hívásnál „süssön át a játék szándékos gecisége”; Uwe „sportos, magas, egzotikusabb, jó svádájú”, a kislányok szépek; Ute franciás, frufrus; az ágy „ne kattogjon, hanem rugózzon”; „moominszerű mesefigura” a fogszabályzón.
- **Nyom:** `jelzo.gd`, `jelenet.gd` (`fo`), `hivas.gd` (`_figyel`, `_reagal`), `figurak.js` (`francia`, `bor`), `tools/fogszabalyzo.py`, `tools/agy_hang.py`.
- **Ellenőrzés:** 26 jelenet kezdőképe, hogy mit lát a játékos, amikor először rajta a sor; végigjátszó próbák (hívás, nyaraló), 81 jelenet betöltése. A hangokat füllel nem ellenőriztem.

## 2026-12-27 – Lépcsőház, vita Terrence miatt, Krampusz, érthetőbb babás iroda
- **Mit:**
  - Új jelenet a hazaérés előtt: a régi pesti ház udvara. Két szomszéd a harmadikos fiúról beszél, a fiú fönt meghallja. Be lehet köszönni, el lehet menni szó nélkül, föl lehet nézni a fiúra. Ha Bluem bemegy, a lakásban az ajtón át tompán tovább hallani őket.
  - Hazalátogatás 30 évesen: a „Terrence-szel élek.” után csend, aztán összevesznek; nagyi vet véget neki. 37 évesen a „Nem alszol itt?” kérdésre kitérően lehet felelni.
  - A házban egyszerre csak egy műsor szól. A ferde tető alatt Bluem és Terrence lehúzza a fejét, a szélén guggol. A babáknál halk, elhangolt zenedoboz szól, több babánál erősebben.
  - Ki lehet menni Krampuszhoz és meg lehet simogatni. 37 évesen sovány, fekszik, a bokáján és az ínyénél egy-egy koromfekete pötty van. Szöveg nem mondja ki.
  - Babás iroda: az asztaloknak betűjük van. Amikor a baba az asztalra kerül, a rendszer őt veszi föl új kollégának, a képernyő neki köszön, és neki jár a szék, nem Bluemnek. A felmérésen is a baba arca látszik.
  - A lakásban, a kanapén három estére egy-egy beszélgetés a munkáról: egyikük sem figyel a másikéra.
- **Miért:** Virág kérései. Krampusz: „ne őszüljön, inkább vékonyabb legyen”, pötty a bokájánál és az ínyénél. „Tedd érthetőbbé a babás irodás jelenetet.” „Egyiküket sem érdekli a másik melója.”
- **Nyom:** `lepcsohaz.gd`, `art/lepcsohaz/`, `hazateres.gd`, `haz.gd` (`_fejet_le`, `_babahang`, `_szolo`), `tools/krampusz.py`, `tools/baba_hang.py`, `asztal.gd`, `lakas.gd` (`_melo`, `_ajton_at`), `figurak.js` (`gugg`, `lenyul`). ElevenLabs: lépcsőház 831 kredit (magyar 382, angol 449; a becslés 700 volt). A vita, a kanapés párbeszéd és Terrence plakátja kitalált.
- **Függőben (felvétel, Virág jóváhagyására vár):** a fehér pulcsis nő a babánál a sárkány hangján; az Ági lapjáról szóló beszélgetés női része másik hangon; a tapsolós részben „Nekem ilyenkor szekunder szégyenem van.” A `taps.txt` és a `taps_en.txt` már az új szöveg, a felvétel még a régi. A lépcsőházi köszönések (`lepcso2.txt`) csak buborékban vannak.
- **Ellenőrzés:** végigjátszó próbák (lépcsőház kétféleképp, hazalátogatás, ház fent és lent, iroda, lakás), 83 jelenet betöltése, képek a kutyáról, a guggolásról és az irodáról. A hangokat füllel nem ellenőriztem.

## 2026-12-27 – Vonat, állomás, nyaraló: Virág javításai
- **Mit:** a két néni durvábban és alattomosabban mar, a zöld kabátos új, hétköznapibb hangot kapott. A vagon jóval alacsonyabb, a teteje el van metszve, fölötte felhős, itt-ott csillagos ég. A kisállomásra apu jön ki egy modernebb kocsival; ha Bluem késve ér oda, lehullott levelek borítják a kocsit, és apu azt mondja, most jött. A „Halkan gyere, alszunk” és a „délután apád alszik” kikerült. A nyaralóban mindenki megszólal, Bluem kivételével. Az ágynál Bluem nem ugrik fel a semmiből: leül a szélére, és azon rugózik, amíg anyu oda nem fordul.
- **Miért:** Virág: túl színészes hang, durvább és alattomosabb marás; alacsonyabb mennyezet, metszet, ég; a szülei sosem aludtak, ha hazaért; nem tud biciklizni; anyu nyelvtana jó, a kiejtése pattogós; Ingrid és Heidi kicsit tomboy; „miért ugrik fel?”
- **Nyom:** `vonat.gd`, `art/vonat/` (`vonat_eg`, `apu_kocsi`), `apu_dzseki`, `bluem_nyar_ul`, `bluem_polo_ul` (`figurak.js`), `nyaralo.gd`, `tools/nyaralo_hang.py`, `tools/forras/nyaralo/OLVASS.md`, `Beall.sorhang`. ElevenLabs: vonat 700, nyaraló 770, ágyrugó 13 kredit. A zöld kabátos hangja Vivianna, géppel mélyítve.
- **Ellenőrzés:** végigjátszó próbák (vonat elöl és hátul, nyaraló magyarul és angolul), képek, anyu németje leiratozva. A hangerőt és a hanghordozást füllel nem ellenőriztem.

## 2026-12-27 – Vonat: két néni a Judit lányáról
- **Mit:** a hátsó kocsiban a két fürdőbe utazó néni egy ismerősük lányáról beszél, aki egyedül jár haza ezzel a vonattal. Áramszünetkor elhallgatnak, az első kocsiba alig hallatszik át. A végén a néni ugyanolyan kedvesen kérdezi meg Bluemet, hogy ő is a fürdőbe megy-e. Magyarul és angolul.
- **Miért:** Virág kérte: Magyarországon végig elszórva ilyen emberek, először a vonaton.
- **Nyom:** `vonat.gd` (`_ketten`), `tools/forras/iroda/vonat*`, `tools/iroda_hang.py`. Hangok: Vica (idős néni), Réka (zöld kabátos). ElevenLabs: 566 kredit.
- **Ellenőrzés:** végigjátszó próba elöl és hátul, képek a kocsiról, a kész hangfájl leiratozva. A hangerőt füllel nem ellenőriztem.

## 2026-12-27 – Zsolti az iroda céltáblája, és Bluem visszafogja magát
- **Mit:**
  - Ebédlő: mélyebb, alattomosabb Zsolti-rész (szívecskék, kitették az ebédes csoportból, ő meg megszereli a nő telefonját).
  - Bluem asztala mögött (`asztal.gd`): Zsolti verse Ági lapján, pont vagy felkiáltójel. Utána Bluem ír alá közelképen (`lap.gd`): a felkiáltójelet áthúzza, és paca lesz; a pontból négy lesz.
  - A hívás előtt (`hivas.gd`): Zsolti egyedül tapsolt, és a kamerába integetett. A hívás akkor indul, amikor abbahagyták. Bluem a lámpának először csak kicsit int, arra nem gyullad ki. A hívás végén mindenki tapsol és szívecskét küld; Bluem keze félúton megáll, aztán a csendben tapsol egyet.
  - Mind magyarul és angolul is.
  - BOMIDO: a zene halk háttér, fölötte vásárlók, pénztárgép, üvegcsék. Anyu szépen mondja az „Entschuldigung”-ot.
- **Miért:** Virág kérte. Hogy Bluem magára érti, amit Zsoltiról mondanak, azt senki nem mondja ki; a főnök ugyanazt mondja Bluemnek („ennyire benne vagy”), amit Zsoltiról a folyosón.
- **Nyom:** `tools/iroda_hang.py`, `tools/forras/iroda/{zsolti2,lap,taps}*`, `tools/bolt_hang.py` (`bolt_zaj`), `jelenet.gd` (`hallja`). ElevenLabs: kb. 1500 kredit.
- **Ellenőrzés:** végigjátszó próbák, képek a lapról és a hívásról. A hangerőket mérőszámmal állítottam be, füllel nem ellenőriztem.

## 2026-12-27 – Anyu hangja, a felolvasott recept, énekelt BOMIDO-dalok
- **Mit:** anyu mondatai a FLIDA-ban hanggal szólnak (Annika, Virág választása), a német két mondat magyaros akcentussal. A magyar mondatok az angol játékban némák, mint a többi magyar beszéd. A karácsonyi könyvben egy női hang németül olvassa fel a Zimtsterne-receptet a Stille Nacht fölött. A BOMIDO mindkét száma énekelt.
- **Miért:** Virág kérte: anyu magyar, akcentusos németet kell beszélnie.
- **Nyom:** `tools/flida_hang.py` (a kiejtés szerint átírt német szöveg is ott van), `tools/forras/flida_anyu_*.mp3`, `tools/forras/zimtsterne.mp3`, `tools/forras/bolt/dal_*.mp3`, `beall.gd` (`felolvasva`).
- **Ellenőrzés:** a német mondatokat a gépi leiratozó hibátlanul értette. A két dal szövegét csak részben, a nyári számét alig. Végigjátszó próbák lefutottak; a hangerőket és az akcentust füllel nem ellenőriztem.

## 2026-12-27 – BOMIDO: a két polc azt árulja, ami ki van írva
- **Mit:** a PARFÜM alatt parfümös üvegek állnak (hasáb, gömb, csepp, karcsú, gumilabdás), a KRÉM alatt pumpás flakon, csavaros tégely és tubus.
- **Miért:** Virág kérte. Addig mindkét polcon ugyanazok a dobozok voltak.
- **Nyom:** `tools/bolt_polcok.py`, `art/bolt/bomido_bent.png`, `mutatvany.gd` (`darab`: a sorba igazítható krémek).
- **Ellenőrzés:** böngészős kép, végigjátszó próba.

## 2026-12-27 – Karácsonyi könyv, BOMIDO-lista, tinderes biztiőr, a krém jólesik
- **Mit:**
  - Szakácskönyv: csilingelő Stille Nacht, égő gyertyák, csillanó cukor. A felolvasott Zimtsterne-recept szövege kész, felvételre vár.
  - BOMIDO: szól a bolt listája, két kitalált előadóval (Kisgróf: Holnap; Neszti: Lejárt a kártyám). A pult képernyőjén látszik, melyik megy. Az őr és az eladó a boltot átkiabálva beszél arról, kit húzott balra az őr; elhallgatnak, amikor Bluem a teszterhez lép. Angolul is.
  - Krém: ha Bluem az egész kézfejét bekente, a bőre csillog, és meleg fénnyel jön ki a boltba. Kb. 40 másodpercig marad rajta.
  - FLIDA: az őr három német mondata hanggal (Virág a b mintát választotta).
  - A nyomasztás szabályai a CLAUDE.md-ben.
- **Miért:** Virág kérte. A krém kipróbálásának eddig nem volt látható értelme.
- **Nyom:** `tools/bolt_hang.py`, `tools/dal.py`, `tools/flida_hang.py`, `otthon.gd` (`_karacsony`), `bolt.gd` (`_kijelzo`, `_duma`, `_ragyog`), `krem.gd`, `ragyogas.gd` (`csillan`), `beall.gd` (`zene`). ElevenLabs: 349 kredit a beszélgetésekre, 410 a hangmintákra.
- **Felvételre vár (a kulcs 10 000-es keretéből 50 kredit maradt):** a recept (172), a két dal énekkel (kb. 400 darabja; leírás: `tools/forras/bolt/dal_trap.txt`), anyu hangja. Anyuhoz reszelős, magabiztos, lendületes hang kell, mély, de feljebb hordva, nem anyukás. Jelöltek: Mária, Annika, Corinna Core, Elena.
- **Ellenőrzés:** böngészős képek a könyvről, a kézről és a boltról, végigjátszó próbák. A hangerőket füllel nem ellenőriztem.

## 2026-12-27 – Folyamatos beszélgetések, alattomosabb Zsolti-blokk
- **Mit:** az ebédlő, a lift és a folyosó beszélgetései egyben szólnak, nem mondatonként. A nőgyógyász ötvenezer. A férfi nem mondja ki előre a „Vagy keressen mást”-ot. Zsoltit mosolyogva, maróbban húzzák le. Az angol alfredo is megvan.
- **Miért:** Virág akadósnak hallotta. Az ok: a felvételhez kapott soridők kihagyják a szüneteket, és a csúszás 11 másodpercig nőtt, ezért szó közben vágtunk, és a két hang helyet cserélt.
- **Nyom:** `tools/szohatar.py` (szóra pontos sorhatárok beszédfelismerővel, `*.hatar.json`), `tools/iroda_hang.py` (`sorai`, `beszelgetes`), `kantin.gd` (`_asztal`), `beall.gd` (`foszlany`). ElevenLabs: kb. 880 kredit.
- **Ellenőrzés:** a kész hangokat beszédfelismerő visszaírta, beszélőnként szétválasztva: a sorrend és a két hang mindenhol stimmel. Végigjátszó próbák rendben. Füllel nem ellenőriztem.

## 2026-12-27 – Spórolósok az ebédlőben, a liftben és a folyosón; angol hangok
- **Mit:**
  - Ebédlő: új beszélgetés (fizetős nőgyógyász, majonézes alfredo, Zsolti). Beülésenként felváltva más témával kezdik. A szomszéd asztalnál ketten ugyanabban a kimosott céges pulcsiban ülnek.
  - Lift: a kiárusításról beszélnek, aztán arról, ki hova költözött. Ahogy Bluem beleszagol a dobozba, elhalkulnak. A lift most 45 másodpercig vár a játékosra (eddig 9).
  - Folyosó: a kártyaolvasónál mögötte beszélnek a kirakott szerverekről és a nyomtatóról.
  - Angolra állítva ugyanezek a hangok angolul beszélnek; a távolabbi asztalok magyar mondatai ott nem szólnak.
- **Miért:** Virág kérte. A hallott foszlány jobb, mint a leírt párbeszéd.
- **Nyom:** `beall.gd` (`FOSZLANY`, `foszlany()`, `kantin_kor`), `kantin.gd` (`_asztal`, `_duma`), `lift.gd`, `folyoso.gd`, `tools/iroda_hang.py`, `tools/kantin_ruha.py`; szövegek: `docs/irodai-foszlanyok.md`. ElevenLabs: 2770 kredit, a kulcs 8000-es keretéből 265 maradt.
- **Ellenőrzés:** visszaírás beszédfelismerővel, végigjátszó próbák, böngészős képek. A hangerőket füllel nem ellenőriztem. Az angol alfredo-beszélgetés nincs felvéve.

## 2026-12-27 – Világos FLIDA, két nő a szomszédokról; élőbb kantin, feszült levegő
- **Mit:**
  - FLIDA: bent világos falak és kő, pénztárosnő, három új vevő. Egy tégelyért jönnek, fizetnek („Wie immer?” „Wie immer.”), és esernyő alatt hazamennek. Bluem megnyithatja a csapot, amit egy vevő elzár, és turkálhat az AKTION-kosárban. Két nő a polcnál a szelektívről és a magyar szomszédokról beszél (hang, felirat nélkül). Amikor az őr elindul, a bolt visszasötétedik, és ők is elhallgatnak.
  - Kantin: félbehagyott, egymásba érő mondatok, korty, rágás, evőeszköz. Közben megtelik a levegő: dübörgés, köd, képcsúszás falatról falatra; amikor mindenki elhallgat, visszaesik.
- **Miért:** Virág kérte. Ausztriában nincs gond a jó közérzettel, ott nem luxus.
- **Nyom:** `flida.gd`, `tools/flida_feny.py` → `flida_fenyes.png`, `flida_pult.png`, `flida_vitrin_fenyes.png`; `tools/figurak.js` (`flida_*`), `tools/flida_hang.py`, `tools/forras/flida_nok.*`, `wieimmer*`; `kantin.gd` (`_levego`), `tools/forras/iroda/duo2.*`, `tools/iroda_hang.py`. ElevenLabs: 752 kredit.
- **Ellenőrzés:** visszaírás beszédfelismerővel, böngészős képsorok, végigjátszó próbák. A hangerőket füllel nem ellenőriztem.

## 2026-12-27 – Kevésbé színészes kantin
- **Mit:** a sárkány és az apuka egyben felvett párbeszédben felelget egymásnak, élőbb szöveggel. A távolabbi asztalok külön, alattuk beszélnek.
- **Miért:** Virág: „lehetnek még ezek a hangok kevésbé színészesek”. A mondatonként adott rendezői utasítás („hencegve”) tette őket azzá.
- **Nyom:** `tools/parbeszed.py`, `tools/forras/iroda/duo.txt`, `duo.mp3`, `tools/iroda_hang.py`, `kantin.gd` (`_duma`). Öt felvétel készült (1360 kredit), az ötödik van benne. A két korábbi hang (`sarkany`, `apuka`) már nem szól.
- **Ellenőrzés:** hangsúlyterjedelem mérése, visszaírás beszédfelismerővel, végigjátszó próba, böngészős kép. Füllel Virág dönt.

## 2026-12-27 – A sárkány mondata: a húga lakása
- **Mit:** az „Aki negyven fölött albérletben él…” helyett: „A húgomnak is van lakása. A szüleink haszonélvezetével. Hát, az nem saját lakás, az gyerekszoba.”
- **Miért:** Bluem a saját lakásában él, a szülei haszonélvezeti jogával (`docs/sztori-a-kartyakbol.md`). A mondat másról szól, Bluem füle hallatára; senki nem magyarázza. Virág jóváhagyta.
- **Nyom:** `tools/iroda_hang.py` (`sarkany2`), `hang/kn_3.wav` (harmadiknak hangzik el, hogy gyors evésnél is hallatsszon).
- **Ellenőrzés:** visszaírás beszédfelismerővel, kantin végigjátszó próba, böngészős kép.

## 2026-12-27 – Tisztább, száraz hangok; finomabb átváltozás az ablaknál; a csiszorgás csak rajzoláskor
- **Mit:**
  - Kantin: nincs visszhang, a távolságot hangerő, tompaság és oldal adja (sztereó). A szomszéd asztalnál, Bluem mellett két új hang ül: főnökösködő harmincas nő (hitel, építkezés) és vagánykodó, már megtört apuka (Apgar, motor, Kati). A többiek távolabb.
  - Ablak: a szarvas alak 40 kockán, lassan válik emberré; a szembefordulás és a továbbindulás pöttyönkénti áttűnés.
  - A csiszorgás csak akkor szól, amikor Bluem ujja húz. A hiba oka: a körbejáróra állított hangfájlt egyszeri hangként is elindítottuk, és így nem állt le többé, a FLIDÁ-ban is szólt. A körbejáró hangok most külön példányok (`Beall.koros`).
  - FLIDA: nincs visszhang és zúgás; vásárlók (zacskó, vállfa, kosár, pénztárgép) és hangosabb rádió.
  - A német kolléga hangján is kevesebb a visszhang.
- **Miért:** Virág kérte. A nálunk látható terek tele vannak tárgyakkal, ezért tompák.
- **Nyom:** `tools/iroda_hang.py` (KN: sorrend, oldal, távolság), `tools/flida_hang.py`, `kantin.gd` (`_duma`), `flida.gd`, `para.gd`, `hatul.gd` (`_atvalt`), `shaders/para_mogott.gdshader`, `tools/figurak.js`, `tools/szorny_kozel.py` (8×9 kocka), `beall.gd`. ElevenLabs: 427 kredit.
- **Ellenőrzés:** visszaírás beszédfelismerővel, böngészős képsorok, végigjátszó próbák. A hangerőket füllel nem ellenőriztem.

## 2026-12-27 – A többiek élete rányomul Bluemre; hangulat-fokozatok; ebédlői, irodai és német hangok
- **Mit:**
  - Kantin: a szomszéd asztalok beszélgetései hallatszanak (ház, hitel, gyerek), falatról falatra közelebbről és sűrűbben; buborék nincs. Egy férfi elviszi Bluem asztalától az üres széket, miközben tele a szája. Ilyenkor mindenki elhallgat.
  - Iroda: összemosódó munkaduma. Körbejár a gratulációs boríték; a „Neked mikor gyűjtünk?” után csend.
  - A folyosói német kolléga és a hívás másik vége fel van olvasva, a felirata megmaradt.
  - Beállítás: Hangulat (világosabb, normál, sötét). A világosabban gyengébb az erőtér, kisebb a démonárnyék, nem csúszik a kép. A sötét fakóbb, a szélein sötétedik, végig morog alatta valami, és az erőtér kétszeres.
  - Indításkor: „Hanggal érdemes játszani.”, alatta hol lehet enyhíteni.
- **Miért:** Virág kérte: „mindenből ömöljön a nyomasztás”, a foszlányok csak hallatsszanak, és legyen világosabb és sötétebb fokozat.
- **Nyom:** `kantin.gd`, `asztal.gd` (`_boritek`), `nemet.gd`, `hivas.gd`, `beall.gd` (`hangulat`, `nyomas()`, `szol()`, `felolvasva()`), `shaders/hangulat.gdshader`, `demon_ero` (project.godot), `eroter.gd`, `villodzas.gd`, `menu.gd`, `jatek.gd` (`_hangsor`), `tools/iroda_hang.py`, `tools/forras/iroda/`, `docs/irodai-foszlanyok.md`. ElevenLabs: 737 kredit és négy rövid visszaellenőrzés.
- **Ellenőrzés:** beszédfelismerő visszaírta a magyar sorok többségét, böngészős képsorok, végigjátszó próbák. A hangerőarányokat füllel nem ellenőriztem.

## 2026-12-27 – Az autóablaknál közelről jön a szarvas alak, és az őrnek arca van
- **Mit:** Előbb csak egy karom nyúl be az ablak széle mögül, aztán belép a nagy, szarvas, karmos alak, és mire a lámpa fölkattan, őr lett belőle. Ahol Bluem letörölte a párát, ott az őr színes arca látszik, a párán át csak az árnya. Közben is lehet rajzolni, az ujj nyoma vastagabb lett. Távozáskor oldalról is ugyanaz az arc.
- **Miért:** Virág kérte: a mérete legyen a korábbi közeli, és ne csak ellenfényes árny legyen.
- **Nyom:** `hatul.gd` (`_megallnak`, `_or_jar`), `shaders/para_mogott.gdshader`, `tools/figurak.js` (`or_arny_oriasi`), `tools/szorny_kozel.py` → `art/auto/szorny_kozel.png`, `art/auto/hatar_or_kozel.png` (Pixelwright, azonos néven), `eroter.gd` (`szorny` meta).
- **Ellenőrzés:** böngészős képsor letörölt és párás ablakkal, végigjátszó próbák.

## 2026-12-27 – Erőtér a szörnyalakok körül; az ablaknál lépkedő szörny
- **Mit:** Ha szörnyalak vagy démonná nőtt árnyék van a képen, alig hallható dübörgés és fülledt nyomás szól, a környezetben nagyon enyhe neonköd rezeg, és ritkán néhány képsor egy-két képponttal megcsúszik. Az alakkal együtt jön és múlik el, a feliratokhoz nem ér. A párás ablaknál rajzolás közben szarvas alak jön végig az út szélén, rendesen lépkedve, és az ablaknál megy össze őrré. Az ujj nyiszeg a vizes üvegen, amíg húzza.
- **Miért:** Virág kérte; az őr eddig derékig látszó képként úszott be.
- **Nyom:** `scripts/eroter.gd`, `shaders/eroter.gdshader`, `tools/eroter_hang.py`, `jelenet.gd` (`szorny()`: a `*_arny` figurák és a `demon`-os falárnyékok maguktól bekerülnek), `hatul.gd` (`_megallnak`, `_or_jar`), `para.gd`.
- **Ellenőrzés:** böngészős képsor, végigjátszó próbák. Füllel nem ellenőriztem.

## 2026-12-27 – A FLIDA és a krém hangjai
- **Mit:** Bolti rádió: kitalált osztrák műsor és saját, 80-as évekbeli hangzású zene, tompán, a mennyezetről; kívülről alig hallani. Alapzaj pénztárgéppel, kosárral. A tégely lecsavarása, visszacsavarása, a krém cuppogása (annyira szól, amilyen gyorsan keni). A kocsikerék hangja nem lóg át többé az autós jelenetből a boltba, és bent az eső sem hallatszik.
- **Miért:** Virág kérte, a nedves betonos hang zavarta.
- **Nyom:** `tools/flida_hang.py`, `tools/zorejek.py`, `flida.gd`, `krem.gd`, `vitrin.gd`, `auto.gd`, `beall.gd` (`hurok()`).
- **Ellenőrzés:** a műsort beszédfelismerő visszaírta, végigjátszó próbák.

## 2026-12-27 – Zörejek: kutya, cica, evés, vár, varázsló, KVAK
- **Mit:** Virág felvételei: a FLIDA előtti kutya nyüszít, majd örül (a vakkantás helyett), a kertben Argosz is; a cica hallhatóan földet ér; nagyi szendvicsét rágja Bluem; a telefonos rendelés visszajelez; a gumi a vizes úton annyira hangos, amilyen gyorsan araszol a kocsi. Újak: sült hal, sör, uborka, uborkasaláta, lapát, vödör, omló vár, KVAK, a varázslónál kulcs, szörny, kapu, elmerülés.
- **Miért:** Virág küldte, illetve kérte.
- **Nyom:** `tools/zorejek.py` (vágás, zajszűrés, hangerő), `tools/zorej.py` (új zörej készítése), `tools/forras/zorej/`.
- **Ellenőrzés:** hangerő méréssel, végigjátszó próbák. Füllel nem ellenőriztem. A szendvics felvételén sok az alapzaj, erősen szűrtem.

## 2026-12-27 – Andris a rádióban, Alice a vonaton
- **Mit:** A vízállásjelentést Andris mondja, a felirat hozzá igazodik. A pályaudvari és a kocsibeli bemondásokat Alice (hét felvétel); a peronon visszhangos tölcsér szól, a kocsiban rossz kis hangszóró, és ahol a felirat kihagy, ott a hang is recsegésbe vész. A felirat addig marad, amíg a bemondó beszél.
- **Miért:** Virág választása: „Andris és Alice”.
- **Nyom:** `tools/bemondo_hang.py` (az `allomas_hang.py` helyett), `tools/forras/`, `hang/vo_*.wav`, `vonat.gd` (`_bemondo`), `radio.gd` (`KEZD`). Roger felvétele: `tools/forras/vizallas_roger.mp3`.
- **Ellenőrzés:** visszaíratás beszédfelismerővel, végigjátszó próbák, böngésző. Füllel nem ellenőriztem.

## 2026-12-27 – ElevenLabs bekötve, hangpróbák
- **Mit:** `tools/beszed.py` beszédet készít az ElevenLabsszel, `tools/allomas_hang.py` pályaudvari hangszórót és visszhangot tesz rá, a `tools/vizallas_hang.py` más felvétellel is fut. Próbák: a vízállásjelentés Andris hangján, az első vonatos bemondás Matilda, Alice és Andris hangján. A játékba még egyik sem került be, Virág választ.
- **Miért:** Virág összekötötte a fiókját; „Mehet a próba”.
- **Nyom:** a kulcs a felhős környezetben van, a repóban nincs. Magyarhoz az `eleven_v3` modell kell; egyszerre legfeljebb három kérés mehet.
- **Ellenőrzés:** beszédfelismerővel visszaírattam: a nyolc sor recsegéssel együtt is szó szerint érthető.

## 2026-12-27 – Szól a vízállásjelentés; az irodában nincs személyes tárgy
- **Mit:** Az autó és a konyha rádiójában Virág felvétele szól, régi kazettás-rádiós hanggal: szűk kis hangszóró, nyávogó szalag, rövid kiesések, sistergés, búgás, recsegés, halk fütty. A felirat a kimondott sorral együtt vált. Az irodából kikerült Argosz fényképe, a patkó és a tengerpartos kép; a kép helyén céges asztalrend-lap van. A fénykép és a patkó Bluem lakásának falán lóg, ha megszerezte.
- **Miért:** Virág: „ne pusztán tedd be, hanem pls tegyél rá old cassette band noiseokat vagy recsegést”; „Bluem sosem perszonalizálja az office space-ét”.
- **Nyom:** `tools/vizallas_hang.py`, `tools/forras/vizallas.mp3` (ElevenLabsszel készült hang; közzététel előtt meg kell nézni, mit enged a csomag), `hang/vizallas.wav`, `radio.gd` (`KEZD`), `level.gd`, `lakas.gd` (`_emlekek`), `tools/iroda_lap.py`, `CLAUDE.md`. Próba: `lakas=allattal`, `lakas=allatnelkul`.
- **Ellenőrzés:** hangszínkép (a sorok kezdete egyezik), autós, konyhai és lakásos végigjátszás, böngészős képek. Füllel nem ellenőriztem.

## 2026-12-27 – A kutyának következménye van; lazább szöveg, feszesebb tempó
- **Mit:** Aki a FLIDA előtt megsimogatja a kutyát, annál lesznek állatok az életben: a pinty, a két cica, Argosz, később Krampusz és Dorka, a kertben az ól mellett egyre több kis halom virággal, az irodai táblán Argosz fényképe. Aki elmegy mellette, annál üres az ól és a perzsa helye, nincs kalitka, a végén dobozok állják el a szobaajtót, és három mondat is másképp szól. A kutya hozzábújik, megrázza magát, vakkant, és elinduláskor utánaugrik, ameddig a póráz engedi. A „homokvár” kikerült a kimondott szövegből („És ki épít velem várat?”), vagy harminc mondat rövidebb lett, a hosszú szünetek rövidebbek.
- **Miért:** Virág: „az akcióknak legyen vmi következménye néha”; „lazuljon a szöveg… nem kell túlmagyarázni. legyen dinamikusabb az egész”.
- **Kitalált, Virág még nem erősítette meg:** a halmok a kertben, a fénykép az irodában.
- **Nyom:** `beall.gd` (`allat`, mentve; a FLIDA indulása törli, a simogatás beállítja), `mutatvany.gd`, `haz.gd` (`_halmok`), `hazateres.gd`, `level.gd`, `telefon.gd`, `szovegek.gd`, `jelenet.gd` (`var_`), `hang/vakk.wav` (`tools/kutya_hang.py`). Próba: `haz=nappal=allatnelkul`, `hazateres=harmadik=allattal`.
- **Ellenőrzés:** betöltési próba; végigjátszó próbák a házra, a hazatérésekre (állattal és anélkül is), az autóra, az irodai jelenetekre, a hűtős párbeszédre; böngészős képek. A hangot füllel nem ellenőriztem.

## 2026-12-27 – Apu mondata a halasbódénál
- **Mit:** „Lassan menjünk, kezdődik a Forma-1.” a régi, kétmondatos változat helyett.
- **Miért:** Virág mondata.
- **Nyom:** `szovegek.gd` (`i_v1`).
- **Ellenőrzés:** betöltési próba, böngészős kép.

## 2026-12-27 – A hűtő előtt Bluem felelhet
- **Mit:** Az „Érdekelne ez téged egyáltalán?” után Bluem két félmondatból válaszol (hat változat), anyunak mindegyikre van egy mondata. Aztán „Majd meglátjuk.”, visszafordul a mosogatáshoz, és Bluem kérdésére („Az mikor lesz?”) már csak a csap folyik.
- **Miért:** Virág: „itt is legyen vmi párbeszéd, ha már”.
- **Nyom:** `otthon.gd` (`_huto`), `szovegek.gd` (`hp_…`). A mondatok Claude vázlatai.
- **Ellenőrzés:** betöltési próba, robot mind a hat válasszal és a hallgatással, böngészős képek.

## 2026-12-27 – Íves autóablakok, a tárgyak saját fénye
- **Mit:** Az autó oldalablakának és a két első kis oldalablaknak a sarka folyamatos ív, a kárpit széle és az első ülés válla is. Az aktiválható dolgok körül nincs többé udvar vagy keret: maga a tárgy melegszik fel enyhén, rajta az egérrel jobban. A fehér fénypont maradt.
- **Miért:** Virág: „az ilyen szélek lehetnének majd szép seamlessly ívesek”; „az aura lehet kisebb”, „kevéssé keretszerű, inkább maguk a spriteok kapjanak egy enyhe fényt”.
- **Nyom:** Pixelwright `auto_belso_bal` (2. képkocka) és `auto_elol`; `art/auto/oldalablak.png`, `szelvedo.png`, `szelvedo_eso.png`; `scripts/derites.gd`, `shaders/derites.gdshader`, `jelzo.gd`.
- **Ellenőrzés:** betöltési próba, robotok, böngészős képek.

## 2026-12-26 – Régi jelenetek csiszolása: lift, nyaraló, közös fények
- **Mit:** A liftben a tömeg közelről saját, nagy méretű figurákból áll (eddig a kicsik voltak kétszeresre nagyítva), új fülkével: tükör a hátakkal, gombtábla, terhelési tábla, letépett sarkú hirdetmény, matrica. A piros gomb egy pillanatra megállítja a liftet. Nagy felület köré nem kerül udvar, csak fénypont. A szélek sötétítő pöttyei halványabbak, így nem ütnek át a figurákon. Anyu árnyéka a nyaralóban halkabb, csak a bántó mondatnál erősödik meg. A súgósor vékony sötét peremet kapott.
- **Miért:** Virág: „Csiszold a régieket”. Egymás mellé téve a lift maradt el a legjobban a lakás és a ház mögött.
- **Nyom:** `lift.gd`, `art/intermezzo/lift_bent.png`, `tools/figurak.js` (`_kozel` alakok), `jelzo.gd`, `piszka.gd`, `shaders/legkor.gdshader`, `nyaralo.gd`, `jelenet.gd`.
- **Ellenőrzés:** figuralap-ellenőrző, betöltési próba, robotok, böngészős képek.

## 2026-12-26 — Bluem a nagyszoba galériáján alszik

**Mit:** az ágy és az ágyra tett doboz a nagyszoba galériájára került (`lakas.gd`, `art/lakas/lakas.png`). A kisszoba galériáján párnák, a távcső és a szintetizátor helye van.
Lefekvéskor Terrence fölkel a kanapéról, fölmegy, leoltja a lámpát, és Bluem mellé fekszik.
**Miért:** Virág döntése. Az előző bejegyzésben az alvóhely még kitalált volt, ez javítja.
**Nyom:** Pixelwright: `lakas`. Próba: `#lakas=este`.
**Ellenőrzés:** robot végigjátszotta üres és teli rendeléslistával, böngészőben megnézve.

## 2026-12-26 — Az átszervezős hívás, Bluem lakása, jobb mozgás, fényudvar

**Mit:**
- `hivas.gd`: hétfői hívás telefonfülkéből. A lámpa mozgásra ég, integetni kell neki; a hívásban ezt jelentkezésnek veszik. Közben Bluemnek meg kell találnia magát a folyton átrendeződő szervezeti ábrán. A múlt hétfő babája lesz a csapatvezetője, a végén kettesben ülnek a tárgyalóban.
- `lakas.gd`: Bluem lakása hétfő este. Kisszoba, nagyszoba konyhafülkével, mindkettőben galéria, ablaktalan zuhanyzós fürdő, régi pesti ház. Ide érkezik, amit a telefonján rendel: dobozból kerül a helyére, és minden használatnál rövidebb időre visz el valahová. Terrence a kanapén ül; ha Bluem leül mellé, csak az eső esik. Lefekvéssel ér véget, ahhoz az ágyról le kell kerülnie a doboznak.
- Az irodából kikerültek a csomagok.
- Mozgás (`jelenet.gd`, `haz.gd`): gyorsabb indulás és megállás, hosszabb úton belelendül, a közben jött kattintás nem vész el, egy lépésnyi ráhagyás a tárgyaknál. A lakás lépcsőjén meg lehet állni és fordulni.
- Fényudvar (`jelzo.gd`, `Jelzo.aura`): amivel lehet valamit csinálni, az körül meleg, pöttyös szélű fény van; erősebb, ha Bluem ott áll vagy az egér rajta van.

- A fényudvar Virág kérésére („ennél decensebb aura kell”) keskenyebb és halványabb lett.
- Terrence nagyobb alkatú, szakállas férfi (`tools/figurak.js`), kék dzsekiben, hogy ne hasonlítson Bluem zöld kabátjára.
- `pc.gd`: a számítógépes jelenet a nyomva tartott egér javítása óta nem indult el (két azonos nevű változó). Javítva, és most minden szkript betöltődik.

**Miért:** Virág: „jöjjön az átszervezős hívás”; „nem az irodában gyűlnek a dolgok, hanem Bluem lakásában”; „legyen sokkal jobb a mozgás és sokkal jobban látható kis aura révén, hogy mivel lehet vmit akciózni”. A hívás minden mondata, a résztvevők és a baba csapatvezetősége kitalált. A lakás elrendezése Virágé, a bútorok és az, hogy ki melyik galérián alszik, kitalált. A környék szándékosan nincs leírva.

**Nyom:** képek: `art/hivas/`, `art/lakas/`, `art/haz/bluem_int_ul.png` (Pixelwright: `hivas`, `hivas_arc`, `lakas`, `lakas_targy`). Próba: `#hivas`, `#hivas=bent`, `#hivas=targyalo`, `#lakas`, `#lakas=este`.

**Ellenőrzés:** robot végigjátszotta a hívást (némítva és mikrofonnal), a lakást (üres és teli rendeléslistával), a vonatot, a hazatérést, az irodát, a házat és Bluem szobáját. Böngészőben megnézve. Kontroller, telefon és hang nincs kipróbálva.

## 2026-12-26 — Telefon, menekülések, vonatút haza, Terrence

**Mit:**
- Bluem telefonja 26 éves korától (`telefon.gd`; T, Y vagy a kis ikon): anyu hívása életkoronként más beszélgetéssel, rendelés, térkép a Seagarden Streetig. Négyféle készülék az évek szerint.
- A kínálat 26, 30, 37 és 41 évesen bővül (6, 11, 16, 20 dolog). Rendeléskor pár másodpercre tenger, erdő, csillagok, hó, repülő jön a jelenet fölé (`menekules.gd`); a drágább nagyobb, de hamarabb elmúlik. (A dobozok előbb az irodában gyűltek; Virág kérésére Bluem lakásába kerültek.)
- Új jelenet: `vonat.gd`. Peron, kocsi, kisállomás. A szerelvény kettéválik; aki hátul marad, a fürdő felé megy, és későn ér haza.
- 37 és 41 évesen Terrence is jön látogatóba, Bluem után megy, ő viszi a szatyrot.
- Az iroda részletesebb; a házban, aki a tévé előtt megy el, már nem kerül a képernyő mögé.
**Miért:** Virág kérte: 0–24 telefon, vonatos kaland, bővülő menekülések, hiteles vonatbelső, 31 éves kortól Terrence-szel járnak haza, az új részek érjék utol a régieket.
**Nyom:** `art/vonat/vonat.png`, `telefon_aru.png` (Pixelwright: `vonat`, `telefon_aru`); figurák: `bluem_26`, `kalauz`, `terrence`. Próba: `#vonat`, `#vonat=hatul`, `#vonat=allomas`.
**Ellenőrzés:** robot mindkét vonatágat, a hazatérést, az irodát és a házat végigjátszotta; böngészőben megnézve. A vonatbelső ugyanilyen korú magyar személykocsi két fotója alapján (Wikimedia Commons) újrarajzolva: sötétzöld-fekete műbőr, krém csővázak és csomagtartó, okker ajtó, pergő festékű ablakkeret, pára; függöny nincs. Kontroller, telefon, hang nincs kipróbálva.

## 2026-12-26 — Hétfő: az asztal; otthon egyre rövidebb időre

**Mit:** Új jelenkori hétfő (`asztal.gd`): a Bleibénél nincs saját asztal, minden széknek van gazdája; a szatyorból kiültetett baba kap széket, bögrét, köszöntést. A látogatások rövidülnek: 30 évesen egész hétvége (este, éjszaka, reggel), 37 évesen egy nap, 41 évesen egy-két óra.
**Miért:** Virág: a jelenkori hétfők szabadon kitalálhatók a céges valóságból; a látogatások a hétvégéről egy napra, majd egy-két órára rövidülnek.
**Nyom:** `game/scripts/asztal.gd`, `hazateres.gd`; `art/fejezet3/iroda_ter.png`, `iroda_apro.png` (Pixelwright); figurák: `gondnok`, `vezeto`, `kollega_ul`. Próba: `#asztal`, `#asztal=babaval`, `#asztal=vissza`.
**Ellenőrzés:** robot végigjátszotta, böngészőben megnézve. Az éjszaka-reggel átmenet csak robottal. Kontroller, telefon, hang nincs kipróbálva.

## 2026-12-26 — Bluem szobája; a ház, évtizedekkel később

**Mit:** Új a szoba a középső szinten (`szobam.gd`) és a hazatérés 30, 37 és 41 évesen (`hazateres.gd`). Papa fotelja Bluem elköltözése előtt kiürül. Nagyi teltebb. Az antennánál szélesebb a tiszta sáv, az egér végig nyomva tartható.
**Miért:** Virág kérte; a ház öregedése babákban és holmikban látszik, nem falkopásban. Az antennánál nála lent hangyás maradt a kép.
**Nyom:** `game/scripts/szobam.gd`, `hazateres.gd`, `haz.gd`, `jelenet.gd`; `game/art/haz/szobam.png`, `haz_kacat.png`, `haz_romlas.png` (Pixelwright, ugyanezen a néven); figurák: `tools/figurak.js`. Próba: `#haz=evek`, `#haz=ejjel`, `#haz=indul`, `#hazateres`, `#hazateres=masodik`, `#hazateres=harmadik`.
**Ellenőrzés:** robot végigjátszotta mindkettőt, böngészőben képernyőképekkel megnézve. Kontrollerrel, telefonon és hangra nincs kipróbálva.

## 2026-12-26 — A padlásszoba megtelik babákkal

**Mit:** A ház harmadik része új: a kopogás kikerült. Bluem megkapja a kész padlásszobát, lerakja az ágyról a babákat, de évről évre több lesz; a végén bőrönddel elmegy.
**Miért:** Virág: a szobát neki szánták, de anyu telerakta a babagyűjteményével, és sosem lakott ott. A kopogást én találtam ki, és ellentmondott ennek.
**Nyom:** `haz.gd` (`_kesobb`, `_agynal`, `_elmegy`), `art/haz/haz_babak.png` (Pixelwright: `haz_babak`), `szovegek.gd`.
**Ellenőrzés:** Géppel végigfut, böngészőben megnézve.

## 2026-12-26 — A ház; a netes részből kikerül a holland

**Mit:**
- Új jelenet a 2. és a 3. fejezet között: a ház hosszmetszete, két nappali, két tévé, egy antenna. Bluem végigjárja a szinteket, a padláson forgatja a rudat; ha az egyik szinten tiszta a kép, a másikon havazik. Bármelyik samlira leülhet. Hétvégén fent verseny, lent vidra. Évekkel később a kész padlásszobából kopog le.
- Pinty, cirmos, perzsa cica, Argosz a kertben. A dió legurul a lépcsőn, a kabát ujja megmozdul.
- Pötyi, a kitalált pesti lány naplója saját rajzzal; Bluem beír neki valamit, aztán kitörli.
- A betárcsázós gépen a szerepjáték, a macskás oldal és a levelezőtárs is angol. Új oldalak: naplók, Lagymatag láma klub.
**Miért:** Virág: „Jöjjön a ház”, „felejtsd el a hollandot, angolul legyen a vámpíros szerepjáték”, az állatokról, a naplókról és a pesti lányról írt emlékei.
**Nyom:** `haz.gd`, `shaders/teve.gdshader`, `shaders/haz_feny.gdshader`, `art/haz/` (Pixelwright: `haz_metszet`, `haz_eg`, `haz_teve`, `haz_allatok`, `lama_lap`), `tools/haz_hangok.py`, `tools/figurak.js` (ülő család, `bluem_kamasz`), `pc.gd`, `kvak.gd`, `szovegek.gd`.
**Ellenőrzés:** A ház géppel végigfut mindkét antennaállással; böngészőben billentyűvel és egérrel is megnézve. Kontrollerrel, telefonon és füllel nem próbáltam.

## 2026-12-26 — Betárcsázva: több választás, elkérhető vonal, vámpíros szerepjáték

**Mit:**
- Minden üzenetre három válasz van, és a holland mindegyikre másképp felel. A képre is úgy reagál, ahogy a játékos beállította (gömb, éjszaka, magas víz).
- Három további ismerős ír: egy új-zélandi szerepjátékos, egy német, aki szavakat gyűjt, és egy fiú a suliból.
- Amíg anyu telefonál, a hálózat ablakában „Szólok anyunak” gomb van, háromféle kéréssel.
- Kapcsolat közben az INTERNET böngésző: egy vámpíros szerepjáték három másik játékossal, egy macska oldala lassan töltődő képpel, világóra.
- Éjjel addig marad fent, ameddig akar; a hold ikonnal fekszik le.
**Miért:** Virág: „legyen a betárcsázva-jelenetnél több opcióm”, „nem tudom, hogyan vehetném el a landlinet a szüleimtől”, „tudjak vámpíros szerepjátékozni is a browserben”.
**Nyom:** `game/scripts/kvak.gd` (a beszélgetések és a szerepjáték), `pc.gd`, `szovegek.gd`, `art/fejezet3/macska_lap.png` (Pixelwright: `macska_lap`).
**Ellenőrzés:** A beszélgetések minden ága bejárva, zsákutca nincs. A jelenet háromféle válaszsorral végigfut. Böngészőben: vonalkérés, böngésző, szerepjáték.

## 2026-12-26 — A windowsos gép, hanggyűjtemény, a varázslós ajtó

**Mit:**
- Új jelenet a szóló után („Betárcsázva”): tájprogram, üzenetek egy holland levelezőtárssal, foglalt vonal, éjszakai tárcsázás párnával, a van Gogh-osan árnyalt, félkész váza, apu mappája és jegyzete, a végén CD postán.
- Szerkeszthető hanggyűjtemény: minden hang magyar néven, a zenék hangszerenként külön is.
- A varázslós játék zárt ajtaja zörög, és megmutatja, hogy kulcs kell hozzá.
- Új ötletlap a háromszintes házról.
**Miért:** Virág emlékei a gépről; „csinálj egy hanggyűjteményt az eddigiekből, amit szabadon szerkeszthetnék”; „itt miért nem tudok átmenni?” (az ajtónál semmi nem jelezte, hogy zárva van).
**Nyom:** `game/scripts/pc.gd`, `sziget.gd`, `varazslo.gd`, `beall.gd`, `jatek.gd`, `menu.gd`, `szovegek.gd`, `tools/pc_hangok.py`, `tools/hanggyujtemeny.py`, `hang/modem.wav`, `uzenet.wav`, `cd_alter.wav`, `cd_metal.wav`, `art/fejezet3/pc_szoba.png`, `pc_targyak.png`, `apa_hatterkep.png` (Pixelwright), `docs/fejezetek/06`, `07`.
**Ellenőrzés:** A jelenet próbarobottal kétféleképpen végigfut (csendben és anyut felébresztve). Böngészőben billentyűvel és egérrel is kipróbálva. A sávok összege kiadja a kész zenét. Kontroller, hangok füllel, valódi telefon: nem.

## 2026-12-26 — Az otthoni gép: hét lemez, rajzprogram, varázslós játék

**Mit:** Új jelenet a vendégség után: Bluem egyedül ül a holland gép előtt, és próbálgatja a lemezeket. A részletek: `docs/fejezetek/06-otletek-fius-haz.md`. A játékos rajza megmarad, és a demó végén visszajön.
**Miért:** Virág: „amit sokkal szívesebben toltam az otthoni géppel, az a kezdetleges rajzolgatás volt, meg a különféle lemezek próbálgatása”. A gép és a varázslós játék képe az ő referenciái szerint készült, másolás nélkül.
**Nyom:** `game/scripts/gep.gd`, `varazslo.gd`, `rajzprog.gd`, `beall.gd` (`rajz`), `jatek.gd`, `menu.gd`, `szovegek.gd`, `tools/gep_hangok.py`, `hang/meghajto.wav`, `morajlas.wav`, `art/fejezet3/otthoni_gep.png`, `lemezek.png` (Pixelwright: ugyanezen a néven).
**Ellenőrzés:** Minden lemez elindul és kiadható, a jelenet véget ér. A termek kereséssel bejárhatók. Böngészőben billentyűvel és egérrel is kipróbálva. Kontroller, hangok füllel: nem.

## 2026-12-26 — Vendégségben: a fiús ház és a játszható kis játék; Bluem hajszínei

**Mit:**
- Új jelenet a táncóra és a tábor között. Három gyerek ül a tévé előtt, a képernyőn saját, kitalált kis játék fut, három pályával. A nagyobbik fiú megmutatja és elrontja, aztán Bluem jön; dől a karral, a fiúk beszólnak. Minden ötödik elrontásnál elkérik tőle a kart: odaadhatja vagy próbálkozhat tovább.
- A harmadik pályához ketten kellenek: a társ csak akkor jut át a rácson, ha Bluem odaát rááll a taposókőre. Nem mondják meg.
- Hazafelé a kis figura a kocsi ablakában fut a háztetőkön, Space-re ugrik, a falu végén lemarad.
- Bluem haja az évek alatt Virág felsorolása szerint vált.
**Miért:** Virág: „ha fiús házhoz mentünk, ott mindig voltak kezdetleges videojátékok”, „Én is játszhattam”, „béna voltam”; „bluemnek kamaszként szőkésbarna haja volt”, és a teljes hajszínlista.
**Nyom:** `game/scripts/vendeg.gd`, `kisjatek.gd`, `tools/kispalya.py`, `tancos.gd` (`HAJAK`), `art/fejezet3/fius_szoba.png`, `fiuk_hatulrol.png` (Pixelwright: `fius_szoba`, `fiuk_hatulrol`), `menu.gd`, `jatek.gd`.
**Ellenőrzés:** A pályákat kereső és próbarobot is bejárta. Böngészőben: a szoba, az elkért kar, anyu, a hazaút, a menü.

## 2026-12-26 — Bluem nem ismeri a filmet

**Mit:** Az első moziban Bluemet megkérdezik: „Te ezt nem láttad?”. Három válasz közül választ, aztán egy sort elkésve mond. A második délutánra tudja a szöveget. Új ötletlap a fiús házról és a videojátékról.
**Miért:** Virág: otthon nem nagyon néztek ilyet, a filmeket ma sem vágja; a fiús házaknál volt videojáték, innen a pixeles nosztalgia.
**Nyom:** `game/scripts/tabor.gd` (`_nemlatta`), `szovegek.gd`, `docs/fejezetek/06-otletek-fius-haz.md`.
**Ellenőrzés:** Böngészőben, magyarul.

## 2026-12-26 — A mozi mondatai a magyar szinkronból

**Mit:** A három filmrészlet új párbeszédet kapott: szőnyeg és királylány, tumor, „Ugye meghalt?”. A párbeszédek több fordulósak. Miután elmegy a hang, az óriás összes sorát Bluem mondja. A nőgyógyászos mondatot egy fiú túl korán kezdi, leintik.
**Miért:** Virág elküldte a pontos mondatokat; az eddigiek nagyrészt kitaláltak voltak.
**Nyom:** `game/scripts/tabor.gd` (`VALASZOK`, `_valaszolnak`), `szovegek.gd` (`tb_*`).
**Ellenőrzés:** Böngészőben mindkét délután, magyarul. Filmcím és szereplőnév nincs a játékban.

## 2026-12-26 — Érthetőbb mozi fiúkkal, több választás a levélben, jelenetválasztó

**Mit:**
- Mozi: a gyerekek mondják előre a sort, az óriás utánuk, filmfelirattal. A film mozog, és visszaszámlálással indul. Három délután helyett kettő. Fiúk is vannak a teremben és a nézőtéren.
- Levél: négy félmondat, mindegyikhez három változat; választható címzett és melléklet; az emlékeztető elhalasztható; elküldés után visszavonás, újabb levél vagy várakozás. A kollégák ehhez igazodva szólnak át.
- Menü: a 3. fejezetben a levél, a táncóra, az esős délután és a szóló külön is indítható.
**Miért:** Virág: „a moziteremben nem értem, mi történik, vmint a levelezésben sincs sok opcióm, moziteremben legyenek fiúk is”. A vászon és az ablak maradjon rejtély: „maradjon titokzatos”, „ragadjon be, ha nem jövök rá”; ezért nincs rá súgó, szöveg, sem automatikus továbblépés.
**Nyom:** `game/scripts/tabor.gd`, `level.gd`, `tancos.gd` (rövid haj, sapka), `menu.gd`, `jatek.gd`, `szovegek.gd`, `art/fejezet3/mozi_film.png` (Pixelwright: `mozi_film`, két képkocka).
**Ellenőrzés:** Böngészőben: a vászon, az ablak, a mozi első és második délutánjának eleje, a levél félbehagyva, üresen és végigírva, a jelenetválasztó. A mozi után a szóló elindul. Az angol szövegek csak a kódban átnézve.

## 2026-12-26 — A táncosok is testformát kaptak

**Mit:** A csontvázból rajzolt figurák (táncóra, szóló, tábor, a mail lebegő alakjai) testét újraformáltam: mell, homorú derék, fenék, comb, térd, vádli, boka, sarok, áll, keskeny csukló. Szemből és hátulról mindkét kar a törzs mellett lóg. Az árnyék megszakítás nélkül fut végig a testrészeken.
**Miért:** Virág: „Jó, jöjjenek a táncosok”, és a korábban küldött anatómiai minták.
**Nyom:** `game/scripts/tancos.gd` (`TEST`, `_lanc`, `kep`, `Alak.rajz`).
**Ellenőrzés:** Négy alkat hat irányból és hét tartásban, a szóló tíz pillanata; böngészőben a táncóra és a szóló mozgás közben, a tábor állva. Egy figura rajzolása kb. 1 ms (előtte 0,8); ami nem mozdul, azt nem rajzolja újra.

## 2026-12-26 — Nagyi keze, a szendvics, papa mellkasa, nyakak, testformák

**Mit:** Nagyi szemből két kézzel nyújtja a szalámis, tojásos, uborkás, paprikás szendvicset szalvétán, oldalról egy kézzel. Papa mellkasa nem dagad, a háta az üléshez simul; papa és nagyi nyaka keskenyebb, és a gallérba fut. Minden kis figura testformát kapott: mell, homorú derék, fenék, laza térd, vádli; a gyerekeknek kis pocak.
**Miért:** Virág: „Nagyi keze és a szendvics még mindig rémálom”, „különálló virslikkel”, „Nagypapi mellkasa furán domború”, „Nyakuk is fura”, és a hozzá küldött kéz-, test- és anatómiai minták.
**Nyom:** `scripts/kar.gd`, `hatul.gd`, `tools/figurak.js`, `art/auto/nagyi_kez*.png`, `papa_kozel.png`, `nagyi_kozel.png`, az `art/fejezet1` és `art/kantin` figuralapjai. A szabályok: `docs/kepi-irany.md`. A régi `tools/szendvics.py` kikerült.
**Ellenőrzés:** A figuralapok ellenőrzője: nincs levált rész. Böngészőben megnézve: nagyi szemből (kínál, visszautasítva, megharapva) és oldalról, papa közelképe, a nyaraló. Az összes külső referencia végignézve.

## 2026-12-26 — Tábori mozi, és a karok a vállból lógnak

**Mit:** Új jelenet az óra és a szóló között: esős tábori délután, a színházteremből mozi lesz. A szobrász, a kézműves és a táncos gyerekek együtt ülnek, és kívülről fújják a film sorait; a harmadik délutánon Bluem a film hangja. Az egész játékban javítva a karok: minden kis figura (34 lap), a kantinban ülő Bluem, a csontvázas figurák (óra, szóló, tábor), nagyi és papa közelképe, és nagyi szendvicset nyújtó karja.
**Miért:** Virág kérése: „ovizsaru sorait kívülről fújó kézműves foglalkozásos és szobrásztáboros gyerekek”, „a színházterem mozivászonnal mozivá alakul”; „a karok ne külön legyenek a testről… a vállon lógnak egyben”, „a nagy közeli figuráknak a legfeltűnőbb”.
**Nyom:** `scripts/tabor.gd`, `jatek.gd`, `szovegek.gd` (`tb_*`), `tools/figurak.js` (`vall`), `scripts/tancos.gd` (`ujj`), `scripts/kar.gd`, `art/auto/nagyi_kozel.png`, `papa_kozel.png`. Új szabály a `CLAUDE.md`-ben és a `docs/kepi-irany.md`-ben.
**Ellenőrzés:** A figuralapok ellenőrzője: nincs levált rész, a talp nem csúszik. Tizenhét jelenet script-hiba nélkül indul. Böngészőben végignézve: a tábor mindhárom délutánja és a vége, a kocsi közelképei, konyha, óra, nyaraló, bolt, kantin, folyosó. Nincs kipróbálva: kontroller, a hangok füllel, az angol szöveg a táborban, a teljes játék egyben.

## 2026-12-25 — Bleibe: adathalász-oktatás, előtte próbalevél

- **Mit:** írás közben levél jön: „Sonka Ottó, b1eibe. Megérkezett a sonkája.” Két gomb: Átveszem, Jelentem. A szóköz, amivel a játékos épp ír, az Átveszem gombon van. Ez a cég próbalevele, és mindkét válasz után oktatás jön: Horgász Huba, Kattint Kati, egy kérdés, oklevél. A levelet így három oktatás szakítja félbe, az óra 9:41-től 10:51-ig megy.
- **Miért:** Virág: „Adathalász”. A hang a Sonka Ottó-modulé. A próbalevél ugyanazzal a csapdával dolgozik, mint később a Küldés gomb.
- **Nyom:** `game/scripts/oktatas.gd` (`_hal`), `game/scripts/level.gd` (`_proba`), `szovegek.gd` (`ok_hal_*`, `lv_pr*`). Próba: `level=halas`.
- **Sorrend:** az első két oktatás a Küldés csapdája elé került, mert aki beleesett, eddig egyet sem látott. A tűzvédelem csak annak jön, aki végigírja a levelet. Egy leütés most három betű, eddig négy volt.
- **Ellenőrzés:** az új oktatás böngészőben végignézve magyarul; a Jelentem gomb billentyűvel és egérrel is jó. Scripttel végigjátszva a levél mindkét útja, magyarul és angolul, hiba nélkül; az új angol sorok kiférnek. Kontrollerrel nincs kipróbálva.

## 2026-12-25 — Kisebb határőr, egységes stílus, élőbb mondatok

- **Mit:**
  - **Határőr:** kisebb, mint az eddigi kettő, lapos tányérsapkás, a papírjai fölé dől. A bal ablakszemben ül, így az ablakosztó nem áll ki a fejéből. A lélegzése, a felnézése és a gőzölgő kávé maradt.
  - **Referenciák:** mind végignézve, a közös szabályok a `docs/kepi-irany.md` elején. Claude visszaküldött hibái kimaradtak a mintából, belőlük „így ne” lista lett.
  - **Igazítás:** a folyosó, az iroda és az ovi mennyezete zöldesszürkéből kékeslila lett (a paletta `terem`, `belso`, `felho`, `padlo` színei változtak). Az irodai ablakok városa kékes. Az autó éjszakai tájának ovális felhői helyett szabálytalanok vannak.
  - **Szövegek:** „teszter” helyett „kipróbálós” az oviban és otthon; anyu kérdésére a félmondatok minden párosításban értelmesek; az eladó kérdésére illik a válasz; a német lányok gyerekesebben beszélnek („Gemein…”, „Klasse!”, „Zieh mal an!”).
- **Miért:** Virág: „vedd kisebbre, vagy jobb volt az eredeti”, „a hegyes fejfedő indokolatlan”, „alakíts ki belőlük egységes stílust”, „amit a te rajzaidból hibaként küldtem, azt vond ki”, „figyelj a nyelvi természetességre”.
- **Nyom:** `game/art/auto/hatar_or.png`, `taj.png`, `art/intermezzo/folyoso.png`, `art/fejezet3/iroda_*.png`, `art/fejezet1/ovi_panel.png`, `scripts/szovegek.gd`.
- **Ellenőrzés:** a módosított jelenetek hiba nélkül indulnak; a címkép, a határ, a folyosó, az iroda és az ovi böngészőben megnézve. A szövegváltozások játék közben nincsenek végignézve. A Pixelwrightban a paletta változott, ezért a régi, nem használt rajzok színe ott eltérhet a játékbelitől.

## 2026-12-25 · A színházterem festett díszlete

- **Mit:** a két lapos háromszög helyén rétegzett festett erdő: felhős ég, hegy, három sor fenyő, ösvény, páfrány, két gomba. A zöld már nem lóg ki a keret mellett a téglára.
- **Miért:** Virág: „ezt a növényzetet is gazdagítsd majd”. Mérce: a határ fenyői.
- **Nyom:** `tabor_terem.png` (Pixelwright: `tabor_terem`).
- **Ellenőrzés:** a szóló és az évek jelenete böngészőben, képernyőképen.

## 2026-12-25 · A Bleibe és a kötelező oktatás

- **Mit:** Bluem munkahelye nevet kapott: Bleibe, kitalált telco. Logó és szlogen a folyosón, a liftben, a kantinpulton, az irodai plakáton, a bögrén. Játéksarok az üvegfal mögött: ha Bluem elmegy mellette, fölkapcsol a lámpa, és a csocsó egyedül játszik. A levélírást kétszer szakítja félbe kötelező oktatás (Compli Andi és Sonka Ottó; Lángos Lajos), nem tekerhető videóval, egykérdéses kvízzel, oklevéllel; közben a levél órája 9:41-ről 10:27-re ugrik.
- **Miért:** Virág kérte: brandingelt játéksarok, fiktív telco, „bleibe verbunden”, „beliBE”, kínos compliance- és tűzvédelmi teszt.
- **Nyom:** `oktatas.gd`, `csocso.gd`, `level.gd`, `folyoso.gd`, `iroda_*.png`, `folyoso.png`, `lift.png`, `kantin_uj.png`.
- **Ellenőrzés:** mindkét oktatás végigjátszva böngészőben. Webes keresés: nem találtunk Bleibe nevű telcót (cégjegyzékben nem néztük). Az oktatás szövegei Claude mondatai. Nem próbált: angolul, kontrollerrel.

## 2026-12-25 · Közös felhőrajz, fenyőminőségű növények, könyöklő határőr

- **Mit:** a puszta egének rajzolata a HAL, a határ, az óvoda, a kantin, a folyosó, az iroda és a tornaterem egén is, borult és esti színekkel. Csipkés jegenyék és bokor a pusztán, fenyők a tornaterem ablakában, új szobanövények. A határőr a címképen könyököl, lélegzik, néha fölnéz. A nyaraló papucsa kétpántos, parafatalpú.
- **Miért:** Virág: „ez a fajta felhősség követendő mindvégig”, „ezek a fenyők is szépek”, „ne legyen ilyen merev tartása a határőrnek”.
- **Nyom:** Pixelwright-sprite-ok, `hatar_or.png`, `ablak.gd` (`hataror`).
- **Ellenőrzés:** képernyőképeken. A nyaraló, az autós táj és a pláza ege a régi maradt.

## 2026-12-25 · Folyamatos javítás: ételek, ablakok, színházterem, rejtett csikós

- **Mit:** új ételek (franciasaláta töltött tojással, banános és epres tej, málnaszörp, hasábburgonya); a hal körvonal nélkül fogy. Fürdőruhás figurák, tiltottabb sör. Szocreál részletek az óvodáskorban, utána nyelvőrület (angol és német hirdetés). A tábor színházterme két évad alatt tornateremmé kopik. Meglepetések az ablakokban, mozgó háttérrészek, szirmok a német család körül, fény a felnövő Bluem körül. A pusztán hibátlan lovaglás után egy csikós kíséri Bluemet, és patkó kerül az irodai asztalra. Természetesebb magyar, hibás német, külön lefelé mozgólépcső, hátközépig érő haj.
- **Miért:** Virág üzenetei egész nap; „folyamatos improvement az eddigi részeknek is”.
- **Nyom:** `etel.gd`, `leng.gd`, `ablak.gd`, `ragyogas.gd`, `lekopik.gdshader`, `puszta.gd`, `halasbode.gd`, `ora.gd`, `szocreal_*.png`, `tabor_terem.png`.
- **Ellenőrzés:** minden jelenet hiba nélkül indul; képernyőképek a legtöbb jelenetről; a hibátlan lovaglást script játszotta végig. Nem látott: a lefelé mozgólépcső, a csikós kísérő, a sörnél a sikeres lopott korty. Nem próbált: hangok füllel, kontroller, angolul végig.

## 2026-12-25 · A levél és az óra, jegyzet minden fejezethez

- **Mit:** a 3. fejezet eleje játszható: a levél, a kollégák fejéből lányok sora, az óra anyuval az ajtóban, onnan a szóló. Új apróságok a korábbi jelenetekben: a kombi az étkező ablaka előtt, a kislány és a homokos lábnyom a folyosón. Áttekintő lap (`docs/fejezetek/00-attekintes.md`), és minden fejezetlapon külön rész az apróságoknak.
- **Miért:** Virág: „jöjjön a mail és az óra anyuval, … figyelj oda továbbra is az apróságokra, és lehet nyugodtan izgalmasabb és meglepőbb, … minden fejezethez készüljön jegyzet”.
- **Nyom:** `level.gd`, `ora.gd`, `tancos.gd` (szemből nézet, elforduló fej, anyu), `folyoso.gd`, `kantin.gd`, `torna_zene.py`.
- **Ellenőrzés:** böngészőben, billentyűzettel és csak egérrel, képernyőképeken nagyítva. Javítva: szemből szakállnak látszó haj, hátracsavarodó fejek, az autó eltakarta a vendégek fejét. Nem próbált: hangok füllel, kontroller, angolul végig.
- **Vázlat:** a levél szövege és az óra párbeszéde Claude mondatai, Virág írja át.

## 2026-12-25 · A szóló megépült, és van fejezetválasztó

- **Mit:** a 3. fejezet közepe játszható. A lány szólója (kb. 45 mp, saját zene), utána Bluem áll a fényben és utánozza, miközben tízévesből huszonhat éves lesz; a falon végig a lány árnyéka táncol. Apróságok: a lepke, akinek az árnyéka gyerek nagyságú; a füzérről leváló papírcsillag, ami évekig a padlón marad; a gyerek, aki észreveszi Bluem lábát; a szalag, ami lenyúlik, ha a játékos elengedi a gombot. A címképen „Fejezetek” menü.
- **Miért:** Virág: „Bluem ezután másfél évtizedet áldozott a balettnövendék aurájának utánzására…”. Az eredeti ötletben Bluem saját árnyéka táncolt szépen; az új mondat után az árnyék a lányé lett. „Jöhetnek az apró meglepetések.”
- **Nyom:** `szolo.gd`, `tancos.gd`, `szolo.gdshader`, `szolo_zene.py`, `menu.gd`, `jatek.gd`, `docs/fejezetek/05-tancora.md`.
- **Ellenőrzés:** böngészőben az elejétől a végéig, képernyőképekkel; a menüből a 2. és a 3. fejezet indul. Nem próbált: a zene füllel, kontroller, angol felirat, csak egérrel végigjátszva.

## 2026-12-25 · A tánccsoport fejezet: a tábor és a szóló

- **Mit:** `docs/fejezetek/05-tancora.md` kibővítve Virág tábori emlékeivel és nyolclépéses szerkezettel.
- **Miért:** a visszaemlékezés többrétegű; az összekötő szál egyetlen mozdulat, amely testről testre és korról korra megy tovább.
- **Nyom:** csak jegyzet, még nincs megépítve.
- **Ellenőrzés:** az emlékek Virág üzenetéből valók, a szerkezet javaslatként van jelölve.

## 2026-12-25 · Új fejezet ötlete: a tánccsoport

- **Mit:** `docs/fejezetek/05-tancora.md`: Virág története a rosszul kiküldött mailről és a vidéki táncórákról, két kártyájával összevetve, játékjavaslattal és négy kérdéssel.
- **Miért:** Virág kérte. A játék közepe: a lányok az ajtóban álló anyut nézik, nem Bluemet.
- **Nyom:** csak jegyzet, még nincs megépítve.
- **Ellenőrzés:** a tények Virág üzenetéből és a kártyákról valók; a javaslatok meg vannak jelölve.

## 2026-12-25 · Kedves és nyomasztó apróságok mindenhova

- **Mit:** új piszkálható vagy magától élő részletek.
  - Az ovi bal ablakában egy magányos gyerek arra megy, amerre Bluem; ha Bluem az üveghez nyúl, ő is odateszi a tenyerét, és a lenyomata ott marad egy ideig.
  - FLIDA, 1988: fához kötött, ázó kutya az ajtó felé néz; simogatásra megrázza magát, és egy darabig Bluemet nézi.
  - BOMIDO, ma: a lopásgátló kapu ok nélkül jelez, az őr közelebb jön. A krémes polcon Bluem egyenlő közökre igazítja a tégelyeket; egy mindig visszacsúszik.
  - Puszta: puli szegődik Bluem mellé, vele fut, és ha a póni megáll, leül. A póni megálláskor négy lábon áll (eddig vágta közben dermedt meg).
  - Német hívás: átázott veréb a párkányon; amikor Bluem az üvegre rajzol, elrepül. A második kérdéskörnél a fénycső is akadozik.
  - Homokvár: katica mászik az ásó nyelén; felrebben, ha Bluem hozzányúl, és átül a toronyra, amíg az áll.
- **Miért:** Virág: „gazdagítsd kedves és nyomasztó részletekkel”, „ilyenek bőven mehetnek mindenhova”. Egyiket sem magyarázza szöveg, egyik sem kell a továbbjutáshoz.
- **Nyom:** `mutatvany.gd` (ovi_kint, flida, bolt), `puszta.gd` (`_puli`, `_poni_all`), `nemet.gd` (`_vereb_rajz`, `_cso`), `homokvar.gd` (`_katica_rajz`).
- **Ellenőrzés:** mindegyik képen megnézve a futó játékban, kivéve a csőfény akadozását a hívásban és a kész toronyra ülő katicát.

## 2026-12-25 – Élfény, mélységi járás, Bluem mérete az étkezőben

**Mit:**
- Élfény minden figurán, a pusztán a lovakon, a fogaton és a bokrokon is. Képpontonként számolja, merre van a fényforrás: a felé néző szél kap fényt, a távolsággal gyengül, a ruha saját színén szóródik. Jelenetenként egy sor adja meg a fényeket (`fenyforras`), legfeljebb négyet.
- Mélység: aki lejjebb áll, közelebb van, és ő takar (`_melyseg`). A figurák útvonalat kaphatnak (`utvonal`), így a nyaralóban az asztal elé kerülnek, nem mennek bele.
- Az étkezőben Bluem akkora, mint a többi ülő vendég (`tools/figurak.js`, `lep: .81`).
- Az élfény a régi, eltérő hátterű figurákat is egységesebbé teszi, mert mind ugyanazt az árnyalót kapja.
- Homokvár: a lapátot markoló kéz új, Virág fotója alapján: a hüvelykujj a nyélen fekszik, a mutatóujj a nyél alá görbül, a többi ujjnak a hegye látszik, a kézfej a csuklóba keskenyedik. Az alkar ugyanazzal a három sávval fut ki a képből.
- Puszta: a póni ugrás közben már nem torpan meg; a bokor lombcsomókból áll, a karám kézzel ácsolt, a szürkemarhák szarva látszik.
- Nyaraló: Uwe nem indul el, amíg Bluem egy tárggyal foglalkozik.
- Javítva: a kirakódarabok füle kilógott a saját képéből, és ettől összeomlott a böngészős játék.

**Miért:** Virág: „Legyenek ellenfényben élfények a spriteokon, fizikának megfelelően”, „a karakterek godotban a térben megfelelően tudjanak járni”, „maradjon karbantartható a kód”, „kantinban Bluem akkora legyen, mint mások”.

**Nyom:** `game/shaders/elfeny.gdshader`, `game/scripts/jelenet.gd`, a jelenetek `fenyforras(...)` sorai, `game/tools/figurak.js`.

**Ellenőrzés:** 14 jelenet fej nélkül futtatva scripthiba nélkül, képernyőképek hét jelenetről nagyítva is, figuralapok ellenőrzése („hiba: nincs”).

## 2026-12-25 – Homokvár egyedül, 2. fejezet: a nyaraló, a Pusztafahrt és a német hívás

**Mit:**
- Halasbódé: nagyobb falatok és kortyok, papa és nagyi kommentárjával. Utána Bluem egyedül épít homokvárat: a homok leomlik, apu ásója eldől, anyu azt mondja, „Mindjárt.”. A „ha lenne tesód” mondat papáé és nagyié.
- Folyosó, hétfő: egy nem közvetlen kolléga németül telefonál, az ablakokban megjelenik a Balaton.
- Nyaraló: Ingrid, Heidi, Ute és Uwe csak németül beszélnek. Kilenc holmit lehet megszagolni (tusfürdők, három póló, törölköző, szandál, kirakó, kifestő, fogszabályzótok); mindegyik illata a saját színével a szobában marad. Játszható kirakó és szám alapján kifestő.
- Kívül a körön: a lányok sarka felé színesebb a levegő. Aki mellé Bluem odaáll, az egy pillanatig kedves, aztán visszafordul. Bluem fénye hűvösebb, az övék melegebb. A nem neki szóló német lyukasan ér oda.
- Anyu kérdése („Érdekelne ez téged egyáltalán?”): a válasz cetlijeiről peregnek a betűk, és bármi marad belőle, arra is van egy mondat. A tüske az éles fehér pont, ami innentől Bluem mellkasán marad.
- Póni, fogat vagy maradás. A lányokat nem lehet utolérni.
- A hívás a jelenben: három kör németül, egyre több hiányzó betűvel. Utána a faliújság német cetlije is lyukas.
- Piszkálható apróságok az étkezőben, a liftben és a határon is (`piszka.gd`).

**Miért:** Virág kérései („egyedül mennyire nem vagyok talpraesett”, „legyen színes-szagos”, „ne legyen jó válasz, tüske marad”, „egy univerzális nemzeti kisebbségi érzést kitapinthatóvá tenni”, „legyen sokminden aktiválható minden szcénában”).

**Nyom:** `game/scripts/{homokvar,akado,tuske,kozeli,nyaralo,puszta,nemet,piszka}.gd`, `game/art/fejezet2/`, `game/tools/figurak.js`. A német mondatok, anyu válaszai és a hívás szövege Claude vázlatai; az „Érdekelne ez téged egyáltalán?” és a „nem kérünk” Virágé.

**Ellenőrzés:** minden jelenet fej nélküli futtatása, képernyőképek egérrel és billentyűvel, a 2. fejezet gépi végigjátszása. A hangokat senki nem hallgatta meg, igazi kontrollerrel nem próbáltuk.

## 2026-12-25 – Új figurák, démonok, rejtett lehetőségek, erősebb halas emlék

**Mit:**
- Minden figura közös emberi mércével, saját alkattal. A határőr és a halasbódénál apu démonból emberré zsugorodik.
- Kossuth-hangulatú rádió az autóban és a konyhában. Nagyi karja a vállából nő. Apu a középső tükörben is megszólítható. A BOMIDO eladójának démonárnyéka van. Nyilak mutatják, mire érdemes kattintani.
- Rejtett dolgok, amiket semmi nem jelez: a köszönés, a rakétás mászóka, a homokozó, otthon a szakácskönyv, a lábas és a rádió. Nagyi visszautasított szendvicse este az asztalon van.
- Vastag, fehér kenyeres szendvics; visszautasításkor nagyi még egyszer utána nyúl. Új uborkasaláta, villa, tál.
- Lift: közelebbi kép, a dobozban felismerhető rántott hús, beleszagolás, és ugyanabban a formában válik át a sült hallá.
- Halasbódé: Bluem választ a hal, a kovászos uborka és a sör habja közül. Apu árnyéka minden mondattal nő, minden falat visszaszorítja; ha mindhárom íz megvolt, elönti a képet a nap. Apu mondataiból magyarul és angolul is kiderül, hogy a saját tévéműsorát akarja nézni; Bluem megkérdezi, ki épít vele homokvárat.
- Kipróbáltam egy új, részletesebb halat; Virág szerint túlságosan eltért, ezért a régi maradt. Az uborkák és a tábla abból a rajzból vannak (`game/tools/hal.py`), a korsó az ő stílusában készült.

**Miért:** Virág kérései ebben a körben („nem mindenki munkás”, „csomó minden ne legyen obvious”, „a liftes rántotthúsos jelenet legyen egyértelműbb”, „a halas core memory legyen erősebb”).

**Nyom:** `game/tools/figurak.js`, `game/scripts/{kar,radio,jelenet,ovi_kint,hatul,uborka,lift,halasbode}.gd`, `game/shaders/arany.gdshader`. A rádió számai, apu új mondatai és a súgók Claude vázlatai.

**Ellenőrzés:** figuralapok ellenőrzése (nincs levált rész, felnőtt talp nem csúszik), minden jelenet fej nélküli futtatása, képernyőképek, billentyűs végigjátszás.

## 2026-12-25 – Egérrel, kontrollerrel és WASD-vel is; magyar feliratok a BOMIDO-ban

**Mit.**
- Egér: egy kattintásra Bluem odasétál, és ott magától megnézi vagy megszólal. Lenyomva tartva követi az egeret. A súgó egérre vált („Kattintás: megnézi”), a jobb felső két vonal a szünet, a jobb gomb a vissza. Az „Itt: kész / elég / hátra” súgó maga is gomb. Nagyi szendvicsénél a szendvicsre kattintva elveszi, máshova kattintva elfordul.
- WASD és nyilak egyformán; a súgó mindkettőt írja.
- BOMIDO: PARFÜM, KRÉM, a tégelyen TESZTER. A FLIDA német marad.
- Kézközelkép: eltűnt a hüvelykujj tövénél a vágásnak látszó vonal, és a kabátujj ránca már nem lóg rá a mandzsettára.
- Túllógások javítva: a BOMIDO plakátjának foltja, a folyosó ablakán a felhő és az eső, a kantin ablakosztóin a falevelek.

**Miért.** Virág: „lehessen egérrel könnyűszerreljátszani, ha lehet, meg kontrolelrrel, és wasd-billntyűkkel egyaránt”; „magyar nylevű feliratok, mivel-a 2020-as évek Magyarországán szinte minden elérhető”; „nem kell ez a vágás a kézre itt”; „ezeka  fajta hibák ne legyenek, túllógás ásik felületre”.

**Nyom.** `scripts/beall.gd` (`eger`), `jelenet.gd` (`hely_itt`, `ITT`, `SZUNET_HELY`), `jelzo.gd`, `hatul.gd`, `uborka.gd`, `krem.gd`, `vitrin.gd`, `mondat.gd`, `art/bolt/bomido_bent.png`.

**Ellenőrzés.** Minden jelenet lefut szkripthiba nélkül. Billentyűvel egy teljes végigjátszás végigért (köszönés nélküli ág). Egérrel a kantin, az autó, a határ, a FLIDA vitrinje, az ovi, a konyha, a pláza és a bolt külön-külön kipróbálva, egyetlen összefüggő egeres végigjátszás nem volt. Kontroller csak szimulálva: menü, konyha, FLIDA, bolt.

## 2026-12-25 – Könnyebb játék, kontroller, légkör, démonárnyékok

**Mit.**
- Kontroller: a bal vagy a jobb karral és a keresztgombbal lehet járni és választani, A/X: rendben, B: vissza. Egy karmozdulat egy lépés. A súgó magától vált billentyűről gombra.
- Könnyebb: mondatválasztásnál és a boltban feleolyan gyorsan telik az idő. Új beállítás: „Válaszidő: ráérős / szoros”. A séta 20%-kal gyorsabb. A padlón halvány pont mutatja, hol lehet valamit csinálni, Bluem feje fölött ott a gomb.
- Légkör minden jelenetben: a fénytől távol pöttyös sötétség, köd, por (`shaders/legkor.gdshader`).
- Démonárnyékok: bántó mondatnál az illető árnyékának szarva nő és megnyúlnak az ujjai, aztán visszahúzódik. Anyu (a sarki néni szóvátétele, „Érdekelne ez téged egyáltalán?”, „Ilyet nem mondunk”), az oviban a vádoló gyerekek és az óvónő, az ovi előtt a sarki néni ködalakja, ha Bluem nem köszön.
- Balaton: apu a forma-1-re akar hazaérni, ezért ma nem ő építi a homokvárat; anyu napozna. A vödör mellett két lapát van. A víz alatt egyszer elúszik egy nagy hal árnyéka. A távoli dombok a vízbe futnak.
- Folyosó: Bluem mögött sorra kialszanak a lámpák.
- Új rajzok: kantin igazi fákkal, ovi, folyosó, halsütő, az ovi előtti ég gyárkéményekkel és füsttel.

**Miért.** Virág: „elég nehéz játszani. lehessen kontrollerrel is játszani, legyen gazdagabb a környzeet, parallel polírozd az egész eddigi játék kinézetét, mnej tovább, legyen misztikusabb”; „változhatnának a kicsit gonosz dolgot mondó emberek árnyképei démonná néha (családi és közösségi dinamika mutatása vizuálisan)”; „a fák legyenek fák, ne buborékos felhős valamik”.

**Nyom.** `scripts/beall.gd`, `jelzo.gd`, `jelenet.gd` (`legkor`, `falarnyek`, `arnyek_kovet`, `demon`), `halasbode.gd`, `shaders/falarnyek.gdshader`.

**Ellenőrzés.** Minden jelenet lefut szkripthiba nélkül. Kontroller csak szimulálva: menü, séta, választás rendben. Valódi kontrollerrel, és a claude.ai keretén belül nincs kipróbálva. Az angol szöveg nincs végigjátszva. Papának és nagyinak az autóban még nincs árnyéka.

## 2026-12-25 – A konyha az új képi irány szerint

- **Mit:** új konyhakép. Egyetlen lámpa világít az asztal fölött, a szoba széle sötét. Látszik a két oldalfal és a mennyezet, az előtérben egy szék támlája és egy növény áll. Anyu és Bluem nagyobb (84 és 52 képpont), arc nélkül, sima szélű foltokból. Anyu mosogat, az árnyéka a behúzott függönyre esik.
  - *Az árnyék:* a „Tessék?”-nél anyu odafordul, és az árnyéka nagyobbra nő. Ha Bluemnek sikerül elmondania, visszamegy kicsire. Szöveg nem magyarázza.
  - *Elhelyezés:* a hűtő, a könyv, a saláta, a lábas és anyu új helyet kapott a jelenetben. Bluem kicsit távolabb áll meg, és a szövege oldalra tolódik, hogy ne takarja anyut.
- **Miért:** Virág: „Konyha legyen az első.” A mérce a `docs/kepi-irany.md` hat pontja. Az eső most csak a függöny résében látszik, mert az árnyéknak világosabb felület kellett.
- **Nyom:** Pixelwright `konyha_lampa`, `konyha_elol`; `game/tools/figurak_nagy.js`, `figura_nagy_lapok.py`; `game/shaders/falarnyek.gdshader`; `otthon.gd`, `jelenet.gd`, `arnyek.gd`. A régi `konyha_este.png` megmaradt, a játék nem használja.
- **Kitöltő tárgyak, nem Virág emlékei:** paprikafüzér, falióra, fűszeres polc, rádió, szódásszifon, kenyértartó, muskátli, konyharuha. Virág cserélheti őket. A többi helyszínen még a régi, kisebb figurák vannak.
- **Ellenőrzés:** böngészőben megnézve a séta, a hűtő, a könyv, a saláta, és a beszélgetés a „Tessék?”-től a feloldásig, meg a „nem köszönt” változat eleje. Egy script a fejezetet az elejétől a végéig lejátszotta, hiba nélkül (a szövegbuborék eltolása előtti változaton). Leváló testrész nincs, a talp nem csúszik (script). Kontrollerrel és angolul nincs végigjátszva.
- **Új referenciák:** Virág tizenegy képe közben jött, a tanulságuk a `docs/kepi-irany.md` végén van.

## 2026-12-25 – Rendes járás, félmondatok, a bolt belül, és az 1987-es közjáték

- **Mit:**
  - *Járás:* a figurák lépnek. A képkockát a megtett út adja, a talpon lévő láb áll; indulásnál nekilendülnek, megálláskor befejezik a lépést. Minden figura új lapot kapott, arc nélkül, lazább foltokkal.
  - *Félmondatok:* a szavankénti rakosgatás helyett Bluem mondatának először a kezdetét, aztán a végét választja a játékos. Közben a többiek szavai kiszorítják a sajátjait. Vissza lehet lépni.
  - *Papa:* közelről látszik, amikor anyu németjét bántja; a végén anyu elhallgat. *Nagyi:* szendviccsel kínál, egyre közelebb tolja, akkor is, ha Bluem mást néz.
  - *A határ:* a kocsiban kívülről csak szürke profilok, mellettük tömör árnyfigura. Bent leáll a motor, a párás ablakon zseblámpa fénye mozog, valaki megáll a túloldalon, aztán elmegy. Szöveg nincs.
  - *BOMIDO belül:* be lehet menni (vagy el lehet menni mellette). A három feloldás szerint Bluem kipróbálja a krémet és elkeni a kezén; gyorsan fizet és megy; vagy visszahúzza a kezét.
  - *Több, a pára-rajzoláshoz hasonló dolog:* krém elkenése, uborkaszeletek tologatása a tányéron, tócsák az ovi előtt.
  - *Tovább a történettel:* zsúfolt lift rántott hússal, a badacsonyi halasbódé 1987-ben, folyosó, belépőkártya.
  - *Autós képek:* mind új. A papa, a nagyi és a párás ablak mögött ugyanaz az autóbelső van: egy régi szedán, vékony vonalakkal, kint a határral, illetve egy faluval.
  - *Hátulról nézve:* új apu, anyu, nagyi, papa, két kárpitozott első ülés, műszerfal és tetőkárpit. A szélvédőn kívüli kép maradt.
  - *Halasbódé:* mindenki ellenfényben áll, sötét alakként, a nap felőli szélén egy pixelnyi fénycsíkkal (`ellenfeny.gdshader`).
- **Miért:** Virág kilenc pontja, és amit közben a képekről írt: „összefüggő, kézszerű kéz”, „támaszkodj a referenciákra”, „miért van külön a kéz a kartól”, „a szemüvege ne tegye gengszterré”, „a dacia nem busz”, „kifolyt az ősz szemöldök”, „a környezet legyen lightosabb kontúrú és precízebb”, „mindenki legyen ellenfényben”. A tanulság a `CLAUDE.md`-ben van.
- **Nyom:** `jelenet.gd`, `mondat.gd`, `hatul.gd`, `auto.gd`, `bolt.gd`, `krem.gd`, `uborka.gd`, `tocsa.gd`, `lift.gd`, `halasbode.gd`, `folyoso.gd`, `szovegek.gd`; `game/tools/figurak.js`, `figura_lapok.py`; képek: Pixelwright (`auto_elol`, `auto_hatulrol`, `auto_belso`, `auto_belso_bal`, rá a `papa_kozel` és a `nagyi_kozel` alakja). Javaslat a folytatáshoz: `docs/csaladi-dinamika-javaslat.md`.
- **Vázlat, Virág átírja:** papa és nagyi mondatai, a szendvics mint tárgy, a félmondatok, a boltbeli három rövid párbeszéd. A sörhab nem játszható, a korsó csak a képen van ott.
- **Ellenőrzés:** a járás, a félmondatok, a krém, a tányér, a bolt mindhárom változata, a határ, a lift, a halasbódé és a folyosó böngészőben megnézve. Kontrollerrel és angolul nincs végigjátszva.

## 2026-12-25 – Új figurák, tiszta konyha, Szigliget a hűtőn

- **Mit:**
  - A festett konyha helyett szabályos pixelart: tiszta élek, tömör színek, a lámpafény pöttyözött átmenettel. Rendes székek párnával, asztal lábakkal.
  - Mind a tizenegy járó figura és az ülő Bluem újra: arc orrpálcika nélkül, gallérba futó nyak, valódi testforma, lépésnél gördülő talp. A séta tempója a lépéshosszhoz igazítva.
  - A család az autóban hátulról újra: tarkó, fül, váll, inggallér, nagyi dauerja, papa kalapja.
  - A hűtőn háromba hajtott prospektus: Pusztafahrt, Szigliget, Balaton. Közelről is megnézhető. Az „Érdekelne ez téged egyáltalán?” erre vonatkozik, nem a szakácskönyvre (Virág javítása).
- **Miért:** Virág: „ember csinálta szabályos pixelart legyen”, „lehet pöttyös, ditheres”, „a nyakuk nem csatlakozik a ruhájukhoz”, „nem tudod normalizálni az orrukat?”, „ezek továbbra is borzalmasak” (a család).
- **Nyom:** Pixelwright `figurak_uj`, `auto_csalad`, `konyha_tiszta`, `prospektus`; `game/tools/figura_lapok.py`; `otthon.gd`, `jelenet.gd`, `szelvedo.gd`, `szovegek.gd`; `CLAUDE.md` rajzszabályai.
- **Ellenőrzés:** a kivágó script minden képkockán megnézi, hogy semmi sem válik le a testről: rendben. Kantin, autó, FLIDA, ovi kint és bent, konyha böngészőben megnézve. „Én is mehetek velük?” még vázlatmondat. Kontrollerrel nincs próbálva.

## 2026-12-25 – A konyha festve: ne látsszon rajta, hogy gép rajzolta

- **Mit:** a konyha még aznap újra készült. A fényt a lámpa adja, a széle sötétbe vész. Szabályos pöttyminta helyett ecsetvonásszerű foltok, kissé egyenetlen élek, használt tárgyak: résnyire nyitott ajtó, hiányzó csempe, rozsda, egymásnak dőlő tányérok, ráncos terítő, muskátli, rongyszőnyeg.
- **Miért:** Virág: „ne úgy nézzen ki, mintha a Claude csinálná, olyan legyen, mintha rendes art lenne”. Ami bejött nála: a rakétás mászóka, vagyis egy konkrét tárgy erős formával.
- **Módszer a többi képhez:** minden felületnek saját, kilencfokú színsora van (a sötétje lila felé megy), a fokot a fény és egy vízszintesen nyújtott, foltos zaj adja. Forrás: Pixelwright `konyha_festett`.
- **Nyom:** `game/art/fejezet1/konyha_este.png`, `game/scripts/otthon.gd`, `CLAUDE.md`.
- **Ellenőrzés:** böngészőben megnézve. A többi helyszín még a régi, laposabb módon készült.

## 2026-12-25 – Új autó, új konyha, és több történés a fejezetben

- **Mit:**
  - *Hátul az autóban* (új, játszható): a szélvédő az öttagú családdal, a hátsó ülésről. Akire Bluem ránéz, kivilágosodik és megszólal: anyu németül gyakorol, papa nem elégedett. A bal szélen a párás oldalablakra ujjal lehet rajzolni, aztán Bluem elalszik.
  - *A határ:* új esti kép, a FranChia a sorompónál vár, zöldet kap, átmegy. Ez lett a címkép is.
  - *A sarki néni* az ovi előtt: köszönni kell neki. Ha elmarad, anyu este már tudja.
  - *A konyha:* új kép egy lámpával, piros lábassal, uborkasalátával. Az asztalon a német karácsonyi szakácskönyv, kinyitható; utána Bluem kérdez, és anyu visszakérdez: „Érdekelne ez téged egyáltalán?” A hűtőn Bluem rajza.
  - A konyha akkor is jön, ha az oviban sikerült elmondania: ilyenkor a „Mi volt ma az oviban?” kérdésre annyit mond: „Semmi.” Az 1. feloldás ettől nem változik.
- **Miért:** Virág: „Jöhet a konyha és az autó is, később polírozzuk az egészet, tartalmi gazdagítást kérek”. Forrás a kártyákról: a kacsintós néni, a német szakácskönyv, „érdekelne ez téged egyáltalán?”; a jegyzetből: anyu a „perfekt német”, papa nem elégedett. Minden új mondat vázlat.
- **Nyom:** `game/art/auto/`, `game/art/fejezet1/konyha_este.png`, `szakacskonyv.png`, `neni.png`; `game/scripts/szelvedo.gd`, `para.gd`, `hatul.gd` (újak), `ablak.gd`, `auto.gd`, `ovi_kint.gd`, `otthon.gd`, `jatek.gd`, `szovegek.gd`; `game/tools/szelvedo_eso.py`, `sarki_neni.py`.
- **Ellenőrzés:** böngészőben a kezdőképtől a plázáig géppel végigjátszva, hiba nélkül; a rajzolás, a néni és a konyha külön is. Kontrollerrel nem próbáltam.
- **A polírozáshoz (Virág referenciái, 2026-12-25):** The Librarian és egy sötét szobás játék: sötét szélek, egy-egy fényfolt, a figura a fényben.

## 2026-12-25 – Panelovi kintről és bentről, baljós villódzás

- **Mit:** új rövid jelenet az ovi előtt: szürke, esős lakótelep, kétszintes panelovi, rakétás mászóka, a játékos Bluemet az ajtóig viszi. Bent alacsony födém, neoncsövek, olajlábazat, műanyag játékok (dömper, gyűrűpiramis, pöttyös labda, búgócsiga, kacsa, vonat, kockák), az ablakban lakótelep. A napfény kikerült. A fény villódzik, amikor a FLIDÁBAN elindul az őr, amikor az oviban a többiek szavai kiszorítják Bluemét, és amikor a plázában megtorpan (3. vég).
- **Miért:** Virág: „Legyen az ovin kívül is igen gloomy a hangulat, az ovi is panelovi, viszonylag alacsony mennyezettel, műanyag szocreál játékokkal” és „A neon és a világítás flickerelhet baljósan, ha a jelenet indokolja”. A szabály a CLAUDE.md-ben átírva.
- **Nyom:** `game/art/fejezet1/ovi_kint.png`, `ovi_panel.png` (Pixelwright), `game/scripts/ovi_kint.gd`, `villodzas.gd`, `ovi.gd`, `flida.gd`, `jelen.gd`, `jatek.gd`. A régi `ovi_reggel.png` kikerült.
- **Ellenőrzés:** böngészőben az utca végigjátszva, az ovi a harmadik mondatig; a villódzás mindhárom helyen képsorozaton lemérve. Két kihagyás közt legalább 0,45 mp van (szemkímélés).

## 2026-12-25 – Neon akcentusként, és a játékos adja a falatokat

- **Mit:** a FLIDA doboztáblája helyett függőleges, rózsaszín neoncégér az utca fölött, a fénye a vizes járdán és az alatta elhaladókon is látszik. A BOMIDO felirata korall neon. A kantinban minden falat egy gombnyomás (hat falat): a mozdulat egyre gyorsabb, a terem sötétedik, az utolsó falat indítja az átcsúszást.
- **Miért:** Virág: „Nem tilos a neon már, akcentusként” és „Adom a falatokat”. A szabály a CLAUDE.md-ben is átírva.
- **Nyom:** `game/scripts/neon.gd` (új), `kantin.gd`, `flida.gd`, `jelen.gd`, `szovegek.gd` (`sug_falat`), `game/art/fejezet1/flida_este.png`, `plaza_este.png`.
- **Ellenőrzés:** böngészőben mindhárom jelenet végigjátszva az érintett részig, hiba nélkül.

## 2026-12-25 – Új kantin, új átcsúszás, esti kék autós képek

- **Mit:** a kantin a többi helyszín stílusában: üvegfal esős várossal, őszi fák, narancs lámpák, zöldeskék pult, kollégák az ablaknál. Bluem oldalról ül az asztalnál (felnőtt figura, új `ul` mozdulat). A terem falatonként sötétedik. Az utolsó falatnál minden elsötétül, csak Bluem és az esős ablaktábla marad, az uborkaszeletek felszállnak, a kép az ablakba közelít, abból lesz a szélvédő. A szélvédő és a kocsis táj esti kék, a féklámpa piros maradt.
- **Miért:** Virág referenciái (A Space for the Unbound: szoba a sötétben; Kathy Rain 2: színes fények). Az „ablakból szélvédő” döntés megmaradt.
- **Nyom:** `game/art/kantin/kantin_uj.png`, `kantin_asztal.png`, `bluem_ul_*.png` (Pixelwright), `game/scripts/kantin.gd`, `ablak.gd`, `auto.gd`, `game/shaders/sotet.gdshader`, `ablaktorlo.gdshader`. A régi háttér és az asztal vízfénye kikerült.
- **Ellenőrzés:** böngészőben a kezdőképtől a FLIDA-ig végignézve, hiba nélkül. Javítva: a szélvédő eddig áttűnés nélkül ugrott be, mert a shader felülírta az átlátszóságot. A falatokat még nem a játékos adja.

## 2026-12-25 – A pláza újra: sötét folyosó, világító BOMIDO, naplemente a kijáratnál

- **Mit:** új, széles plázaháttér: mozgólépcső, bezárt Möblus egy égve hagyott lámpával, a kivilágított BOMIDO korall plakáttal, a kijáratnál naplemente. A tesztereken itt mindegyiknek van kártyája. A padló tükröz, Bluem fénye a helyhez igazodik, néha elmegy egy-egy járókelő. Mindhárom vég az új helyekhez igazítva.
- **Miért:** Virág referenciái (The Drifter, Milkmaid of the Milky Way), és hogy a pláza a FLIDA párja legyen: ugyanaz a nyúlás, ma.
- **Nyom:** `game/art/fejezet1/plaza_este.png`, `plaza_uveg.png` (Pixelwright), `game/scripts/jelen.gd`, `game/scripts/jelenet.gd` (`tukor()` közös lett), `flida.gd`.
- **Ellenőrzés:** böngészőben mindhárom vég megnézve. Elöl elhaladó fekete sziluetteket is próbáltam, kísértetiesek voltak, kikerültek. A kantin háttere még a régi. Az átcsúszáshoz félretett referencia: fény és szálló színfoltok egyetlen alak körül (Milkmaid of the Milky Way).

## 2026-12-25 – Az ovi újra: őszi reggel, nagy fa az ablakban

- **Mit:** új ovis háttér: széles ablak, mögötte egy nagy őszi fa, bent hűvös félhomály, a padlón és a szőnyegen beeső reggeli fény. Elöl sötét sziluettek (fikusz, kisszékek), a fényben lassan szálló por, odakint hulló levelek. A kamera kijjebb van, a teljes terem látszik. A FLIDA-vitrin fölső polcáról is lekerült a maradék körvonal.
- **Miért:** Virág újabb referenciái (The Rewinder, What Lies in the Multiverse, Ministry of Broadcast, The Last Door, The Drifter, Kathy Rain): egy nagy színes főszereplő a háttérben, sötét előtér, irányított fény.
- **Nyom:** `game/art/fejezet1/ovi_reggel.png`, `ovi_eloter.png` (Pixelwright), `game/scripts/fenykeve.gd`, `game/scripts/ovi.gd`, `game/art/fejezet1/flida_vitrin.png`.
- **Ellenőrzés:** böngészőben megnézve. Az ovis sikeres mondat gépi futtatásban végigment („nem loptunk” + „nyitva volt a teteje” → jó vég). A pláza és a kantin háttere még a régi.

## 2026-12-25 – FLIDA újra: esős este, kontúr nélkül, és a szavak

- **Mit:** a FLIDA új, széles jelenet: esős utcáról lépnek be a kivilágított boltba, a nedves aszfalt és a padló tükrözi a figurákat. A körvonal kikerült minden figuráról, a tégelyekről, a vitrinről, a cégérről, a beszédről és a papírcetlikről; a formákat a színfoltok választják el. Új játékelem: amit Bluem a boltban megnéz, abból lesz egy szava, és az oviban meg otthon ezekből rakja össze a mondatát. Amit nem vett észre, annak a helyén mások szava áll („lopni”, „rendőr”). A tégelyek nézése közben az őr tükörképe közeledik az üvegben; ha odaér, anyu vesz le egyet.
- **Miért:** Virág referenciái (How We Know We're Alive, Long Dream, NORCO, VirtuaVerse és egy havas lengyel utca) sötét környezetet, egy uralkodó fényt, sok valódi tárgyat és kontúr nélküli formákat mutatnak. „durva kontúrokat soha sehol ne”, „sok még midnig a kontúr”. A szógyűjtés a jóváhagyott alapötlet („Építsd meg”).
- **Nyom:** `game/art/fejezet1/flida_este.png` (Pixelwright, `flida_este`), `flida_vitrin.png`, `game/shaders/tukor.gdshader`, `game/scripts/szocetli.gd`, `flida.gd`, `vitrin.gd`, `ovi.gd`, `otthon.gd`, `mondat.gd`, `buborek.gd`, `hatas.gd` (zápor), `game/tools/kontur_nelkul.py`. Sorrend új exportnál: összerakás → `talpra.py` → `lagyit.py` → `kontur_nelkul.py`.
- **Ellenőrzés:** böngészőben végigvezetve: utca, bolt, szógyűjtés, vitrin, az őr odaér, ovi és otthon a szavakkal, pláza. Az oviban a sikeres mondat végigjátszva még nincs. Az új szavak vázlatok, Virág írja át. Az ovi, a pláza és a kantin háttere még a régi.

## 2026-12-25 — A konyha újra, a figurákhoz méretezve

- **Mit:** új konyha a Pixelwrightban (`otthon_konyha (arányos)`): a pult, az asztal, a székek, a kredenc és az ajtó a figurák méretéhez igazítva (1 px kb. 2,7 cm). A kamera kétszeres, és Bluemmel megy, mint a FLIDA-ban. Nyugodt terrakotta járólap, menta csempe, több tárgy. Színkiemelés: a lámpa narancsa és a lábas pirosa. A régi festő (`tools/konyha_fest.py`) csak `--felulir` kapcsolóval ír felül.
- **Miért:** Virág: a figurák mérete nem illett a környezethez, a környezet gyenge volt; az első járólap „nagyon fura”; „lehet dúsabb”. A feltöltött rajzkészletek csak referenciák (Virág), nem kerültek a repóba.
- **Nyom:** `game/art/fejezet1/otthon_konyha.png`, `game/scripts/otthon.gd`, `game/tools/konyha_fest.py`.
- **Ellenőrzés:** játékbeli képernyőkép a konyháról. A konyhai párbeszéd nincs végigjátszva az új helyekkel.

## 2026-12-25 — Egyenes séta, fekete kontúr helyett színes szél

- **Mit:** mind a tíz figura új sétát kapott a Pixelwrightban (egyenes test, ellentétes kar és láb, térdhajlítás; a könyvtári séta előredőlt). A fekete körvonal minden rajzon a szomszédos anyag sötétebb árnyalatára cserélve (`game/tools/lagyit.py`): figurák, FLIDA-vitrin és tégelyek, kantinbeli ülő Bluem.
- **Miért:** Virág: „durva kontúrokat soha sehol ne”, „legyenek a figurák még sokkal jobbak”.
- **Nyom:** `game/art/fejezet1/*.png`, `game/art/kantin/bluem_ul_*.png`, `game/tools/lagyit.py`. Sorrend új exportnál: összerakás → `talpra.py` → `lagyit.py`.
- **Ellenőrzés:** képernyőkép a FLIDA-ból: a figurák egyenesen járnak, a szélük a saját színükből sötétül. Nyitott: a konyhában a bútorok túl nagyok a figurákhoz (a pult olyan magas, mint a felnőtt Bluem); a hátterek újrarajzolása és a jelenetenkénti színkiemelés hátravan.

## 2026-12-25 — Talpon álló figurák, üveg a plázában, új FLIDA-vitrin

- **Mit:** a figurák lapjai talpra állítva (`game/tools/talpra.py`: a legalsó festett sor felnőttnél a 60., gyereknél a 45.), a `jelenet.gd` ehhez igazítva, halk árnyék a talp alatt (`game/scripts/arnyek.gd`). A FLIDA-ban a figurák a padlón járnak (TALP 250, kamera 204). A plázában Bluem kint az üvegfal előtt jár, csak bent kerül mögé (`jelen.gd`). A FLIDA-vitrin háttere és a hat tégely újra, Pixelwrightban.
- **Miért:** Virág: a figurák a levegőben sétáltak; a plázában Bluem az üveg mögé került kint is; a vitrin rajzstílusa nem illett a többihez.
- **Nyom:** `game/art/fejezet1/*.png`, `game/scripts/{jelenet,flida,jelen,arnyek}.gd`, `game/tools/talpra.py`.
- **Ellenőrzés:** minden képkocka alja egy sorban; képernyőképek a FLIDA-ról, az oviról és a plázáról rendben. Az új vitrin a játékban még nincs képernyőképen ellenőrizve. Az új, egyenes séta csak anyun van kész a Pixelwrightban, a játékba nem került.

## 2026-12-25 — Mind a tíz figura kézzel, a Pixelwrightban

- **Mit:** anyu, az óvónő, a két vásárló, az őr, az óvodás Bluem és a három óvodás a Pixelwrightban, kézzel rajzolva, a felnőtt Bluem mintájára. Csontvázra épülnek, a séta a könyvtárból jön, az állás és a nyúlás saját. A ruhák és a színek a régiek maradtak (anyu kékeszöld kabát, óvónő világos köpenyruha, idős vásárló kalap és barna kabát, másik vásárló zöld kabát, őr szürke egyenruha és sapka, Bluem copfok és piros ruha). A `figurak.py` csak `--felulir` kapcsolóval ír.
- **Miért:** Virág szerint a generált figurák furák voltak. A kézi Bluem után azt kérte: „Mehet a többi figura is”, és azt, hogy mindent a Pixelwrightban csináljunk.
- **Nyom:** `game/art/fejezet1/{anyu,ovono,vevo_a,vevo_b,or,bluem_ovis,ovis_a,ovis_b,ovis_c}.png`, `game/tools/figurak.py`, `docs/mappak.md`.
- **Ellenőrzés:** minden képkocka egyben van, végtag és fej sehol sem válik le. A talpvonal megegyezik a régi lapokéval (az őré egy pixellel lejjebb tolva). Webes export, képernyőkép a FLIDA-ból, az oviból és a konyhából.

## 2026-12-25 — Felnőtt Bluem kézzel, a Pixelwrightban

- **Mit:** a felnőtt Bluemot kézzel rajzoltam újra a Pixelwright stúdióban (karakter: „Bluem felnőtt (kézi)”, chr_7d28d654), a csontváz-könyvtár emberi testére.
  - A testarányok az antigravity-figurákat követik. A csípő és a térd feljebb került, így a láb a magasság fele, a fej kb. hetede.
  - Kerek koponya, látszó arcél, a hosszú vörös haj hátra omlik, olívzöld kabát combközépig, kockás farmer, sötét bokacsizma. A körvonalat és az átfedések vonalát a stúdió teszi rá.
  - Mozgás: a könyvtár sétája (11 kocka), csendes állás (2 kocka), előrenyúlás (6 kocka). A lap elrendezése a régié, a .tres nem változott.
- **Miért:** Virág: „Rajzold kézzel”, „mindenhez használd a Pixelwrightot”. A generátoros figurák furák voltak, főleg a fejük.
- **Nyom:** `game/art/fejezet1/bluem_felnott.png` (a Pixelwright képkockáiból összerakva). A `tools/figurak.py` a felnőtt Bluemot már nem írja felül. Palettán új rámpák: okabat, vhaj, csizma.
- **Ellenőrzés:** a stúdió filmcsíkjai, webes export, képernyőkép a plázáról.
## 2026-12-25 — Álnevek a sztorileírásban

- **Mit:** a `docs/sztori-a-kartyakbol.md`-ben a kollégák álnevet kaptak. Melyik álnév kié, az szándékosan nincs leírva a repóban. A „Figyelni kell” rész már nem sorolja fel a neveket. Más fájl nem változott.
- **Miért:** a repó Virág döntése szerint nyilvános marad, és ő kérte, hogy csak a sztorileírásban legyenek álnevek.
- **Nyom:** `docs/sztori-a-kartyakbol.md`, a Plum Street chatből. Ugyanez a csere a `main` ágon is.
- **Ellenőrzés:** a fájlban már nincs valódi kollégák neve. A korábbi commitokban és a többi fájlban megmaradtak.

## 2026-12-25 — Az otthoni konyha újrafestve; a figurák arányai az antigravity-figurák felé

- **Mit:**
  - **Konyha:** teljesen új kép, közös festőkészlettel (`tools/festo.py`). Minden pixelnek anyaga és tónusa van, a színt a jelenet fénye adja az anyag sötét-hűvöstől világos-melegig tartó rámpájából. Dither csak a lépcsők határán van, körvonal fix színnel. Esős, sötétkék éjszakai ablak a szemközti ház világos ablakaival, vitrázsfüggöny, foltos fal, csempe, zománcos tűzhely piros fazékkal, kék kredenc tányérokkal, kockás terítő uborkasalátával. A függőlámpa fénykúpja az asztalra esik, a sarkok hűvös félhomályban maradnak.
  - **Kamera:** az otthoni jelenetben 1×, hogy az egész szoba látsszon (az antigravity-ág is így mutatja a tereket).
  - **Figurák:** felnőttnél kb. 7,5 fejnyi magasság, hosszabb láb és kar, vékonyabb végtag; a gyerekek kicsit kisebbek. Virág szerint még mindig furák, ez nyitott kérdés.
- **Miért:** Virág: „legyen sokkal jobb a környezet, vedd ihletésnek az antigravity munkáját”, „minden figura vegye jobban alapul az antigravity figuráinak anatómiai arányait”.
- **Nyom:** `game/tools/festo.py`, `game/tools/konyha_fest.py` (ez írja az `otthon_konyha.png`-t; a `kornyezet_javit.py` konyhás része és a `fenyek.py` konyhás sora már nem kell hozzá), `game/tools/figurak.py` (`_aranyit`), `scripts/otthon.gd` (kamera), `scripts/jelenet.gd` (buborékmagasság).
- **Ellenőrzés:** nagyított kép, összefüggés-vizsgálat minden figurakockán, webes export, képernyőkép.

## 2026-12-25 — Valósághű arányok, nőiesebb felnőtt Bluem, első fénykör

- **Mit:**
  - **Figurák:** valósághű arányok. Kisebb fej (felnőttnél kb. a magasság hetede), hosszabb láb, keskenyebb váll és végtag. Arc nem kell (Virág: nem baj, ha nincs).
  - **Felnőtt Bluem:** nem férfias. Hosszú, dús vörös haja lapockáig ér és járás közben lendül, egy tincs a vállán. Keskeny váll, sötét olívzöld kabát, kockás kék nadrág. A lila kapucnis kimaradt (Virág: „ezt a lilát is elengedhetjük”).
  - **Hátterek:** első fénykör (`tools/fenyek.py`). Telítettebb, mélyebb árnyékok, a lámpák és ablakok körül meleg fényfolt, finom lépcsőkkel és rendezett ditherrel. A figurák az esti konyhán és a plázán a jelenet fényét kapják (`alak_feny`).
  - **Terrence:** raszta haja van (szereplok.md).
- **Miért:** Virág két kísérleti ág (antigravity/sea-garden, demo/pixel-walk) ötleteit kérte a saját águnkra. A figuráknál a valósághű anatómia, a háttereknél a hangulat és a fény.
- **Nyom:** `game/tools/figurak.py`, `game/tools/fenyek.py` (bemenete a `*_rajz.png`, a javító scriptek mostantól azt írják), `scripts/jelenet.gd` (`alak_feny`), `otthon.gd`, `jelen.gd`.
- **Ellenőrzés:** nagyított lapok, összefüggés-vizsgálat, webes export, képernyőképek.

## 2026-12-25 — Új testek: csontvázból rajzolt figurák

- **Mit:** a tíz szereplő (két Bluem, anyu, óvónő, három ovis, két vásárló, őr) testét újrarajzoltam egy figuragenerátorral, ami a közös sablon helyett csontvázból rajzol: csípő, térd, boka, váll, könyök, csukló.
  - A végtag kapszula, ezért az ízületnél mindig egyben marad. Ellenőrizve: mind a 166 képkockán egyetlen összefüggő folt a figura.
  - Járás: hajlik a térd, a kar a lábbal ellentétesen lendül, a csípő magasságát a földön lévő láb adja.
  - Mindenkinek saját aránya, lépéshossza és tartása van. A néni rövidebben lép és előrehajol, az őr széles vállú, bajuszos, sapkás, az óvónő köpenyruhás, kontyos.
  - Felnőtt Bluem és ovis Bluem Virág 2026-12-24-es referenciarajzait követi: vörös hosszú haj, bő lila kapucnis, kockás nadrág; szőke copfok piros gumival, piros ruha.
  - A magasság és a talppont a régi lapokéval egyezik, a .tres fájlok és a jelenetek nem változtak.
- **Miért:** Virág: „Próbáld meg te” (a test újrarajzolása, mert a régi közös sablon minden szereplőnél egyforma volt).
- **Nyom:** `game/tools/figurak.py`. Az `atszinez.py`, a `formak.py` és a `fejek.py` ezekre a figurákra már nem kell, a `figurak.py` felülírja a lapjukat.
- **Ellenőrzés:** összefüggés-vizsgálat minden képkockán; nagyított lapok négy fázisban; webes export, képernyőkép a FLIDA-ból, az oviból és a konyhából.

## 2026-12-25 — Formák: más sziluettek, konyha, pláza, polcáru

- **Mit:**
  - **Figurák:** ne csak a színük különbözzön. Az óvónő térdig érő világos köpenyruhát kapott sötét harisnyával, az ősz hajú néni térd alá érő teveszőr kabátot, az egyik ovis kislány ruhát. A kabát alját képkockánként A-vonalban húzza le a lábak fölé, a lelógó kéz elöl marad, a láb a szegély alól folytatódik.
  - **Konyha:** a sakktáblás csipke helyett redőzött vitrázsfüggöny van, felül a karnison összehúzva, alul csipkés szegéllyel. Alatta átlátszik az esti ablak.
  - **Pláza:** a kockás, torz arcú plakát helyett egy parfümös üveg van rajta.
  - **FLIDA:** a polcon a dobozok egy része kupakos flakon lett, hogy ne legyen minden egyforma tégla.
- **Miért:** Virág: „a rajzok formáin is dolgozz és a környezeten is”.
- **Nyom:** `game/tools/formak.py` (sorrend: `atszinez.py` → `formak.py` → `fejek.py`), `game/tools/kornyezet_javit.py` (a `*_alap.png` eredetikből), `game/tools/flida_javit.py` (5. lépés).
- **Ellenőrzés:** webes export, képernyőkép a FLIDA-ból és az oviból, közeli kamerával; nagyított lapok a sziluettekről több képkockán.

## 2026-12-25 — Gyorsabb autó, organikusabb mozgás

- **Mit:**
  - **Autó:** a képen kívülről indul, és körülbelül 5,5 másodperc alatt hajt át rajta (eddig 10 másodperc alatt jutott el a kép közepéig). Egyenletesen gurul, zökkenő nélkül (Virág: „ne zökkenjen”). A kerekek mögött felfröccsen a víz.
  - **Figurák:** mindenki kicsit más ütemben lélegzik és lép, így nem mozognak egyszerre. A hosszabb sétákon elindulnak és megállnak, nem egyenletes sebességgel csúsznak.
  - **Buborékok:** vesszőnél és pontnál rövid szünet van az írásban, mint a beszédben.
  - **Eső:** a ferdesége lassan hullámzik, mintha széllökések jönnének.
- **Miért:** Virág: „az autó haladjon gyorsabban, minden legyen kicsit organikusabb”.
- **Nyom:** `game/scripts/auto.gd`, `jelenet.gd`, `buborek.gd`, `hatas.gd`.
- **Ellenőrzés:** webes export, két képernyőkép az autós jelenetből, egy séta a FLIDA-ban; a böngésző 60 fps-sel fut, konzolhiba nem volt.

## 2026-12-25 — Az autó kívülről: esős borúban

- **Mit:** a naplementés autós kép esős borúra festve, a szélvédő szürkészöld színeivel. A fakó okker FranChia az egyetlen meleg folt a képen. Az úton nedves fény csillan, hulló eső és esőhang szól. A címkép is ezt a képet használja.
- **Miért:** az átcsúszásban esik az eső a szélvédőn, utána a naplemente ütközött vele. Virág: „Legyen esős”.
- **Nyom:** `game/tools/auto_esos.py` (az `auto_taj_naplemente.png` és az `auto_kocsi_naplemente.png` eredetikből), `game/scripts/auto.gd`.
- **Ellenőrzés:** webes export, képernyőkép a jelenet közepéről.

## 2026-12-25 — Új átcsúszás: a kantin ablakából szélvédő; gördülékenyebb séta

- **Mit:**
  - **Átcsúszás** (`game/scripts/ablak.gd`): az uborkasaláta-tavacska-szélvédő képsor helyett ez fut.
    - Az utolsó falat harsanására elhalkul a kantin zaja, és felerősödik az eső a nagy ablakfalon.
    - A kép lassan ráközelít egy ablaktáblára, és ködön át a FranChia esőáztatta szélvédője lesz belőle, a hátsó ülésről nézve. A szélvédő Virág rajzából van.
    - A két ablaktörlő egyre lassabb ritmusban háromszor végigsöpör. Ahol a lapát átment, ott tiszta az üveg, és a cseppek pixelenként jönnek vissza (`shaders/ablaktorlo.gdshader`). A ritmusra Bluem elbóbiskol: a kép elsötétül, és jön az autó kívülről.
    - A kiváltó ok változatlan: az uborkasaláta íze, ahogy Virág szövegében. A tavacska kimaradt.
  - **Tiszta szélvédő** (`game/tools/szelvedo_tiszta.py`): a cseppeket a saját színeikből ismeri fel, és a helyüket a fölöttük lévő sorok mintájával tölti ki. Az előttünk menő autóhoz nem nyúl.
  - **Séta:** a lépés képkockái a haladás sebességéhez igazodnak, a gyereké rövidebb lépéssel. Eddig egy lépésciklus 1,33 másodperc volt, ezért csúszott a láb, és lassúnak hatott. Bluem gyorsabban sétál (34-ről 42 képpont/s-ra). A lépéshang a tempóhoz igazodik.
  - **Kép:** a 2D-s kép egész pixelre illeszkedik (`snap_2d_transforms_to_pixel`), hogy a kamera mozgás közben ne rángasson.
  - **Hang:** egy elhalkítás már nem állítja le az utána induló háttérhangot.
- **Miért:** Virág ezt választotta az átmenetre („Ablakból szélvédő”), és ezt jelezte: „az animációk lassúak, döcögnek”.
- **Nyom:** `game/scripts/ablak.gd`, `game/shaders/ablaktorlo.gdshader`, `game/art/fejezet1/szelvedo_tiszta.png`, `game/scripts/jatek.gd`, `game/scripts/jelenet.gd`, `game/scripts/beall.gd`, `game/project.godot`. A régi `atcsuszas_01.tscn` megmaradt, de a játék nem használja.
- **Ellenőrzés:** webes export, Playwright: a címképtől a FLIDA-ig végigfut; a közelítés, a szélvédő és az ablaktörlő képkockáit megnéztem. A böngésző 60 fps-sel fut. A séta simaságát csak állóképeken láttam, mozgás közben nem.

## 2026-12-25 — Javítókör a rajzokon

- **Mit:**
  - **FLIDA:** a bal oldali üres, zajos fal nyugodt sík lett, lábazattal. A pult fölé rózsás plakát került, ugyanaz a rózsa, mint a vitrin tégelyén. A fekete pacás padló helyett világos kőpadló van fugákkal, az ajtónál nedves lábtörlővel és halvány lábnyomokkal. A jobb szélen a fekete csík helyett falpillér áll. A mennyezet szemcséi is eltűntek.
  - **Ovi:** a fal szemcséi el. Az ablakon túl a terepmintás foltok helyett ködös őszi fák látszanak törzzsel és lombbal, kevés részlettel (rövidlátás).
  - **Figurák:** hogy ne legyen mind egyforma, a fej kapott részleteket. Az óvónőnek konty, az őrnek tányérsapka ellenzővel és jelvénnyel, az ősz hajú néninek kalap, az egyik ovisnak copf hajgumival. Képkockánként a haj helyéhez igazodnak, így a fejjel együtt mozognak, és sosem válnak le.
- **Miért:** Virág: „próbáljunk meg egy kör javítást az összes rajzon”. Ha ez nem elég, Virág rajzol néhány sprite-ot és környezeti mintát, és azokhoz igazítom a rajzaimat.
- **Nyom:** `game/tools/flida_javit.py`, `game/tools/ovi_javit.py` (az `*_alap.png` eredetikből indulnak), `game/tools/fejek.py` (az `atszinez.py` után fut; az őr az `or_alap.png`-ből).
- **Ellenőrzés:** webes export, képernyőképek a FLIDA-ból, az oviból és a konyhából, közeli kamerával.

## 2026-12-24 — Újra: a teszterkeresés és a mondat kiferdülése lett a játék

- **Mit:**
  - **FLIDA:** közeli, Bluemmel együtt mozgó kamera (gyerekszemmagasság). Két vásárló jár a polcok közt, az őr az ajtónál áll és körbenéz. A krémes vitrinnél Bluem közelről látja a hat tégelyt, kézbe veheti őket (német címke, egy mondata), visszateheti, vagy egyet odaad anyának. Egyik sincs teszternek jelölve, kettő majdnem egyforma, csak egy pötty a különbség. Amelyiket odaadja, azt csavarja le anyu. Az őr érkezésekor a kamera vele megy.
  - **Ovi:** a „nyomd meg a szünetben” helyett mondat-összerakás. Bluem szavai cetliken vannak a kép tetején, a mondat Bluem alatt áll össze, a pont mondatja ki. Három mondat:
    - mi volt a hétvégén;
    - miért jött az őr: itt csak a hallott szavak vannak meg, ezért ferdül ki;
    - a pillanat: megvannak a saját szavai, de a többi gyerek beszéde egyre sűrűbben jön, és az ő szavaik kiszorítják Bluemét.
    - Ha ezekből nem kerül bele semmi, és van benne legalább két saját szó, az az 1. feloldás. Ha kifut az időből, azt mondja, ami összeállt. Közeli kamera a körre.
  - **Otthon:** ugyanez, anyu közbeszólásai keverednek bele. Közeli kamera.
  - Az időzítő (`idozites.gd`) már nincs használatban.
  - Irányítás: Esc / Start a szünet, Backspace / X / B a hátra, illetve a törlés.
- **Miért:** Virág: „ez így gagyi, próbáld újra, nincs játékélményem”. Megbeszéltük, hogy a fejezet két fájdalma legyen maga a játék: nem lehet tudni, melyik a teszter, és a gyerek szájából kiferdül a mondat. Virág: „Igen, ezt csináld”. Krindzs-szűrő: „Mehet, de így”: a cetlik csendesek, egyik szó sincs „helyesként” kiemelve, nincs számláló és pontszám.
- **Nyom:**
  - Kód: `game/scripts/mondat.gd`, `game/scripts/vitrin.gd`, `flida.gd`, `ovi.gd`, `otthon.gd`, `jelenet.gd` (kamera, képernyő-koordináták), `szovegek.gd` (szócetlik `w_*`, tégelyek `f_t*`, címkék `f_c_t*`).
  - Képek: `game/art/fejezet1/flida_vitrin.png`, `flida_tegelyek.png` (Pixelwright `spr_76f62c50`, `spr_9b07f73a`), a vásárlók: `vevo_a`, `vevo_b` (`tools/atszinez.py`).
  - Minden szó és mondat vázlat.
- **Ellenőrzés:** webes export, Playwright: a FLIDA a vitrinnel (kézbe vesz, visszatesz, odaad) és az őrrel, az ovi mindhárom mondattal, az otthon a kudarc-ággal. Konzolhiba nem volt. Kontrollerrel és angolul nem játszottam végig.

## 2026-12-24 — Az 1. fejezet játszható demója

- **Mit:** az első fejezet végigjátszható a böngészőben (artifact: „Sea Garden – 1. fejezet, demó”). A sorrend: címkép → kantin → átcsúszás → az autó kívülről → FLIDA → ovi → (otthon) → ma, a plázában → vége, aztán vissza a címképhez.
  - **Címkép és menü:** Indítás, Beállítások (nyelv HU/EN, hangerő, szövegtempó, teljes képernyő), Kilépés (csak asztali változatban). Esc / B: szünetmenü (Folytatás, Beállítások, Vissza a címképhez). Billentyűzet, egér és kontroller (bal kar / D-pad, A, B, Start) egyaránt működik. A súgó az eszközhöz igazodik.
  - **Beszédbuborék:** a saját pixelbetűk, 1 px-es körvonal, levágott sarkok, kis farok a beszélő felé, betűnként előjövő szöveg halk betűhanggal. A német mondatok halványabbak, mert a gyerek nem érti őket. A vázlat-jel egy apró, tompa sárga pont a buborék sarkában.
  - **FLIDA:** gyerek Bluemet a játékos vezeti. Megnézheti az ablakot, a kosarat és a polcokat (a polcokon olvasható német termékcímkék). Ha odamegy anyuhoz, anyu lecsavar egy bontottnak látszó tégelyt, és jön az őr.
  - **Ovi és otthon, a „kimondod vagy lenyeled” pillanat:** mások beszélnek, közben szünetek nyílnak, és egyre rövidebbek. Ha Bluem egy szünetben szólal meg (Space / A / kattintás), kimondja. Ha valaki éppen beszél, belekezd („Nem, mi…”), de elnyomják. Nincs számláló és nincs villogó jel. Az ovi sikere az 1. feloldás. Ha nem sikerül, jön az otthoni jelenet: ott a siker a 2., a kudarc a 3. feloldás.
  - **Ma, a plázában (kitalált BOMIDO):** felnőtt Bluemet a játékos vezeti. A bejáratnál a feloldás szerint cselekszik, kiírás nélkül: 1. bemegy, és kipróbálja a tesztert; 2. bemegy, gyorsan levesz valamit, és már jön is ki; 3. megáll, visszanéz, és továbbmegy.
  - **Új képek (Pixelwright):** ovis terem (jeles fogas, gyerekrajzok, falióra, radiátorok, játékpolc, szőnyeg, ködös udvar az ablakon túl), esti konyha (kredenc, gáztűzhely pöttyös lábassal, rádió, 1988-as naptár, viaszosvászon asztal uborkasalátával, vitrázsfüggöny), plázabeli szépségbolt Virág fotói alapján (fekete homlokzat nagy fehér betűkkel, nyitott bejárat, fényes fehér belső, teszterpultok tükrökkel, akciós tábla). Az autós képből külön réteg lett a táj és a kocsi, így a kocsi átgurul a képen.
  - **Új figurák:** felnőtt Bluem (hosszú, vörösesbarna haj, lila dzseki, farmer), az óvónő (világos köpeny) és három ovis gyerek. A meglévő figuralapok átszínezésével készültek (`game/tools/atszinez.py`), ezért ugyanúgy járnak, állnak és lélegeznek.
  - **Mozgás és hang:** eső az ablakokon, hulló levelek az ovi ablaka mögött, gőz a lábas fölött. Halk, szintetizált hangok: betűhang, lépés, uborkaharsanás, eső, óraketyegés, bolti zsongás, motor, csepegő csap, pláza, kattanás (`game/tools/hangok.py`).
- **Miért:** Virág: „most ne állj meg, csinálj egy élvezetes, játszható demót az első chapterből”, „legyen indítógomb stb.”, „lehessen kontrollerrel is navigálni”, „legyenek opciók”, „a vázlatos mondatok is látványukban egy modern pixelart-indiegame hangulatát kell, hogy idézzék”, „legyen minden eléggé részletgazdag ahhoz, hogy egy mai ember figyelmét is lekösse”. A plázabolt Virág referenciafotói nyomán készült; valódi márkanév és embléma nincs rajta. A szerkezet a fejezetlap jóváhagyott táblázatát követi (két pillanat, három feloldás). Krindzs-szűrő: „Mehet, de így”: nincs pontszám, nincs gyűjtögetés, nincs felugró tipp, a következmény csak cselekvésben látszik.
- **Nyom:** `game/scenes/jatek.tscn` (új fő jelenet), `game/scripts/` (`jatek`, `menu`, `beall`, `szovegek`, `buborek`, `iras`, `jelenet`, `idozites`, `hatas`, `auto`, `flida`, `ovi`, `otthon`, `jelen`), `game/art/fejezet1/`, `game/hang/`. Pixelwright: `spr_6575a2a5` (ovi), `spr_73ec87f8` (konyha), `spr_27a4ff97` (pláza), `spr_7c836d3f` (autó). Minden párbeszédsor vázlat a `game/scripts/szovegek.gd`-ben, magyarul és angolul; Bluem mondatait Virág írja át.
- **Ellenőrzés:** webes export, böngészőben automatikusan végigjátszva (Playwright, Chromium): a teljes út a címképtől a végéig és vissza, az otthoni jelenet a sikeres ággal, a mai jelenet mind a három feloldással. Konzolhiba nem volt. Az otthoni kudarc-ágat és a kontrollert csak kódban ellenőriztem, élőben nem.

## 2026-12-24 — Az autó kívülről: sárga FranChia a naplementében

- **Mit:** új kép, `game/art/fejezet1/auto_kivulrol.png`, 240×135-ös, a játék 2×-re nagyítja. Oldalnézet alacsony kamerából: a sárga FranChia a vizes úton halad a ködös naplemente felé. Csomós, alulról világított felhők, nyárfasor, a távolban a határ, a nap fénye az aszfalton tükröződik. Az ablakokban a család kicsi sziluettje ül: elöl anyu és apu, hátul papa kalapban, középen az elbóbiskoló Bluem piros masnival, a túloldalon nagyi göndör feje. Előtte egy második belső próba is készült (`spr_3a034780`): a táj ott jól sikerült, a közeli figurák nem.
- **Miért:** Virág szerint a közeli figurák merevek, „nem organikusak a formáid”. Ezért úgy döntöttünk, hogy a jelenetek kis figurásak lesznek, közelit csak a fordulópontokon használunk, és azokhoz Virág vázlata vagy fotó kell. Virág: „sárga franchiánk volt”. A tónus tompa mustár, hogy beleférjen a naplemente ellenfényébe. Az első forma taxira hasonlított („legyen franchiásabb a forma”), ezért átrajzoltam a hetvenes-nyolcvanas évek családi szedánjainak vonalaira: hosszú, lapos csomagtartó, széles hátsó oszlop, hosszú, alacsony motorháztető szögletes orral, krómcsík és krómozott lökhárítók, kisebb kerekek. Embléma nincs rajta. Virág ezután fotókat küldött a családi autó típusáról („ez a fura forma”), és a forma ezekhez igazodott: magas, keskeny szedán, rövid, magas, hátul lejtő csomagtartó, hosszan lejtő hátsó ablak vékony oszloppal, kerek tető, lejtő motorháztető lekerekített orral, hátrafelé emelkedő oldalél, vékony krómozott lökhárítók, krómos dísztárcsák. A márkát, az emblémát és a rendszámot nem rajzoltuk meg. A sárga túl taxis lett, ezért Virág döntése alapján fakó, barnás okkerre változott. Utána az orr egyenesen levágott, szögletes lett, a csomagtartó végén pedig ott a kis ferde letörés („az a csúnya kis lejtés”).
- **Nyom:** Pixelwright `spr_7c836d3f`; nézőkép: `docs/probak/auto_kivulrol_4x.png`.
- **Ellenőrzés:** a Pixelwright előnézetén. A játékba még nincs bekötve, Virág ítélete még hiányzik.

## 2026-12-24 — Próba: autóbelső új képi nyelven

- **Mit:** az autóbelső próbaváltozata egy külön Pixelwright-képen (`spr_e62eeb78`). A régi kép érintetlen. Egy színcsaládból készült: szürkületi lilás-kék (`ap` ramp), egy tompa meleg a bőrhöz és az ülésekhez (`am`), és egy korall kiemelés, az előttünk menő kocsi féklámpája (`ak`). A felületek tiszta, éles szélű foltok, a dither csak az égbolt sávhatárain van. Az alakok ellenfényes sziluettek egy formában, fényes peremmel; nagyi és papa sziluettje az oldalablak előtt rajzolódik ki.
- **Miért:** Virág szerint „nagyon furák még mindig a Pixelwright-képek”. Az ok a felfújt, párnaszerű árnyalás és a mindenütt használt dither volt. Virág referenciái: egyszínű, egy kiemeléses képek, rajzolt formák, tiszta foltok, kicsi sziluettek. A képeket nem másoltuk, csak a módszert vettük át.
- **Nyom:** `docs/probak/auto_belso_proba_2x.png` (2×-es nézőkép, nem a játék asset-je).
- **Ellenőrzés:** a Pixelwright előnézetén. Virág ítélete még hiányzik.

## 2026-12-24 — Autóbelső: kidolgozott család, hiteles ülések, határ a ködben

- **Mit:** a `game/art/fejezet1/auto_belso.png` újrarajzolva. Az első ülések magas, ívelt támlát kaptak kerek vállal, peremmel, bordás betéttel és rudas fejtámlával; apu és anyu testét eltakarják, csak a fej, a tarkó és a nyakból lejtő váll látszik. A fej, a fül és a nyak egy formában van, fénnyel és árnyékkal. Nagyi hátulról, az ablak felé fordulva látszik, szabálytalan dauerrel, lejtős vállal, karral és visszafogott mintájú otthonkával. Papa profilból látszik horgas orral, puhakalapban és kötött pulóverben. A távolban a ködben egy határátkelő lapos teteje, fülkék és egy zöld útirányjelző tábla látszik, felirat nélkül.
- **Miért:** Virág: „sokkal kidolgozottabbak legyenek a szereplők”, „ne az ülések mögött legyenek a torzóik”, „az autóüléseknek legyen hiteles formájuk”, „a fülek egyben legyenek a fejekkel”, „ne legyen a válluk egy vállfa”, „nagyi haja nem egy marshmallow-virág”, „legyen minden sokkal életszerűbb”. A határ és a tábla Virág referenciaképeiből jön. Új állandó szabály a PROJEKT.md-ben: „Testek a nagy képeken”.
- **Nyom:** Pixelwright `spr_9a25787d` v183; `docs/PROJEKT.md`.
- **Ellenőrzés:** a Pixelwright előnézete 2×-es nagyításban, a PNG 480×270-es. A játékban még nem futott, mert a fejezet kódja hiányzik.

## 2026-12-24: átcsúszás ködön át

- **Mit:** Az uborkáról a tavacskára és a tavacskáról a szélvédőre vezető átmenet új módot kapott (`atcsuszas.gdshader`, mode 3). A régi kép ködbe süllyed: a sötétjei oldódnak fel előbb, a legvilágosabb fény marad meg utoljára. Egy pillanatig szinte csak homály látszik, a köd színe közben lassan a következő kép felé fordul. Aztán az új kép a mélyéből bukkan elő: előbb a sötét foltok, utoljára a fény. Rendezett ditherrel készül, négy lépcsőben, elmosás nélkül. Az átmenet 5,5 mp. Az elbóbiskolás a régi marad.
- **Miért:** Virág: a teljes képernyős, formák mentén átrajzolódó átmenet „így nem túl misztikus”. A javaslatomra azt választotta: „Ködön át”. A krindzs-szűrő ítélete: „Mehet”, az átmenet csendes, és a hangulat-mércét követi.
- **Nyom:** Virág üzenetei ebben a chatben.
- **Ellenőrzés:** A webes exportban, böngészőben (Playwright, 100 kocka) az uborka ködbe süllyed, és előbukkan belőle a tavacska.

## 2026-12-24: Bluem ülve Pixelwrightban

- **Mit:** Az ülő Bluem három képe (`game/art/kantin/bluem_ul_0..2.png`: tálnál, félúton, szájnál) Pixelwrightban újrarajzolva, a `bluem_ul` sprite három kockája. Marad a vörös hosszú haj, a lila kabát és a sötétkék felső, de tompább színekkel, a teremhez hangolva. Ellenfény esik rá az ablak felől: halk, hideg fény csillan a haja peremén és a vállán, az arca enyhén árnyékos. A villás kar minden kockán egy darabban nő ki a vállból. A teste az asztallap vonalánál (a figura 27. sora) véget ér, mert a figura az asztal fölé kerül a jelenetben. A `tools/bluem_rajz.py` már csak az álló képet rajzolja.
- **Miért:** Virág választása: „Bluem újrarajzolása”. Az első változatra: „ne tűnjön úgy, mintha szakállas lenne”, „kicsit mintha szakálla lenne”, „miért van a torzója az asztalon rajta?”. Ezért az arc alja világos lett, árnyék csak oldalt van, a nyak vékony, és a haj nem zárul az álla alá.
- **Nyom:** Virág üzenetei ebben a chatben, a referenciája: `art/referencia/2026-12-24-bluem-felnott.png`.
- **Ellenőrzés:** Pixelwright-előnézet 8–10× nagyításon, mindhárom kockán. Webes exportban, böngészőben is ellenőrizve: a három mozdulat váltakozik az asztalnál.

## 2026-12-24: hangulat-mérce, kantin Pixelwrightban

- **Mit:** A `docs/PROJEKT.md` új pontja a hangulat-mérce: lépcsőzött légperspektíva, szűk értéktartomány, egy kiemelés, kicsi figura és sok csendes tér, részlet csak elöl, halk tükröződés. A kantin hátterét és Bluem asztalát Pixelwrightban újrarajzoltam: `kantin_hatter` (kint, terem, padló, emberek) és `kantin_asztal` (asztal, tárgyak). Kint köd van, lépcsőzött irodaház- és fasor-sziluettekkel, az üveg előtt négy ködös őszi fa áll. A terem félhomályos, halk fénycsövekkel, a fényes padló halkan tükrözi az üvegfalat. Kevés ember van, kicsi, ellenfényes sziluettek. Bluem asztalán a saláta zöldje az egyetlen kiemelés, a tálca tompább lett. Az ablak mögött hulló levelek ködös színt kaptak (`levelek.gd`). Törölve: `tools/kantin_festo.py`, `tools/kantin_alakok.py`. Bluem még a régi rajz (`tools/bluem_rajz.py`).
- **Miért:** Virág: a szélvédős kép hangulata „rásülhetne az egész játékra”, „ne a színekre gondolj, de a hangulatra”. Egy másik játék koncepcióképét hozta referenciának („ilyesire gondolok”). Abból csak a módszert vettük át. A mérce beírására és a kantinra: „igen, írd be és kezdd a kantinnal”. A krindzs-szűrő ítélete: „Mehet, de így”, a hangulatot és a módszert vesszük át, a képet nem.
- **Nyom:** Virág üzenetei ebben a chatben. A referenciakép nem került a repóba.
- **Ellenőrzés:** Pixelwright-előnézetek. A webes exportban, böngészőben (Playwright) a kantin, a vízfény az asztalon és a vágás az uborkára működik.

## 2026-12-24: tavacska és szélvédő Pixelwrightban

- **Mit:** A tavacska és a szélvédő képe a Pixelwright stúdióban készült el újra, rétegenként: a „Sea Garden” projekt `tavacska` és `szelvedo` sprite-ja. A tavacska rétegei: meder, kavicsok, halak, fényháló, nap, nád. A szélvédő rétegei: égbolt, kint, autó, eső, belső. Mindkét kép a `game/art/atcsuszas_pa/` mappába került, a rajzolási sorrend- és folttérképeikkel együtt. Az `atcsuszas.gd` már ezeket tölti be. Törölve: `tools/kep_tavacska.py`, `tools/pa_kozos.py`, `tools/pixelart_tisztito.py`, `tools/pixelart_forma.py`.
- **Miért:** Virág: „pixelwright legyen ofkorsz”, „a mostaniakat is építsd át azzal”. A tavacskához: a levelek és a halak legyenek „változatosabb formájúak és diszkrétebbek és misztikusabbak”, a kavicsok „vegyenek fel egy vízbeli színt”, „kevesebb kontúr, több lágyság”. A szélvédőhöz: a felhők legyenek „cool retro pixelart vibeúak”, ne „virág alakú vattacukorra” emlékeztessenek, illeszkedjenek „seamlessly”, „mindennek legyen gloomy hatása”, „ne maradjanak el az esőcseppek”, „sokkal inkább vesszen homályba minden”. Az utolsó változatra azt mondta: „az utolsó már szuper”.
- **Nyom:** A felhők zajból épülő, lapos rétegfelhők, ditheres átmenettel. A köd áttérképezéssel készült (`kodlomb` és `felho` rámpa), nem rácsmintával. A féklámpák a ködön át is élesek maradnak.
- **Ellenőrzés:** Pixelwright-előnézetek 2–4× nagyításon. A webes exportban, böngészőben (Playwright, 90 kocka) a tavacskából a szélvédőbe vezető átcsúszás a formák mentén rajzolódik át.

## 2026-12-24: uborka-közeli, új kapor és lilahagyma

- **Mit:**
  - **Kapor:** hat kaporág került a képre. Mindegyiknek vékony, sötét szára van, kétoldalt villásan elágazó, tűszerű levélkékkel, világos hegyekkel és alattuk kis vetett árnyékkal. Eddig szétszórt firkák voltak.
  - **Lilahagyma:** öt hagymakarika-darab került a képre. Vastag, áttetsző ívek, kívül bíbor héjszéllel, belül halványlila hússal és fényes csíkkal, a végükön elvékonyodnak. Eddig lila kukacnak látszottak.
  - Az artifact frissítve.
- **Miért:** Virág a kérdésemre ezt választotta: „Kapor és hagyma”. Én jeleztem előtte, hogy firkának és lila kukacnak látszanak. A krindzs-szűrő ítélete: „Mehet.”
- **Nyom:** Virág válasza ebben a chatben.
- **Ellenőrzés:** böngészőben, képkockán ellenőrizve, közelítve is.

## 2026-12-24: uborka-közeli, rétegzett halom és változatosabb szeletek

- **Mit:**
  - A tálban két réteg van. Az alsó réteg sűrű, esetleges: kisebb és közepes szeletek láncokban tapadnak egymásra, néhány ferdén áll, köztük retek. A sorrendjük véletlen, és ez a réteg egy fokkal sötétebb, mert mélyebben fekszik.
  - Felül négy nagy, hangsúlyos szelet ül középtájt. Mindegyik szélére rácsúszik egy kisebb, és öt retek is a felső rétegben van, így jól látszik.
  - A szeletek változatosabbak: két héjszín és három hússzín van. A nagy szeleteken áttetsző, csepp alakú magcikkek látszanak magsorral, a kicsiken csak néhány mag. A retek is szabálytalan formájú.
  - Az artifact frissítve.
- **Miért:** Virág a kérdésemre, hogy mit igazítsak az uborkán, ezt választotta: „Elrendezés és szeletek”. Az eredeti rajzán is van pár nagy szelet középen, és körülöttük sűrűsödik a többi. A krindzs-szűrő ítélete: „Mehet.”
- **Nyom:** Virág válasza ebben a chatben, az eredeti rajz: `art/referencia/2026-12-23-uborka.png`.
- **Ellenőrzés:** böngészőben, közelített képkockán ellenőrizve.

## 2026-12-24: szabálytalan, egymásra csúszó uborkaszeletek; diszkrétebb kontúr mindenhol

- **Mit:**
  - Az uborka-közeli szeletei most szabálytalanok: kicsit csálé szélűek, és néhány ferdén áll. Láncokban, esetlegesen fekszenek, egymásra tapadva és csúszva, véletlen sorrendben, így van, ami a másik alá bújik.
  - A kontúr mindenhol diszkrétebb lett. Az uborkán és a reteken csak az árnyékos oldalon van körvonal, a forma egy fokkal sötétebb színében. A tál és a tálca éle is lágyabb.
  - A kantinban a tárgyak körvonala félúton van a saját színük felé, és csak az árnyékos oldalon jelenik meg. A figurák körvonala a saját színük ×0,74 (eddig ×0,5), a fatörzsek és a lombok alsó éle is halványabb, Bluem körvonala világosabb lila.
  - Az artifact frissítve.
- **Miért:** Virág ebben a chatben ezt kérte: „gondolj az eredeti képen látott szabálytalan szeletekre, és egy általános esetleges elhelyezkedés-egymásra tapadás látsszon”, és „általában legyen diszkrétebb mindenhol a kontúrozás”. A krindzs-szűrő ítélete: „Mehet.”
- **Nyom:** Virág üzenetei ebben a chatben. Az uborka eredetije az `art/referencia/2026-12-23-uborka.png`.
- **Ellenőrzés:** böngészőben, képkockákon ellenőrizve: a kantin közelről és az uborka-közeli.

## 2026-12-24: az uborka-közeli pixelartként újraépítve

- **Mit:** az uborkasaláta-közeli új képet kapott, `game/art/atcsuszas_pa/uborka.png` néven. A `game/tools/kep_uborka.py` rajzolja tárgyanként, úgy, ahogy a fákat: terrazzo asztal, narancs tálca a két kis csillanással, bézs tál, mélyzöld öntet. Benne kilenc nagy, vaskos uborkaszelet van vastag héjjal, lédús peremmel, kerek magokkal és fényes ecetcsillanásokkal, mellettük retek, lilahagyma, kapor és bors. A körvonal puha: az árnyékos oldalon a forma saját, egy fokkal sötétebb színe, a fényes oldalon egy világosabb. A fény balról felülről jön, a tárgyaknak vetett árnyékuk van, a sarkok sötétebbek. Az átcsúszás most ebből a képből indul. Virág rajza az `art/referencia/`-ban és a `game/art/atcsuszas/`-ban változatlan. Az artifact frissítve.
- **Miért:** Virág ebben a chatben: „tartsd meg a témát, de építs úgy pixelartot, ahogy a kis fáknál, de egyből abban és annál jobb minőségben”. Az első változatra: „túl gagyi, legyen guszta, cuki, de sötét cute pixelart”. A másodikra: „még túl éles a sötét kontúr, finomítsd, lehet juicybb, vaskosabb hatású az egész”. A krindzs-szűrő ítélete: „Mehet”, a két csillanás Virág rajzából jön, nem díszítés.
- **Nyom:** Virág üzenetei ebben a chatben, a rajza: `art/referencia/2026-12-23-uborka.png`.
- **Ellenőrzés:** böngészőben képkockákkal ellenőrizve: kantin, vágás az uborkára, majd a tavacska belerajzolódása.

## 2026-12-24: valószerű fák, dúsabb és komorabb kantin; a teljes képernyős képek szűrése elvetve

- **Mit:** a fák törzzsel, elágazó ágakkal és sok kisebb levélcsomóval készülnek, köztük átlátszik az ég. Minden fa egy darab, ezt a script ellenőrzi. Kint egy távoli fasor és két halvány irodaház áll. Bent cserepes növények vannak az ablak előtt, kávégép és tálcatorony a pultnál, három ember áll sorban, és két asztallal több van. A figurák ellenfényben ülnek: árnyékos arc, pír nincs, meleg fénykontúr a fej és a vállak tetején, mélyebb színek. Bluem palettája is ilyen lett (`tools/bluem_rajz.py`). Kipróbáltam két automatikus eszközt a teljes képernyős képekre (palettaszűkítés, majd foltokra bontás), de egyik sem került be, és mindkettőt töröltem. Az artifact frissítve.
- **Miért:** Virág ebben a chatben: „fák lehetnek realisztikusabbak, környezet lehet sűrűbb, dúsabb, másik karakterek és Bluem is lehet komorabb, indie gamebb”. A teljes képernyős képekről: „ne a színeket fogd vissza, hanem a formák feleljenek meg jobban a pixelart szabályainak”. Az automatikus foltosítás posztereffektet adott, nem pixelartot: csíkos árnyékokat és elveszett vonalakat. Ezért elvetettem. A krindzs-szűrő ítélete a komorabb hangra: „Mehet”, öncélú sötétkedés nélkül.
- **Nyom:** Virág üzenetei ebben a chatben. A rajzai az `art/referencia/`-ban és a `game/art/atcsuszas/`-ban változatlanok.
- **Ellenőrzés:** böngészőben képkockákkal ellenőrizve. A szűrők eredményét egymás mellé tett képeken néztem meg.

## 2026-12-24: a kantin részletei, a pohár víz

- **Mit:** Bluem tálcája mellé, a fénycsíkba egy pohár víz került. A vízfény ebből indul, a pohár körül sűrűbb. A padló halványan tükrözi az ablakokat. A fák lombja dithereses árnyalást kapott, mint Virág rajzain, és lehullott levelek kerültek a fűre. Kint négy levél lassan hullik (`scripts/levelek.gd`), csak az üvegtáblák közepén. A többi asztalon tányérok és poharak vannak. A sarkok lépcsőzetes ditherrel sötétebbek. A terem színe falatonként egy árnyalatnyit a tenger felé fordul (CanvasModulate a `kantin.gd`-ben). Az artifact frissítve.
- **Miért:** Virág ebben a chatben: „ez jó irány, de még tekerhetsz tovább rajta”. A krindzs-szűrő ítélete: „Mehet”. Csendes fény- és palettaváltás, nincs csillogás. A vízfénynek a pohár ad okot.
- **Nyom:** Virág szélvédő-rajzának dither-technikája.
- **Ellenőrzés:** böngészőben képkockákkal ellenőrizve. A levelek nem kerülnek a keret elé, a vízfény a pohár körül indul.

## 2026-12-24: a kantin fénye és a vízfény

- **Mit:** a kantin hangulata átdolgozva. Ellenfény van: a belső tér sötét és hűvös, az ablak világít. Az ég és a padló rendezett dither-átmenet, mint Virág szélvédőjén. Az ablakokból meleg fénycsíkok esnek a padlóra a keretek árnyékával, és rávetülnek az asztalokra és az emberekre is. A fény világosít, nem fakít ki. Egy fénycsík éppen Bluem asztalára esik. Ebben a csíkban egy új shader (`shaders/vizfeny.gdshader`) vízfényként hullámzik, falatonként sűrűsödik, és melegből a tenger zöldjébe fordul. Így előre jelzi a tavacskát. Az artifact frissítve.
- **Miért:** Virág ebben a chatben: „ennél legyen sokkal jobb és misztikusabb a grafika”. A krindzs-szűrő ítélete: „Mehet, de így”. A misztikum fényből és színből jön (`CLAUDE.md`: mágikus jelenség alapból csendes átmenet). Nincs csillogás, glow, köd vagy villanás, a vízfény vonalai éles pixelek.
- **Nyom:** Virág szélvédő- és tavacska-rajza (dither-átmenetek, a víz alatti fényháló).
- **Ellenőrzés:** böngészőben képkockákkal ellenőrizve. A vízfény az első falatnál alig látszik, a negyediknél jól kivehető. A fénybe kerülő figurák színe megmarad.

## 2026-12-24: a fák nem esnek szét

- **Mit:** a kantin ablaka mögött minden fa egy darab: a korona egyetlen összefüggő forma, és ráül a törzsre. Ablakonként egy fa áll, így egyik se lóg át a másikon vagy a keret mögé. A `tools/kantin_festo.py` ellenőrzi, és megáll, ha egy korona szétesik, vagy nem ér a törzshöz. Az artifact frissítve.
- **Miért:** Virág ebben a chatben: „ne essenek szét a fák”, egy kivágott képpel, amin a koronák a törzs fölött lebegtek és egymásba vágtak.
- **Nyom:** Virág képe ebben a chatben.
- **Ellenőrzés:** a script lefut, az összefüggőség-ellenőrzés minden fán átmegy. A kivágott ablaksort nagyítva megnéztem.

## 2026-12-24: a kantinjelenet, Bluem átrajzolva, Bluem-minőség mindenre

- **Mit:** elkészült az 1. fejezet nyitánya (`game/scenes/nyitany_01.tscn`): a kantin (`kantin_01.tscn`, `scripts/kantin.gd`), aztán vágás az uborka-közelire, aztán az átcsúszás. Bluem egyedül eszik, a falatok egyre gyorsabban jönnek, szöveg nincs. A felnőtt Bluem átrajzolva normális arányokkal (`bluem_felnott_2.png`, `tools/bluem_rajz.py`). Az ülő változat három képkocka, mindegyik egy egész figura, a kar a vállból nő ki. A kantin minden tárgya és vendége pixelenként rajzolt, körvonallal és árnyalatokkal (`tools/kantin_festo.py`, `tools/kantin_alakok.py`). A tálca és a tál az asztallap perspektívájában ül. A `CLAUDE.md` új szabálya: Rajzminőség. Az artifact frissítve, új címe „Sea Garden – nyitány”.
- **Miért:** Virág ebben a chatben: „Kezdd a kantinjelenettel”, utána menet közben: „a végtagok sosem válhatnak külön a testtől”, „meg Bluem válla. Nyugodtan rajzold át a figurát, a ruháját is stb.”, „normálisan nézzen ki”, „legyen normálisabb a környezet”, „a többi figura is legyen Bluem-minőségű”, „az asztalon a tál perspektivikusan helyesen helyezkedjen el”, „a fák is legyenek Bluem-minőségűek és minden objektum is”. A krindzs-szűrő ítélete: „Mehet, de így”. A stressz nem verejtékcseppekből vagy óraketyegésből látszik, hanem a tempóból.
- **Nyom:** Virág felnőtt Bluemje (`art/referencia/2026-12-24-bluem-felnott.png`) a színekkel, a hajjal és a ruhával. Az uborka-közeli tálcája és asztala (narancs tálca, pöttyös szürke lap) a kantin asztalán.
- **Ellenőrzés:** a festő-scriptek megállnak, ha egy figura vagy kar külön darabokra esik (összefüggőség-ellenőrzés). Böngészőben negyed másodpercenként vett képkockákkal ellenőrizve: a falatok, a vágás és az átcsúszás rendben fut.

## 2026-12-24: az ovis Bluem, a méretezési lap igazítva

- **Mit:** Virág ovis Bluem-rajza bekerült ide: `art/referencia/2026-12-24-bluem-ovis.png`, és a játékba: `game/art/szereplok/bluem_ovis.png`. 24×40-es vászon, az alak 37 px magas, 10 szín, átlátszó háttér. Szőke copfok piros gumival, piros ruha, összekulcsolt kéz, sötétkék szandál. A talp a 38. sorban van, alatta egy üres sor (a felnőttnél a talp az utolsó sorban). Ezt a játékban az elhelyezésnél egy pixellel kiegyenlítem, a rajzhoz nem nyúlok. Ezzel megvan mind az öt stílusreferencia. A méretezési lap és a `docs/PROJEKT.md` figuramagasságai a két rajzhoz igazítva (felnőtt 62 px, ovis 37 px).
- **Miért:** Virág ebben a chatben elküldte („minibluem.png”). Az előző bejegyzésnél jeleztem, hogy a lapot a rajzokhoz igazítom.
- **Nyom:** a feltöltött fájl, változatlanul.
- **Ellenőrzés:** a vászonméret megfelel a lapnak. Egymás mellé téve a felnőtt-gyerek arány hihető. Az artifact frissítve, a megtekintőben betölt.

## 2026-12-24: a felnőtt Bluem

- **Mit:** Virág felnőtt Bluem-rajza bekerült ide: `art/referencia/2026-12-24-bluem-felnott.png`, és a játékba: `game/art/szereplok/bluem_felnott.png`. 32×64-es vászon, az alak 62 px magas (a 2. sortól a 63.-ig), a talp a vászon alján, 12 szín, átlátszó háttér. Lila oversized pulóver, vörös haj, kockás ditherrel árnyalt nadrág, fekete cipő. Ez a stílusreferencia a többi figurához.
- **Miért:** Virág ebben a chatben elküldte („bluemnagy.png”). Az öt stílusreferencia egyike.
- **Nyom:** a feltöltött fájl, változatlanul.
- **Ellenőrzés:** a mérete megfelel a méretezési lapnak (32×64). A lila alak jól elválik a türkiz háttértől (próbaképen a tavacskán és a szélvédőn). A jelenetbe még nincs betéve.

## 2026-12-24: új szélvédő

- **Mit:** Virág új szélvédő-rajza bekerült ide: `art/referencia/2026-12-24-szelvedo-2.png`. Az első változat megmaradt. A játékban (`game/art/atcsuszas/szelvedo.png`) az új van, a segédképei újragenerálva. Az artifact frissítve, az 1. fejezet lapja az új rajzra hivatkozik. Ezzel az átcsúszás mindhárom képe Virág végleges stílusreferenciája.
- **Miért:** Virág ebben a chatben elküldte az új szélvédőt („még az utolsó két képet az ubisali szintjére hozom”).
- **Nyom:** a chatbe feltöltött fájl („sze_lve_do_.png”), 480×270, változatlanul.
- **Ellenőrzés:** böngészőben képkockákkal ellenőrizve, a tavacska → szélvédő átrajzolódás és az elbóbiskolás is működik.

## 2026-12-24: Virág csak stílusreferenciát rajzol

- **Mit:** a `docs/PROJEKT.md` Rajzok pontja: Virág öt rajzot ad stílusreferenciának (felnőtt és ovis Bluem, uborka, tavacska, szélvédő). Minden más grafikát Claude készít ebben a stílusban.
- **Miért:** Virág ebben a chatben: „csak az első két Bluemet és ezt a három képet fogom adni stílusreferenciának, és max később belenyúlok. Nem akarok megposhadni az artkészítésben.”
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a „Claude feladata a látványban” pont változatlan, ez most a teljes grafikára vonatkozik.

## 2026-12-24: méretezési lap artifactként

- **Mit:** új artifact, „Sea Garden – méretek”: https://claude.ai/artifact/8LJvQoYE2EjHmUZv1frxF2. Benne az alapfelbontás, egy méretarányos ábra (felnőtt és ovis Bluem, cégér), a képek, a figurák és az apró dolgok vászonmérete, és a rajzolás és az export szabályai. A `docs/PROJEKT.md` Alapfelbontás pontja hivatkozik rá.
- **Miért:** Virág ebben a chatben: „csinálsz nekem egy artifactet csak méretezési kritériumokkal?”
- **Nyom:** az artifact forrása egyetlen HTML-fájl, a tartalma a `docs/PROJEKT.md` döntéseiből jön.
- **Ellenőrzés:** az artifact megtekintőjében megnézve, hibaüzenet nélkül tölt be.

## 2026-12-24: új tavacska

- **Mit:** Virág új tavacska-rajza bekerült ide: `art/referencia/2026-12-24-tavacska-2.png`. Az első változat megmaradt. A játékban (`game/art/atcsuszas/tavacska.png`) az új van, a segédképei újragenerálva. Az artifact frissítve, az 1. fejezet lapja az új rajzra hivatkozik.
- **Miért:** Virág ebben a chatben: „még az utolsó két képet az ubisali szintjére hozom”, és elküldte az új tavacskát.
- **Nyom:** a chatbe feltöltött fájl („IMG_1211.png”), 480×270, változatlanul.
- **Ellenőrzés:** böngészőben képkockákkal ellenőrizve, az átrajzolódás az új rajzzal is működik.

## 2026-12-23: az átmenetek a formák mentén rajzolódnak át

- **Mit:** az átcsúszásban a következő rajz a formái mentén rajzolódik ki. Előbb a körvonalak, aztán a foltok laposan, végül a részletek. Az elbóbiskolásnál a szélvédő előbb foltokká egyszerűsödik, aztán foltonként sötétül el. Új eszköz: `game/tools/rajzolasi_sorrend.py`, ez minden rajzhoz előre kiszámolja a sorrendet és a folt-képet. A shader (`shaders/atcsuszas.gdshader`) és a jelenet scriptje ezt használja. Az átmenetek hosszabbak lettek (4 s). Az artifact frissítve.
- **Miért:** Virág ebben a chatben: „Az átmenetek olyanok legyenek, hogy a rajzok egymásba rajzolódnak át a formák mentén”. A krindzs-szűrő ítélete: „Mehet”.
- **Nyom:** a segédképek: `game/art/atcsuszas/*_sorrend.png` és `*_folt.png`. A rajzok változatlanok.
- **Ellenőrzés:** böngészőben fél másodpercenként vett képkockákkal ellenőrizve. A körvonalak az előző képre rajzolódnak, a foltok utána töltődnek ki.

## 2026-12-23: a Godot-projekt indul, az első átcsúszás

- **Mit:** elindult a `game/` Godot 4.8-projekt (480×270, egész számú nagyítás, Compatibility renderer, nincs Godot-logós betöltőkép). Az első jelenet (`scenes/atcsuszas_01.tscn`) az 1. fejezet átcsúszása: uborkasaláta, tavacska, szélvédő, elbóbiskolás, ismétlődve. Az átmenetek egy shaderben vannak (`shaders/atcsuszas.gdshader`), rendezett ditherrel: a tálból körkörösen, hullámzó vízzel, aztán fentről csorogva, mint az eső, végül egyenletes elsötétedés. Böngészős export: `tools/export_web.sh`. Előnézet artifactként: https://claude.ai/artifact/3QDuxAraezcAvh6zptaEVb
- **Miért:** Virág ebben a chatben: „Indítsd el”. A krindzs-szűrő ítélete: „Mehet” (csendes átmenetek, nincs villanás, a rajzokhoz nincs hozzáadva csillogás vagy szöveg).
- **Nyom:** Virág három rajza (`art/referencia/2026-12-23-*.png`). Godot 4.8-stable (6b1d9928d), a web_nothreads_release sablon. Az artifact szervere nem szolgálja ki a `.pck` fájlt, ezért az export `data.pck.wasm` néven viszi ki, változatlan tartalommal.
- **Ellenőrzés:** a fej nélküli import és export hiba nélkül lefutott. Böngészőben képernyőképekkel ellenőrizve (a 4., 7., 11., 16. és 20. másodpercnél), és az artifact megtekintőjében is elindul, hibaüzenet nélkül.

## 2026-12-23: a harmadik rajz, a szélvédő

- **Mit:** Virág szélvédő-rajza bekerült ide: `art/referencia/2026-12-23-szelvedo.png`. Az 1. fejezet lapján ott van mindhárom átcsúszás-kép, a villámról szóló krindzs-megjegyzéssel.
- **Miért:** Virág ebben a chatben elküldte a rajzot, az átcsúszás harmadik képét.
- **Nyom:** a chatbe feltöltött fájl („eso.png”), 2400×1350-es, vagyis 5x nagyítás. Legközelebbi szomszéd módszerrel kicsinyítettem vissza 480×270-re.
- **Ellenőrzés:** a visszanagyított kép pixelre egyezik a feltöltöttel. A krindzs-szűrő ítélete: „Mehet, de így” (a villám távoli, és nincs képernyővillanás).

## 2026-12-23: a második rajz, a tavacska

- **Mit:** Virág tavacska-rajza bekerült ide: `art/referencia/2026-12-23-tavacska.png`. Az 1. fejezet lapja hivatkozik rá.
- **Miért:** Virág ebben a chatben elküldte a rajzot, az átcsúszás középső képét.
- **Nyom:** a chatbe feltöltött fájl („Tavi.png”), 2400×1350-es volt, vagyis a 480×270-es rajz pontosan 5x nagyítva. Legközelebbi szomszéd módszerrel kicsinyítettem vissza 480×270-re.
- **Ellenőrzés:** a visszanagyított kép pixelre egyezik a feltöltöttel, vagyis a kicsinyítés veszteségmentes.

## 2026-12-23: az első rajz, az uborkasaláta

- **Mit:** Virág első rajza bekerült ide: `art/referencia/2026-12-23-uborka.png` (480×270, az uborkasaláta tálban, felülnézetből). Az 1. fejezet lapja hivatkozik rá. A `docs/mappak.md` kiegészült az `art/referencia/` mappával.
- **Miért:** Virág ebben a chatben elküldte a rajzot.
- **Nyom:** a chatbe feltöltött fájl („Uborkq.png”), változatlanul átmásolva.
- **Ellenőrzés:** a méret pontosan 480×270, a fájl nincs átméretezve vagy átszínezve.

## 2026-12-23: a magyar cím is Sea Garden

- **Mit:** a `docs/PROJEKT.md` Cím pontja: a magyar változat címe is Sea Garden.
- **Miért:** Virág ebben a chatben: „Maradjon Sea Garden”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak ez a pont változott.

## 2026-12-23: az intermezzo visszaútja

- **Mit:** az intermezzo lapjára bekerült a visszaút: a lift ajtajának hangja, a lábak gépiesen viszik a folyosón, a belépőkártya csippanása hozza vissza. Javaslatként: a folyosón nincs irányítás, és a paletta lassan fordul vissza. A kérdés lezárult.
- **Miért:** Virág ebben a chatben leírta. A krindzs-szűrő ítélete: „Mehet”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** az intermezzo lapján nem maradt nyitott kérdés.

## 2026-12-23: a cím háttere

- **Mit:** a `docs/PROJEKT.md` Cím pontja kiegészült: sok víz, uborka, kék és zöld színek lesznek benne, de nem vezérmotívumként.
- **Miért:** Virág ebben a chatben: „lesz benne sok víz és uborka, meg ezek a kék és zöld színek, de nem ez lesz a vezérmotívum, csak szeretem a tengert”. A krindzs-szűrő ítélete: „Mehet” (nincs szimbólumvadászat).
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak a Cím pont változott.

## 2026-12-23: a cím Sea Garden

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült a játék címe: Sea Garden. A címről szóló nyitott kérdés lezárult. A README első sora is a címmel kezdődik. A repó neve nem változik.
- **Miért:** Virág ebben a chatben: „Sea Garden legyen a neve”, és pontosította: „A játék címe”. A krindzs-szűrő ítélete: „Mehet”.
- **Nyom:** Virág üzenetei ebben a chatben.
- **Ellenőrzés:** a nyitott kérdések listáján nem maradt cím.

## 2026-12-23: minden jelenkori nap hétfő

- **Mit:** a `docs/PROJEKT.md` fejezetszerkezetébe szabályként bekerült, hogy minden jelenkori nap hétfő.
- **Miért:** Virág ebben a chatben: „legyen ja, legyen mindig hétfő”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** az eddigi két lap (1. fejezet, intermezzo) már hétfőn játszódik.

## 2026-12-23: az intermezzo napkezdetkor

- **Mit:** az intermezzo jelene napkezdetkor van, Bluem kivételesen időben ér az irodába.
- **Miért:** Virág ebben a chatben: „napkezdetkor van lift, Bluem kivételesen időben ér az irodába”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a „rántott hús ebédre” értelmezés kiegészítés, Virág javíthatja.

## 2026-12-23: az intermezzo napja

- **Mit:** az intermezzo jelene egy másik őszi hétfő. A kérdés lezárult.
- **Miért:** Virág ebben a chatben: „lehet ez egy másik napon, legyen ugyanúgy hétfő”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak az intermezzo lapja változott.

## 2026-12-23: Bluem a halasbódénál

- **Mit:** az intermezzo lapjára bekerült, mit csinál Bluem: a nagyi halgerezdeket ad neki, kovászos uborkát eszik, maszatos, és talán megkóstolja a sörhabot. Az uborka visszatérő motívumként jelölve. A „mit csinál Bluem” kérdés lezárult.
- **Miért:** Virág ebben a chatben leírta. A krindzs-szűrő ítélete: „Mehet” (a sörhab kommentár nélkül).
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** nyitva maradt: a lift napja és a visszaút a jelenbe.

## 2026-12-23: a halasbódés intermezzo jelenete

- **Mit:** az intermezzo lapjára bekerült a jelenet: a nagypapa sziluettje a napban, a nagyi a nyári vászonruhában, anya és apa sűrűsödő vitája, amit Bluem nem ért. Javaslatként: a vita hallható, de érthetetlen mormogás. A korábbi „cozy máz” megjegyzés helyére a pontos értelmezés került (meleg, alatta feszültség).
- **Miért:** Virág ebben a chatben pontosította, hogyan érti a cozyt, és leírta a jelenetet. A krindzs-szűrő ítélete: „Mehet”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a vita tárgyát nem döntöttem el, Virág bizonytalanságát meghagytam („nem tudom”).

## 2026-12-23: az első intermezzo

- **Mit:** új lap, `docs/fejezetek/02-intermezzo-halasbode-1987.md`: túlzsúfolt lift és rántott hús, a badacsonyi halasbódé, 1987, választás nélkül. A `docs/PROJEKT.md` fejezetszerkezete kiegészült az intermezzókkal. A `docs/mappak.md` leírja a számozást.
- **Miért:** Virág ebben a chatben leírta a második jelenkori pillanatot és az intermezzót. A krindzs-szűrő ítélete: „Mehet, de így” (a meghittség konkrét dolgokból jön, nincs „cozy” máz).
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a halasbódénál mi történik, nincs kitalálva, nyitott kérdésként áll a lapon.

## 2026-12-23: a Mounjaro kimarad

- **Mit:** a `docs/szereplok.md`-ből kikerült a Mounjaro-részlet. Edit lényege: hízelgő motivátorként használja az AI-toolokat. A `CLAUDE.md`-ben a nyitott Mounjaro-döntés lezárult: kimarad.
- **Miért:** Virág ebben a chatben: „a mounjaro-t hagyjuk is ki, lényeg, hogy ő hízelgő motivátorként használja az AI-toolokat”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a Mounjaro csak a sztori-dokumentumban maradt, a Plum Street összefoglalójában.

## 2026-12-23: Dóra és Edit egy személy

- **Mit:** a `docs/szereplok.md`-ben Dóra és Edit egy figura lett, Edit néven, a Plum Street Dóra-részletével (rövid ital a repülőn, Mounjaro és hambi). A `docs/PROJEKT.md` figuralistája is így módosult.
- **Miért:** Virág ebben a chatben: „akkor Dóra=Edit”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a Mounjaro-részletről a külön döntés továbbra is nyitott. A sztori-dokumentum változatlan.

## 2026-12-23: Jöttment valódi neve Terrence

- **Mit:** a `docs/szereplok.md`-ben Jöttment játékbeli valódi neve Terrence.
- **Miért:** Virág választása ebben a chatben: „Terrence”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a valódi ember neve nem került a repóba.

## 2026-12-23: Edit reakciója

- **Mit:** a `docs/szereplok.md`-be bekerült Edit AI-reakciója (napi generált profilkép, ebből merít motivációt a fogyásra), a krindzs-szűrő megjegyzésével.
- **Miért:** Virág ebben a chatben leírta. A krindzs-szűrő ítélete: „Mehet, de így” (nincs testpoén, a kép és Edit közötti távolság a lényeg).
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak az Edit-sor került be. Dóráról még nincs anyag.

## 2026-12-23: szereplőlap, kollégák, Jöttment, Wuggle

- **Mit:** új lap, `docs/szereplok.md`: Bluem, Jöttment, Poggel, a kollégák AI-reakciói (Viki, Asztrid, Bence) és egy családi részlet. A `docs/PROJEKT.md`-ben Jöttment pontosítva (a saját grafikusi márkaneve), és a kitalált nevek közé bekerült a Wuggle (keresőmotor). A `docs/mappak.md` kiegészült.
- **Miért:** Virág ebben a chatben leírta, hogyan reagálnak a kollégák, kicsoda Jöttment, és mi lehet a valódi neve a játékban. A krindzs-szűrő ítélete: „Mehet” (a humor a szereplőkből jön, és cselekvésben látszik).
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** Jöttment valódi neve nem került a repóba, csak Virág játékbeli ötletei (Terrence, François). A valódi emberekre utaló részletek átírandók nyilvánosság előtt, ez a lap tetején jelölve.

## 2026-12-23: Jöttment

- **Mit:** a `docs/PROJEKT.md`-be bekerült, hogy Bluem barátja a Seagardenben Jöttment. Két nyitott kérdéssel: ez a neve, vagy a család szava rá, és mi legyen az angol változatban.
- **Miért:** Virág ebben a chatben: „Bluem barátja Jöttment”. A krindzs-szűrő ítélete: „Mehet, de így”. Ha a család szava, erős. Ha a játék maga nevezi így, gúnynévnek hathat.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak ez a mondat került be.

## 2026-12-23: Poggel Bluem barátjának ismerőse

- **Mit:** a `docs/PROJEKT.md`-ben pontosítva: Poggel, a streamer, Bluem barátjának ismerőse.
- **Miért:** Virág ebben a chatben: „nem Bluem barátja, hanem Bluem barátjának ismerőse”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak ez a mondat került be.

## 2026-12-23: Poggel a streamer

- **Mit:** a `docs/PROJEKT.md`-ben javítva: Poggel nem Bluem barátja, hanem a streamer, akinek a mörcs készült. A mörcs a grafikus éveket idézi vissza.
- **Miért:** Virág ebben a chatben: „Poggel a streamersrác, akinek készült egy, a grafikázós éveket visszaidéző mörcs”.
- **Nyom:** Virág üzenete ebben a chatben. Az előző bejegyzés kérdése ezzel lezárult.
- **Ellenőrzés:** a megbízást szerző barát neve a Seagardenben még nincs eldöntve.

## 2026-12-23: Poggel, és a kolléga-figurák kiindulása

- **Mit:** a `docs/PROJEKT.md` jelenkori vonalában rögzítve: a figurák a Plum Street alakjaiból indulnak, a felismerhető részleteik átírva. Gogu/Gogger neve a Seagardenben Poggel.
- **Miért:** Virág ebben a chatben: „igen, és Gogu legyen Poggel”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a sztori-dokumentum (a Plum Street összefoglalója) változatlan. Hogy Poggel kolléga vagy Bluem barátja/pasija, az még kérdés (a sztori-dokumentum szerint „a barátja”).

## 2026-12-23: a jelenkori vonal AI-kerete

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült a jelenkori vonal: AI-keret, egy ellenfél helyett több kolléga-figura, Bluem maga is használja az AI-t, és a Plum Street befejezései helyett Virág újakat ír. A fejezetszerkezetben a „Bence-szál” helyére a jelenkori vonal került. A nyitott kérdés helyett új került be: a jelenkori vonal anyaga (Virágtól).
- **Miért:** Virág korábbi felvetése (`docs/jegyzetek/2026-12-23-virag-2.md`), és a válaszai ebben a chatben: „Több ilyen figura”, „Igen, ő is”, „Újakat írok”. A krindzs-szűrő ítélete: „Mehet, de így” (nincs kiselőadás, nincs gonosz AI vagy cég, Bluem benne van, és ez cselekvésben látszik).
- **Nyom:** Virág válaszai ebben a chatben.
- **Ellenőrzés:** a `docs/sztori-a-kartyakbol.md` Bence-szál része változatlan, az a Plum Street összefoglalója.

## 2026-12-23: előnézet artifactként

- **Mit:** a `docs/PROJEKT.md` Előnézet pontja pontosítva: a böngészős export artifactként jelenik meg, a chatben nézhetően.
- **Miért:** Virág ebben a chatben: „annyi a kérésem, hogy itt nézhessem artifactként, mert a privát oldal nem tuti, hogy működni fog”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak ez a mondat változott.

## 2026-12-23: előnézet böngészős exporttal

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült, hogy az előnézet a Godot-projekt böngészős exportja lesz, privát webes oldalként, és csak a projekt indulása után.
- **Miért:** Virág ebben a chatben: „nekem akkor elég a godot projekt tényleges elkezdése után, ha exportálsz böngészős változatot”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak ez a pont került be.

## 2026-12-23: Godot 4.8

- **Mit:** a `docs/PROJEKT.md`-ben a Motor pont: Godot 4.8, Compatibility renderer. A Godot-verzióról szóló nyitott kérdés lezárult.
- **Miért:** Virág választása ebben a chatben: „Godot 4.8”. Új projekt, kód még nincs, és a 4.8 a legújabb stabil (2026-12-10). A Compatibility renderer illik a kis erőforrásigényhez.
- **Nyom:** Virág üzenete. A verzió forrása: godotengine.org/download/archive (4.8-stable, 2026-12-10). A Plum Street beállításai: `kveleo-web/PaprikaCombat-Repo`, `godot-port/huntazia/project.godot` (4.7, gl_compatibility), csak olvasva.
- **Ellenőrzés:** a nyitott kérdések listáján nem maradt Godot-verzió.

## 2026-12-23: alapfelbontás 480×270

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült az alapfelbontás (480×270) és a nagyjából vett figuramagasságok. Az alapfelbontásról szóló nyitott kérdés lezárult.
- **Miért:** Virág választása ebben a chatben: „480 x 270”. A krindzs-szűrő ítélete: „Mehet” (az érzést a testtartás viszi, a kulcspillanatokban lehet közeli kép).
- **Nyom:** Virág üzenete ebben a chatben. A Plum Street-mérés az előző bejegyzésben.
- **Ellenőrzés:** a nyitott kérdések számozása rendben van.

## 2026-12-23: 16:9, és a felnőtt Bluem mérete a Plum Streetben

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült, hogy a képernyő teljes asztali, 16:9. Az alapfelbontásról szóló nyitott kérdés kiegészült a Plum Street felnőtt Bluemjének méretével.
- **Miért:** Virág ebben a chatben: „a játék teljes normál desktopképernyős méretű lenne, 16:9”. Kérte, hogy nézzem meg a felnőtt Bluem pixelméretét.
- **Nyom:** `kveleo-web/PaprikaCombat-Repo`, ág `main-m4dcec`, commit `55e0ba4`, `godot-port/huntazia/assets/art/char/blink_0.png` és `scripts/backdrop_character.gd`. Csak olvasva, a Plum Street repóban semmi nem változott.
- **Ellenőrzés:** a méretet és a színszámot a PNG-ből mértem (277×562, kb. 490 pixel magas alak, 14 szín).

## 2026-12-23: a szemműtét ideje

- **Mit:** a `docs/PROJEKT.md` látványról szóló pontja kiegészült: a szemműtét 2003 körül volt. Nyitott kérdésként bekerült, legyen-e éles látású szakasz utána.
- **Miért:** Virág ebben a chatben: „2003 körül lehetett a műtét, 23 éve kb.”
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a kb. 19 éves kor a sztori-dokumentum időrendjéből számolva (42 éves 2026-ban). Ha nem stimmel, javítandó.

## 2026-12-23: a rajzok és Claude feladata a látványban

- **Mit:** a `docs/PROJEKT.md` Rajzok pontja kiegészült: ha egy rajz megfelelő minőségű, egyből bekerül a játékba. Új pont lett Claude feladatáról: Virág rajzai köré átlagos játékosnak is érthető, festői, nem erőforrásigényes környezetet építeni. Új nyitott kérdés: alapfelbontás és figuramagasság.
- **Miért:** Virág ebben a chatben: „referencia legyen, ha sikerül olyan minőségben rajzolnom, akkor kerüljenek be, de a te dolgod az lesz, hogy ezek köré megteremtsd egy random gamer számára is élvezhető, értelmezhető, mégis művészi és festői, de nem rettenetesen erőforrásigényes környezetet”. A krindzs-szűrő ítélete: „Mehet” (a közel olvasható, a festőiség a távolban él).
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a nyitott kérdések számozása rendben van.

## 2026-12-23: a rövidlátás a jelenben

- **Mit:** a `docs/PROJEKT.md` látványról szóló pontja kiegészült: a rövidlátás a jelenben is megvan, mert a lézeres szemműtét óta Virág szeme megint romlott.
- **Miért:** Virág ebben a chatben: „még most is, azaz most már megint, mert romlott a szemem a lézeres szemműtétem óta”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak ez a mondat került be. Hogy a műtét mikor volt, és van-e éles időszak utána, az nincs leírva.

## 2026-12-23: a rövidlátás mint festőiség

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült, hogy Bluem rövidlátása látványként felnőttkorig megmarad (a távoli dolgok elmosódnak, pixelartosan), és ez adja a játék festőiségét. Az 1. fejezet lapján a nyitott kérdés lezárult.
- **Miért:** Virág ebben a chatben: „igen, abszolút, sőt felnőttkorig, ez adja a festőiséget”. A krindzs-szűrő ítélete: „Mehet” (a stílusnak oka van, nem díszítés).
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** új életrajzi részlet nem került be.

## 2026-12-23: FranChia

- **Mit:** a család régi autójának kitalált márkaneve FranChia. Bekerült a `docs/PROJEKT.md` kitalált nevei közé (a „Kitalált boltnevek” sor neve „Kitalált nevek” lett) és az 1. fejezet lapjára. Az autómárkáról szóló nyitott kérdés lezárult.
- **Miért:** Virág ebben a chatben megadta a nevet.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a valódi márkanév nem került a repóba.

## 2026-12-23: az 1. fejezet átcsúszásának képei

- **Mit:** az 1. fejezet lapjára bekerült az átcsúszás képsora: villa és uborkasaláta, tavacska, esőáztatta szélvédő, a régi autó a határátkelőnél, elbóbiskolás, aztán a FLIDA, ahol Bluem négyéves marad. Pontosítva: a család öttagú (papa is ott van), és ősz van. A „hol ér földet” kérdés lezárult, helyette új került be az autó márkájáról.
- **Miért:** Virág ebben a chatben leírta a képsort. A krindzs-szűrő ítélete: „Mehet” (látványos pillanat a fordulóponton, monológ nélkül).
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a lapra nem került valódi autómárka. Új életrajzi részlet nem került be.

## 2026-12-23: az 1. fejezet átcsúszása

- **Mit:** az 1. fejezet lapjára bekerült, mi indítja az átcsúszást (stressz, az uborkasaláta íze és harsanása a multis étkezőben), és javaslatként, hogyan látszik: hang és palettaváltás, monológ nélkül, és a rövidlátás látványként (a távoli dolgok elmosódnak). Két új nyitott kérdés került a lapra.
- **Miért:** Virág ebben a chatben leírta az átcsúszást. A krindzs-szűrő ítélete: „Mehet, de így”. Az „egy íz visszarepít” elcsépelt lehet, ezt a konkrétság és a stressz menti meg. Monológ nincs, a rövidlátás csak látványban jelenik meg.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a nagyi főztje, anyu salátamániája és a balatoni zöldségek Virág szavai. Új életrajzi részlet nem került be.

## 2026-12-23: az 1. fejezet jelenkori napja

- **Mit:** az 1. fejezet jelenkori napja egy véletlenszerű őszi hétfő. A nyitott kérdés helyett új került be: mi indítja az átcsúszást.
- **Miért:** Virág ebben a chatben: „legyen egy random őszi hétfő”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak az 1. fejezet lapja változott.

## 2026-12-23: „párja” helyett „pasija”

- **Mit:** az 1. fejezet lapján a „párja” „pasija” lett. A `CLAUDE.md` krindzs-szabályai közé bekerült, hogy a „pár”, „párja” helyett pasi, faszi vagy barát áll.
- **Miért:** Virág ebben a chatben: „nekem a párja egy olyan ick-szó, pasija, faszija, barátja mind jobbak és modernebbek és lazábbak és nem cringe-ek”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a jegyzeteken kívül egyik `docs/`-lapon sincs már „párja”.

## 2026-12-23: az 1. fejezet 2. és 3. feloldásának következménye

- **Mit:** az 1. fejezet lapján mindhárom feloldásnak megvan a jelenkori következménye, egy táblázatban arról, hogyan látszik cselekvésben. A nyitott kérdés lezárult.
- **Miért:** Virág ebben a chatben: „Ha Bluem csak a szülők előtt tudja kimagyarázni, akkor majd túl gyors döntéseket hoz boltokban, hogy látszódjék: meg tudja venni. Ha a szülei is butának/autisztikusnak gondolják: inkább nem megy be ezekbe a boltokba, csak olyanokkal, akik jobban öltözöttek v idősebbek nála, vagy a pasijával”. A krindzs-szűrő ítélete: „Mehet”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a táblázat csak cselekvést ír le, kiírt játékszöveget nem.

## 2026-12-23: AMPHLEURA

- **Mit:** új kitalált boltnév, AMPHLEURA (egy harmadik valódi parfümlánc megfelelője). Bekerült a `docs/PROJEKT.md` kitalált boltnevei közé és az 1. fejezet lapjára.
- **Miért:** Virág ebben a chatben kérte.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a valódi név nem került a repóba.

## 2026-12-23: a jegyzetek szerepe

- **Mit:** a `CLAUDE.md` Tartalom részébe bekerült, hogy a `docs/` lapjai munkajegyzetek Claude-nak, a vizuál pontos kialakításához (cégér, keret stb.), nem játékszöveg.
- **Miért:** Virág ebben a chatben: „többnyire mindezt megmutatni fogjuk, és csak neked kell majd a jegyzet a vizuál megfelelő kialakításához, pl. ha egy cégért kell csinálnod egy rajzon”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak ez az egy bekezdés változott.

## 2026-12-23: BOMIDO és Möblus

- **Mit:** a két valódi parfümlánc helyett BOMIDO és Möblus áll az 1. fejezet lapján és a naplóban. A `docs/PROJEKT.md` Döntések részébe bekerült a kitalált boltnevek listája.
- **Miért:** Virág megadta a kitalált neveket. A `CLAUDE.md` szerint cégnév nem kerülhet a repóba.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a repóban nincs valódi boltnév, és a valódi és kitalált nevek párosítása sincs leírva.

## 2026-12-23: az 1. fejezet szerkezete jóváhagyva, FLIDA

- **Mit:** az 1. fejezet két pillanatos szerkezete (ovi, otthon, kimondod vagy lenyeled) jóváhagyott lett. A valódi drogérialánc neve helyett mindenhol FLIDA áll (PROJEKT.md, sztori-dokumentum, fejezetlap). A két parfümlánc neve kikerült a fejezetlapról és a naplóból.
- **Miért:** Virág: „Mehet így”, és hogy a valódi drogérialánc neve helyett FLIDA legyen. A `CLAUDE.md` szerint cégnév nem kerülhet a repóba.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** Virág kérésére a szó szerinti jegyzetben (`docs/jegyzetek/2026-12-23-virag-2.md`) is FLIDA lett, a fejlécben jelölve. A repóban nem maradt valódi boltnév.

## 2026-12-23: megmutatjuk, nem meséljük el

- **Mit:** általános szabály lett a `docs/PROJEKT.md` fejezetszerkezetében és a `CLAUDE.md` krindzs-szabályai között: a következmények és az érzések mindig cselekvésben látszanak, kiírt szövegben soha.
- **Miért:** Virág ebben a chatben: „nem írunk ki ilyeneket, minden akciókban lesz látható, nem meséljük el, megmutatjuk”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** az 1. fejezet lapja (`docs/fejezetek/01-ovi-1988.md`) már e szerint készült.

## 2026-12-23: az 1. fejezet lapja

- **Mit:** elkészült a `docs/fejezetek/01-ovi-1988.md`: a visszaemlékezés, Virág három feloldása, a két pillanatos szerkezet (javaslatként, még nincs jóváhagyva), a jelenkori következmény és a nyitott kérdések. A `docs/mappak.md` kiegészült a `docs/fejezetek/` mappával.
- **Miért:** Virág ebben a chatben megadta az első feloldás jelenkori következményét: „ha Bluem jól kijön a dologból kiskorában a visszaemlékezésben, akkor Bluem nem fogja magát bűnözőnek érezni a BOMIDO-, Möblus- stb.-szerű boltokban többé, meg úgy általában sehol”. A krindzs-szűrő ítélete: „Mehet, de így” (a következmény a viselkedésen látszik, nem kiírt szövegen).
- **Nyom:** Virág jegyzete és üzenetei ebben a chatben.
- **Ellenőrzés:** új életrajzi részlet nem került be. A boltnevekről nyitott kérdés került a lapra, mert a `CLAUDE.md` szerint cégnév nem kerülhet a repóba.

## 2026-12-23: a játék 1988-ban indul

- **Mit:** a `docs/PROJEKT.md`-ben az időkeret és az első fejezet 1987-ről 1988-ra változott.
- **Miért:** Virág ebben a chatben: „induljon 88-ban. akkor már jobban tudatomnál voltam”.
- **Nyom:** Virág üzenete ebben a chatben. Az eredeti jegyzet (`docs/jegyzetek/2026-12-23-virag.md`) változatlan, abban 1987 marad.
- **Ellenőrzés:** a PROJEKT.md-ben nem maradt 1987-es kezdés.

## 2026-12-23: az 1. fejezet anyaga, a jelenkori vonal kérdése

- **Mit:** Virág jegyzete szó szerint bekerült ide: `docs/jegyzetek/2026-12-23-virag-2.md` (az 1. fejezet: ovis Bluem, 1988, drogéria, Oberpullendorf, három lehetséges feloldással). A `docs/PROJEKT.md`-ben a hiányzó anyag listájáról lekerült az ovi, és új nyitott kérdés lett a jelenkori vonal átgondolása (az AI és a munka).
- **Miért:** Virág ebben a chatben megírta az 1. fejezetet, és felvetette, hogy a jelenkori vonalon dolgozni kell.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a jegyzet szövege egyezik az üzenettel. Fejezetterv még nem készült, előbb Virág dönt a feloldások tálalásáról.

## 2026-12-23: krindzs-mérce a Seagarden Streethez

- **Mit:** a `CLAUDE.md`-be bekerült, mi érvényes a Plum Street krindzs-mércéjéből. Bátrabb, festőibb színek. Humor, ha szereplőből jön. Csendes átmenetek, a fordulópontokon néhány látványos pillanattal. Nyelvenként külön szűrés. A többi pont változatlan. A `docs/PROJEKT.md` nyitott kérdései közül ez lezárult.
- **Miért:** a `CLAUDE.md` szerint ezt Virág dönti el. Négy kérdésre válaszolt ebben a chatben.
- **Nyom:** Virág válaszai: „Bátrabb, festőibb színek”, „Szereplőkből jövő humor”, „Néhány látványos pillanat”, „Nyelvenként külön”.
- **Ellenőrzés:** a `krindzs-kritikus` skill szövege nem változott. A projektre vonatkozó eltérések a `CLAUDE.md`-ben vannak.

## 2026-12-23: a múlt változhat

- **Mit:** a `docs/PROJEKT.md` fejezetszerkezetébe bekerült, hogy egy visszaemlékezésbeli választás megváltoztathatja a múltat, és ezzel a jelent. A nyitott kérdés lezárult.
- **Miért:** Virág ebben a chatben: „A múlt változhat”. A krindzs-szűrő ítélete: „Mehet, de így”. A változás nem lehet mindent megjavító vágyteljesítés, ára van, és az eredeti változat is lejátszható út marad.
- **Nyom:** a beszélgetés ebben a chatben. Hogy az eredeti változat lejátszható út maradjon, azt Virág külön megerősítette („Maradjon meg”).
- **Ellenőrzés:** új életrajzi részlet nem került be.

## 2026-12-23: fejezetszerkezet

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült a fejezetszerkezet. A jelen a keret, minden fejezet egy jelenkori nap és egy visszaemlékezés, amely választásokkal oldódik fel. Ezek határozzák meg a következő nap és a következő visszaemlékezés lehetőségeit. Két új nyitott kérdés: hiányzó anyag (ovi, pesti évek, grafika), és hogy egy választás megváltoztatja-e a múltat.
- **Miért:** Virág ebben a chatben: „ezek jó fejezetek, viszont minden legyen egyfajta visszaemlékezés és a fejezet feloldása valamilyen választásokkal, amitől majd a következő jelenkori nap és a következő visszaemlékezős fejezet megoldási lehetőségei függeni fognak”. A krindzs-szűrő ítélete: „Mehet, de így” (a hatás a lehetőségekben látszik, nem pontszámban vagy tanulságban).
- **Nyom:** a beszélgetés ebben a chatben.
- **Ellenőrzés:** új életrajzi részlet nem került be.

## 2026-12-23: játékmenet-alap

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült a játékmenet kiindulása: NITW-szerkezet, Oxenfree-párbeszéd időzített hallgatással, a korok egymásba csúszása mint mágikus realizmus, könnyű platformozás. A „platformer vagy séta” kérdés lezárult, helyette új kérdés került be: mi csúszik át a korok között.
- **Miért:** Claude javaslatára (a krindzs-szűrő ítélete: „Mehet, de így”, rádió és glitch nélkül) Virág azt írta: „Jó kiindulás”.
- **Nyom:** a beszélgetés ebben a chatben.
- **Ellenőrzés:** sztorirészlet nem került be. Hogy mi csúszik át a korok között, az Virág kérdése maradt.

## 2026-12-23: a rajzok szerepe pontosítva

- **Mit:** a `docs/PROJEKT.md` Rajzok pontja: Virág nem minden rajzot ad, hanem erős referenciát az egészhez.
- **Miért:** Virág ebben a chatben: „nem minden rajzot fogok én adni, csak erős referenciát az egészhez”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** csak ez a pont változott.

## 2026-12-23: a nem saját kártyák kimaradnak

- **Mit:** a `docs/PROJEKT.md` Döntések részébe bekerült, hogy a nem saját (második személyű, általános) kártyák kimaradnak. A nyitott kérdések közül ez törlődött. A `docs/sztori-a-kartyakbol.md` megfelelő részéhez a döntés is bekerült.
- **Miért:** Virág ebben a chatben: „a nem sajátnak minősülő részei a sztorinak mehetnek, még írni fogok úgyis hozzá”.
- **Nyom:** Virág üzenete ebben a chatben.
- **Ellenőrzés:** a saját anyagból semmi nem került ki, csak a döntés rögzült.

## 2026-12-23: Virág jegyzete, döntések, napló

- **Mit:** a jegyzet szó szerint bekerült ide: `docs/jegyzetek/2026-12-23-virag.md`, a nyelvi kiegészítéssel együtt (EN/HU, mindkét változaton végig lehet játszani). A `docs/PROJEKT.md` kapott egy Döntések részt (műfaj, haladás, hatások, főhős, időkeret, nyelv, motor, rajzok), az Első lépések helyett pedig egy új Nyitott kérdések listát. Létrejött a `docs/naplo.md` és a `docs/mappak.md`, a README hivatkozik rájuk.
- **Miért:** Virág jegyzete megválaszolta a PROJEKT.md első három nyitott kérdését. Azt kérte, hogy minden változásnak legyen oka és nyoma, ahogy a Plum Street repóban is.
- **Nyom:** Virág jegyzete a Plum Street chatből továbbítva. Ebben a chatben Virág pontosította a nyelvi részt, és jóváhagyta mindhárom lépést („Mehet mind a három”).
- **Ellenőrzés:** a jegyzet szövege egyezik a továbbított szöveggel. Sztori- vagy világrészlet nem került be, csak az, ami a jegyzetben áll.
