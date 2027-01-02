"""A demó megoldókulcsa (Virág, 2026-12-31): egy forrásból docs/megoldokulcs.md és az artifact lapja.
python3 tools/megoldokulcs.py <kimeneti mappa> [kep.png]"""
import sys, html, base64, io
# jelenet, döntés, mit kell csinálni, billentyű, egér, kontroller, a nyom, jó hatás, rossz hatás
D = [
("A kantin", "Elviszik mellőle a széket?", "A férfi keze már az üres széken van. Feljön egy mondat: „De, ide még jönnek.” Ki lehet mondani, vagy le lehet nyelni. A mondat megvár.",
 "Space röviden: kimondja. Space nyomva: lenyeli.", "Kattintás: kimondja. Nyomva tartva: lenyeli.", "A röviden: kimondja. RT lassan behúzva: lenyeli, annyira, amennyire húzod.",
 "Lenyelni könnyebb és simább, a kéz magától azt csinálná. A mondat egy pillanatra megáll a nyelve hegyén, és a kontroller ott remeg.",
 "Kimondja: a szék ott marad, a szomszéd asztal elhallgat. A hívásban minden kérdése megmarad, és meg is kérdezik a véleményét, igaz, a választ nem várják meg.",
 "Lenyeli: elviszik a széket. Minden lenyelt mondat számít a hívásban, és este is: kettő után Terrence-nek már csak egyféleképpen tud mesélni, négy után csak annyit, hogy „…”."),
("A kocsi hátulja", "A párás ablak", "Mielőtt a határőr odaér, az ujjával rajzolhat a párás üvegre. Ha az üveg közepének felső részét letörli, látszik mögötte az őr arca.",
 "Nyilak: az ujja.", "Nyomva húzni.", "Bal kar. Az ujja akadozik a vizes üvegen, ezt finoman érezni.",
 "Semmi nem kéri, hogy ott töröljön. Aki az arc magasságában nagyobb foltot tisztít, az lámpafénynél meglátja, hogy ott egy ember áll.",
 "Meglátta az arcát: a FLIDÁ-ban eszébe jut, hogy ezt az őrt meg is lehet kérdezni.",
 "Nem látta: a boltban semmi nem szól arról, hogy az őr megszólítható. Attól még az."),
("A kocsi hátulja", "Nagyi szendvicse", "Elveszi, vagy elfordul.", "Space: elveszi. Nyilak: elfordul.", "Kattintás a szendvicsre, vagy mellé.", "A: elveszi. Bal kar: elfordul.",
 "Nagyi keze addig marad kint, amíg nem döntesz.", "Elveszi: megeszi az úton.", "Elfordul: a szendvics hazáig utazik, és otthon, a konyhaasztalon hever."),
("FLIDA", "Megkérdezni az őrt", "Oda kell menni az őrhöz, és megszólítani. Az őr a hátad mögött jár, és csak akkor közeledik, ha nem nézel rá. Ha felé fordulsz, megáll: ilyenkor lehet odalépni.",
 "Nyilak, majd mellette Space.", "Kattintás az őrre.", "Bal kar, majd A.",
 "A kocsiablak. Aki ott látta az arcát, annak itt megjelenik a két gondolat, a kérdezéssel együtt. Aki nem látta, az a vitrin üvegében figyelje: az őr tükörképe egyre közelebb jön, aztán megáll mögötte, és vár. Rá is lehet lépni. Az őr maga is megmutatja a kipróbálósat, ha udvariasan kérdezik.",
 "Bluem ügyes: az oviban ezt mondja el, otthon rövidebb és könnyebb a beszélgetés, este pedig elhangzik egy mondat, ami másképp nem.",
 "Ha nem kérdezi meg, és ő sem találja meg a kipróbálósat, anyu bont fel egyet a vitrinnél, és jön az őr."),
("FLIDA", "A polcok szavai", "Amit a polcoknál megnéz, abból lesz szava az oviban. A legfontosabb három: az egyik nyitva volt, egyformák voltak, túl sok betű volt rajta.",
 "Space a polcoknál.", "Kattintás a polcokra.", "A a polcoknál.", "A nyitott doboz és a két egyforma üveg egymás mellett áll, nem az első polcon.",
 "Van mivel elmagyarázni, mi történt.", "Ha a polcok mellett csak elsétál, az oviban csak azt tudja mondani, amit mások mondtak rá."),
("Az ovi előtt", "Köszönni a néninek", "Az ovi előtt áll egy néni. Meg lehet szólítani, mielőtt bemegy.", "Mellette Space.", "Kattintás a nénire.", "Mellette A.",
 "Nincs rajta nyíl. A néni odanéz, ha elmennek mellette.", "Délután, a sétán Bluemtől kérdezi meg, milyen volt odaát, és ha Bluem hallgat, annyiban hagyja.",
 "Szemükre veti, hogy reggel észre sem vették, és anyunak hozza szóba, mit láttak odaát."),
("Az ovi előtt", "Homoksütik", "A homokozó szélén lehet sütni párat.", "Space.", "Kattintás.", "A.", "Az ovi várja, nem siet senki.",
 "Délután, esőben, ott sorakoznak, ahol hagyta.", "Üres a homokozó széle."),
("Az ovi", "Mikor ül le", "Előtte az egész terem bejárható. A körbe csak akkor kezdenek bele, ha odamegy, és leül.", "Nyilak, a körnél Space.", "Kattintás a körre.", "Bal kar, a körnél A.",
 "A tízóraihoz két egyforma üveg jár, az egyik nyitva. Aki a boltban nem nézte meg a polcokat, annak itt még eszébe juthat.",
 "Több szóval ül le.", "Azzal ül le, amit a boltból hozott."),
("Az ovi", "Elmondani, mi történt", "Félmondatokból rakja össze. Ha sokáig vár, a saját szavai egyszer elcsúsznak, és az kerül előre, amit mások mondanak. A választás akkor is megmarad. A „…” is válasz: hallgat.",
 "Fel, le, Space. Backspace: másképp kezdi.", "Kattintás a félmondatra, mellé: másképp kezdi.", "Bal kar, A, B: másképp kezdi.",
 "Ahogy a többiek beszélnek, a szavuk a cetlijeire száll, és a papír szürkül: minél szürkébb, annál kevesebb maradt a sajátjából. Azok a végek segítenek, amiket ő látott: nyitva volt, egyforma volt, ki lehetett próbálni. Az őrrel és a tolvajjal kezdődő mondatok ellene fordulnak.",
 "A kör megérti. Utána az egyik gyerek az ajtónál várja, a többiek segítenek neki, és játszanak vele.", "Mások fejezik be helyette a mondatot. A kör után összebújnak, és odébb mennek, ha közelít."),
("Hazafelé", "Amit a néni előtt mond", "Egy mondat jön fel, kimondja vagy lenyeli. Csak akkor, ha az oviban nem sikerült elmondania; ha igen, a néni köszön, és mennek tovább.", "Space röviden, vagy nyomva.", "Kattintás, vagy nyomva tartás.", "A, vagy RT lassan.",
 "Itt nincs tiszta jó: amit kimond, azt anyu is hallja.", "Kimondja: a néninek anyuval együtt kell felelnie rá.", "Lenyeli: csendes gyereknek tartják. Kimondva viszont otthon lesz nehezebb, mert anyu már tudja."),
("Otthon, 1988", "Vacsora előtt", "Előbb Pusztafahrtról kérdezik, aztán a boltról. Mindkettőre felelhet, vagy hallgathat.", "Fel, le, Space.", "Kattintás.", "Bal kar, A.",
 "Anyu arra felel jól, amit Bluem látott, nem arra, amit szégyell.", "Rövid este, és anyu érti: otthagyja a mosogatót, és odaáll apu mellé a lámpa alá. Aki Pusztafahrtra igent mond, évek múlva is közelebb ül hozzájuk.", "Anyu visszafordul a csaphoz, apu megvárja az ajtóban, hogy befejezze. Ha Pusztafahrtra nemet mond vagy hallgat, évek múlva messzebb húzza a sámlit."),
("A gép", "Odaadni a rajzot?", "Bejönnek érte a vendégek miatt. Megmutatja, vagy megtartja.", "Rajzol: nyilak és Space. Válasz: Space.", "Húzva rajzol.", "Bal kar és A. B: kiadja a lemezt.",
 "Van ideje befejezni, senki nem viszi el a kezéből, amíg nem felel.", "Megtartja: a rajz a saját lakása falán lóg, és este tovább lehet rajzolni.", "Megmutatja: a szülők falán lóg, amikor hazamegy. Itt sincs rossz válasz, csak más fal."),
("A hívás", "Jelentkezés", "A keze akkor is fent van, ha csak a lámpának integetett. Eldöntheti, mit mond.", "Space: integet. Fel, le, Space: mondat.", "Kattintás.", "A: integet. Mielőtt elalszik a lámpa, a kontroller halkan jelez.",
 "Ahány mondatot lenyelt addig, annyival kevesebb kérdése marad.", "Aki semmit nem nyelt le, annak mind a három kérdése megvan.", "Aki lenyelt valamit, arról itt azt mondják, vele ezt már átbeszélték. Erre is felelhet, és ezt is lenyelheti."),
("A hívás", "A 121", "Baba dicsér vagy szid, nem derül ki. Köszönöm, vagy elnézést.", "Balra, jobbra, Space.", "Kattintás.", "Bal kar, A.",
 "Szándékosan nincs jó válasz. Ez az egyetlen hely, ahol a nyom az, hogy nincs nyom.", "–", "A baba arca mindkettőre ugyanaz. A szék minden elnézésnél lejjebb süllyed, és lent is marad. Az összefoglalóban az áll, amit többször mondott."),
("A délelőtt", "A saját számlálója", "A segéd ugyanazt a sablont adja, mint Norbinak. Ha Bluem kiveszi belőle, ami nem kell, és ő maga rendezi az utcát, a kép az övé lesz. Öt dologhoz kell hozzányúlnia.",
 "Nyilak, Space.", "Kattintás, húzás.", "Bal kar, A.", "„Hagyd, majd én.” Onnantól az ablakok, a lámpák és a fák is megfoghatók.",
 "Este a lakás zenéjében visszajön az utcája hangja.", "A sablon marad, a zene is."),
("A ház", "Az antenna", "Odafent és odalent más adót néznek. Van egy középső állás, ahol mindkét tévé megy, de csak addig, amíg tartod.",
 "Balra, jobbra finoman, és ott tartani.", "Lassan húzni, és nem elengedni.", "Bal kar, finoman. A végállásoknál kattan egyet, középen alig fog: ezt a kézben könnyebb megtalálni, mint szemmel.",
 "A kiabálás elhallgat, ha közel jársz.", "Egy percre mindenki ugyanazt nézi, és nevetnek.", "Elengeded, és megint kiabál valaki."),
("A kamaszszoba", "Gondolatok zárt ajtónál", "Három dologról tud ábrándozni, de csak csukott ajtónál telik meg a gondolat. Ha hallod a lépteket, vagy két láb árnyéka jelenik meg az ajtó előtt a padlón, hagyd abba, mielőtt benyitnak.",
 "Space: ábrándozik, abbahagyja. Az ajtónál Space.", "Kattintás.", "A. A lépteket a padlón át előbb érezni, mint hallani.",
 "Minden benyitásnak ideje van. Aki mohó, annak az a gondolata is elvész, amelyiknél rajtakapták. Félbehagyni ér: gyorsabban telik meg legközelebb.",
 "Amelyik végigment, annak kigyúl fölötte az égősor egyik íve. Ha legalább kettő megmarad, a mai lakásban este ég a füzér.", "Rajtakapják, a gondolat odalesz, az íve kialszik, és a mai lakásban nem ég a füzér. Magától is este lesz, a harmadik benyitás után."),
("A kamaszszoba", "Zseblámpa a paplan alatt", "Anyu kétszer jön. Le kell kapcsolni, mielőtt az ajtóhoz ér, és nem szabad túl hamar visszakapcsolni.", "Space: lámpa.", "Kattintás.", "A. Négy lépés, aztán másodszorra csak kettő: a kézben ez is előbb van.",
 "Anyu lekapcsolt lámpánál is áll és hallgatózik egy ideig. Meg kell várni, amíg elmegy.", "Az álom a karácsonyi Bécsbe viszi, és a fán már ég pár fény.", "Anyu kopog, amíg ki nem alszik a lámpa. A fa sötéten várja, és elölről kell kezdeni."),
("A robogós fiú", "Egy mondat és egy kátyú", "Kimondhatja, hogy „Nem nekem.” És megnézheti, hol zökken a robogó.", "Space röviden, vagy nyomva. A kátyúnál Space.", "Kattintás a kátyúra.", "A, vagy RT. A robogó a talpban közeledik, és minden körben ugyanott rándul egyet.",
 "A kerék mindig ugyanazon a ponton zökken, fölcsap a víz, és a fiú ott lassít. A mesetapéta mindent betakar, csak a kátyút nem. Semmi nem mutat rá.", "Belerúg egy kavicsot, és ugyanaz a víz csap föl. Megérti, miért lassított: visszajönnek a színek, és onnantól kevesebb a téves jel.", "Azt hiszi, neki szólt. A jelek később is jönnek, akkor is, ha semmi nincs mögöttük."),
("A hazalátogatás", "Käthe levele", "Apu gombot kér. Lent, nagyi foteljén áll egy kék doboz, abban van egy levél is. A levelet megtarthatja, visszateheti, vagy megmutathatja anyunak.", "Balra, jobbra, Space.", "Kattintás.", "Bal kar, A.",
 "Nem kötelező lemenni érte. A döntés megvár, és mindháromnak folytatása van.", "Megmutatja: van kivel beszélni róla, és a préselt orgona bekeretezve lóg a mai lakásban.", "Megtartja: a mai lakásban a párnája alatt van. Visszateszi: nagyi doboza a polcon áll."),
("Este a lakásban", "Terrence telefonja", "Amíg világít, megkérdezheti, odahajolhat, vagy hagyhatja.", "Mellette Space.", "Kattintás a telefonra, vagy Terrence-re.", "Mellette A.",
 "Tizenhat másodpercig világít.", "Kérdezett: a nyomda írt. Ennyi, és éjszaka nem jön elő újra.", "Odahajolt, de nem kérdezett: Terrence lefelé fordítja a telefont, és a sötétben magától mentegetőzik."),
("Este a lakásban", "Két fény a sötétben", "Két dolog világít: Terrence telefonja és Bluem gépe. Ez az utolsó döntés, és ez is megvár.", "Balra, jobbra, Space. Backspace: alszik tovább.", "Kattintás az egyikre. Az ágyra kattintva alszik.", "Bal kar, A. B: alszik tovább.",
 "Nem kell egyik sem. Az is választás, hogy a kijelző magától alszik el.", "A gép: azt folytatja, amit elkezdett. Az ágy: elengedi.", "A telefon: megnézi, és nem lesz okosabb tőle."),
]
D = [tuple(x.replace("Elviszik mellőle a széket?", "Elviszik mellőle a széket?") for x in d) for d in D]
R = [("A mondat a torkában", "Ahogy az RT-t húzza, erősebben. Kimondva elmúlik."), ("Léptek a padlón", "A kamaszszobában előbb érezni őket, mint hallani."), ("Az antenna", "A két végén kattan, középen alig fog."), ("Az ujja a párás üvegen", "Akadozik."),
     ("A robogó", "Közeledik a talpban, a kátyúnál rándul."), ("A morajlás", "A tenyér előbb veszi észre, mint a fül."), ("A rakéta mászóka", "Fokonként egy koppanás."), ("A hívás lámpája", "Halkan jelez, mielőtt elalszik."), ("CYBERCHEM RALLY", "RT gáz, LT fék, annyira, amennyire húzod. Tankoláskor a kút lüktet, az út szélén kavics.")]
KUT = [("Lilán 95", "Fölemeli, ami az út mentén áll. Alatta át lehet látni a másik útra."), ("Hexaméz", "Lassít, de kétszer annyi ideig tart, és elsimítja a kátyút."), ("Pehelysav", "A kocsi a föld fölött megy. Ezzel lehet a szántón átvágni."), ("Nulladin", "A kész táj helyén a tervrajzot mutatja.")]
ki = sys.argv[1]
fej = ("Forrás: `game/tools/megoldokulcs.py`; ebből készül az artifact is. Új döntésnél ide kerül be először.",)
md = ["# Megoldókulcs, a demó", "", fej[0], ""]; elozo = ""
for j, c, mit, bi, eg, ko, ny, jo, ro in D:
    if j != elozo: md += [f"## {j}", ""]; elozo = j
    md += [f"### {c}", "", mit, "", f"- **Billentyű:** {bi}", f"- **Egér:** {eg}", f"- **Kontroller:** {ko}", f"- **A nyom:** {ny}", f"- **Jó hatás:** {jo}", f"- **Rossz hatás:** {ro}", ""]
md += ["## Rezgés", ""] + [f"- **{a}:** {b}" for a, b in R] + ["", "## CYBERCHEM RALLY", ""] + [f"- **{a}:** {b}" for a, b in KUT]
open("../docs/megoldokulcs.md", "w").write("\n".join(md) + "\n")
e = html.escape; import re
kod = base64.b64encode(open(sys.argv[2], "rb").read()).decode() if len(sys.argv) > 2 else ""
jel = []; [jel.append(d[0]) for d in D if d[0] not in jel]
idk = {j: f"j{i}" for i, j in enumerate(jel)}
test = ""
for j in jel:
    test += f'<section id="{idk[j]}"><h2>{e(j)}</h2>'
    for _, c, mit, bi, eg, ko, ny, jo, ro in [d for d in D if d[0] == j]:
        test += f'<article><div class="mit"><h3>{e(c)}</h3><p>{e(mit)}</p><p class="nyom"><b>A nyom</b> {e(ny)}</p></div><dl class="gomb"><div><dt>Billentyű</dt><dd>{e(bi)}</dd></div><div><dt>Egér</dt><dd>{e(eg)}</dd></div><div><dt>Kontroller</dt><dd>{e(ko)}</dd></div></dl><div class="hat">' + (f'<p class="jo"><b>Jó hatás</b>{e(jo)}</p>' if jo != "–" else "") + f'<p class="ro"><b>{"Rossz hatás" if jo != "–" else "Hatás"}</b>{e(ro)}</p></div></article>'
    test += "</section>"
lap = f'''<!DOCTYPE html><html lang="hu"><head><meta charset="utf-8"><title>Sea Garden megoldókulcs</title>
<meta name="claude:search" content="Megoldókulcs a Sea Garden pixeles kalandjáték demójához. Jelenetenként leírja a döntéseket: mit kell csinálni, billentyűzeten, egérrel és Xbox-kontrollerrel, mi a nyom, és mi a jó vagy rossz hatás. Sötét, esti színű, végigolvasható útmutató, végigjátszás.">
<meta name="viewport" content="width=device-width,initial-scale=1"><link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Atkinson+Hyperlegible:wght@400;700&display=swap">
<style>
*{{box-sizing:border-box;min-width:0}}html{{scroll-padding-top:64px}}
body{{margin:0;color-scheme:dark;background:#1d1a2e;color:#efe9dc;font:16.5px/1.55 "Atkinson Hyperlegible",system-ui,sans-serif;overflow-x:clip}}
h1,h2,h3{{font-weight:700;line-height:1.08;margin:0;text-wrap:balance}}
h1{{font-size:clamp(34px,6vw,52px)}}h2{{font-size:clamp(27px,4vw,38px);color:#ffc46a}}h3{{font-size:21px}}
p{{margin:0;max-width:68ch}}
header{{background:#3a2f58}}header img{{display:block;width:100%;aspect-ratio:480/170;object-fit:cover;object-position:50% 62%;image-rendering:pixelated}}
.be{{padding:28px max(5vw,16px) 34px;display:grid;gap:26px;grid-template-columns:repeat(auto-fit,minmax(min(100%,320px),1fr))}}
.be h1+p{{margin-top:14px;font-size:18px}}.be ul{{margin:0;padding:0;list-style:none;display:grid;gap:10px;align-content:start}}.be li b{{color:#ffc46a}}
nav{{display:flex;gap:4px;overflow-x:auto;background:#141223;padding:6px max(5vw,12px)}}nav a{{flex:none;color:#efe9dc;text-decoration:none;padding:11px 12px;border-radius:6px}}nav a:hover,nav a:focus-visible{{background:#3a2f58;outline:0}}
section{{padding:clamp(28px,4vw,52px) max(5vw,16px)}}section:nth-of-type(even){{background:#26213b}}
article{{margin-top:26px;display:grid;gap:18px 34px;grid-template-columns:minmax(0,1.25fr) minmax(0,1fr);max-width:1240px}}
article+article{{padding-top:26px;border-top:2px solid #4a406a}}
.mit p{{margin-top:8px}}.nyom b{{color:#8fd8c4;margin-right:4px}}
dl{{margin:0;display:grid;gap:8px;align-content:start}}dl div{{display:grid;grid-template-columns:6.2em 1fr;gap:10px}}dt{{color:#b9adcf}}dd{{margin:0}}
.hat{{grid-column:1/-1;display:grid;gap:12px;grid-template-columns:repeat(auto-fit,minmax(min(100%,300px),1fr))}}.hat p{{max-width:none;padding:13px 16px;border-radius:8px}}.hat b{{display:block;margin-bottom:2px}}
.jo{{background:#ffc46a;color:#2a1a24}}.ro{{background:#5a2f4c}}
.ket{{display:grid;gap:34px;grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr));margin-top:20px;max-width:1240px}}.ket dl div{{grid-template-columns:1fr;gap:0}}.ket dt{{color:#ffc46a;font-weight:700}}
@media(max-width:760px){{article{{grid-template-columns:minmax(0,1fr)}}}}
</style></head><body>
<header>{f'<img alt="Bluem az ovi előtt áll az esőben; a mondatát kimondhatja vagy lenyelheti" src="data:image/png;base64,{kod}">' if kod else ''}
<div class="be"><div><h1>Sea Garden megoldókulcs</h1><p>A demó minden döntése: mit kell csinálni, hogyan, mi a nyoma a jó megoldásnak, és hol látszik később. A játékban ebből semmi nincs kiírva.</p></div>
<ul><li><b>A játék megvár.</b> Egyik döntés sem dől el magától.</li><li><b>Hallgatni is lehet.</b> A „…” külön válasz, és annak is van hatása.</li><li><b>Egy mondat két dolgot tehet:</b> röviden nyomva kimondja, lassan behúzva lenyeli.</li><li><b>Aki elakad,</b> hét másodperc után nyilat kap arra, merre tovább. Arra nem, hogy mi a jó.</li></ul></div></header>
<nav aria-label="Jelenetek">{"".join(f'<a href="#{idk[j]}">{e(j)}</a>' for j in jel)}<a href="#kontroller">Kontroller</a><a href="#rally">CYBERCHEM RALLY</a></nav>
{test}
<section id="kontroller"><h2>Kontroller</h2><div class="ket"><dl><div><dt>Bal kar, iránykereszt</dt><dd>Járás, választás, rajzolás, antenna. A kar finoman is mozdítható.</dd></div><div><dt>A vagy X</dt><dd>Megnézi, megszólal, kimondja.</dd></div><div><dt>B</dt><dd>Vissza, másképp kezdi.</dd></div><div><dt>RT</dt><dd>Lenyeli a mondatot, annyira, amennyire húzod.</dd></div><div><dt>LB, RB, Y</dt><dd>Közelebb megy, fülhallgató, telefon.</dd></div><div><dt>Start</dt><dd>Szünet. A rezgés a beállításokban kikapcsolható.</dd></div></dl>
<dl>{"".join(f"<div><dt>{e(a)}</dt><dd>{e(b)}</dd></div>" for a, b in R)}</dl></div><p style="margin-top:22px">Rezgés csak ott van, ahol Bluem is a testében érezné. Ami a kézben előbb van meg, az hangból vagy képből is kiderül, tehát kontroller nélkül is minden megoldható.</p></section>
<section id="rally"><h2>CYBERCHEM RALLY</h2><p style="margin-top:12px">Terrence játéka, este, a laptopján. Három út megy egymás mellett, köztük a szántón is át lehet hajtani. Állj meg egy kútnál, és ami belemegy a tankba, az a kocsitól indulva végigfut a tájon, amíg el nem fogy. Fel és le (RT és LT, egérrel a görgő): gáz és fék.</p><div class="ket"><dl>{"".join(f"<div><dt>{e(a)}</dt><dd>{e(b)}</dd></div>" for a, b in KUT)}</dl><dl><div><dt>A lámpa alatt álló alak</dt><dd>Az első út végén, a vázlatos részen áll. Ha lassan mész, fölveszi, és onnantól ketten ülnek a kocsiban.</dd></div></dl></div></section>
</body></html>'''
open(f"{ki}/index.html", "w").write(lap); print(len(D), "döntés")
