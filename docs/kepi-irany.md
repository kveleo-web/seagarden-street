# Képi irány az egész játékhoz (Virág referenciái, 2026-12-25)

Virág: „általánosságban mutatom ehhez a játékhoz”. Tehát **minden helyszínre** érvényes, nem csak az autóra. A képeket nem másoljuk be, és nem másoljuk le. A legközelebbi minta a Cats and the Other Lives.

**Nincs mixel (Virág, 2026-12-29):** egy jelenetben egy képpontméret, közös rácson. Más rajzot nem mintázunk át tört arányban: a körvonala kerül a rácsra, egyszer. Ami közeledik, annak minden állása külön rajz.

## Egységes stílus (az összes referencia újranézése után, 2026-12-25)

Miből készült: Virág külső referenciáiból, meg abból, amit a játékban kifejezetten jónak mondott (a puszta ege, a határ fenyői, a halasbódé, a lovaglás). **Amit Claude saját rajzaiból hibaként küldött vissza, az nem minta** (lásd „Így ne”).

1. **A sötét mindig színes:** kék vagy lila, este és bent is. Zöldesszürke, semleges szürke fal, árnyék, mennyezet nincs. A zöld a növényé és a festett falé.
2. **Egy hideg alap, egy meleg pont.** A képet egy meleg folt viszi (ablak, lámpa, cégér, nap), minden más hozzá képest hideg vagy halkabb. Napsütésben fordítva: meleg alap, hideg árnyék.
3. **Nagy, lapos foltok, három-négy árnyalat.** Szabálytalan, vízszintesen elnyúló szélek. Pötty csak ott van, ahol a fény elfogy.
4. **Ég:** nagy, lapos, egymásra csúszó foltok, két-négy közeli színből. Ugyanaz a rajzolat nappal, borúban és éjjel.
5. **Távolság:** minden sík eggyel halványabb és kékebb az előtte lévőnél. Részlet csak elöl van. Az ablakon át látszó város is így készül.
6. **Növény:** csipkés szél, több réteg, a lombon átlátszik az ég.
7. **Alak:** kicsi a térhez képest, egy tömb, egy tiszta sziluett. A fej és a váll nem szimmetrikus, a súly az egyik oldalon van. Árnyalaknak arca nincs.
8. **Tárgy:** a nevén felismerhető, használt, van oka ott lenni.

**Így ne (a visszaküldött hibákból):** túl nagy alak a keretéhez képest; háttérvonal, ami a fejből nő ki (ablakosztó, oszlop, ág); egyforma, ovális felhő; gömb alakú lomb; kocka alakú víztükör; levágott csukló; a törzs mellett külön csíkként lógó vagy a mellkasból induló kar; fogazott körvonal az ételen; felismerhetetlen tárgy; szomszéd felületre lógó folt.

**Test, kéz, nyak (Virág mintái, 2026-12-26):**
- **Kéz:** egy tömb. Előbb a teljes körvonal bütykökkel és lépcsőzött ujjbegyekkel, aztán két-három szögletes fénysík, egy árnyékforma, az ujjak között rövid vonal. Ujjanként összerakott kéz („virsli”) nincs. A csukló keskenyebb a tenyérnél, és a mandzsettából jön.
- **Nyak:** keskenyebb az állkapocsnál, enyhén előre dől, a gallérba szűkül; az áll árnyéka végigfut rajta.
- **Oldalnézet:** a mell az áll alá esik, nem elé. Homorú derék, fenék, a térd nincs kifeszítve, a vádli hátul van. A gyereknek pocakja van és homorú háta, az öreg háta hajlott.
- **Szendvics:** nyitott, szalámis-tojásos, szalvétán, felülről látszik.

**Időről időre** (új jelenet előtt, és ha sok új kép gyűlt össze) az összes referenciát újra végig kell nézni egy lapon, mellé tenni a játék jeleneteit, és ami kilóg, azt igazítani.

## Minta: a lift népe (Virág, 2026-12-28: „ez a festőiség elég király, máshol is lehet rá példa”)

Nagy, tömör kabátfolt, benne egy árnyékforma, egy fénysík, egy-két redő. A fej kicsi, lehajtva vagy elfordulva, állkapoccsal és tarkóval, sosem gömb. Mindenkinek más a tömege és a tartása, és egymást takarják, nem egyforma távolságra állnak. Így készül: `game/tools/liftesek.py`. Sorra vehető vele: folyosó, ebédlő, ahol még egyforma figurák állnak.

## Később: állatok a tömegben (Virág, 2026-12-28; még nem épül)

- Krokodilok és zsiráfok a vasúti aluljáróban, a hétfői tömegben. Senki nem nézi meg őket, szöveg nem említi őket.
- Később máshol is felbukkanhat ilyen: egy strucc, egy kéregető galamb.
- Virág régi kedvenc festményeinek hangulata a minta; saját rajzok készülnek, a képeket nem másoljuk.

## Kész (2026-12-28): a határátkelőn feltűnő, merre van nyugat (Virág, 2026-12-28)

Most egy kis GRENZE tábla mutatja a sötét, esős oldalon. Terv: nagyobb, megvilágított tábla, nyugat felől melegebb fény az úton és az ég alján. A címkép és az autós jelenet együtt változzon; a régi mellé téve kell megnézni.

## Következő: osztrák ég és a FLIDA hangja (Virág, 2026-12-28)

- **Ég:** Ausztriában száraz idő ellenére is lehetnek játékos, színes felhők, a puszta egének módján (nagy, lapos, szabálytalan foltok).
- **FLIDA, hang:** csak az szóljon hangosan, ami mellett Bluem áll. A többi halk és tompa.

## Amit minden jelenetnél ellenőrzünk

1. **Egy fényforrás** (lámpa, tűz, ablak, cégér). Ami messze van tőle, sötét, de nem üres.
2. **Tárgyakkal teli szoba.** Minden tárgynak gazdája van, és mond róla valamit. Kitalált családi emléktárgy nincs, ezekről Virágot kérdezzük.
3. **Arc nélküli alakok**, akik a képmagasság negyedét-harmadát kitöltik. A testtartás és az árnyék beszél.
4. **Árnyék mint szereplő:** a falra vetülő árnyék lehet nagyobb annál, aki veti.
5. **Mintás felület, pöttyös átmenettel**, rajta éles körvonalú tárgyak.
6. **Mélység:** oldalfal, mennyezet, az előtérben sötét tárgyak.

Sorrend: a konyha kész (2026-12-25, minta a többihez). Javaslat utána: ovi, kantin, FLIDA, a többi.

# Honnan jön

Négy kép egy sötét, nagy pixeles kalandjátékból (temető, könyvtár, pince, kamra). Szöveg nem jött hozzájuk. Ami átvehető:

- Egy fényforrás van, és csak az látszik jól, amit elér. A kép nagy része sötét marad.
- A háttér vízszintes, törött foltokból áll, a részlet a fényben sűrűsödik.
- Az alak két-három folt, az arca egyetlen világos folt.

Három további kép (The Plague Doctor of Wippra, szöveg nélkül):

- A figura a képmagasság negyede-harmada (nálunk most nagyjából az ötöde), kevés, nagy folttal. A testtartás mondja el, ki kicsoda.
- Meleg, törött barnák, és képenként egy élénkebb szín: rózsaszín ég, sárgászöld takaró.
- Minden tárgy használt és szabálytalan: egyenetlen deszka, lelógó ruha, szalma a padlón.

Metaphobia és Kathy Rain (szöveg nélkül, az elsőnél egy <3):

- A szobát sarokból látjuk: oldalfal, mennyezet, padló is van, nem csak egy szemközti fal.
- Egy fénypászma jelöli ki, hol történik valami. Az előtérben sötét, felismerhető tárgyak állnak.
- Minden falnak és asztalnak gazdája van: képek, lemezek, kabátok, telefon. A tárgyakból derül ki, ki lakik ott.
- Pöttyös átmenet a falon és a tetőn, éles forma a tárgyakon. Ezt a módszert kapta most az autóbelső.

Cats and the Other Lives (Virág: „nézd <3”) – a konyhához és a családhoz ez a legközelebbi minta:

- **Mindenki egy asztalnál ül**, van, aki háttal. A csillár csak az asztalt világítja meg, a szoba széle sötét. Arc nincs, a testtartás beszél.
- **A felnőtt árnyéka óriási a falon**, a gyerek kicsi, és lent van. Ötlet: otthon az árnyék mérete mutatja, milyen kedvében van, aki hazajött. Szöveg nélkül működik, és Bluem hangból meg árnyékból olvas.
- Mintás tapéta pöttyös fényeséssel, egyetlen erős fényforrás.
- Egy másik kép ugyanebből: idős nő fotelban, a tűz az egyetlen fény, körben trófeák. A falon lévő tárgyak nyomasztják a szobát, a nő mégsem csinál semmit.

Hét további kép (2026-12-25, szöveg nélkül: rózsaszín tál, város motorossal, alak a monitor előtt, színes autó az erdőben, naplemente a hegynél, tó, havas erdő). Ami közös bennük, és átvehető:

- **Képenként kevés szín.** Három-négy színcsalád, a legsötétebb szín lila vagy kék, sosem szürke vagy fekete. Egyetlen élénk szín viszi a képet (rózsaszín, sárga).
- **Az árnyék is színes:** a tál kék árnyéka, a felhők bordó alja.
- **A fényforrás körül pöttyös udvar van**, ami kifelé ritkul (az alak a monitor előtt). A konyhai lámpa fala is így fogy el.
- **A távolság lapos rétegekből áll:** minél messzebb van valami, annál halványabb és egyszínűbb. Részlet csak elöl van. Ez az autós tájhoz, az ovi udvarához és a panelsorhoz kell.
- **Az ég is szerepel:** nagy, rendes formájú felhők, pöttyös átmenet a színek között.
- A fák és bokrok széle szabálytalan, vízszintes tűcsomókból áll, nem kör alakú lomb.

Külső helyszínnél (ovi udvara, út, határ) ez a hét kép a minta, belső térnél a Cats and the Other Lives.

Még négy kép (2026-12-25, szöveg nélkül: robot portré, kilenc kis tárgy, zöld hajú nő portréja, sokkarú alak egy almával):

- **Közelkép arccal** (a nő): nagy, sima bőrfoltok három-négy árnyalatban, meleg árnyék, a fény csak az orron, a csuklón és a vállon csillan. A kéz az arcot támasztja, és a karral egy formát ad. A háttér ugyanabból a zöldből van, mint a haj egyik csíkja.
- **Egy szín, egy kivétel** (a sokkarú alak): az egész kép zöldesszürke, csak az alma narancs. Ezzel lehet szöveg nélkül megmutatni, mire kell figyelni. A fény köre a padlón pöttyösen, gyűrűkben fogy el.
- **Színes él a világos formán** (a robot): a megvilágított oldallal szemben rózsaszín és lila szegély választja el a hátteret, nem fekete kontúr.
- **Kis tárgyak:** egyszerű, azonnal felismerhető sziluett, két-három árnyalattal. A fekete körvonalat nem vesszük át (Virág: „durva kontúrokat soha sehol ne”).

További tizenöt kép (2026-12-25). Virág közben ezt írta: „legyen misztikusabb”, „a fák legyenek fák, ne buborékos felhős valamik”.

- **A misztikum mércéje a kacsás kép:** lilás sötét, elöl egy nagy, faragott, sötét tárgy, középen egyetlen világos, apró, hétköznapi dolog. Kevés hideg kék pont. Semmi nem magyarázza.
- **Óriás a város mögött** (rózsaszín ég): a hatalmas alak csak pöttyökből áll, lent egy pici család megy a bolt előtt, és nem néz oda. Nálunk: a sarki néni alakja a ködben, a nagy hal a Balatonban.
- **A pingvin:** négy szín, és a felnőttből csak a hasa és a lába látszik, mert a kicsi szemmagasságából nézzük. Otthoni és ovis közelképhez.
- **A sivatagi tornyok:** az előtér sötét sziklája keretezi a képet, a távoli dolgok egyetlen halvány színből vannak.
- **Mintás pulóver, ruha pöttyökkel** (a két vörös hajú alak, a két nyúl): a kötött minta két árnyalat sakktáblája. Nagyobb figurák ruhájához.
- **A szemüveges portré, a cica, az öltönyös ördög:** nagy, tiszta foltok, egy meleg háttérszín. Az ördögnél a tartás mond el mindent, nem az arc.
- **Fa:** törzs, elágazó ágak, és az ágvégeken apró, fekvő levélcsomók, köztük átlátszik az ég. Kör alakú lombfolt nincs.
- Amit nem veszünk át: harci kijelző, pontszámok, ablakkeretes „live stream” felületek, fekete körvonalas képek.
- **Gyárkémények** (lila ég): egyetlen szín a tájra, fekete tömbök, lassú, pöttyös füst. Ebből lett az ovi előtti ég.
- **Számos tábla** („csak simplán jó”, nem követelmény): négy szín, dupla keret, pöttyös fal. Kaputelefonhoz, lifthez.
- **Vulkán:** négy szín elég egy egész tájhoz; a kitörés csak ritkuló pöttyökből áll.
- **Róka kabátban:** két-három lapos folt az arcon, a gallér világos széle keretezi. Közelképekhez.
- **Arc közelről, oldalra néző szemekkel:** az érzést a tekintet iránya adja. Egy fénycsík az orron, egy árnyékfolt az arc szélén, a haj három barnából, hegyes tincsekben.
- **Sötét alak, csak a széle világít:** az arcból semmi nem látszik. Terv: papa és nagyi közelképe a bántó mondatnál így sötétül el, és ebben a körvonalban nő szarv.
- **Sárkányok a párás város fölött** (két kép): a hatalmas dolog csak egy árnyalattal sötétebb az égnél, elöl egy sötét domb és egy apró ember. Senki nem reagál rá. A néni ködalakja és a gyárkémények ezt követik.
- **Faház színes ég alatt:** az ég négy sávja egymásra rétegzett, kerek foltok; egyetlen meleg pont, az ablak.
- **Aggódó arc nagy szemekkel, felemás árnyékkal:** a szemöldök íve és az arcot átlósan kettévágó árnyék elég az érzéshez.
- **Paprika a deszkán:** egy fehér fénycsík, sakktáblás átmenet a sötétbe, a deszka erezete rövid, vízszintes vonásokból. Az uborkához és a konyhai közelképekhez.
- **Gombák sötétben:** csak a megvilágított oldal látszik, a szár elvész a feketében. Kis tárgyakhoz esti jelenetben.
- **Ló és lovas két színből, repedt oszlop:** a mozgást a körvonal adja; a repedés a felület formáját követi, nem lóg le róla.
- **Oszlop a lomb előtt:** a fény felőli oldal világos, a másik három lépésben sötétedik; a háttér lombja egyetlen sötét folt, csak a széle leveles.
- **Rönkház kopasz fák közt:** hideg, üres ég, a tető zsindelye szabálytalan, a fű széle az előtérben eltakarja a ház alját; a fák ága vékony és színes szürke. Országúti őszhöz.
- **Virágos rét:** a virágok közelről nagyok, távolabb egy-egy pötty; ettől mély a kép. Nyári tájhoz.
- **Oszlop pöttyös ég előtt, kapu:** az égen kétféle pöttyözés váltja egymást; a kapu sötét közepe viszi be a szemet. A kapu díszítése nem ide való.
- **Vörös lombos hegyoldal:** a levelek nagy, ferde foltok, vékony sötét ág tartja őket; mögötte három-négy kék hegysor. Az őszi úthoz.
- **Négy zöldből festett kép** (vízesés, borostyános kő, loboncos állat): kevés árnyalattal is olvasható, ha a legvilágosabb csak a lényegre kerül. Emlékképhez, álomhoz.
- **Kazettás magnó, régi számítógép:** ferde nézet, tömör lapok, pár kopott jel. Mintának a nyolcvanas évekbeli tárgyakhoz.
- **Virágdobó:** kinyújtott kar, széles terpesz, tömör sötét ruha pöttyös átmenettel, és egyetlen színes folt a kézben. Lendületes mozdulatokhoz.
- **Fekete arc világító szemmel, éjkék csillagok közt:** a fej csak körvonal, minden érzés a szemben van. Papa és nagyi elsötétülő közelképéhez.
- **Fátylas nő hideg fényben:** három szürkéskék az arcra, meleg szegély az állon. A haj egyetlen sötét tömb.
- **Fiú a mólón, hátulról:** nem látszik az arca, a görnyedt háta mesél. Mögötte a víz három foltos szélű színgyűrű. Balatonhoz.
- **Hintázó lány hosszú árnyékkal:** üres háttér, és az árnyék nagyobb, mint ő. Játszótérhez.
- **Kút mellett térdelő alak:** egyetlen szürkéből is olvasható, mert a hajlott hát íve tiszta.
- **Medence, autó orra, falióriás részletek:** két-három lapos szín, köztük egy sáv sakktábla; a tárgyat az árnyékos fele vágja ketté.
- **Gomolyfelhő ajtóval a dombon:** a felhő tömbje sok apró, éles szélű labda, balról fehér, jobbról lila. Az egyetlen fekete téglalap viszi el a képet. Nyári éghez, átcsúszáshoz.
- **Fekete ruhás lány őszi erdőben:** a sötét alak mögött minden halvány; a levelek nagy, laza foltok.
- **Hideg kék és lila tájak** (tíz kis kép): négy-hat szín, egyetlen meleg pont. A fű pár rövid vonás.
- **Billentyűzet, ufós torony, tükörben borotválkozó alak:** ferde nézet, ismétlődő elemek kis eltérésekkel. Tárgyakhoz.
- **Kopasz ág egyetlen vörös levéllel:** tört vonalú ág, felül szürke, alul barna. A lapos felhő alját csak pár vonal jelzi. Országúthoz.
- **Kétszínű legelő kerítéssel:** az égbolt egyenletes sakktábla, a felhők belőle kivágott tiszta foltok; az előtérben pár sötét fűcsomó ad mélységet.
- Nem veszünk át: kártyakeret, sebzésszöveg, képre írt idézet, márkanév, játékcím.

## Emberforma, 1. rész (Virág, 2026-12-25)

Két minta: a sapkás munkás, és a szélben álló, bő kabátos lány sziluettje.

- **Arány:** a munkás feje sapkával együtt nagyjából a magassága hetede, a válla és karja a magasság harmada, a két cipő közt közel a fele. Kis fej, széles váll, széles terpesz.
- **Háromnegyedből áll,** nem tiszta oldalnézetből: mindkét kar és mindkét láb látszik.
- **Ruha:** bő nadrág, ami a cipőn megtörik, két-három nagy ránc. A cipő nagy és nehéz.
- **A kéz** egy tömör folt, a kar vége, sosem külön darab.
- **Arc:** csak a sapka árnyéka és egy jel. **Sziluett:** a széllel szálló haj és a kabát alja mondja el, ki ő.
- **A mostaniak ehhez képest** (mért érték, a magassághoz): anyu álló alakja a vállánál 0,16, a munkás 0,31. A mi felnőttjeink túl keskenyek és túl oldalnézetiek. A következő figurakör ezt javítja, a 2. résszel együtt.

## Mérce és tanulságok (Virág, 2026-12-25)

- **A mérce a halasbódé távoli képe:** erős ellenfény, néhány nagy színfolt, tiszta sziluettek. „Az egész játék majd legyen ennyire erős.” Apu démonná válása is marad.
- **Hógömb, lámpás alak a fűben:** a kép nagy része majdnem fekete, egyetlen meleg fényfolt viszi. Estéhez, magányhoz.
- **Ősz hajú nő vörös virággal, kalóz csontváz, koponyát tartó kezek:** egy anyag három-négy lapos árnyalat, a kéz tényleg megfogja a tárgyat, az ujjak körbeérnek.
- **Erdő tavacskákkal:** minden tócsa egy másik világ. Átcsúszáshoz.
- **Fekete-fehér portré:** két szín is elég, ha az árnyék formája pontos.
- **Homokvárak:** csipkés tornyok, körülöttük laza homok. **Ásó:** lapos, hegyes lap, nyél, D fogantyú; sosem kalapácsszerű.
- **Puszta:** ménes és csikós oldalról, por, alacsony nap. A bokor lombcsomókból áll, nem egy gúla.

**Önellenőrzés minden új rajznál:** a végtag a testhez tartozik, a kéz fog; a tárgy a saját nevén felismerhető; a stílus egyezik a többi jelenettel; a forma mögött van logika (mi tartja, mire való); semmi nem lóg át a szomszéd felületre.

**Kisebbségi érzés, képben:** a többiek egymás felé fordulnak, a fény és a szín az ő oldalukon van, Bluem egy fél lépéssel a körön kívül áll, a szavak lyukasan érnek oda. Kiírva sehol.

- **Ívek (Virág, 2026-12-27):** ami a valóságban hajlik (autóablak sarka, kárpit széle, háttámla), az folyamatos ív, nem egymáshoz tört egyenes szakaszok.
- **Jelzés (Virág, 2026-12-27):** az aktiválható tárgy maga kap enyhe fényt a körvonalán belül; keret és udvar nincs.

## Fény, árnyék, tartás (Virág, 2026-12-29)

- A lámpák udvara és a vetett árnyék lehet sima, nem pixeles átmenet, ha visszafogottan keveredik a rajzzal. Új fénynél az eredeti mellé téve nézzük meg; arcot, feliratot nem éget ki.
- Ránézésre látszik, ki mit csinál. Aki beszélget, az valahová dől, mutat valamit, legyint; aki vár, az közben eszik, olvas, telefonál. A tartás előbb mesél, mint a buborék.
- Az állatok (krokodil, galamb, zsiráf) a tömeg részei: ugyanolyan komoly rajz, mint az embereké, és senki nem néz oda.

## Tanulságok a két átdolgozott figuracsomagból (2026-12-29)

Virág a mostani figurák két idegen átdolgozását küldte el. **Átvenni semmit nem szabad belőlük, csak tanulni** (Virág: a második „talán nagyon gyerekmesés”, „tök más stílus, de van személyisége”, a kis figurákon „színileg kurvajó” megoldásokkal).

- **Az árnyék színt vált, nem csak sötétedik.** Zöld kabáté a mélykék-zöld, rózsaszíné a bíbor, a piros pulóveré a lilás bordó, a kék ruháé az ultramarin. Nálunk az árnyék ugyanaz a szín, feketével keverve, ettől tompa.
- **A fény is színt vált:** a kék ruha világosa zöldes, a farmeré lilás. A világos oldal nagy, összefüggő folt, nem egy képpontnyi csík.
- **A közelebbi kar világosabb a törzsnél.** Ettől válik le a testről vonal nélkül is. Nálunk a kar és a törzs egyszínű, csak egy sötét csík van köztük.
- **A bőr árnyéka meleg vörös, de csak a távolabbi karon és lábon,** kevés helyen. Ha mindenhol ott van, leégettnek látszik.
- **A fejforma egyénít.** Kontyos, félrefésült, lenyírt, kalapos fej egyetlen foltból is más ember. Ehhez nem kell nagyobb fej.
- **Kevés szín elég:** a színesebb hatás figuránként 24–29 színből kijön; a több mint száz szín szemcsés.

**Ami nem a mienk:** nagy, gömbölyű fej; kiugró, egy képpontos orr és piros száj (a kis figuráknak nincs arca); egyforma, párnás váll és külön csőként lógó kar; minden alakon ugyanaz a tartás; rövid haj Bluemen; a rózsaszín nadrág bőrszínűnek látszó hátsó lába.

## Snittek és séták (Virág, 2026-12-29)

- **Mozisabb snitt:** a kocsi közelképei és a poszterfiú a minta. 160×90 képpont háromszorosan, nagy lapos foltok, kevés tónus, 2–6 mp, utána vissza a játékba. Mindig olyat mutat, ami a jelenetben ott van.
- **Emlékek összekötése:** Bluem sétál, és valami eltakarja (oszlop, plakát, busz). Mire előjön, más korú, és más helyen jár. Nincs áttűnés, a két hely egymás mellett áll egy világban. Az oszlop oda- és visszafelé ugyanaz.

## Lomb és utazás (Virág, 2026-12-30)

- **Fa, bokor:** nem egyforma gombócok. Az ágak végén különböző nagyságú levélcsomók ülnek, hátul sötétebbek, a napos oldalon világosabbak; a körvonal szabálytalan, itt-ott átlátszik az ég, és látszanak az ágak. A bokor a földnél több szárból indul. Minta: a diófa az utcán.
- **Utazás:** az út maga az átmenet. A jármű a helyén marad, a táj több rétegben, különböző sebességgel megy mögötte, közben lassan változik a napszak, és az új hely beúszik a kép széléről. Minta: `hazaut.gd`.
- **Útjelző:** nyíl alakú tábla, a valódi irányba mutat.

## A kisváros képe (Virág fotói, 2026-12-30)

A város valódi nevét sehol nem írjuk le; a játékban Seagarden. A képek nem kerülnek a repóba.

- **Főutca:** enyhén kanyarodó, szűk utca, zárt sorban egy-két emeletes régi házakkal. Vajsárga, okker, mályvapiros, halványzöld homlokzat, fehér ablakkeret, a sarkokon kis torony vagy zárt erkély, téglavörös tetők. A földszinten boltok, ponyvák, kandeláber muskátlis kosárral.
- **Háttér:** az utca végén a templom két egyforma tornya, zöldesszürke, hagymás, órás sisakkal. Ez a város sziluettje, messziről is erről lehet megismerni.
- **Tér és kastély:** széles, üres, kövezett tér; fehér, U alakú kastély vörös manzárdtetővel, előtte nagy gesztenyefák.
- **Áruház (a tipográfia mintája):** a hatvanas-hetvenes évekből való, bordás alumíniumdoboz egy üvegezett földszint fölött, emeleti ablaksávval. A felirat fele hatalmas kezdőbetűs folyóírás, a másik fele széles, csíkos nyomtatott nagybetű, és este fehéren és rózsaszínen világít. Lent sárgán kivilágított, festett kirakat. A játékban a folyóírásos rész „Seagarden”, a nyomtatott „ÁRUHÁZ”.
- **Két kor:** a gyerekkorban működik, este ragyog; a jelenben kopott, a betűk sötétek, a földszinten vegyes üzletek.

**További részletek (Virág második képsora, 2026-12-30; mind referencia, utca-, cég- és személynév nélkül):**

- **Boltíves átjáró:** fehér ház alatt széles, sárgára festett, több ívből álló kapualj, középen egyetlen lámpa. A tér napos, bent árnyék van, a túloldalon keskeny bolti utca és egymás mögött lógó kis cégérek. Kész átmenet két hely vagy két kor között: Bluem átmegy alatta, és máshol jön ki, vágás nélkül.
- **Főtér:** sárgás kőlap, lépcsős talapzatú kút szoborral, zöld kandeláberek virággal. Körben sárga, rózsaszín, mályva és nyers téglás ház, zöld ablakkeret, zöld spaletta, piros ponyva. A kéttornyú templom szemből: homokszínű kő, oromzat, magas, sötétzöld órás sisakok.
- **Lakótelep:** négyemeletes, homokszínű panel, látszó illesztésekkel; a lépcsőház függőleges üvegsávja a ház közepén; vegyes ablakok, kevés erkély, lapos tetőn kis kémények. Előtte kopár nyírfák, füves sáv, sorban parkoló autók, betonoszlop egymásra kötözött plakátokkal, biciklis.
- **Szocreál főút:** négyemeletes, homokszínű ház beugró erkélyekkel, muskátlival, a földszinten végig üzletsor egyetlen cégérsávval. Sárga városi busz, fehér távolsági busz, régi kis autók, foltozott aszfalt, frissen festett sávok, borult ég.
- **Városhatár-tábla:** nagy, fehér lap több lábon, három nyelven köszönt, alatta testvérvárosok címerrel és zászlóval. A játékban csak Seagarden lehet rajta, kitalált testvérvárosokkal.
- **Fürdő:** hosszú, alacsony, modern épület lapos tetővel, üvegfallal, kopár park szélén, ködös, szürke időben. Bent ferde, fehér mozaikos oszlopok, vörösesbarna fagerendás mennyezet, kerek, csempézett szélű medencék, kis íves híd, sárga fal, nagy üvegtáblák; este sötét, csak a víz világít. **Bluem gimis korában épült meg (Virág, 2026-12-30); addig uszoda volt, máshol.** Gyerekkori jelenetben tehát nem szerepelhet.
- **Udvar a régi falnál:** fehérre meszelt, zárt udvar; kerek saroktorony, amely tölcséresen szűkülve ül egy vaskos kőoszlopon, a párkány alatt sötét, festett mintasor. Mély, árnyékos boltívek, macskakő, meredek barna cseréptető, mögötte a templom két sisakja. Cukrászda piros-fehér napernyőkkel és fehér, csipkés vasszékekkel.
- **A régi uszoda (Bluem gyerekkora, a fürdő előtt; Virág, 2026-12-30):** hosszú csarnok, a teteje egyetlen, csúcsos ívű, világosszürke héj, majdnem a földig ér. A vége teljes magasságban osztott üvegfal, kékes üveggel. Oldalt alacsony ablaksáv, előtte sorban kifelé dőlő támaszok, a tetőgerincen kis szellőzők. Füves domboldalban ül, mögötte sűrű fák, előtte aszfaltút. A héj alja vékony okkersárga szegély, alatta sötétbarna, ferde fa támaszok az ablakok közt, legalul szürke betonlábak ritmusa. **Belül:** hatalmas, csúcsíves fahajó: széles ívek egymás után, köztük ferdén rakott, sötét deszkázat, a gerincen egy sor kis lámpa vagy szellőző, két oldalt alacsony ablaksáv, a végén a világos üvegfal; a medence szélén pár lépcső. (A belső kép az építkezésről van: a kész medence színe, az öltöző, a feliratok ismeretlenek, ezeket kérdezni kell.) 1981-től 2003-ig működött, vagyis Bluem egész gyerekkorában.
- **A régi strandfürdő (Virág, 2026-12-30; név nélkül):** három állapotban ismerjük, ugyanabból a nézetből.
  - *Fénykor (régi képeslap, fekete-fehér fotók):* fehér, szimmetrikus épület sötét, erdős domboldal előtt. Középen sátortetős pavilon három íves üvegajtóval és terasszal, kétoldalt hosszú, oszlopos kabinsor, a tetején sétány korláttal; cserepes pálmák, muskátli, napernyő. A nagy medencét keskeny betonstég osztja ketté, azon állnak és sétálnak az emberek.
  - *A bejárat az utca felől:* alacsony, vörös ház fehér pillérekkel, félköríves ablak a kapu fölött, régi, domború betűs STRANDFÜRDŐ felirat és egy ferdén kiálló kék-fehér STRAND tábla.
  - *Rom (a jelen):* üres, repedt medence, benne bokrok és autógumik; hámló sárga fal, törött íves üvegek, zöld ajtótok, rozsdás korlát; a büfé falán kézzel festett figurák, egy szakács és „pizzarendelés itt”. A sárga kerítésfal repedésében borostyán.
  - *Mikor (Virág, 2026-12-30, emlékezetből, nem biztos):* Bluem nagyjából 14–15 éves koráig lehetett ott úszni; az utolsó években a bontás miatt már talán nem. A hivatalos bezárás egy keresési találat szerint 2003. 
  - *Emlék (Virág, 2026-12-30):* a régi alkotótábor strandolásai itt voltak. A medence alján már jött föl a máz, és sértette a lábakat: az okosak strandcipőt húztak, a többiek nem törődtek vele, mert fitt gyerekek voltak és vagányak. A játékban ez csak látszik: van, aki cipőben megy a vízbe, van, aki mezítláb; senki nem magyarázza.
- **A könyvtár (Virág, 2026-12-30):** a kastélyban van. *Raktárszoba:* padlótól mennyezetig könyv, egymásba nyíló termek, sötét ajtókeretek egymás mögött, a végén sárga fény. *Olvasóterem:* festett boltozat, aranyozott oszlopfők, nagy csillár, íves könyvszekrény, fölötte feszület; hosszú asztalok, zöld kárpitos székek, kis tulipánburás lámpák, a szőnyegen kötélkorlát. *Hangulatnak egy régi iskolai szertár:* döntött padok, üveges szekrények, a szekrény tetején kitömött, széttárt szárnyú madár.
- **További core memory helyszínek (Virág, 2026-12-30):** táncpróbák, alkotótábor, mozi. A részleteket kérdezni kell, kitalálni nem.
- **A művelődési ház (Virág, 2026-12-30; név nélkül):** kétszintes, sima fehér doboz, sűrű függőleges bordákkal. *Régen:* terrakotta-rózsaszín bordák, keskeny ablakok csúcsos kerettel, nyitott oszlopsor az üvegajtók előtt, széles, lapos lépcső, kovácsoltvas korlát, piros felirat, az oszlopok mögött plakátvitrin. *Ma:* szürke bordák, sarki üveg előtető, spirálra nyírt bokrok. Ugyanaz az épület két korban, csak az egyikből kimosták a színt. Mindhárom itt volt: a táncpróbák, az alkotótábor, és a tábor idején a mozi (Virág, 2026-12-30). A rendes mozi máshol volt; képet küld róla, addig nem találunk ki semmit. Hangulatnak egy blogcikk címe: „az elmúlás szele 2”.
- **A kisváros széle, télvégi napfényben (Virág, 2026-12-30; egy utazóblog képei, név nélkül):** üres körforgalom, a közepén nagy kő, rajta ferdén nekidöntött, festett városnévtábla, alacsony kőperem, boróka és levendula. Panzió: mély, piros cseréptető, félkör alakú padlásablakok, íves barna üvegajtók, faragott fakonzolok, ovális, kézzel festett cégér; fent ferde falú, halványzöld folyosó, műszőnyeg, narancsbarna ajtó, rajta szám. Barackszínű panelek végig üveg lépcsőházzal, köztük fű és egy magányos fenyő. Parkban emlékkő, fatetős tábla régi képeslapokkal, kopjafa. Kórház: rózsaszín, hosszú, íves közép, gömbre nyírt, kopasz fák előtte.
  - A blog hangja is tanulság: szárazon sorolja, mi hol van („lent étterem is található, elég olcsó és jó nagy adagot adtak”), és ettől ül rá az egészre az elmúlás. A szövegét nem vesszük át.
- **A belváros közelebbről (Virág, 2026-12-30; ugyanaz az utazóblog, név nélkül):** *Főtéri templom:* karcsú homlokzat, két szorosan mellé simuló torony, fekete sisak, benne az óra; oromzat fölött lépcsős attika füzérrel, a tetején szobor két angyalkával. *Kút:* korsós lány patinás tálon, egyik karja a feje fölött, a korsó a csípőjénél. *Másik, kéttornyos kőtemplom* kopasz faágak között, ellenfényben, előtte mellszobrok és oszlopon kiterjesztett szárnyú madár. *Belváros széle:* négyemeletes, erkélyes blokk közvetlenül a barokk utca mellett; keskeny utca hámló sárga házzal, szürke ablakkeretekkel. *Piac napközben:* üres, rácsos standok fűrészfogas, piros-szürke tetővel, zárt faházas ajándékbolt, egy melegítős ember megy át előtte.
- **A tér és a „majdnem sétálóutca” (Virág, 2026-12-30):** mély narancssárga, emeletes ház hullámos, régi cseréptetővel, két szemöldökablakkal; kőkeretes, íves kapualj, zöld ajtók, fölöttük kis vaskorlátos erkélyek, a lábazaton lehullott vakolat, a falon egy régi felirat halvány nyoma. Előtte világos kőburkolat, kockakövek, félgömb alakú pollerek. Körben színes, alacsony házsor, köztük egy-egy mai, hegyes tetejű bankfiók.
- **A földalatti színház (Virág, 2026-12-30; név nélkül):** az utcán csak egy kis kőbódé látszik, durva, sárgásszürke terméskőből, piros deszkaajtóval, lapos betontetővel, oldalt piros plakátszekrény és postaláda; a tetején túl nagy narancssárga tábla, kék, íves betűkkel, kerek képpel. Alatta pince van. Virág szerint régen „valami katakomba” volt; a kilencvenes években és a kétezres évek elején pincesöröző, egy hajófajta nevével (a nevet Virág megerősítette, 2026-12-30; az évek egy keresős MI-től vannak, nem biztosak). A színház egy keresési találat szerint 2005-ben költözött be. A játékban kitalált, tengeri nevet kaphat. Hogy ő mit csinált ott, nem tudjuk; kérdezni kell, nem kitalálni.
- **A tér széle (Virág, 2026-12-30):** világos kőkockák sorban a burkolaton, borult ég, háromszintes, lapos iroda- vagy bolthomlokzat a régi házsor mellett, kettős karú lámpák.
- **Szobrok rossz helyen (Virág, 2026-12-30; „borzalmas ez a város, nem???? XD”):** mozgalmas barokk szentszobor faragott kőkorláttal egy sima, zöldessárga blokk tűzfala előtt, mellette parkolótábla. Régi zománc utcatábla: fehér alap, vékony piros keret, kék, keskeny betűk; alatta műemléktábla, az alatt egy üres vaspánt, amelyről valami hiányzik. Parkban szögletes, kardos kőalak zászlórúddal, két oldalán sötét, összezárt tuják. Az emléktábla szerint ezt az emlékművet a háború után eltávolították, és 2000-ben állították föl újra: Bluem kisgyerekkorában nem volt ott. A politikai szöveget nem vesszük át.
  - Tanulság: a díszes és a sivár közvetlenül egymás mellett áll, és senki nem nézi meg.
- **A liget (Virág, 2026-12-30):** magas, kopasz platánok és vadgesztenyék ritkásan, barna fű, kitaposott földút, egy pad, mellette betonjárda és alacsony, omló fal. A szélén fehérre meszelt fal, fölötte drótkerítés, mögötte lovas szobor, előtte egy sárga főútvonaltábla, pont a szobor közepén.
- **A művelődési ház kertje (Virág, 2026-12-30):** kopott füves tér, benne szétszórva kis absztrakt fémszobrok betonkockákon: egy fehér, átlyukasztott korong rozsdafoltokkal, egy piros, egy kék, egy magas fehér. Mögöttük, ugyanabban a sorban, sárga és kék szelektív kukák, és távolról nem dönthető el, melyik a szobor. A bloggernek ez a felirata: „Kérem szépen, ezek a Kompozíciók.” Bluem ezek mellett járt táncpróbára és az alkotótáborba.
- **A színházliget szobrai (Virág, 2026-12-30: „lehangoló szocreál szobrok, és semmi kertépítés”):** nagy, üres, barna fű, rajta rendszer nélkül, egymástól messze, bokor, virágágy és pad nélkül: hátradőlve ülő, vaskos kőalak, előtte letört betondarab narancssárga festékcsíkkal; bronz mellszobrok sápadt kőtalapzaton, rajtuk zöld lefolyás és filctollas firka; köpenyes, kalapos bronzalak hosszú evezővel vagy rúddal és egy könyvvel. A táblákon a szobrász neve nagy, az ábrázolt emberé alatta kicsi. Háttérben villanyszekrény, kerítés, kukák. Színek: fakó barna, szürke, piszkosfehér. A nevek nem kerülnek be.
  - Még két szobor onnan: két táncoló kőnő lepelben, az egyik szemből, koronával, a másik háttal, lobogó hajjal, likacsos, mállott kő; és egy szakállas férfi fekete mellszobra, ruha nélkül, kidolgozott mellkassal, karok nélkül. A fiatal fák tövében kis kőtáblák, mint a sírkövek. Hátul zászlórudak és tujafal. A táncoló nők a táncpróbához vezető úton állhatnának; hogy mit jelentenek, semmi nem mondja ki.
- **A művelődési ház mellett (Virág, 2026-12-30):** a lépcső teraszra visz, elég széles egy egész közönségnek. Szemben íves kapu, amely sehová nem vezet, alacsony boltív, oszlopsor korlát nélkül, terméskő fal borostyánnal, elterülő boróka, és egy visszavágott, csupasz rózsaágyás.
- **Szobrok, malom, strand belülről, macskaköves udvar (Virág, 2026-12-30; ugyanaz az utazóblog, nevek nélkül):**
  - *Gyászoló nők, háromszor:* egy ülő bronzasszony üres öllel, kitárt kézzel, frissen rakott díszkövön; három kendős nő összebújva, arcukat a kezükbe temetve, a sehová nem vezető ív alatt; kicsit arrébb kettétört, három fejes, régi sírkő, amelyet cementtel raktak össze.
  - *Vízimalom:* magas, piros cseréptetős, vakolatlan alsó szintű ház, borostyán, üres padlásablakok, rozsdás rács, mögötte átlátni a túloldalra. Mellette fehér ház cserépsapkás, rácsos kerítésfallal.
  - *A strand belülről, betört ablakon át:* hámló fehér ablakkeret, üres pénztártér, rózsaszín-kék lábazatú pult, vaskorlát, íves ablakok, mögöttük a világos kert; egy sarokban sötétkék, hullámos szélű festés maradéka. Az utcán megmaradt a STRAND tábla, a buszmegálló és az üres plakáttartók.
  - *Tűzfalreklám:* kifakult, szürkészöld, ferde sáv, benne vastag, kerek, dőlt kisbetűk, foltokban lekopva. Tipográfiának minta: egy kitalált márka rég megszűnt hirdetése.
  - *Udvar a sárga ház kapualja mögött:* a sötét boltív alól macskaköves, fehér, árkádos udvar nyílik, falikarok, sarokra ültetett kerek torony, az eresz alatt vörös, festett mintasor, zöld ablakkeretek, fa külső lépcső, egy nagy, csonkolt fa.
  - Az udvar az átjáró párja lehet: kis, sötét kapualj, és mögötte egyszer csak valami tényleg szép, amit rendben is tartanak.
- **A mozi, nagyjából a jelenben (Virág, 2026-12-30):** nagy, sima, krémszínű homlokzat, lépcsősen magasodó közép, rajta három kerek ablak, kétoldalt kis szögletes ablakok párkánnyal; szürke, keskeny MOZI betűk, a nagy falhoz képest kicsik. Lent végig üveg előtető, alatta meleg sárga ajtók, oldalt plakátvitrin; előtte sűrűn parkoló autók, naplemente után. Este ez az egyik hely, ahol ég a fény. A 2017-es kép; hogy Bluem gyerekkorában milyen volt kívül és belül, nem tudjuk, kérdezni kell.
- **Este a téren (Virág, 2026-12-30):** a templomot alulról narancssárga reflektor világítja, a tornyok sisakja a fekete égbe vész, a lámpák kis narancs pontok, az összecsukott napernyők fehér oszlopok. A sétálóutca esti templomán ez már így van.
- **A városi tévé (Virág, 2026-12-30; név nélkül):** egyetlen üvegajtó egy rózsaszín ház oldalán, kék, kockaszerű embléma, félig leeresztett reluxa, fölötte piros csőrács. Az egész tévé egy ajtó.
- **Éjszaka a belvárosban (Virág, 2026-12-30):** sötétszürke házsor, és egyetlen hely van nyitva, egy cukrászda: három magas, meleg sárga ajtónyílás. A kastély szemből, messziről: U alakú, tompa sárgán megvilágítva, két magányos lámpa között, előtte üres, vörösesbarna tér és egy sor kőkocka. Tanulság: a fekete kép nagy részén nincs semmi, a fény kevés és messze van.
- **Buszállomás és bolti utca délelőtt (Virág, 2026-12-30; nevek nélkül):**
  - *Hajnali indulás:* alacsony, szürke váróépület, törött betonperem, faragott fakorlát, fehér busz bekapcsolt lámpával, mögötte alacsony nap.
  - *Állomás:* nagy barna fű, fehér-kék buszok, lámpaoszlopok, magányos padok, kitaposott ösvény keresztben a parkon.
  - *Kijelző:* két kék tábla egymás mellett, zöld pontmátrix. Ugyanabban a teremben az egyik 23, a másik 24 fokot mutat; a hosszú állomásnevek vége levágva; az érkező járatok közt egy, amelyik ugyanerről az állomásról jön. Szárazon, magyarázat nélkül átvehető, kitalált nevekkel.
  - *Pénztárak:* két fehér műanyag ablak, 2-es és 3-as, zöld táblácskával, mindkettő besötétítve, körülöttük tele A4-es lapokkal.
  - *Bolti utca:* sárga házsor, lakattal lezárt söröző, zöld ponyva, faládás növények, kovácsoltvas lámpák, messze az áruház fehér doboza az utca végén.
  - *Járókelő:* rövid, szőke haj, fehér steppelt dzseki, bordó alj, fekete harisnya, magas sarkú, nagy fekete táska, siet. A sétálóutca mai felére való típus; senkit nem rajzolunk le fotó után, és a játék nem nevet rajta.
- **Tűzoltóság, panel, körforgalom, iskola (Virág, 2026-12-30; nevek nélkül):**
  - *Fej az oszlopon:* csak egy bronzfej, váll nélkül, magas, karcsú kőoszlop tetején, derékmagasságban nemzetiszín szalag; két faláda, mindegyikben egy kis papírzászló, körben elterülő boróka és lecsüngő ágú fa, mellette az áruház üvegfala.
  - *Tűzoltóság:* három sáv egymás fölött (tégla, halványzöld, foltosan lekopott barack), három piros kapu, kicsi piros betűk, előtte kőtűzoltó, aki határozottan elmutat valahová, a kapukkal ellentétes irányba.
  - *Panel:* négyemeletes, nyeregtetővel, mustársárga erkélyek kis zöld napellenzőkkel, lent végig garázsajtók. A lakótelephez ez is minta.
  - *Körforgalom:* rózsaszín kő, a tetején kovácsolt korona, amelynek a pántjai rácsorognak a kőre.
  - *Iskola:* hosszú, halványzöld, kétemeletes, régi épület, íves ablakok sorban, piros cseréptető, a közepén tornyos bejárat. Hogy Bluem ide járt-e, kérdezni kell.
- **A víztorony (Virág, 2026-12-30: „ettől a víztoronytól szabályosan rettegtem kiskoromban”):** vaskos henger alakú törzs, rajta szélesebb, fehéresszürke, bordás, felfelé kissé kiszélesedő tartály, a tetején antennák, mint a rövid szőrszálak. Alacsony cseréptetők mögül emelkedik ki, az utca végén, és mindig ott van. Halványzöld, háromszintes házsor kis erkélyekkel, elöl gömbkoronájú fa.
  - *Pontosabban, több kép alapján (Virág, 2026-12-30):* fölfelé enyhén szélesedő, foltos betontörzs, rajta jóval szélesebb, világosszürke tartály, amely fölfelé szintén tágul. **A tartály alja alulról nézve sötét, sugárirányú bordák gyűrűje, mint egy kopoltyú vagy egy nyitott száj.** A palástján két csoportban három-három keskeny, függőleges ablakrés, egy függőleges sötét csík, a peremén körben antennák, középen piros-fehér rácsos árboc. Földszintes kertes házak fölött áll, közvetlenül az udvarok végében, több házmagasnyira. Belül csigalépcső, a mélybe látni rajta. Régi képeken épülés közben: állványzattal, daruval a tetején, még fenyegetőbb.
  - Rajzhoz: messziről a gomba-sziluett és a sötét gallér a lényeg; közelről, alulról nézve a bordák.
  - Megélt félelem, a játékba való. Napfényben, tiszta égen ijesztő, nem éjjel. Hogy mitől félt pontosan (a magasságtól, a hangjától, attól, hogy nézi vagy hogy ledől), kérdezni kell, nem kitalálni.
- **Üzletdoboz és emlékpark (Virág, 2026-12-30; nevek nélkül):**
  - *Üzletdoboz a város szélén:* egyetlen hosszú, fehér, ablaktalan doboz, az oldalán egymás mellett óriási cégtáblák, előtte nagy üres föld, kitaposott ösvénnyel a bejáratig; két ember gyalogol. A mai Seagarden széléhez, csak kitalált márkákkal.
  - *Emlékpark („egy park, amiben alig vannak tehát fák???? XD”):* felszámolt temető helyén. A leírás szerint térképet formáz, az utak folyók, a fák városok; a helyszínen ebből csak ritkás fák és fű látszik. Faragott faoszlopok sorban, betontalapzaton, elöl egy üres talapzat két kiálló vasalattal. Tanulság: a terv csak a tábláról és felülről érthető. A politikai jelentése nem kerül be.
  - *Ugyanott közelebbről:* ovális fatáblák karón, a fűben, tájegységek nevével; mögöttük családi házak, kukás pad, egy magában álló faragott kapu kerítés nélkül. Három méter magas földhalom széles betonlépcsővel, a tetején szobor, közvetlenül mögötte valakinek a rózsaszín háza. Az oszlopok a kétezres évekből valók, Bluem gyerekkorában nem álltak. Nevek és jelképek nem kerülnek be; átvehető a halom a lépcsővel és a kapu, amely mellett bárhol el lehet menni.
  - *Átvehető jelenetkép:* domb tetején faragott király, a palástján filctollas firka. Faragott, szárnyas kapu; alatta tiszta kavicsos út, mellette a fűben kitaposott ösvény, mindenki azon jár. Üres beton virágtartó. Lásd a politikáról szóló szabályt a CLAUDE.md-ben. Az oszlopok 2003 körüliek (Bluem 19), a tábla 2010-es (Bluem 26): leghamarabb a 26 éves vonatos hazaútnál lehet kész az egész, gyerekkorban nincs ott.
- **A húsüzem (Virág, 2026-12-30; név nélkül):** az alacsony kertes házak utcája végén egyszer csak ott az üzem: halványzöld, magas épület fehér táblákkal befoltozott ablakokkal, vastag csövek a tető magasságában, vörös téglakémény, létrák, hosszú hullámlemez fal, amelyen nem látni át. Ember nincs a képen.
  - *Ötlet:* a morajlásnak („mintha erőmű lenne a település határában”) lehet ilyen háttere: a csövek a házak fölött, a hang a fal mögül. Hogy mi az, nem mondja meg semmi. Döntés nincs róla.
  - Virág először azt írta, sosem járt ott, aztán pontosított: „sétáltam erre is” (2026-12-30). Tehát ismerős környék, ahol elmegy az ember; konkrét emlék nincs hozzá, az üzemben nem járt. Átmenő utca lehet, önálló jelenet nem.
- **Az üzem környéke (Virág, 2026-12-30; nevek nélkül):**
  - *Hosszú romház a buszmegállónál:* földszintes, sárga, rózsaszín ablakkeretekkel, sávokban lejött vakolat, alatta tégla; az első ablak friss forgácslappal lezárva, a többi rács mögött, a sor a távolba fut. A járdán világosabb, foltozott csík.
  - *Üzembejárat:* ablaktalan, fehér hullámlemez fal, rajta nagy, kétrészes, ovális embléma folyóírással; bordó lábazat, előtte levágott ágú platán.
  - *Fasor:* egyemeletes, hosszú sárga ház rózsaszín lábazattal, előtte sűrű, kopasz fasor, egy járókelő piros szatyorral.
  - *Volt tejbolt:* fehér fal, sárga keretezés, bordó lábazat és kétszárnyú ajtó, két ablak belülről lefehérítve, rajtuk ottmaradt kék tehenes matricák. Cégér nincs, csak ezekből derül ki, mi volt.
  - *Befalazott épület:* kétemeletes, bézs, minden nagy ablaka befalazva, egy-két helyen kilátszik a tégla; előtte csonkolt fa és ferde villanyoszlopok.
- **Régi gyár, vasúti átjáró, állomás (Virág, 2026-12-30; nevek nélkül):**
  - *Gyár a résen át:* rozsdás gerendák és szögesdrót közt belátni: magas téglakémény abroncsokkal, a teteje piros-fehér, rajta antennák; betonmederben patak, kis híd korláttal, sárga csövek keretként átvezetve, üres épületek.
  - *Textilgyár:* mályvarózsaszín homlokzat, félig betéglázott ablakok, tuják. A felirat vastag, talpas, vadnyugatias, különálló világosszürke betűkből áll, árnyékot vetnek a falra. Tipográfiának az egyik legjobb minta az egész sorozatból.
  - *Átjáró:* nyitott, égnek álló piros-fehér sorompók, zöld rácsos lámpaoszlopok, kétszintes fehér őrház piros erkéllyel, rajta az állomás névtáblája, fehér léckerítés.
  - *Ütközőbak:* a vágány fűben ér véget egy kopott, fekete-sárga baknál, közvetlenül az út mellett; mögötte egyenesen az állomásig látni.
  - *Állomás:* rozsdás vízdaru, széles, üres vágánymező, alacsony házak, egyetlen piros-sárga motorkocsi. A blog szerint a járatot megszüntették, majd 2010-ben napi három pár vonattal újraindították.
  - *Hova való:* a 26 éves Bluem vonatos hazaérkezéséhez (apu itt várja kocsival), Seagarden névtáblával. A vasúttársaság neve, színe és szignálja nem kerül be.
  - *Az állomás belülről (Virág, 2026-12-30):* sárgára márványozott fal, fehér lécpadok öntöttvas karfával, rácsos, üres árusablak, fölötte ép kék tábla: „Ajándék, Dohányáru”; parafatábla két papírral. A „Büfé, Étterem” tábla is kint van, mögötte sötét, üres helyiség, fali óra, színes, törtcsempés mozaikcsík és mozaikoszlop, a pulton régi italplakátok. Kék indulótábla három nyelvű fejléccel, a sorok fele üres; sárga nyomtatott menetrend.
  - *Peron és parkoló:* térköves peron, kék névtábla vasoszlopon, tuja faládában, a motorkocsi az ütközőbaknál; a parkolóban a kétezres évek kisautói, mögötte tornyos, sárga ház. Kihalt környék, csak gyerekek hangja a túloldalról és az aluljáróból.
  - *Raktár:* hosszú, alacsony, palatetős teherraktár, farönkök, elöl hullámos tetejű, kivágott mintás betonkerítés, tüskés hajtások.
  - Tanulság: a táblák épek és tiszták, csak az nincs meg, amit hirdetnek.
  - *Az állomás mellett (Virág, 2026-12-30):* málló, vörös-fehér téglafal, mögötte kopasz gyümölcsfák, kis fehér templom hagymás, cserépsapkás toronnyal, mellette kőből rakott, ablaktalan építmény, tetején ferdén levágott, fehér, íves toronnyal, mint egy kémény vagy hajókürtő. Távoli sziluettnek jó a kisállomás mögé.
- **Az új strand, a termál kívülről (Virág, 2026-12-30; gimis korában épült):** hosszú, alacsony, vízszintes épület, lapos tető barna szegéllyel, fehér és üveg mezők váltakozva, középen sárga tömb egy kerek ablakkal, sárga oszlopos üvegbejárat. Előtte nagy térköves tér, hosszú sorokban csigavonalú biciklitárolók, szinte mind üres. Rendezett, tiszta, modern; a régi strand hámló, vörös épületének párja.
  - *A termál hátulról, télen:* négyszintes, csupasz, foltos betontorony, amelyből kék, narancs és zöld csúszdacsövek tekerednek ki; körülötte sárga fű, drótkerítés, zárt zöld kapu, két szemeteskonténer. A strand szezonon kívül, a kerítésen kívülről nézve.
  - *Virág a termálról (2026-12-30):* „egyszer-kétszer voltam, szokásos magyar termálvibe, 0 hangulat, pár gyúrós forma, szokásos családok a váratlan kiadások terhe alatt, a régi barokk strandfürdő különleges napozóslelátó hangulata és a régi sztorik nélkül”. Tehát a kettő nem egyenrangú: a régi strand a core memory (napozólelátó, sztorik), a termál legfeljebb rövid ellenpont. A gyúrósok és a családok a szokott, nem gonosz módon: hallott foszlány az árakról, a belépőről, a lángosról.
- **Festett szurkolói fal (Virág, 2026-12-30; nevek nélkül):** fehér épület oldalán kifakult, piros, festett tábla, fehér talpas betűkkel, labdás emblémával és bagolyforma címerrel; a szponzor nevét az emblémában egy ferde, barna téglalappal lefestették, a többit meghagyták. Átvehető kitalált csapattal: biztató jelmondat, benne egy kitakart név.
- **Nagy park patakkal (Virág, 2026-12-30; név nélkül; a park és a patak is fontos hely Virágnak, hogy miért, azt még nem mondta el):** ritkás, magas fák, sárga fű, halvány kavicsút hosszú faárnyékokkal; két összenőtt törzs elöl. Ívelt, narancsbarna fahíd X-mintás korláttal, kőfalú hídfők, keskeny patak. Napos, nyugodt, sétálnak benne. Jó minta a ház melletti parkhoz és a hosszú kutyasétához: az árnyékok keresztben az úton adják a távolságot.
  - ***A patak fontos* (Virág, 2026-12-30: „ez … fontos”).** Hogy miért, még nem tudjuk; ne találjuk ki, és ne használjuk el háttérnek. Képe: keskeny, lassú, zöldesszürke víz, amely nyílegyenesen tart hátra, két meredek part vastag barna avarral, ferdén belógó ágak, a túloldalon házak a fák közt; egy helyen egy lehajló fa boltívet hajt fölé, a vízben az ég tükröződik.
  - *A hídról nézve:* elöl a korlát szürke, repedezett gerendája, rajta kifakult zöld és piros filces írások; alatta a patak, a part vastag avarral, a vízen fatörzsek árnyéka fekszik keresztben, a napos csíkban csillog.
  - *A platán:* a park közepén egyetlen hatalmas, öreg, világos törzsű fa, csomós, dagadt tővel és alacsonyan, vízszintesen kinyúló ágakkal; körülötte vékony, egyforma fák, padok. Messziről is fölismerhető forma.
  - *A kastély a parkból:* ellenfényben, a kopasz fák mögött halványan, szinte csak világos folt az ablaksorokkal, enyhe dombon. Elöl sötét törzsek, az aszfaltút felénk fut, rajta a fák teljes árnyékrajza ágakkal együtt. Rétegeknek jó minta: sötét elöl, világos közép, elmosódás nélkül halvány háttér.
  - *A platán közelről:* rengeteg törzs egyetlen redős, elefántláb-szerű tőből, a vízszintes ágak könyökben megtörnek, a nap az ágak közt süt át.
  - *A régi szálló a park szélén:* hosszú, sárgásfehér, barokk épület manzárdtetővel, ovális, fehér keretes ablakok sora, rácsos ablakok, kis tetőablakok, foltokban pirosabb cserép. Ma üres, a bejáratát kiszáradt kúszónövény fogja be. Amikor üzemelt, ide jöttek a testvérvárosi küldöttek, és anyu tolmácsolt (lásd `docs/szereplok.md`). A szálló valódi neve nem kerül be.
  - *Javaslat (Claude), döntés nincs róla:* ugyanaz az ovális ablaksor kétszer: egyszer világít, poharak, két nyelv, középen anyu; felnőttként üres, a növény mögül nézve.
- **A kastély (Virág, 2026-12-30: „a kastélyban volt a zeneiskola és a könyvtár”):** U alakú, fehér, kétemeletes barokk épület, bordó manzárdtetővel, kőkeretes, díszes ablakokkal, a tetőn óra és ovális ablak; tágas, világos udvar. Előtte sovány, hosszú lábú bronz katona-költő, csonkolt, gomolygó ágú fa, fekvő kőoroszlán, sötét, faragott oszlop.
  - A könyvtári olvasóterem (lásd fent) tehát ebben az épületben van. Nappal tele hangokkal: több ablakból egyszerre gyakorolnak, a könyvtárban meg csönd van. Ez Claude következtetése a két intézményből, nem Virág emléke. A kártyákon ott a „zongora hét év után, egy hang nélkül” (`docs/sztori-a-kartyakbol.md`): lehet, hogy ide járt, de ezt meg kell kérdezni.
  - ***Az oroszlánok* (Virág, 2026-12-30: „az oroszlánokat mindig is szerettem, álmodni is szoktam velük”).** Vörösesrózsaszín kőoroszlán, magas, szürke betontömbön, félig ülve, félig kiállva a négy lábára, nagy, tömött, csigás sörénnyel, nyugodt, kicsit szomorú arccal; hosszú árnyékot vet. Megélt szeretet, a víztorony (rettegés) párja: két nagy, mozdulatlan dolog a gyerekkorból. Az álmok tartalmát nem tudjuk, nem találjuk ki.
  - *Ötlet, döntés nincs róla:* az oroszlán az álomszerű részekben mozdulhat meg. Nem fenyeget, nem beszél, nem magyarázza semmi. Nappal kő.
  - *Szín:* a blog szerint a kastély régi képeken még sárga volt. A gyerekkori jelenetekben tehát lehet sárga, felnőttként fehér; Virággal egyeztetni.
  - Az oszlop 1989-es, tehát Bluem ötéves korától ott állhatott.
  - *A kastély udvara szemből:* legyező alakban rakott vörös kockakő út vezet be az U közepébe, kétoldalt világos murva; a bal szélen egy másik oroszlán, címerpajzzsal.
  - *Sárga tornyos villa a kanyarban:* vékony, nyolcszögletű torony hegyes pléhsisakkal, széles, kalapszerű eresszel. Messziről fölismerhető sziluett.
  - *A régi szálló főbejárata:* sövények közt fölvezető út, középen kőkeretes, íves kapu, kétszárnyú, forgácslappal foltozott ajtó. Az íveken külön szerelt, talpas, kék oldalú világos betűk: balra HOTEL, jobbra a név. A félkör ablakokban zöld alapon a későbbi kaszinó piros-fehér, íves felirata: két korszak cégére egymáson. Az üveg mögött ottmaradt cserepes növények, egy részük kiszáradt, egy részük még zöld. Tipográfiának kiváló, kitalált névvel.
- **Szövetkezeti tábla és széles járda (Virág, 2026-12-30; nevek nélkül):** barna fémtábla téglafalon, lekerekített krémszínű mezővel, fehér vízszintes vonalakkal; öt sorra tört, hosszú hivatalos név ritkított, talpas nagybetűkkel, minden sor más betűközzel, hogy kitöltse a szélességet; mellette kövér, narancs betűembléma ívbe hajló felirattal, alul nagy KÖZPONT. A nyolcvanas–kilencvenes évek tipográfiájának jó mintája, kitalált szövetkezettel. A másik képen barna, pagodatetős bódé, kovácsoltvas utcalámpa, hosszú, nyílegyenes térköves járda.
- **A helyi busz (Virág, 2026-12-30; nevek nélkül):** sárga, szögletes, öreg városi busz szemből, 7-es szám, a kijelzőn úti cél helyett csak a város neve. Legyezőben rakott szürke kockakő a megállóban, a kerítés árnyéka sávokban a járdán, kétágú kék lámpák, háttérben a kastély sarka a dombon. A játékban: Bluem tömegközlekedik, a kijelzőn „Seagarden”, márkajel nélkül.
- **Hogyan fekszik a ház (Virág, 2026-12-30; térkép, cím és név nem kerül be):** kertes utca sarkánál, közvetlenül mellette folyik a patak, átellenben a kis, háromszögletű, fás liget. A patak onnan fölfelé, fák közt a nagy park felé tart. A piac és a buszállomás pár utcányira van, a főtér és a kastély azon túl. Ez magyarázhatja, miért fontos a patak: a házuk mellett folyik. A gyerekkori ház körüli jelenetekhez ez az elrendezés a mérvadó.
- **A ház kívülről (Virág, 2026-12-30: „ez a házunk, ahol a szüleim élnek”; kép, cím nem kerül a repóba):** kétszintes, tömbszerű, világos bézs vakolatú ház, alacsony hajlású, barna cseréptetővel, kis tetőablakkal és téglakéménnyel. Az emeleten két ablak félig leengedett, sárgásbarna redőnnyel; balra magas, több osztatú üvegfal (szerintem lépcsőház), alul egy ablak és fehér garázskapu, terméskő lábazat. Balra kerítés és nagy fák, jobbra fehér kerítésfal.
  - *Közelebbről (2026-12-30; a házszám sem kerül be):* kontytető két gerinccel, világosabb-sötétebb barna cserepekkel, két téglakémény, középen antenna. A magas üvegfal üvegtégla, rácsos osztással, zöldesszürke. A redőnyök fa színűek, mögöttük fehér csipkefüggöny. Szabálytalan, világos terméskő lábazat sötét fugával. Balra fehér, kovácsolt díszes kapu terméskő oszlopok közt, mögötte átlátszó tetejű kocsibeálló; az ablak előtt magas rózsabokor, a fal tövében elvadult növények. A bal oldalon közvetlenül sűrű fák. A ház felét a jobb oldali, kijjebb ugró tömb adja.
- **A ház körül (Virág, 2026-12-30; nevek nélkül):** a gyerekkorban a szomszéd egy kis, furaszagú mindenesbolt volt, ma már nem bolt, autómosó van ott. A kutyasétáltatós utca lefelé kanyarodik: hosszú fehér sarokház sárga párkánnyal, vakolt, földszintes házak sora, íves vaskapu, gömbkoronás fák.
- **Ovi és általános iskola (háttér, nem feladat):** az ovi vöröstéglás, lapos tetős, hosszú épület fehér ablakokkal, nyírekkel, rózsákkal, lépcsőkkel; az udvarán hatalmas nyírek, hinta, drótkerítés betonoszlopokkal. Az iskola fehér, piros tetős, dombon áll, korlátos lépcső és tujasor vezet föl hozzá. Virág: „csak azért küldöm, hogy megismerj, nem történelmi hitelességre törekvés”.
  - *Az iskola utcai homlokzata:* fehér, díszes, faragott barna kapuval, íves ablakokkal, oszlopos erkéllyel. *Szemben a kórház régi gyógyszertára (nevek nélkül):* hosszú, kétszintes, málló szürkésbarna vakolatú ház, csigás oszlopfőkkel, kőurnákkal a párkány korlátján, íves, vasrácsos ablakú kétszárnyú kapuval, kovácsoltvas konzolon lógó ovális cégérrel. Az egyik frissen festve, a másik hámlik, egymással szemben. Háttér, nem feladat.
- **Vasútállomás (Virág, 2026-12-30; nevek nélkül; elkészült: `tools/allomas.py`):** világos, kétszintes épület, a sarkain sötét téglamezők, mélyvörös, széles eresz, a tetőn lépcsős téglatömb kerek ablakkal; kék „Vasútállomás” tábla, alatta kerek óra a bejárat fölött, pár lépcső két beton virágtartóval, mellette nagy hársfa.
- **Újabb képek (Virág, 2026-12-30; háttér, nevek és címek nélkül; jelenet csak külön kérésre):**
  - *A színház hátulról:* hosszú, lapos, fehér falú épület sűrű, függőleges vörösesbarna bordákkal, a földszinten apró négyzetes ablakok, rakodórámpa, zöld konténer, körülötte rozsdás levelű nagy fák.
  - *A nagy park főbejárata:* alacsony téglafal két vaskos téglaoszloppal, köztük széles, nyitott, lapos kőtér, mögötte murvás út a fák közé, levendula és narancssárga virágágyás, karcsú oszloplámpák, amiknek a felső harmada világít.
  - *A régi strand bejárata, ma nem működik:* hosszú, málló rózsaszín fal világos pillérekkel, alul a téglája látszik, a végén kis kontytetős, íves kapuzatú épület. A falon kék „ELADÓ” tábla, előtte autók parkolnak a murván.
  - *A mozi a jelenben:* sima, sivár bézs homlokzat, rajta magas, keskeny, szürke MOZI betűk, a pont helyén kis 3D; hosszú üveg előtető, alatta üvegajtók plakátokkal. A kukákra is rá van festve, hogy MOZI.
  - *Az utcájuk eleje a belváros felé:* lejtős, kanyarodó út. Egyik oldalon kis, narancssárga-barna, málló vakolatú borozó hullámos cseréptetővel, előtte hordók asztalnak; Virág szerint „since forever működött”. Szemben szürke, erkélyes, háromemeletes panel, a földszintjén régen elektronikai bolt; jobbra bézs panel a gyógyszertárral. A tetők fölött a két templomtorony. Lefelé rózsaszín-szürke, hosszú, ablakrácsos ház; a lejtő alján fák: ott a kis park, ami mellett a házuk áll.
  - *Az ovi és az iskola között:* ugyanaz a sétány megy el az ovi előtt és az iskola mögött. Innen nézve: szűk, lejtős utca, világosszürke, emeletes házak vörösesbarna eresszel, balra egy citromsárga földszintes sarokház, jobbra alacsony, cserepes kis bolt cukrászkellékekkel a kirakatban, szemben léckerítés mögött oszlopos tuják, a lejtő végén sűrű fák.
  - *Az ovi utcája, ami a robogós fiúé is:* a kettő ugyanaz az utca. Körforgalomból nyílik, a sarkán óriási kék lucfenyő, sárga, cserepes ház terméskő lábazatos, zöld drótkerítéssel, ferdén megtámasztott fa villanyoszlop, piros tűzcsap. Szemben zöld molinó: „KÉSÉLEZÉS”, alatta sorolja, mi mindent éleznek, nyíllal, hogy 10 m. A körforgalom felé háztartási bolt, előtte a járdán kirakott mosógép, és aki rajta ül. (Ezért itthon is állhat egy-egy magányos, kertbe ültetett fenyő; fenyves továbbra sincs.)
    Beljebb (Virág: a robogós fiú valahol itt lakott, a betonépületek, társasházak egyikében, „néha itt mentem el tehát a kutyával”): hosszú, nyílegyenes, széles utca, a végét nem látni. Egyik oldalon egyforma, alacsony, narancssárga sorházak piros tetővel, sok kis kéménnyel; a másikon emeletes szürke házak magas, sötét fenyők mögött. Murvás, poros padka, parkoló autók, betonoszlopon lámpa, keresztben vezetékek. Üres, nincs hová elbújni benne.
    A társasházak közelről: háromemeletes, lapos tetős, durva, szürkésbézs és barackszínű vakolat, középen magas, sötét keretes üveg lépcsőház, alatta barna, kétszárnyú kapu kis betontetővel; terméskő lábazat zöld vaskerítéssel, kőoszlopos kiskapu. Elkészült: `tools/setaut.py`.
  - *Bölcsi a környéken:* nyírt sövény mögött alacsony, krémszínű ház, fedett homokozók, óriásplatán. Szemben már villaszerű házak, sarokkilátóval, gúla alakú toronysisakkal, oszlopos kerítéssel; a járda szélén gömbkoronás fák.
  - *A ház felől nézve az utca:* jobbra a hosszú, fehér, sárga párkányos sarokház, közvetlenül mögötte a családi ház, a végén a park magas, kopasz fái. A játékban ugyanez a sorrend.
  - *Hársfasoros mellékutca:* öreg, egymásba érő koronájú hársak két sorban, a járdán és a füvön sárga levelek, kovácsoltvas kapuk, repedezett aszfalt.
- **A gyerekszoba tapétája (Virág képei, 2026-12-30; mehet, bárhol, teljes képernyőn, a fantázia beindulásának jeleként: `mesetapeta.gd`):** német mesetapéta, ismétlődő mintával. Fönt halvány, felhős ég: repülő bőröndös alak, vadlúdcsapat, almafás ház az ablakban nénivel, piros tetős torony, amiből arany hajfonat lóg le. Középen puszta domb egy ülő óriással, rózsás udvar szakáccsal, városka. Lent sűrű, kékeszöld fenyves: mézeskalácsház a kemence előtt hajoló öregasszonnyal és fekete macskával, törpék lámpással, nagy, sötét hajú lány ölében törpével, margaréták. A mesék egymásba érnek, nincs köztük határ. Saját rajzolású mesefigurákkal, nem az eredetit másolva.
- **A Flibs-könyv (Virág képei, 2026-12-30):** régi pszichológiakönyvek és bauhausos kiadványok: zöld vászonkötés, sűrű antikva félkövér kezdőszavakkal, középre zárt élőfej, vastag groteszk cím, fekete-fehér műtermi fotókollázs, védőborító-fül, ceruzás bejegyzés az előzéken, réz kéz mint lapfogó. Elkészült: `tools/konyv.py`, `tools/konyv_abra.py`.
