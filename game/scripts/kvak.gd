class_name Kvak
extends RefCounted
# A KVAK többi ismerőse a windowsos gépen: kis beszélgetések, akkor haladnak, amikor él a vonal.
# Csomópont: o = amit ők írnak, v = [[Bluem válasza, hova visz], …]. Kitalált szövegek; a játék nem fordítja le őket.
# A blackharbour a böngészőben futó vámpíros szerepjáték (Virág, 2026-12-26: online szerepjáték a világ másik felén élőkkel).

const EST := {
	"nightmoth": {
		"a": {"o": ["bluem. where are you", "the city is open. we wait for you"], "v": [["which city?", "melyik"], ["i come", "jon"], ["i have homework", "lecke"]]},
		"melyik": {"o": ["INTERNET, then BLACK HARBOUR. you know it. you had the red coat last time"], "v": [["i come", "jon"]]},
		"lecke": {"o": ["i too. it is seven in the morning and i have not started"], "v": [["ok. i come", "jon"]]},
		"jon": {"o": ["mau.lobo is on the roof again"]}},
	# a böngészőben: többen játsszák, a the.city meséli. [ki, mit]; a válasz harmadik tagja: kinek jár, a negyedik: mi lesz belőle
	"blackharbour": {
		"a": {"o": [["the.city", "- the sun is gone. who are you tonight? -"]], "v": [["- somebody who used to dance -", "ebred", "", "tanc"], ["- somebody with a dog -", "ebred", "", "kutya"], ["- somebody who does not talk -", "ebred", "", "csend"]]},
		"ebred": {"o": [["the.city", "- good. you wake up under an old theatre. you are hungry -"], ["mau.lobo", "- i am on the roof -"], ["nightmoth", "he is always on the roof"]], "v": [["- i climb to the roof -", "teto"], ["- i open the door to the stage -", "szinpad"], ["- i listen -", "dob"]]},
		"dob": {"kocka": ["sziv", "gyomor"]},
		"sziv": {"o": [["the.city", "- one heart. above you. slow, not afraid -"]], "v": [["- i follow it -", "szek"], ["- i leave it alone. i go to the roof -", "teto"]]},
		"gyomor": {"o": [["the.city", "- you hear only your stomach -"], ["mau.lobo", "i hear it also"]], "v": [["- i go to the stage -", "szinpad"], ["- i go to the roof. sorry -", "teto"]]},
		"szinpad": {"o": [["the.city", "- the stage is dark. one lamp is still on. on a chair there is a coat -"]], "v": [["- i take the coat -", "kabat"], ["- i step into the light -", "feny"], ["- i dance -", "tanc", "tanc"], ["- the dog goes first -", "eb", "kutya"], ["- i wait. i have time -", "szek", "csend"]]},
		"kabat": {"o": [["the.city", "- it is red. it fits. in the pocket there is a ticket, 1931 -"]], "v": [["- whose is it? -", "szek"], ["- mine now -", "teto"]]},
		"feny": {"o": [["the.city", "- vampires hate the light -"], ["nightmoth", "- not this one -"], ["the.city", "- ok. not this one -"]], "v": [["- i stay until it goes out -", "szek"], ["- enough. to the roof -", "teto"]]},
		"tanc": {"o": [["the.city", "- the floor remembers you. in the last row one seat folds down -"]], "v": [["- i do not stop -", "vegig"], ["- i look -", "szek"]]},
		"eb": {"o": [["the.city", "- the dog finds somebody in the last row and lies down on his feet -"]], "v": [["- i sit down also -", "szek"]]},
		"szek": {"o": [["the.city", "- an old man in the last row. he waited sixty years for the second act -"]], "v": [["- i drink -", "iszik"], ["- i play the second act for him -", "vegig"], ["- i ask his name -", "neve"]]},
		"neve": {"o": [["the.city", "- he has forgotten it. he asks yours -"]], "v": [["- bluem -", "bluem"], ["- i also have forgotten -", "vegig"]]},
		"bluem": {"o": [["the.city", "- he says it is a good name for a theatre -"]], "v": [["- i play the second act for him -", "vegig"], ["- to the roof -", "teto"]]},
		"iszik": {"o": [["the.city", "- he says: at last. and he claps, very quiet -"], ["mau.lobo", "wow"], ["nightmoth", "now i am sad and here the sun is shining"]], "v": [["- i carry him home -", "teto"], ["- i take his seat for one night -", "teto"]]},
		"vegig": {"o": [["the.city", "- he claps alone. it is loud like a full house -"], ["nightmoth", "- i clap too. from the street -"]], "v": [["- i bow -", "teto"], ["- i run away to the roof -", "teto"]]},
		"teto": {"o": [["mau.lobo", "- welcome to my roof. half of a pigeon? -"]], "v": [["- thank you. i eat it -", "galamb"], ["- no. i am proud -", "buszke"], ["- the dog says yes -", "galamb", "kutya"]]},
		"galamb": {"o": [["mau.lobo", "- now we are family -"], ["nightmoth", "- i see a ship in the harbour. it has no lights -"]], "v": [["- where does it go? -", "hova"], ["- i go to the ship -", "hajo"], ["- i stay up here -", "marad"]]},
		"buszke": {"o": [["mau.lobo", "- proud and hungry. i know this. i eat both halfs -"], ["nightmoth", "- i see a ship in the harbour. it has no lights -"]], "v": [["- where does it go? -", "hova"], ["- i go to the ship -", "hajo"], ["- i stay up here -", "marad"]]},
		"hova": {"o": [["the.city", "- away. nobody came back. one sent a card. it was only blue -"]], "v": [["- i go -", "hajo"], ["- i stay. somebody must read the cards -", "marad"], ["- does it take dogs? -", "ebhajo", "kutya"]]},
		"ebhajo": {"o": [["the.city", "- the captain looks at the dog. then at you. the dog yes -"]], "v": [["- then we stay both -", "marad"], ["- he comes under my coat -", "hajo"]]},
		"hajo": {"o": [["the.city", "- the harbour becomes small -"], ["mau.lobo", "- i wave -"], ["nightmoth", "- i do not wave. but i stand there -"], ["mau.lobo", "sorry. my mother needs the phone"], ["nightmoth", "mine also"], ["the.city", "mine too. sunrise, everybody"]], "v": [["again from the beginning?", "ujra"]]},
		"marad": {"o": [["the.city", "- the ship leaves without a sound. three on one roof -"], ["nightmoth", "- nobody says something. it is good -"], ["mau.lobo", "sorry. my mother needs the phone"], ["nightmoth", "mine also"], ["the.city", "mine too. sunrise, everybody"]], "v": [["again from the beginning?", "ujra"]]},
		"ujra": {"o": [["the.city", "five minutes. i tell her it is for school"]], "v": [["who are we tonight?", "a"]]}},
	"blauer.elefant": {
		"a": {"o": ["hallo! du bist aus ungarn?", "ich brauche ein wort. was heisst fernweh auf ungarisch?"], "v": [["elvágyódás", "szo"], ["das haben wir nicht", "nincs"], ["was ist fernweh?", "mi"]]},
		"mi": {"o": ["wie heimweh. nur in die andere richtung"], "v": [["dann hab ich das", "van"], ["elvágyódás", "szo"]]},
		"szo": {"o": ["wie spricht man das??"], "v": [["langsam", "lassan"], ["gar nicht. man seufzt nur", "sohaj"]]},
		"nincs": {"o": ["kein wort dafür? oder kein gefühl?"], "v": [["kein wort", "van"], ["kein geld", "penz"]]},
		"van": {"o": ["ich auch. ich wohne neben einem flughafen"], "v": [["wohin fliegen die?", "hova"]]},
		"lassan": {"o": ["ich hab es meinem bruder gesagt. er denkt, ich bin krank"], "v": [["wofür brauchst du das?", "hova"]]},
		"sohaj": {"o": ["das kann ich schon"], "v": [["wofür brauchst du das?", "hova"]]},
		"penz": {"o": ["haha. das wort kenne ich"], "v": [["wofür brauchst du das?", "hova"]]},
		"hova": {"o": ["ich sammle. ich habe es schon in elf sprachen", "du bist die zwölfte"]}},
	"zsolti83": {
		"a": {"o": ["szia", "fiú v lány, hány éves, honnan?"], "v": [["zsolti, én vagyok az. a suliból", "suli"], ["99, fiú, a szomszédból", "vicc"], ["te kezdd", "kezd"]]},
		"kezd": {"o": ["17, fiú, a mellettem lévő padból írok neked mindjárt, ha így haladunk", "bluem??"], "v": [["na, csakhogy", "suli"]]},
		"vicc": {"o": ["bandi bácsi??", "de jó, h van gépe"], "v": [["zsolti, én vagyok az. a suliból", "suli"], ["fiam, vidd be a kukát", "kuka"]]},
		"kuka": {"o": ["elnézést, viszem", "...", "várj", "BLUEM"], "v": [["kivitted?", "kivitte"]]},
		"kivitte": {"o": ["ki", "matek megvan?"], "v": [["meg", "meg"], ["mi volt feladva?", "nincs"]]},
		"suli": {"o": ["ja", "akkor nem kell bemutatkoznom", "matek megvan?"], "v": [["meg", "meg"], ["mi volt feladva?", "nincs"], ["neked úgyse adom oda", "nem"]]},
		"meg": {"o": ["beolvasod?"], "v": [["reggel a buszon", "vege"], ["a hármast én se tudtam", "vege"]]},
		"nincs": {"o": ["akkor már ketten vagyunk"], "v": [["reggel a buszon?", "vege"]]},
		"nem": {"o": ["tudtam", "a külföldi haverodnak bezzeg írsz"], "v": [["honnan tudod?", "tud"]]},
		"tud": {"o": ["ő az egyetlen, akinél mindig fent vagy"], "v": [["reggel a buszon", "vege"]]},
		"vege": {"o": ["oké. megyek, anyám tárcsázni akar"]}}}

var nev := ""
var chat: Array = []       # [{ki, s}]
var opc: Array = []        # a választható sorok szövege
var _hova: Array = []
var jell := ""             # a szerepjátékban: ki vagyok ma este
var ir := -1.0
var uj := false
var el := false            # fent van-e
var _cs := "a"
var _i := 0
var _t := 0.0

func _init(n: String, kesik: float) -> void:
	nev = n
	_t = kesik

# mindent elmondott, és Bluemnek sincs mit felelnie
func vege() -> bool:
	return opc.is_empty() and not EST[nev][_cs].has("v") and not EST[nev][_cs].has("kocka") and _i >= EST[nev][_cs].o.size()

func lep(dt: float, latszik: bool) -> void:
	if not el or not opc.is_empty():
		ir = -1.0
		return
	var cs: Dictionary = EST[nev][_cs]
	if cs.has("kocka"):      # tízoldalú kocka, mindenki látja
		_t -= dt
		if _t < 0.0:
			var d := randi_range(1, 10)
			chat.append({"ki": 2, "s": "bluem: %d" % d})
			_cs = cs.kocka[0 if d > 4 else 1]
			_t = 1.6
		return
	if _i < cs.o.size():
		var kitol: String = cs.o[_i][0] if cs.o[_i] is Array else nev
		var s: String = cs.o[_i][1] if cs.o[_i] is Array else cs.o[_i]
		_t -= dt
		ir = ir + dt if _t < minf(0.4 + s.length() * 0.03, 2.0) and ir >= 0.0 else 0.0 if _t < 2.0 else -1.0
		if _t <= 0.0:
			chat.append({"ki": 1, "s": s, "nev": kitol})
			_i += 1
			_t = 1.6
			ir = -1.0
			uj = not latszik
			Beall.hang("kvak", -15.0 if not latszik else -10.0, randf_range(0.96, 1.04))
	elif cs.has("v"):
		for v in cs.v:
			if v.size() > 2 and v[2] != "" and v[2] != jell:
				continue
			opc.append(v[0])
			_hova.append(v)

func valaszt(i: int) -> void:
	chat.append({"ki": 0, "s": opc[i]})
	Beall.hang("betu", -14.0, 0.9)
	_cs = _hova[i][1]
	if _hova[i].size() > 3:
		jell = _hova[i][3]
	opc = []
	_hova = []
	_i = 0
	_t = 2.6
