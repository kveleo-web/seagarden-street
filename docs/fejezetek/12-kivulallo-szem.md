# Kívülálló szemmel (2026-12-28)

Virág kérése: hol érthetetlen a sztori, és hol túl lassú vagy akadós. A lista a kód és a szövegek végigolvasásából készült, sorrendben, úgy, mintha semmit nem tudnánk Bluemről. Külső ember még nem játszotta végig; ahol tippelek, ott jelzem. A tábori terem kirakója szándékosan nehéz (Virág döntése), azt nem számítom hibának.

## Hol érthetetlen

1. **Nem derül ki, hogy a nő és a kislány ugyanaz az ember.** Az étkezőben egy vörös hajú nő ül, a kocsiban egy szőke kislány. A kislányt néven szólítják, a felnőttet a demó egyetlen jelenetében sem.
   *Javaslat:* egy kolléga az étkezőben vagy a liftben odaszól: „Szia, Bluem!” Egy mondat.
2. **A levél után elvész az idő.** Sorrend: hétfői levél, Bluem táncórát tart, aztán gyerekként a fiúknál játszik, otthoni gép, tábor, szóló, tizenhét évesen a neten, megint táncóra, vonat haza. Ezek közül csak a levél kap időfeliratot.
   *Javaslat:* évszám az ugrásokhoz a mostani neonbetűkkel, vagy a táncóra kerüljön a szóló után, és menjen sorban az idő. A második erősebb, de átrendezés.
3. **Terrence a semmiből jön.** Először harmincévesen hangzik el a neve, anyuék asztalánál, és ott rögtön vita van róla. A néző nem tudja, miért számít.
   *Javaslat:* az első percben egy üzenete a telefonon (már szerepel a fókuszlapon).
4. **A Käthe-szálból csak az látszik, hogy van egy név.** A „Karl” és a „Gréti” elhangzik a házban, de senki nem köti Bluemhez. Aki nem kattint a dobozra és apu postájára, annak kimarad a történet közepe.
   *Javaslat:* egy tárgy kerüljön kötelezően a kezébe (nagyi gombosdoboza), a titok többi része maradhat elrejtve.
5. **A FLIDA őre németül beszél, fordítás nélkül.** Hogy lopásnak nézik, az csak az oviban derül ki. Ez jó késleltetés, de a „Tester” szónak meg kellene ragadnia.
   *Javaslat:* az őr mutasson a kipróbálós polcra, a kamera menjen vele.
6. **A hétfők köréből nem látszik, hogy ki lehet jutni.** Két egymás utáni este le kell tenni a telefont, és kell valaki, akire Bluem korábban odafigyelt (vagy Käthe levele), vagy végig kell játszani a várat az ovi kertjében. Aki rendel, elölről kezdi.
   *Javaslat:* minden jó este után maradjon valami jobbra változott a lakásban (több fény, kevesebb doboz), hogy érezni lehessen az irányt.

## Hol lassú vagy akadós

1. **A hívás** (`hivas.gd`). Aki rögtön bement a fülkébe, akár 37 másodpercig nézte a várakozó képernyőt, amíg kint végigbeszélték Zsoltit. **Javítva:** legfeljebb hat másodperc, közben elhalkulnak. Utána a hívás hosszú, háromszor kell megkeresni magát az ábrán; a második elhagyható lenne.
2. **A ház, péntek és hétvége** (`haz.gd`). Csak akkor megy tovább, ha Bluem leült valakikhez, aztán fölállt. Ezt semmi nem jelzi, aki mászkál, az örökké mászkálhat. A demó utolsó fejezete, itt a legdrágább.
   *Javaslat:* másfél perc után valaki hívja le magához, és onnan menjen tovább magától.
3. **A lift.** Az első 17 másodpercben csak helyezkedni lehet, utána jön a képes kolléga, és csak aztán a doboz.
   *Javaslat:* a doboz szagolható legyen az első kanyar után; aki hallgatni akar, úgyis marad.
4. **A táncóra évei.** Négy kör ugyanazzal a mozdulattal, és a végén még tizenöt-húsz másodperc nézés. A vége szép, a közepéből egy kör kivehető.
5. **Az új asztal** (`asztal.gd`). A baba kiültetése után gondnok, vezető, boríték, péntek, felmérés, este követi egymást. Vicces, de egyben sok.
   *Javaslat:* a boríték és a felmérés között Bluem tudjon sétálni egyet.
6. **Az ovi és az otthoni beszélgetés** ugyanazt a mondatrakót használja háromszor-háromszor, majdnem egymás után. Tipp: a harmadiknál fárad el.
7. **A gép és a net** lazább rész, itt nincs cél. Aki nem szeret régi gépeken kutatni, annak ez a játék leglassabb pontja. Tipp.

## Ha csak három dologra jut idő

1. A felnőtt Bluemet szólítsák a nevén az első percben, és írjon neki Terrence.
2. A ház menjen tovább magától, ha a játékos elakad.
3. Legyen rend az években a levél után.

**Kész (2026-12-28):** mindhárom. Az időrendet nem átrendezés oldja meg, hanem a hajátmenet (`hajido.gd`).

## Tanácsok (GPT Dot, 2026-12-30)

Virág küldte tovább. Fölírva, építeni csak az ő „mehet”-jére.

1. **Elmulasztható felfedezések:** elkapott félmondat, fiókban hagyott tárgy, régi gépen talált fájl. Kiegészítés: amit el lehet mulasztani, arról a játék ne is szóljon; se jel, se számláló.
2. **Jelenetek, amelyek egyszerűen csak jólesnek:** nézelődni egy boltban, régi zenét hallgatni, szépen elrendezni valamit. Nem kell minden öröm mögé tragédia vagy rejtvény. Claude szerint ebből van a legkevesebb.
3. **Ugyanaz a hely két életkorban, ugyanabból a nézőpontból**, magyarázat nélkül. A sétálóutca már ilyen.
4. **Független kritikus**, aki nem ismeri Claude indokait: mi eredeti, mi túlmagyarázott, hol unatkozna.

A legfontosabb: ne legyen belőle feladatgyűjtemény.
