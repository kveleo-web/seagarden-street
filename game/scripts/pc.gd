extends Jelenet
# 3. fejezet: a korai windowsos gép, Bluem tizenhét-tizennyolc (Virág, 2026-12-26). Tájprogram CD-ről, üzenetek egy
# levelezőtárssal, angolul; a gépen apával osztozik.
# Betárcsázós net, ami csak akkor megy, ha senki nem telefonál. A végén postán jön egy CD.
# A sziget képét a játékos állítja be, és a gép tényleg kiszámolja (Sziget). Az üzeneteket a játék nem fordítja le.

const K := Vector2(70, 14)          # a képernyő bal felső sarka, 288×180
const TARS := "rainboat"
const IKONOK := ["ARCHIPEL", "INTERNET", "KVAK", "PALETTA"]
const APA := ["monza.bmp", "szamla.xls", "szerzodes.doc", "szerzodes jo.doc", "szerzodes ez a jo.doc", "NE TOROLD.txt"]
var _jelszo := Szamok.new()         # apu jelszava: Bluem születésnapja (Virág, 2026-12-28); a szám a folyosói automatánál is előkerül
var _nyitva := false
var _fiok := -1                     # a levelezőben: -1 választ, 0 Bluemé, 1 apué
var _lev := 0
var _levnyit := false
var _apasel := 5
const FW := 104                     # a festő vászna, kétképpontos pontokkal
const FH := 64
const FESTEK := [Color("f8f5ea"), Color("1e1520"), Color("26406a"), Color("3e6cae"), Color("94bcd8"), Color("c23446"), Color("f6b85a"), Color("4c8444"), Color("c85690")]
const GOLYOK := [["mag", 0, "ISLAND"], ["magas", 5, "HEIGHT"], ["viz", 5, "SEA LEVEL"], ["eg", 4, "SKY"], ["ko", 4, "MATERIAL"], ["gomb", 3, "SPHERE"], ["", 0, "RENDER"]]
const SEB := 640.0                  # ennyi képpont másodpercenként
const SZURKE := Color("bdb8ae")
const VILAGOS := Color("ece8dc")
const SOTET := Color("6e6a66")
const TINTA := Color("1e1520")

var lap := ""                       # próbához: rögtön a böngészőben
var gyorsan := false                # próbához: éjszakától
var vissza := false                 # próbához: a borítéktól
var _t: Texture2D = load("res://art/fejezet3/pc_targyak.png")
var _ablak := "asztal"
var _sel := 0
var _g := 0                         # kiválasztott golyó
var _s := Sziget.new()
var _szamol := false
var _adag := 0.0
var _kesz_kep: Sziget               # az utolsó kész kép: ezt lehet elküldeni
var _hatterkep: Sziget              # ugyanaz nagyban, a végére
var _telefon := false               # valaki beszél a vonalon
var _vonal := "nincs"               # nincs | tarcsaz | el | foglalt
var _tarcsa := 0.0
var _parna := 0.0
var _zaj := 0.0
var _ejjel := false
var _lampa := 0.0                   # éjjel az előszoba lámpája
var _ora := [19, 42]
var _oramp := 0.0
var _chat: Array = []
var _ir := -1.0                     # a másik épp ír
var _opc: Array = []
var _opcsel := 0
var _opcbe := 0.0
var _szoba: Array = []              # választás a szobában (kulcsok)
var _rect: Array = []
var _felt := -1.0                   # mennyi ment át a képből
var _uj := false                    # olvasatlan üzenet
var _felmax := 1.0                  # idáig mehet át a kép (este megszakad)
var _tobbi := [Kvak.new("nightmoth", 9.0), Kvak.new("blauer.elefant", 5.0), Kvak.new("zsolti83", 14.0)]
var _vamp := Kvak.new("blackharbour", 1.2)
var _lap := ""                      # a böngésző lapja: "" a kezdőlap
var _link := 0
var _toltve := 0.0                  # a macskás lap képe soronként jön
var _macska: Texture2D = load("res://art/fejezet3/macska_lap.png")
var _alhat := false                 # éjjel: mehet aludni, ha akar
var _alku := ["pc_al1", "pc_al2", "pc_al3"]
var _vonalban := 0.0
signal _lefekszik
var _kivel := 0                     # 0: a levelezőtárs, 1-3: a többiek
var _nev := "untitled.bmp"
var _boritek := -1.0
var _vaza := PackedByteArray()      # egérrel rajzolt váza, félbehagyva; a játékos folytathatja
var _vtex: ImageTexture
var _vkep: Image
var _ecs := Vector2(66, 30)         # az ecset: késve és remegve követi a kezet
var _celpont := Vector2(66, 30)
var _szin := 3
var _festett := 0
var _vaza_volt := false
var _kint := false                  # a váza kinyomtatva, bekeretezve
var _apa: Texture2D = load("res://art/fejezet3/apa_hatterkep.png")
var _cd := -1.0
var _cdszam := 0
var _anyu: AnimatedSprite2D
var _modem := AudioStreamPlayer.new()
var _zene := AudioStreamPlayer.new()
var _fedo: ColorRect
signal kapcsolt
signal _dontott(i)
signal _gombnyomas

func _ready() -> void:
	super._ready()
	anyuzaj("anyu_szoba", -22.0)
	hatter(load("res://art/fejezet3/pc_szoba.png"))
	Rajz.uj(self, -8, _eloszoba_rajz)
	Rajz.uj(self, -5, _kep_rajz)
	Rajz.uj(self, 4, _targy_rajz)
	add_child(_modem)
	add_child(_zene)
	_modem.stream = load("res://hang/modem.wav")
	_fedo = ColorRect.new()
	_fedo.color = Color(0.03, 0.03, 0.05, 0.0)
	_fedo.size = Vector2(480, 270)
	_fedo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fedo.z_index = 45
	ui.add_child(_fedo)
	var v := Node2D.new()
	v.draw.connect(_szoba_rajz.bind(v))
	ui.add_child(v)
	set_meta("szoba", v)
	Beall.hatterhang("zsongas", -28.0)
	_vaza_rajz()
	sugo("sug_pc")
	_menet()
	if lap != "":
		_vonal = "el"
		_ablak = "net"
		_lap = lap
		_naplo = 2

# --- a történet ---
func _menet() -> void:
	if not gyorsan and not vissza:
		_anyu_beszel()
		await kapcsolt
		await _este()
	else:
		_kesz_kep = _s
		_szamol = true
		_felt = 0.62
	if not vissza:
		await _fedodik(1.0)
		_ejjel = true
		_ora = [0, 31]
		_ablak = "asztal"
		_sel = 1
		await var_(0.8)
		await _fedodik(0.0)
		await kapcsolt
		await _ejszaka()
	await _fedodik(1.0)
	await _boritekos()
	vege.emit(null)

func _anyu_beszel() -> void:
	_telefon = true
	var hol := {"hol": Vector2(436, 96), "auto": 1.6}
	await var_(1.2)
	for k in ["pc_t1", "pc_t2", "pc_t4", "pc_t5", "pc_t6", "pc_t7"]:
		if not _telefon:
			return
		if _szoba.is_empty() and not _foglalt:
			await mond(null, k, hol)
		_vonalban = 6.0
		while _vonalban > 0.0 and _telefon:
			await get_tree().process_frame
			_vonalban -= get_process_delta_time()
	while _foglalt or not _szoba.is_empty():
		await get_tree().process_frame
	if _telefon:
		await mond(null, "pc_t3", hol)
		_telefon = false
		Beall.hang("kattan", -10.0, 0.8)

# Bluem elkéri a vonalat
func _alkudozik() -> void:
	if _foglalt or not _telefon:
		return
	_foglalt = true
	var l := _alku.duplicate()
	var i := await _szobaban(l)
	var k: String = l[i]
	await mond(null, k + "v", {"hol": Vector2(436, 96), "auto": 1.4})
	if k == "pc_al1":
		_alku.erase(k)
	else:
		await var_(0.5)
		_telefon = false
		_vonal = "nincs"
		Beall.hang("kattan", -8.0, 0.8)
	_foglalt = false

func _este() -> void:
	_felmax = 0.62
	for i in [0, 2]:
		_tobbi[i].el = true
	await _o("hi bluem! you are late")
	match await _valaszol(["my mother was on the phone", "the phone was busy. always busy", "i was here all day. the line was not"]):
		0: await _o("here it is my sister. always")
		1: await _o("here my sister. always")
		2: await _o("haha. my sister also says this about me")
	await _o("did you finish the island?")
	if _kesz_kep == null:
		match await _valaszol(["it is still counting", "not yet. it counts so slow", "nearly. i changed the sky again"]):
			0: await _o("ok. i wait. i have tea")
			1: await _o("then i make more tea")
			2: await _o("again!! what was wrong with the old sky")
		var t := 0.0
		while _kesz_kep == null:
			await get_tree().process_frame
			t += get_process_delta_time()
			if t > 9.0 and t < 100.0 and _anyu == null and not _telefon and _szoba.is_empty():
				t = 100.0
				await mond(null, "pc_apa1", {"hol": Vector2(436, 96), "auto": 1.2})
				if await _szobaban(["pc_apa2", "pc_apa2b", "pc_apa2c"]) == 2:
					await mond(null, "pc_apa5", {"hol": Vector2(436, 96), "auto": 1.2})
		await var_(1.0)
		await _o("and??")
	match await _valaszol(["yes. i send it", "yes!! open your hands", "only if you do not laugh"]):
		1: await _o("they are open")
		2: await _o("i laugh only at my own pictures. send")
	_felt = 0.0
	await _elerte(0.12)
	await _o("i see sky", 0.4)
	await _o("it is slow. tell me. what do you see from your window?")
	match await _valaszol(["a street. and a dog who hates the postman", "the garden. and the house on the other side", "nothing. my father sits in front of it"]):
		0: await _o("here they are friends. it is very boring")
		1: await _o("here is water. and a man, he fishes a bicycle")
		2: await _o("haha. what does he see?")
	await _elerte(0.34)
	_jon_anyu("pc_leteszed")
	await _gombnyomas
	await _o("and now the top of a mountain", 0.4)
	await _elerte(0.55)
	await mond(_anyu, "pc_szamla", {"auto": 1.0})
	_kimegy()
	await _elerte(0.62)
	_ir = 0.0
	await var_(1.0)
	_ir = -1.0
	_chat.append({"ki": 1, "s": "what is und"})
	_telefon = true
	_vonal = "nincs"
	_opc = []
	Beall.hang("kattan", -4.0, 0.7)
	for c in [_chat, _tobbi[0].chat, _tobbi[2].chat]:
		if not c.is_empty():
			c.append({"ki": 2, "s": Beall.t("pc_megszakadt")})
	await var_(1.4)
	await mond(null, "pc_hivas", {"hol": Vector2(436, 96), "auto": 1.4})
	await var_(1.4)
	_telefon = false
	_felmax = 1.0

func _szobaban(l: Array) -> int:
	_szoba = l
	_opcsel = 0
	_opcbe = 0.0
	var i: int = await _dontott
	_szoba = []
	await mond(null, l[i], {"hol": Vector2(240, 214), "auto": 0.8})
	return i

func _jon_anyu(k: String) -> void:
	_anyu = figura("anyu_nagy", 456.0, 205.0, true)
	_anyu.modulate = Color(0.95, 0.88, 0.86, 0.0)
	create_tween().tween_property(_anyu, "modulate:a", 1.0, 0.25)
	await setal(_anyu, 428.0, 30.0)
	await mond(_anyu, k, {"auto": 1.0})
	if await _szobaban(["pc_mindjart", "pc_atmegy", "pc_kit"]) == 2:
		await mond(_anyu, "pc_kit2", {"auto": 0.8})
	_gombnyomas.emit()

func _kimegy() -> void:
	if _anyu == null:
		return
	var a := _anyu
	_anyu = null
	await setal(a, 456.0, 34.0)
	var tw := create_tween()
	tw.tween_property(a, "modulate:a", 0.0, 0.25)
	tw.tween_callback(a.queue_free)

func _ejszaka() -> void:
	_tobbi[2].el = not _tobbi[2].vege()      # aki félbehagyta vele, annál éjjel is fent van (Virág, 2026-12-27: „nem tudtam rákattintani”)
	_tobbi[1].el = true
	var k: Sziget = _kesz_kep
	await _o("you are back!!")
	await _o("i have the sky and the top of a mountain. what is under it?")
	match await _valaszol(["wait. now comes the rest", "you must be patient", "guess"]):
		2: await _o("a cow?")
	_felt = maxf(_felt, 0.62)
	await _elerte(1.0)
	await var_(1.2)
	await _o("ohh")
	# azt mondja, ami tényleg a képen van
	if k.gomb > 0:
		await _o("there is a ball in the air")
		match await _valaszol(["it is a mirror. look, the island is in it", "yes. i do not know why", "every picture needs a ball"]):
			0: await _o("i looked. now i search me in it")
			1: await _o("good. do not find out")
			2: await _o("i tell this to my art teacher")
	elif k.eg == 3:
		await _o("it is night there. here also")
	elif k.eg == 1:
		await _o("so much blue. here everything is grey since october")
	else:
		await _o("the sky burns. is it morning or evening?")
		match await _valaszol(["evening. you can stay longer", "morning. nobody is awake", "it is a computer. it is what i want"]):
			0: await _o("ok. i stay")
			1: await _o("then i am quiet")
			2: await _o("then i want also a computer")
	if k.viz >= 4:
		await _o("the water is very high. your island drowns")
	elif k.magas == 0:
		await _o("the mountain is so small. like here")
	await _o("where is this?")
	match await _valaszol(["nowhere. i made it", "only in my computer", "five minutes behind my house"]):
		0: await _o("i want to go there")
		1: await _o("then i must go into your computer")
		2: await _o("you lie!! but i want to go there")
	await _o("has it a name?")
	if await _valaszol(["no. but my street has a good name. in german: seegarten", "seegarten. like my street", "the island of bluem"]) == 2:
		await _o("no. a real name. how is your street called?")
		await _valaszol(["in german it is seegarten", "something with a garden and a lake. seegarten"])
	await _o("SEA GARDEN?? you live at the sea??")
	match await _valaszol(["no!! see is a lake in german. only a lake", "there is no sea here. nowhere", "yes. at the sea"]):
		2: await _o("i knew it. i saved it")
		_: await _o("too late. i saved it")
	_nev = "seagarden.bmp"
	await var_(0.8)
	await _o("what music do you hear there?")
	match await _valaszol(["what comes in the radio", "always the same five songs", "my father watches motor races. only this"]):
		0: await _o("then you need help")
		1: await _o("oh no. which five")
		2: await _o("that is a kind of music. but you need help")
	await _o("give me your address")
	match await _valaszol(["what?", "with real post??", "only if i can send something back"]):
		2: await _o("send me the sea")
	await _o("everything what i like, on one cd")
	await _o("now i sleep. good night, sea garden")
	await _valaszol(["good night", "sleep well", "it is already tomorrow"])
	# innentől addig marad fent, ameddig akar
	_alhat = true
	_sel = 5
	if _ablak == "uzenet" and _kivel == 0:
		await var_(1.2)
		_ablak = "asztal"
		sugo("sug_pc")
	await _lefekszik

func _boritekos() -> void:
	_ablak = "asztal"
	_ejjel = false
	_vonal = "nincs"
	_ora = [15, 10]
	_sel = 0
	_chat = []
	_felt = -1.0
	_nev = "seagarden.bmp"
	_hatterkep = Sziget.new(288, 168)
	_hatterkep.masol(_kesz_kep if _kesz_kep else _s)
	while not _hatterkep.kesz:
		_hatterkep.szamol(4000, 12.0)
		await get_tree().process_frame
	_ablak = "kep"
	sugo("")
	_kint = true
	await _fedodik(0.0)
	await var_(0.8)
	await mond(null, "pc_apa3", {"hol": Vector2(436, 96), "auto": 1.2})
	await mond(null, "pc_apa4", {"hol": Vector2(240, 214), "auto": 0.8})
	await var_(0.5)
	_anyu = figura("anyu_nagy", 456.0, 205.0, true)
	await setal(_anyu, 424.0, 30.0)
	await mond(_anyu, "pc_level", {"auto": 0.8})
	create_tween().tween_property(self, "_boritek", 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await var_(0.5)
	Beall.hang("betu", -4.0, 0.5)
	await _kimegy()
	sugo("sug_pc")
	await _gombnyomas
	Beall.hang("lepes", -10.0, 1.8)
	_cd = 0.0
	await var_(0.5)
	await _gombnyomas
	sugo("")
	create_tween().tween_property(self, "_cd", 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(0.9, false).timeout
	Beall.hang("kattan", -6.0, 0.8)
	_boritek = -1.0
	await var_(0.6)
	_szam(1, 0.0)
	await _var_vagy_nyom(27.0)
	_szam(2, 0.0)
	await get_tree().create_timer(5.2, false).timeout
	_anyu = figura("anyu_nagy", 456.0, 205.0, true)
	await setal(_anyu, 428.0, 36.0)
	await mond(_anyu, "pc_elromlott", {"auto": 1.2})
	await _szobaban(["pc_ilyen", "pc_ilyen2", "pc_ilyen3"])
	await mond(_anyu, "pc_vissza", {"auto": 1.2})
	_szam(1, 22.0)
	await var_(1.5)
	# anyu ott marad az ajtóban, és hallgatja
	await _var_vagy_nyom(13.0)
	create_tween().tween_property(_zene, "volume_db", -40.0, 2.4)
	await _fedodik(1.0, 2.2)

func _szam(n: int, tol: float) -> void:
	_cdszam = n
	_zene.stream = load("res://hang/cd_alter.ogg" if n == 1 else "res://hang/cd_metal.ogg")
	_zene.volume_db = -9.0
	_zene.play(tol)

func _var_vagy_nyom(mp: float) -> void:
	var a := {"k": false}
	var fn := func(): a.k = true
	await var_(1.0)
	_gombnyomas.connect(fn, CONNECT_ONE_SHOT)
	var t := 0.0
	while t < mp and not a.k:
		await get_tree().process_frame
		if not get_tree().paused:
			t += get_process_delta_time()
	if _gombnyomas.is_connected(fn):
		_gombnyomas.disconnect(fn)

func _fedodik(a: float, t := 0.9) -> void:
	if t <= 2.0:
		await Beall.takar(_fedo, a > 0.5)
		return
	var tw := create_tween()
	tw.tween_property(_fedo, "color:a", a, t)
	await tw.finished

func _elerte(a: float) -> void:
	while _felt < a:
		await get_tree().process_frame

# --- az üzenetek ---
func _o(s: String, var_mp := 0.9) -> void:
	await var_(var_mp)
	_ir = 0.0
	await get_tree().create_timer(minf(0.5 + s.length() * 0.035, 2.4), false).timeout
	_ir = -1.0
	_chat.append({"ki": 1, "s": s})
	_uj = _ablak != "uzenet" or _kivel != 0
	Beall.hang("kvak", -10.0)

func _valaszol(l: Array) -> int:
	await var_(0.4)
	_opc = l
	_opcsel = 0
	_opcbe = 0.0
	var i: int = await _dontott
	_opc = []
	# begépeli
	_chat.append({"ki": 0, "s": ""})
	var s: String = l[i]
	for n in s.length():
		_chat[-1].s = s.substr(0, n + 1)
		if n % 3 == 0:
			Beall.hang("betu", -16.0, randf_range(0.85, 1.1))
		await get_tree().create_timer(0.028, false).timeout
	return i

# --- a vonal ---
func _tarcsaz() -> void:
	if _vonal in ["tarcsaz", "el"]:
		return
	_vonal = "tarcsaz"
	_tarcsa = 0.0
	_zaj = 0.0
	if _telefon:
		_modem.volume_db = -14.0
		_modem.play(0.8)
		await get_tree().create_timer(0.7, false).timeout
		_modem.stop()
		_vonal = "foglalt"
		await mond(null, "pc_beszelek", {"hol": Vector2(436, 96), "auto": 1.0})
		return
	_modem.play()
	if _ejjel:
		sugo("sug_parna")
	var hossz := _modem.stream.get_length()
	while _tarcsa < hossz:
		await get_tree().process_frame
		if get_tree().paused:
			continue
		var dt := get_process_delta_time()
		_tarcsa += dt
		if _ejjel:
			if _parna < 0.7:
				_zaj += dt * (1.0 if _tarcsa > 0.8 else 0.4)
			if _zaj > 2.3:
				_modem.stop()
				_vonal = "nincs"
				await _felebredtek()
				sugo("sug_pc")
				return
	_vonal = "el"
	Beall.hang("ding", -18.0, 1.4)
	sugo("sug_pc")
	await var_(0.7)
	_ablak = "uzenet"
	_kivel_ir(0)
	sugo("sug_kvak")
	kapcsolt.emit()

func _felebredtek() -> void:
	Beall.hang("kattan", -8.0, 1.1)
	create_tween().tween_property(self, "_lampa", 1.0, 0.08)
	await var_(0.7)
	await mond(null, "pc_ejjel", {"hol": Vector2(436, 96), "auto": 1.0})
	await _szobaban(["pc_alszom", "pc_alszom2", "pc_alszom3"])
	await var_(1.0)
	Beall.hang("kattan", -8.0, 0.9)
	create_tween().tween_property(self, "_lampa", 0.0, 0.08)

# --- irányítás ---
func _unhandled_input(e: InputEvent) -> void:
	var katt: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	var ok := e.is_action_pressed("ok")
	var lep := int(e.is_action_pressed("le")) - int(e.is_action_pressed("fel"))
	var old := int(e.is_action_pressed("jobbra")) - int(e.is_action_pressed("balra"))
	# választás a szobában
	if not _szoba.is_empty():
		_valaszt(e, katt, ok, lep + old, _szoba.size())
		return
	if _boritek >= 0.0 or _cdszam > 0:
		if ok or katt:
			_gombnyomas.emit()
		return
	if _ablak == "kep" or _fedo.color.a > 0.3:
		return
	if e.is_action_pressed("megse") or (katt and _ablak != "asztal" and Rect2(K + Vector2(274, 0), Vector2(14, 12)).has_point(e.position)) or (katt and _iksz().has_point(e.position)):
		if _ablak != "asztal":
			if _ablak == "paletta":
				_vazat_latjak()
			if _ablak == "net" and _lap != "" and _vonal == "el":
				_lap = ""
				sugo("sug_pc")
				return
			if _ablak == "posta" and _fiok >= 0 and not katt:      # egyet hátra: levél, lista, fiókok
				if _levnyit:
					_levnyit = false
				else:
					_lev = _fiok
					_fiok = -1
					_jelszo = Szamok.new()
				return
			_ablak = "asztal"
			sugo("sug_pc" if _vonal != "tarcsaz" else _sugo_kulcs)
		return
	if katt and _ablak != "uzenet" and _vonal == "el" and Rect2(K + Vector2(40, 168), Vector2(90, 12)).has_point(e.position):
		_nyit(2)
		return
	match _ablak:
		"asztal":
			if lep + old != 0:
				var ik := _ikonok()
				_sel = ik[posmod(ik.find(_sel) + lep + old, ik.size())]
				Beall.hang("betu", -18.0, 0.9)
			elif ok:
				_nyit(_sel)
			elif e is InputEventMouse:
				for i in _ikonok():
					if Rect2(K + (_ikonhely(i) - Vector2(32, 10)), Vector2(64, 34)).has_point(e.position):
						_sel = i
						if katt:
							_nyit(i)
		"archipel":
			if lep:
				_g = posmod(_g + lep, 7)
				Beall.hang("betu", -18.0, 0.8 + _g * 0.05)
			elif old:
				_allit(old)
			elif ok:
				if _g == 6:
					_indit()
				else:
					_allit(1)
			elif e is InputEventMouse:
				for i in 7:
					if Rect2(K + Vector2(2, 14 + i * 21), Vector2(72, 20)).has_point(e.position):
						if katt:
							_g = i
							if i == 6:
								_indit()
							else:
								_allit(1)
		"net" when _vonal == "el":
			_bongeszo_be(e, katt, ok, lep, old)
		"net" when _telefon:
			if ok or (katt and Rect2(K + Vector2(88, 92), Vector2(112, 18)).has_point(e.position)):
				Beall.hang("kattan", -14.0, 1.4)
				_alkudozik()
		"net":
			if ok or (katt and Rect2(K + Vector2(98, 92), Vector2(92, 18)).has_point(e.position)):
				if _vonal != "tarcsaz" and _lampa == 0.0:
					_tarcsaz()
		"apa":
			var hol := Rect2(K + Vector2(88, 52), Vector2(142, APA.size() * 12))
			if katt and hol.has_point(e.position):
				_apasel = clampi(int((e.position.y - hol.position.y) / 12.0), 0, APA.size() - 1)
			elif lep != 0:
				_apasel = posmod(_apasel + lep, APA.size())
				Beall.hang("betu", -12.0, 1.2)
			if ok or (katt and hol.has_point(e.position)):
				Beall.hang("kattan", -14.0, 1.4)
				if _apasel == 5:      # apa jegyzete a gép kezeléséről
					_ablak = "jegyzet"
				else:
					Beall.hang("ding", -20.0, 0.5)
		"posta":
			var hany := 2 if _fiok < 0 else 1 if _fiok == 0 else 4
			var lista := Rect2(K + Vector2(48, 44), Vector2(212, hany * 16))
			if _fiok == 1 and not _nyitva:
				if _jelszo.be(e, K + Vector2(80, 86)) == "jo":
					_nyitva = true
					_lev = 0
					Beall.hang("ding", -18.0, 1.2)
				return
			if _levnyit:
				if ok or katt:
					_levnyit = false
					Beall.hang("kattan", -14.0, 1.2)
				return
			if katt and lista.has_point(e.position):
				_lev = clampi(int((e.position.y - lista.position.y) / 16.0), 0, hany - 1)
			elif lep != 0 and hany > 1:
				_lev = posmod(_lev + lep, hany)
				Beall.hang("betu", -12.0, 1.2)
			if ok or (katt and lista.has_point(e.position)):
				Beall.hang("kattan", -14.0, 1.4)
				if _fiok < 0:
					_fiok = _lev
					_lev = 0
				else:
					_levnyit = true
					if _fiok == 1 and _lev in [0, 3]:
						Beall.greti = true
		"uzenet" when _vonal != "el" and _vonal != "tarcsaz" and (ok or (katt and Rect2(K + Vector2(4, 122), Vector2(280, 44)).has_point(e.position))):      # megszakadt: innen is vissza lehet hívni a hálót
			_nyit(1)
		"uzenet":
			for i in 4:
				if katt and Rect2(K + Vector2(4 + i * 70, 13), Vector2(69, 11)).has_point(e.position):
					_kivel_ir(i)
					return
			if old != 0:
				_kivel_ir(posmod(_kivel + old, 4))
				return
			var l: Array = _opc if _kivel == 0 else _tobbi[_kivel - 1].opc
			if not l.is_empty():
				_valaszt(e, katt, ok, lep, l.size())

func _valaszt(e: InputEvent, katt: bool, ok: bool, l: int, n: int) -> void:
	if _opcbe < 0.6:
		return
	if l:
		_opcsel = posmod(_opcsel + l, n)
		Beall.hang("betu", -18.0, 1.0)
	elif ok:
		_dont(_opcsel)
	elif e is InputEventMouse:
		for i in mini(n, _rect.size()):
			if _rect[i].grow(1).has_point(e.position):
				_opcsel = i
				if katt:
					_dont(i)
					return

# a böngésző: kezdőlap három hivatkozással, és a lapok
const LAPOK := ["blackharbour", "naplok", "lama", "macska", "ora"]
var _naplo := 0
var _potyi: Texture2D = load("res://art/fejezet3/potyi_rajz.png")      # ahogy Bluem elképzeli
var _pn := 0                        # gyöngyvér hányadik bejegyzése
var _pir := ""
var _pt := 0.0
var _isen := [false, false, false]      # hozzászólt-e
var _gomb := 0
var _lama := 0                      # 0: áll, 1: eszik, 2: ül
var _lamat := 0.0
var _tanult := 0
var _evett := 0
var _lamasz := "pc_lama0"
var _lamatex: Texture2D = load("res://art/fejezet3/lama_lap.png")
func _phossz() -> int:
	var n := _pir.length()
	var t := _pt - n * 0.09 - 1.1
	return mini(n, int(_pt / 0.09)) if t < 0.0 else maxi(0, n - int(t / 0.04))

func _lap_be(e: InputEvent, katt: bool, ok: bool, l: int) -> void:
	if _lap == "naplok":
		if l:
			_naplo = posmod(_naplo + l, 3)
			Beall.hang("betu", -18.0, 0.9)
		var ir := ok
		if katt:
			for i in 3:
				if Rect2(K + Vector2(10 + i * 91, 44), Vector2(88, 14)).has_point(e.position):
					_naplo = i
			ir = Rect2(K + Vector2(14, 140), Vector2(130, 18)).has_point(e.position)
		if ir and _naplo == 2:      # gyöngyvérnek nem küldi el: beírja, aztán kitörli
			if _pir == "":
				_pir = Beall.t("pc_pir%d" % (_pn % 4 + 1))
				_pt = 0.0
		elif ir and not _isen[_naplo]:
			_isen[_naplo] = true
			Beall.hang("betu", -10.0, 0.9)
	elif _lap == "lama":
		if l:
			_gomb = posmod(_gomb + l, 2)
			Beall.hang("betu", -18.0, 0.9)
		var ny := ok
		if katt:
			for i in 2:
				if Rect2(K + Vector2(20 + i * 128, 144), Vector2(118, 16)).has_point(e.position):
					_gomb = i
					ny = true
		if ny and _lamat <= 0.0:
			Beall.hang("kattan", -14.0, 1.4)
			if _gomb == 0:
				_lama = 1
				_lamat = 2.6
				_lamasz = "pc_lama_e%d" % (_evett % 3 + 1)
				_evett += 1
			else:
				_tanult += 1
				_lamasz = "pc_lama_t%d" % ((_tanult - 1) % 5 + 1)
				_lama = 2 if (_tanult - 1) % 5 in [2, 3] else 0
				_lamat = 1.2

func _bongeszo_be(e: InputEvent, katt: bool, ok: bool, lep: int, old: int) -> void:
	if _lap == "":
		if lep + old:
			_link = posmod(_link + lep + old, 5)
			Beall.hang("betu", -18.0, 0.9)
		var megy := ok
		if e is InputEventMouse:
			for i in 5:
				if Rect2(K + Vector2(10, 47 + i * 23), Vector2(230, 22)).has_point(e.position):
					_link = i
					megy = katt
		if megy:
			Beall.hang("kattan", -14.0, 1.4)
			_lap = LAPOK[_link]
			_opcsel = 0
			_opcbe = 0.0
			_vamp.uj = false
			sugo("sug_vamp" if _lap == "blackharbour" else "sug_naplo" if _lap == "naplok" else "sug_pc")
	elif _lap == "blackharbour" and not _vamp.opc.is_empty():
		_valaszt(e, katt, ok, lep, _vamp.opc.size())
	else:
		_lap_be(e, katt, ok, lep + old)

func _dont(i: int) -> void:
	if _szoba.is_empty() and _ablak == "net":
		_vamp.valaszt(i)
		return
	if _szoba.is_empty() and _kivel > 0:
		if _tobbi[_kivel - 1].el:
			_tobbi[_kivel - 1].valaszt(i)
	else:
		_dontott.emit(i)

func _kivel_ir(i: int) -> void:
	_kivel = i
	_opcsel = 0
	_opcbe = 0.0
	Beall.hang("betu", -18.0, 0.8 + i * 0.1)
	if i == 0:
		_uj = false
	else:
		_tobbi[i - 1].uj = false

func _nyit(i: int) -> void:
	Beall.hang("kattan", -14.0, 1.4)
	if i == 5:
		_lefekszik.emit()
		return
	_ablak = ["archipel", "net", "uzenet", "paletta", "apa", "", "posta"][i]
	if i == 6:
		_fiok = -1
		_lev = 0
		_levnyit = false
	if i == 1:
		_lap = ""
	if i == 0:
		sugo("sug_arch")
	elif i == 3 and _vonal != "tarcsaz":
		sugo("sug_paletta")
	elif _vonal != "tarcsaz":
		sugo("sug_pc")
	if i == 2:
		_kivel_ir(_kivel)
		sugo("sug_kvak")

func _allit(d: int) -> void:
	if _g == 6:
		return
	if _s == _kesz_kep:      # a kész kép megmarad, új lap kezdődik
		var u := Sziget.new()
		u.masol(_s)
		_s = u
	_szamol = false
	var k: String = GOLYOK[_g][0]
	if _g == 0:
		_s.mag = posmod(_s.mag + d, 97)
	else:
		_s.set(k, posmod(_s.get(k) + d, GOLYOK[_g][1]))
	_s.ujra()
	Beall.hang("csepp", -20.0, 0.9 + _g * 0.06)

func _indit() -> void:
	if _szamol or _s.kesz:
		return
	_szamol = true
	Beall.hang("meghajto", -18.0, 0.7)

func _process(dt: float) -> void:
	super._process(dt)
	get_meta("szoba").queue_redraw()
	_opcbe = move_toward(_opcbe, 1.0, dt * 4.0)
	_oramp += dt
	if _oramp > 30.0:
		_oramp = 0.0
		_ora[1] += 1
		if _ora[1] > 59:
			_ora = [(_ora[0] + 1) % 24, 0]
	# a számolás a háttérben is megy; előnézetnek elég a két durva menet
	if not _s.kesz:
		if _szamol:
			_adag = minf(_adag + SEB * dt * (40.0 if gyorsan or vissza else 1.0), 6000.0)
			var n := _s.szamol(int(_adag), 9.0) if _adag >= 1.0 else 0
			_adag -= n
			if _s.kesz:
				_szamol = false
				_kesz_kep = _s
				Beall.hang("ding", -10.0, 1.2)
		else:
			_s.szamol(220, 7.0, 1)
	if _ablak == "paletta" and _fedo.color.a < 0.1 and _szoba.is_empty():
		_fest(dt)
	if _felt >= 0.0 and _vonal == "el":
		_felt = minf(_felmax, _felt + dt * 0.045)
	if _ir >= 0.0:
		_ir += dt
	if _vonal == "el" and _fedo.color.a < 0.1:
		_vamp.el = true
		if _ablak == "net" and _lap == "blackharbour":
			var ures := _vamp.opc.is_empty()
			_vamp.lep(dt, true)
			if ures:
				_opcbe = 0.0
		elif _ablak == "net" and _lap == "naplok":
			if _pir != "":
				var e0 := _phossz()
				_pt += dt
				if _phossz() != e0:
					Beall.hang("betu", -16.0, 0.9)
				if _pt > _pir.length() * 0.13 + 1.4:
					_pir = ""
					_pn += 1
		elif _ablak == "net" and _lap == "lama":
			_lamat -= dt
			if _lamat <= 0.0 and _lama == 1:
				_lama = 0
		elif _ablak == "net" and _lap == "macska":
			_toltve = minf(1.0, _toltve + dt * 0.035)
		for i in 3:
			var volt: bool = _tobbi[i].opc.is_empty()
			_tobbi[i].lep(dt, _ablak == "uzenet" and _kivel == i + 1)
			if volt and _kivel == i + 1:
				_opcbe = 0.0
	var nyom := _vonal == "tarcsaz" and _ejjel and (Input.is_action_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) and _tarcsa > 0.25
	_parna = move_toward(_parna, 1.0 if nyom or (_ejjel and Beall.tetlen > Beall.MAGATOL - 8.0) else 0.0, dt * 6.0)
	if _vonal == "tarcsaz" and not _telefon:
		_modem.volume_db = lerpf(-11.0, -29.0, _parna)
		_modem.pitch_scale = 1.0

# --- rajz: előszoba, telefon ---
func _eloszoba_rajz(r: Rajz) -> void:
	r.draw_texture_rect_region(_t, Rect2(406, 135, 26, 16), Rect2(169, 30 if _telefon else 4, 26, 16))
	if _telefon:      # a zsinór ki van húzva valahová, ahová nem látunk
		for i in 34:
			var u := i / 33.0
			var x := roundf(424.0 + u * 39.0)
			var y := roundf(144.0 - u * 22.0 + sin(u * PI) * (13.0 + sin(r.t * 1.3) * 2.0))
			r.p(x, y + (i % 2), 1, 1, Color("6a1a26"))
	if _ejjel and _lampa < 0.5:
		r.p(402, 88, 62, 118, Color(0.03, 0.04, 0.12, 0.8))
		for i in 7:      # résnyi holdfény a padlón
			r.p(436 + i * 2, 178 + i * 4, 9, 3, Color(0.4, 0.5, 0.7, 0.16))

# --- rajz: a képernyő ---
func _sz(r: Rajz, s: String, x: float, y: float, c := TINTA, m := 1) -> void:
	Iras.rajzol(r, s, K + Vector2(x, y), c, m)

func _tab(r: Rajz, x: float, y: float, w: float, h: float, be := false) -> void:
	r.p(K.x + x, K.y + y, w, h, SZURKE)
	r.p(K.x + x, K.y + y, w, 1, SOTET if be else VILAGOS)
	r.p(K.x + x, K.y + y, 1, h, SOTET if be else VILAGOS)
	r.p(K.x + x, K.y + y + h - 1, w, 1, VILAGOS if be else SOTET)
	r.p(K.x + x + w - 1, K.y + y, 1, h, VILAGOS if be else SOTET)

func _cim(r: Rajz, s: String, x: float, y: float, w: float) -> void:
	r.p(K.x + x, K.y + y, w, 11, Color("1f3a72"))
	_sz(r, s, x + 4, y + 2, Color("f8f8f0"))
	_tab(r, x + w - 12, y + 1, 10, 9)
	for i in 5:
		r.p(K.x + x + w - 9 + i * 1, K.y + y + 3 + i, 1, 1, TINTA)
		r.p(K.x + x + w - 5 - i * 1, K.y + y + 3 + i, 1, 1, TINTA)

func _golyo(r: Rajz, x: float, y: float, m: int, sor: Array) -> void:
	for b in range(-m, m + 1):
		for a in range(-m, m + 1):
			if a * a + b * b > m * m + m * 0.6:
				continue
			var f := 0.62 - (a * 0.45 + b * 0.55) / m * 0.55
			var h := (a + m * 0.35) * (a + m * 0.35) + (b + m * 0.4) * (b + m * 0.4)
			var c: Color = sor[clampi(int(f * 3.0 + (0.4 if (a + b) % 2 == 0 else 0.0)), 0, 2)]
			if h < m * 0.25:
				c = Color("fffaf0")
			r.p(x + a, y + b, 1, 1, c)

func _kep_rajz(r: Rajz) -> void:
	r.p(K.x, K.y, 288, 180, Color("2c7078"))
	match _ablak:
		"asztal":
			_asztal(r)
		"kep":
			r.draw_texture(_hatterkep.tex, K)
			if _cdszam > 0:
				_cd_ablak(r)
			else:
				_sz(r, _nev, 6, 156, Color("f8f8f0"))
		"archipel":
			_archipel(r)
		"net":
			_asztal(r)
			_net(r)
		"apa":
			_asztal(r)
			_apa_mappa(r)
		"posta":
			_asztal(r)
			_posta(r)
		"jegyzet":
			_asztal(r)
			_apa_mappa(r)
			_tab(r, 104, 20, 176, 122)
			_cim(r, APA[5], 106, 22, 172)
			r.p(K.x + 108, K.y + 36, 168, 102, Color("f8f5ea"))
			var j := Beall.t("pc_jegyzet").split("\n")
			for i in j.size():
				_sz(r, j[i], 113, 41 + i * 13)
		"paletta":
			_paletta(r)
		"uzenet":
			_uzenet(r)
	# tálca
	_tab(r, 0, 168, 288, 12)
	_tab(r, 2, 169, 14, 10)
	for i in 4:
		r.p(K.x + 5 + (i % 2) * 4, K.y + 171 + (i >> 1) * 3, 3, 2, [Color("c23446"), Color("62a052"), Color("4c7490"), Color("f6b85a")][i])
	if _szamol:
		_tab(r, 134, 169, 60, 10, true)
		r.p(K.x + 136, K.y + 172, roundf(56.0 * _s.arany()), 4, Color("1f3a72"))
	if _vonal == "el" and _ablak != "kep":
		var vil: bool = (_uj or _tobbi.any(func(m): return m.uj)) and int(r.t * 2.5) % 2 == 0
		_tab(r, 40, 169, 88, 10, not vil)
		if vil:
			r.p(K.x + 41, K.y + 170, 86, 8, Color("1f3a72"))
		_sz(r, "KVAK", 45, 171, Color("f8f8f0") if vil else TINTA)
	_tab(r, 248, 169, 38, 10, true)
	_sz(r, "%d:%02d" % _ora, 256, 171)
	# az üveg: halvány sorok, csillanás
	for i in 45:
		r.p(K.x, K.y + 2 + i * 4, 288, 1, Color(0, 0, 0.05, 0.05))
	for i in 14:
		r.p(K.x + 12 + i, K.y + 34 - i * 2, 3, 2, Color(0.9, 0.95, 1.0, 0.06))

func _ikonok() -> Array:
	return [0, 1, 2, 3, 6, 4] + ([5] if _alhat else [])

func _ikonhely(i: int) -> Vector2:
	return Vector2(36, 14 + i * 37) if i < 4 else Vector2(258, {4: 98, 5: 18, 6: 58}[i])

func _asztal(r: Rajz) -> void:
	r.draw_texture(_kesz_kep.tex if _kesz_kep else _apa, K + Vector2(74, 18))
	for i in _ikonok():
		var o: Vector2 = K + _ikonhely(i)
		var kiv: bool = i == _sel and _ablak == "asztal"
		match i:
			0:
				r.p(o.x - 9, o.y - 9, 18, 17, Color("26406a")); r.p(o.x - 8, o.y - 8, 16, 9, Color("f0a890")); r.p(o.x - 3, o.y - 5, 6, 6, Color("4c8444")); r.p(o.x - 6, o.y - 2, 12, 3, Color("2f5c34")); r.p(o.x - 8, o.y + 1, 16, 6, Color("286e92")); r.p(o.x - 5, o.y + 3, 7, 1, Color("5ca8b4"))
			1:
				r.p(o.x - 9, o.y - 1, 18, 8, Color("a8202e")); r.p(o.x - 10, o.y - 7, 20, 5, Color("e0303c")); r.p(o.x - 10, o.y - 3, 5, 3, Color("c23446")); r.p(o.x + 5, o.y - 3, 5, 3, Color("c23446")); r.p(o.x - 3, o.y, 6, 5, Color("ece8dc")); r.p(o.x - 1, o.y + 1, 2, 2, TINTA)
			2:
				# béka
				r.p(o.x - 8, o.y - 3, 16, 9, Color("62a052")); r.p(o.x - 6, o.y - 7, 5, 5, Color("62a052")); r.p(o.x + 1, o.y - 7, 5, 5, Color("62a052")); r.p(o.x - 4, o.y - 6, 2, 3, Color("fffaf0")); r.p(o.x + 2, o.y - 6, 2, 3, Color("fffaf0")); r.p(o.x - 3, o.y - 5, 1, 2, TINTA); r.p(o.x + 3, o.y - 5, 1, 2, TINTA); r.p(o.x - 5, o.y + 1, 10, 1, Color("2f5c34")); r.p(o.x - 9, o.y + 4, 4, 3, Color("4c8444")); r.p(o.x + 5, o.y + 4, 4, 3, Color("4c8444"))
			3:
				r.p(o.x - 8, o.y - 6, 16, 12, Color("c8ac80")); r.p(o.x - 6, o.y - 8, 12, 16, Color("c8ac80")); r.p(o.x + 2, o.y + 2, 4, 3, Color("2c7078"))
				r.p(o.x - 6, o.y - 5, 3, 3, Color("c23446")); r.p(o.x - 1, o.y - 6, 3, 3, Color("3e6cae")); r.p(o.x + 4, o.y - 4, 3, 3, Color("f6b85a")); r.p(o.x - 6, o.y + 1, 3, 3, Color("4c8444"))
			4:
				r.p(o.x - 9, o.y - 7, 8, 3, Color("d89a3a")); r.p(o.x - 9, o.y - 5, 18, 12, Color("f6b85a")); r.p(o.x - 9, o.y - 5, 18, 1, Color("ffe0a0")); r.p(o.x - 9, o.y + 6, 18, 1, Color("a86a20"))
			6:      # boríték
				r.p(o.x - 9, o.y - 6, 18, 13, Color("a89c86")); r.p(o.x - 9, o.y - 6, 18, 12, Color("ece8dc"))
				for q in 8:
					r.p(o.x - 9 + q, o.y - 6 + q * 0.75, 1, 1, Color("8a7c68")); r.p(o.x + 8 - q, o.y - 6 + q * 0.75, 1, 1, Color("8a7c68"))
				r.p(o.x + 4, o.y + 1, 3, 3, Color("c23446"))
			5:      # hold: kikapcsolja és lefekszik
				_golyo(r, o.x, o.y, 8, [Color("b89a58"), Color("f6d06a"), Color("fff4c4")])
				_ures(r, o.x + 4, o.y - 3)
		var nev: String = IKONOK[i] if i < 4 else Beall.t("pc_apa" if i == 4 else "pc_po" if i == 6 else "pc_alvas")
		var w := Iras.szeles(nev)
		if i > 3 and not kiv:      # a háttérkép fölött is olvasható
			r.p(o.x - w / 2.0 - 2, o.y + 9, w + 3, 9, Color("1c4a50"))
		if kiv:
			r.p(o.x - w / 2.0 - 2, o.y + 9, w + 3, 9, Color("1f3a72"))
		Iras.rajzol(r, nev, Vector2(o.x - floorf(w / 2.0), o.y + 10), Color("f8f8f0"))
	var l := K + Vector2(258, 134)
	r.p(l.x - 6, l.y - 6, 12, 14, Color("8a94a8")); r.p(l.x - 7, l.y - 8, 14, 2, Color("ccd4da"))
	for i in 3:
		r.p(l.x - 4 + i * 4, l.y - 3, 1, 9, Color("5a6078"))
	var lw := Iras.szeles(Beall.t("pc_lomtar"))
	Iras.rajzol(r, Beall.t("pc_lomtar"), Vector2(l.x - floorf(lw / 2.0), l.y + 11), Color("f8f8f0"))

func _ures(r: Rajz, x: float, y: float) -> void:
	for b in range(-6, 7):
		for a in range(-6, 7):
			if a * a + b * b <= 40 and (a + 4) * (a + 4) + (b - 3) * (b - 3) <= 68:
				r.p(x + a, y + b, 1, 1, Color("1c3f5c"))

# az épp nyitott apró ablak bezárógombja
func _iksz() -> Rect2:
	var p: Vector2 = {"apa": Vector2(220, 37), "jegyzet": Vector2(266, 23), "posta": Vector2(232, 47) if _fiok == 1 and not _nyitva else Vector2(254, 17)}.get(_ablak, Vector2(-99, -99))
	return Rect2(K + p, Vector2(11, 10))

func _bekezdes(r: Rajz, szov: String, x: float, y: float, w: float) -> float:
	for b in szov.split("\n"):
		var sor := ""
		for z in b.split(" "):
			if Iras.szeles(sor + " " + z) > w:
				_sz(r, sor, x, y)
				y += 11
				sor = z
			else:
				sor = (sor + " " + z).strip_edges()
		_sz(r, sor, x, y)
		y += 13
	return y

# Apu postafiókja. Az emlékeztető szerint a jelszó a nap, amikor Bluem született (Virág, 2026-12-27).
func _posta(r: Rajz) -> void:
	if _fiok == 1 and not _nyitva:
		_tab(r, 64, 44, 182, 84)
		_cim(r, Beall.t("pc_po"), 66, 46, 178)
		_sz(r, Beall.t("pc_po_jelszo"), 74, 66)
		_jelszo.rajz(r, K + Vector2(80, 86), r.t, TINTA, Color("f8f5ea"), Color("c4d4e4"))
		_sz(r, Beall.t("pc_po_eml"), 74, 109, SOTET)
		return
	_tab(r, 40, 14, 228, 148)
	_cim(r, "greti.msg" if _fiok == 1 and _levnyit and _lev == 3 else Beall.t("pc_po"), 42, 16, 224)
	r.p(K.x + 44, K.y + 30, 220, 128, Color("f8f5ea"))
	var k := "pc_pb_" if _fiok == 0 else "pc_po_"
	if _levnyit:
		r.p(K.x + 44, K.y + 30, 220, 28, Color("dcd8cc"))
		_sz(r, Beall.t(k + "f%d" % _lev), 50, 33)
		_sz(r, Beall.t(k + "t%d" % _lev), 50, 45)
		var gy := _bekezdes(r, Beall.t("pc_greti" if _fiok == 1 and _lev == 3 else k + "l%d" % _lev), 50, 63, 208)
		if _fiok == 1 and _lev == 3 and fposmod(r.t, 1.0) < 0.55:      # tizennégyszer elmentve, el nem küldve
			r.p(K.x + 50, K.y + gy, 1, 8, TINTA)
		return
	for i in (2 if _fiok < 0 else 1 if _fiok == 0 else 4):
		var y: float = K.y + 44 + i * 16
		if i == _lev:
			r.p(K.x + 46, y, 216, 15, Color("c4d4e4"))
		if _fiok < 0:      # két kis alak: kinek a fiókja
			r.p(K.x + 53, y + 2, 4, 4, Color("e8b896")); r.p(K.x + 51, y + 7, 8, 6, Color("c23446") if i == 0 else Color("3e6cae"))
			_sz(r, Beall.t("pc_fi%d" % i), 66, 47 + i * 16)
			continue
		r.p(K.x + 50, y + 4, 9, 7, SOTET)
		r.p(K.x + 51, y + 5, 7, 5, Color("ffffff"))
		r.p(K.x + 53, y + 7, 3, 1, SOTET)
		_sz(r, Beall.t(k + "f%d" % i), 64, 47 + i * 16)
		_sz(r, Beall.t(k + "t%d" % i), 128, 47 + i * 16)

func _apa_mappa(r: Rajz) -> void:
	_tab(r, 84, 34, 150, 100)
	_cim(r, Beall.t("pc_apa"), 86, 36, 146)
	r.p(K.x + 88, K.y + 50, 142, 80, Color("f8f5ea"))
	for i in APA.size():
		if i == _apasel:
			r.p(K.x + 90, K.y + 53 + i * 12, 138, 11, Color("c4d4e4"))
		r.p(K.x + 93, K.y + 54 + i * 12, 6, 8, SOTET); r.p(K.x + 94, K.y + 55 + i * 12, 4, 6, Color("c23446") if i == 0 else Color("ffffff"))
		_sz(r, APA[i], 104, 54 + i * 12)

# --- a festő ---
# A váza: van Gogh-osan akarta árnyalni, vastag, ívelt vonásokkal, egérrel. Az egész vásznon van valami, de sehol sincs
# kidolgozva: mindenhol egy réteg, a vonások közt átlátszik a vászon (Virág, 2026-12-26).
func _vaza_fel(y: float) -> float:
	var u := (y - 7.0) / 51.0
	return 7.0 if u < 0.06 else 4.5 + 14.0 * pow(sin(clampf((u - 0.1) / 0.86, 0.0, 1.0) * PI), 0.8) + (3.0 if u > 0.94 else 0.0)

func _festekpont(x: int, y: int, c: int) -> void:
	if x >= 0 and x < FW and y >= 0 and y < FH:
		_vaza[y * FW + x] = c

# egy ecsetvonás: ívelt, két pont vastag, a kéz remegésével
func _vonas(p: Vector2, irany: float, hajlat: float, h: int, c: int, r: RandomNumberGenerator) -> void:
	for i in h:
		var q := Vector2i(p.round())
		_festekpont(q.x, q.y, c)
		_festekpont(q.x + 1, q.y, c)
		if i > 0 and i < h - 2:
			_festekpont(q.x, q.y + 1, c)
			_festekpont(q.x + 1, q.y + 1, c)
		irany += hajlat + r.randf_range(-0.12, 0.12)
		p += Vector2.from_angle(irany)

func _vaza_rajz() -> void:
	_vaza.resize(FW * FH)
	_vaza.fill(0)
	var r := RandomNumberGenerator.new()
	r.seed = 17
	# háttér: két örvény, ami nem akart összeállni; az asztal vízszintes vonásokból
	for gy in range(0, FH, 5):
		for gx in range(-2, FW, 7):
			var p := Vector2(gx + r.randi_range(-1, 2), gy + r.randi_range(-1, 1))
			if p.y > 46.0:
				_vonas(p, r.randf_range(-0.2, 0.15), 0.03, r.randi_range(6, 9), [5, 5, 8, 6][r.randi() % 4], r)
				continue
			var k := Vector2(19, 19) if p.x < 52.0 else Vector2(84, 24)
			var d := p.distance_to(k)
			_vonas(p, (p - k).angle() + PI / 2.0, 1.0 / maxf(d, 4.0), r.randi_range(5, 8), [6, 6, 7, 6, 4][r.randi() % 5] if d > 5.0 else 0, r)
	# a test: a domborulatot követő vonások, bal oldalt sötét, jobbra világosabb; egy réteg, azzal vége
	for y in range(8, 58):
		var fel := _vaza_fel(y)
		for x in range(roundi(50.0 - fel), roundi(50.0 + fel)):
			_festekpont(x, y, 0)
	for y in range(9, 54, 4):
		var fel := _vaza_fel(y)
		var x := 51.0 - fel
		while x < 49.0 + fel:
			var u := (x - 50.0 + fel) / (fel * 2.0)
			var sor: Array = [2, 2, 1] if u < 0.2 else [2, 3, 3] if u < 0.45 else [3, 4, 4] if u < 0.7 else [4, 6, 4] if u < 0.86 else [3, 2, 3]
			var d := (_vaza_fel(y + 3.0) - fel) / 3.0 * (u * 2.0 - 1.0)      # merre fut itt a váza oldala
			_vonas(Vector2(x, y + r.randi_range(-1, 1)), PI / 2.0 - d, 0.05 if u < 0.5 else -0.05, r.randi_range(4, 6), sor[r.randi() % 3], r)
			x += r.randi_range(3, 4)
	# kontúr, remegve; a jobb oldala kicsit nagyobb lett
	for y in range(7, 58):
		for old in [-1.0, 1.0]:
			var a := roundi(50.0 + old * _vaza_fel(y) + sin(y * 0.8 + old) * 0.9 + (y * 0.05 if old > 0.0 else 0.0))
			var b := roundi(50.0 + old * _vaza_fel(y + 1.0) + sin((y + 1) * 0.8 + old) * 0.9 + (y * 0.05 if old > 0.0 else 0.0))
			for x in range(mini(a, b), maxi(a, b) + 1):
				_festekpont(x, y, 1)
	for x in range(43, 58):
		_festekpont(x, 7 + int(x % 5 == 4), 1)
	for x in range(43, 60):
		_festekpont(x, 58 + int(x % 6 == 5), 1)
	_vkep = Image.create(FW, FH, false, Image.FORMAT_RGBA8)
	_vtex = ImageTexture.create_from_image(_vkep)
	_vaza_tex()

func _vaza_tex() -> void:
	for i in FW * FH:
		@warning_ignore("integer_division")
		_vkep.set_pixel(i % FW, i / FW, FESTEK[_vaza[i]])
	_vtex.update(_vkep)

func _fest(dt: float) -> void:
	var le := false
	if Beall.eger:
		var e := (get_local_mouse_position() - K - Vector2(77, 15)) / 2.0
		if e.x < 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var i := floori((get_local_mouse_position().y - K.y - 18) / 15.0)
			if i >= 0 and i < FESTEK.size():
				_szin = i
		elif e.x >= 0.0 and e.x < FW and e.y >= 0.0 and e.y < FH:
			_celpont = e
			le = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	else:
		var ir := Vector2(Input.get_axis("balra", "jobbra"), Input.get_axis("fel", "le"))
		_celpont += ir * dt * 26.0
		if _celpont.x < -4.0:      # a vászontól balra a színek vannak
			if Input.is_action_just_pressed("le") or Input.is_action_just_pressed("fel"):
				_szin = posmod(_szin + int(signf(ir.y)), FESTEK.size())
				Beall.hang("betu", -20.0, 1.0)
			_celpont = Vector2(-5.0, _ecs.y)
		else:
			le = Input.is_action_pressed("ok")
		_celpont = _celpont.clamp(Vector2(-5, 0), Vector2(FW - 1, FH - 1))
	var regi := _ecs
	# golyós egér: késik, és meg-megugrik
	var t := Time.get_ticks_msec() * 0.001
	var ugr := Vector2(sin(t * 23.0) + sin(t * 9.1), cos(t * 19.0) + sin(t * 7.3)) * (0.5 if le else 0.0)
	_ecs = _ecs.lerp(_celpont + ugr, minf(1.0, dt * 11.0))
	if le and _ecs.x >= 0.0:
		var n := maxi(1, ceili(regi.distance_to(_ecs) * 1.5))
		for i in n + 1:
			var p := regi.lerp(_ecs, float(i) / n)
			for q in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				var c: Vector2i = Vector2i(p) + q
				if c.x >= 0 and c.x < FW and c.y >= 0 and c.y < FH:
					_vaza[c.y * FW + c.x] = _szin
					_vkep.set_pixel(c.x, c.y, FESTEK[_szin])
		_vtex.update(_vkep)
		_festett += 1

func _paletta(r: Rajz) -> void:
	_tab(r, 0, 0, 288, 168)
	_cim(r, "PALETTA - vaza.bmp", 1, 1, 286)
	for i in FESTEK.size():
		_tab(r, 26, 18 + i * 15, 22, 13, i == _szin)
		r.p(K.x + 28, K.y + 20 + i * 15, 18, 9, FESTEK[i])
		if i == _szin:
			r.p(K.x + 19, K.y + 23 + i * 15, 4, 3, TINTA)
	r.p(K.x + 76, K.y + 14, 210, 130, SOTET)
	r.draw_texture_rect(_vtex, Rect2(K + Vector2(77, 15), Vector2(208, 128)), false)
	if _ecs.x >= 0.0:
		var h := K + Vector2(77, 15) + _ecs.floor() * 2.0
		r.p(h.x + 1, h.y - 5, 1, 4, TINTA); r.p(h.x + 1, h.y + 5, 1, 4, TINTA); r.p(h.x - 4, h.y + 1, 4, 1, TINTA); r.p(h.x + 5, h.y + 1, 4, 1, TINTA)
	else:
		r.p(K.x + 14, K.y + 23 + _szin * 15, 3, 3, Color("c23446"))

# aki épp arra jár, odavan érte
func _vazat_latjak() -> void:
	if _vaza_volt or _ejjel or _telefon or _anyu or _vonal == "tarcsaz":
		return
	_vaza_volt = true
	await var_(0.4)
	if _telefon or _anyu:
		return
	await mond(null, "pc_vaza1", {"hol": Vector2(436, 96), "auto": 1.2})
	await mond(null, "pc_vaza2", {"hol": Vector2(240, 214), "auto": 1.0})
	await mond(null, "pc_vaza3", {"hol": Vector2(436, 96), "auto": 1.4})

# a tájprogram: homokkő kezelőlap, golyók
func _archipel(r: Rajz) -> void:
	r.p(K.x, K.y, 288, 168, Color("17131c"))
	var ho := [Color("5c4a34"), Color("8a7050"), Color("a88c66"), Color("c8ac80")]
	for y in 156:
		var sz := 72.0 + roundf(sin(y * 0.09) * 1.6 + sin(y * 0.31 + 1.0) * 1.2)
		var c: Color = ho[2]
		var e := sin(y * 0.55 + sin(y * 0.13) * 4.0)
		if e > 0.72:
			c = ho[3]
		elif e < -0.72:
			c = ho[1]
		r.p(K.x, K.y + 12 + y, sz, 1, c)
		r.p(K.x + sz, K.y + 12 + y, 2, 1, ho[0])
		if (y * 7) % 5 == 0:      # repedések
			r.p(K.x + (y * 13) % 50, K.y + 12 + y, 9 + (y * 3) % 12, 1, ho[1])
	_cim(r, "ARCHIPEL", 0, 0, 288)
	for i in 7:
		var o := K + Vector2(14, 25 + i * 21)
		r.p(o.x - 8, o.y - 6, 17, 14, Color("3a2c22")); r.p(o.x - 6, o.y - 8, 13, 18, Color("3a2c22"))
		if i == 6:
			_golyo(r, o.x, o.y, 7, [Color("6a1a26"), Color("c23446"), Color("ff6a62")] if _g == 6 or _szamol else [Color("4a1420"), Color("8a2030"), Color("c23446")])
		else:
			_golyo(r, o.x, o.y, 7 if i == _g else 6, [Color("1a4448"), Color("358a98"), Color("8edcd4")] if i == _g else [Color("4a4852"), Color("8a8890"), Color("ccc8c8")])
			var n: int = GOLYOK[i][1] if i else 5
			var most: int = _s.get(GOLYOK[i][0]) % n
			for j in n:
				_golyo(r, o.x + 15 + j * 8, o.y + roundf(sin(j * 0.9 + 0.4) * -3.0) + 1.0, 2, [Color("6a1a26"), Color("c23446"), Color("ff8a7a")] if j == most else [Color("3a2c22"), Color("5c4a34"), Color("8a7050")])
	r.p(K.x + 76, K.y + 14, 210, 132, Color("8a8890"))
	r.draw_texture(_s.tex, K + Vector2(77, 15))
	_sz(r, GOLYOK[_g][2], 80, 153, Color("ece8dc"))
	if _szamol:
		var mp := int((1.0 - _s.arany()) * 27040.0 / SEB) + 1
		_sz(r, "0:%02d" % mp, 262, 153, Color("ece8dc"))
		r.p(K.x + 150, K.y + 155, 104, 3, Color("3a2c22"))
		r.p(K.x + 150, K.y + 155, roundf(104.0 * _s.arany()), 3, Color("c23446"))

# --- a böngésző ---
const VSZIN := {"the.city": Color("b8a0a0"), "nightmoth": Color("b48ad0"), "mau.lobo": Color("82ac58"), "bluem": Color("ff8a7a")}
func _bongeszo(r: Rajz) -> void:
	_tab(r, 0, 0, 288, 168)
	_cim(r, "INTERNET", 1, 1, 286)
	_tab(r, 4, 14, 16, 11)
	r.p(K.x + 9, K.y + 19, 7, 1, TINTA); r.p(K.x + 10, K.y + 18, 1, 3, TINTA); r.p(K.x + 11, K.y + 17, 1, 5, TINTA)
	_tab(r, 23, 14, 261, 11, true)
	_sz(r, {"": "kikoto", "blackharbour": "blackharbour", "macska": "olive", "naplok": "naplok", "lama": "lama", "ora": "worldclock"}[_lap], 28, 16)
	r.p(K.x + 4, K.y + 27, 280, 138, SOTET)
	match _lap:
		"":
			r.p(K.x + 5, K.y + 28, 278, 136, Color("c4d4e0"))
			_sz(r, Beall.t("pc_kikoto"), 14, 33, Color("1f3a72"))
			for i in 5:
				var y := 47 + i * 23
				if i == _link:
					r.p(K.x + 10, K.y + y, 230, 22, Color("a4bcd0"))
				var n: String = ["BLACK HARBOUR", Beall.t("pc_naplok"), Beall.t("pc_lama"), "OLIVE", "WORLD CLOCK"][i]
				_sz(r, n, 16, y + 2, Color("2030b0"))
				r.p(K.x + 16, K.y + y + 11, Iras.szeles(n) - 1, 1, Color("2030b0"))
				_sz(r, Beall.t(["pc_lk1", "pc_lk4", "pc_lk5", "pc_lk2", "pc_lk3"][i]), 22, y + 13, Color("40485c"))
		"naplok":      # névtelen naplók
			r.p(K.x + 5, K.y + 28, 278, 136, Color("ece6d8"))
			_sz(r, Beall.t("pc_naplok"), 14, 32, Color("7a5446"))
			for i in 3:
				r.p(K.x + 10 + i * 91, K.y + 44, 88, 14, Color("d0b48c") if i == _naplo else Color("dcd4c0"))
				_sz(r, ["hetesbusz", "nemalszom", "gyöngyvér"][i], 16 + i * 91, 48, Color("4a2e1e"))
			var fej_ := Betuk.tord(["19:20", "03:10", Beall.t("pc_n3c")][_naplo], 256)      # a pesti lány naplójának angol címe van
			for i in fej_.size():
				_sz(r, fej_[i], 16, 63 + i * 10, Color("9a7a5a") if _naplo < 2 else Color("a8386e"))
			var l := Betuk.tord(Beall.t("pc_n%d" % (_naplo + 1) if _naplo < 2 else "pc_p%d" % (_pn % 4 + 1)), 256 if _naplo < 2 else 168)
			for i in l.size():
				_sz(r, l[i], 16, 77 + i * 11, TINTA)
			if _naplo == 2:
				r.p(K.x + 193, K.y + 61, 86, 98, Color("7a5446"))
				r.draw_texture(_potyi, K + Vector2(194, 62))
			if _naplo == 2 and _pir != "":
				r.p(K.x + 14, K.y + 140, 172, 16, Color("f8f5ea"))
				_sz(r, _pir.left(_phossz()), 18, 144, TINTA)
				r.p(K.x + 19 + Iras.szeles(_pir.left(_phossz())), K.y + 143, 1, 9, TINTA)
			elif _naplo == 2:
				_tab(r, 14, 140, 130, 18)
				_sz(r, Beall.t("pc_hozza2"), 20, 145)
			elif _isen[_naplo]:
				_sz(r, "bluem: " + Beall.t("pc_enis"), 16, 145, Color("1f3a72"))
			else:
				_tab(r, 14, 140, 130, 18)
				_sz(r, Beall.t("pc_hozzaszol"), 20, 145)
		"lama":
			r.p(K.x + 5, K.y + 28, 278, 136, Color("d8e8c4"))
			var c := Beall.t("pc_lama")
			_sz(r, c, 144 - floorf(Iras.szeles(c) / 2.0), 31, Color("2c6638"))
			r.p(K.x + 83, K.y + 41, 122, 86, Color("2c6638"))
			r.draw_texture_rect_region(_lamatex, Rect2(K.x + 84, K.y + 42, 120, 84), Rect2(120 * _lama, 0, 120, 84))
			var sz := Beall.t(_lamasz)
			_sz(r, sz, 144 - floorf(Iras.szeles(sz) / 2.0), 131, TINTA)
			for i in 2:
				_tab(r, 20 + i * 128, 144, 118, 16)
				if i == _gomb:
					r.p(K.x + 23 + i * 128, K.y + 150, 3, 4, Color("c23446"))
				var g := Beall.t(["pc_etet", "pc_tanit"][i])
				_sz(r, g, 79 + i * 128 - floorf(Iras.szeles(g) / 2.0), 148)
		"blackharbour":
			_blackharbour(r)
		"macska":
			r.p(K.x + 5, K.y + 28, 278, 136, Color("f0c8d8"))
			_sz(r, "THIS IS OLIVE", 104, 33, Color("a8386e"))
			r.p(K.x + 84, K.y + 45, 120, 84, Color("f8f5ea"))
			var h := floorf(84.0 * _toltve)
			r.draw_texture_rect_region(_macska, Rect2(K.x + 84, K.y + 45, 120, h), Rect2(0, 0, 120, h))
			_sz(r, "she is 14. she was here before the internet", 34, 134, TINTA)
			_sz(r, "visitors: 31. i am 30 of them", 62, 148, Color("a8386e"))
		"ora":
			r.p(K.x + 5, K.y + 28, 278, 136, Color("1c2e56"))
			for i in 4:
				var o: int = posmod(_ora[0] + [0, 0, 12, -3][i], 24)
				_sz(r, Beall.t("pc_itt") if i == 0 else ["", "OSLO", "AUCKLAND", "SAO PAULO"][i], 24, 44 + i * 28, Color("f8f8f0"))
				_sz(r, "%d:%02d" % [o, _ora[1]], 124, 40 + i * 28, Color("ffcf78"), 2)
				var nap: bool = o > 6 and o < 18
				_golyo(r, K.x + 226, K.y + 48 + i * 28, 7, [Color("f09050"), Color("ffcf78"), Color("fff4c4")] if nap else [Color("486690"), Color("94aac4"), Color("eef2ee")])
				if not nap:
					_ures(r, K.x + 230, K.y + 45 + i * 28)

func _blackharbour(r: Rajz) -> void:
	var opc: Array = _vamp.opc
	r.p(K.x + 5, K.y + 28, 278, 136, Color("120c14"))
	# fejléc: háztetők, egy ablak ég
	for i in 27:
		var h := 4 + (i * 7) % 9
		r.p(K.x + 5 + i * 10, K.y + 46 - h, 10 if i < 26 else 18, h, Color("2a1420"))
	r.p(K.x + 224, K.y + 40, 2, 2, Color("f6b85a"))
	Iras.rajzol(r, "BLACK HARBOUR", K + Vector2(12, 31), Color("c23446"))
	r.p(K.x + 5, K.y + 46, 278, 1, Color("6a1a26"))
	var sorhossz: Array = opc.map(func(o): return Betuk.tord(o, 262))
	var also := 163.0
	for l in sorhossz:
		also -= l.size() * 10.0 + 3.0
	if opc.is_empty():
		also = 160.0
	var sorok: Array = []
	for u in _vamp.chat:
		var n: String = "bluem" if u.ki == 0 else u.get("nev", "")
		if u.ki == 2:
			sorok.append([u.s, Color("ffcf78"), 0])
			continue
		sorok.append([n, VSZIN.get(n, Color.WHITE), 0])
		for l in Betuk.tord(u.s, 254):
			sorok.append([l, Color("ddd0c4"), 8])
	if _vamp.ir >= 0.0:
		sorok.append([".".repeat(1 + int(_vamp.ir * 4.0) % 3), Color("8a7078"), 8])
	var fer := int((also - 50.0) / 10.0)
	var tol := maxi(0, sorok.size() - fer)
	for i in range(tol, sorok.size()):
		_sz(r, sorok[i][0], 11 + sorok[i][2], 50 + (i - tol) * 10, sorok[i][1])
	_rect.clear()
	var y := also
	for i in opc.size():
		var h: float = sorhossz[i].size() * 10.0 + 2.0
		_rect.append(Rect2(K.x + 7, K.y + y, 274, h))
		r.draw_rect(_rect[-1], Color(Color("6a1a26") if i == _opcsel else Color("2a1420"), _opcbe))
		for j in sorhossz[i].size():
			_sz(r, sorhossz[i][j], 12, y + 2 + j * 10, Color(Color("fff0e0") if i == _opcsel else Color("c0a0a0"), _opcbe))
		y += h + 1.0

func _net(r: Rajz) -> void:
	if _vonal == "el":
		_bongeszo(r)
		return
	_tab(r, 72, 40, 146, 84)
	_cim(r, "INTERNET", 74, 42, 142)
	# két gép, köztük a vonal
	for i in 2:
		var x := 84.0 + i * 100.0
		r.p(K.x + x, K.y + 60, 20, 14, SOTET); r.p(K.x + x + 2, K.y + 62, 16, 10, Color("26406a")); r.p(K.x + x + 6, K.y + 74, 8, 2, SOTET)
	if _vonal in ["tarcsaz", "el"]:
		for i in 8:
			var be: bool = _vonal == "el" or int(r.t * 8.0) % 8 >= i
			if be:
				r.p(K.x + 109 + i * 9, K.y + 66, 5, 2, Color("f6b85a") if (int(r.t * 8.0) + i) % 3 == 0 else Color("e08a2a"))
	var beszel := _telefon and _vonal != "tarcsaz"
	var s := Beall.t("pc_anyuval" if beszel else {"nincs": "pc_nincs", "foglalt": "pc_foglalt", "tarcsaz": "pc_folyamat", "el": "pc_vonalban"}[_vonal])
	_sz(r, s, 145 - floorf(Iras.szeles(s) / 2.0), 81)
	_tab(r, 88 if beszel else 98, 94, 112 if beszel else 92, 16, _vonal == "tarcsaz")
	var b := Beall.t("pc_szol" if beszel else "pc_tarcsaz")
	_sz(r, b, 144 - floorf(Iras.szeles(b) / 2.0), 98, SOTET if _vonal in ["tarcsaz", "el"] else TINTA)

func _uzenet(r: Rajz) -> void:
	var m: Kvak = _tobbi[_kivel - 1] if _kivel > 0 else null
	var chat: Array = m.chat if m else _chat
	var opc: Array = m.opc if m else _opc
	var ir: float = m.ir if m else _ir
	var nev: String = m.nev if m else TARS
	if _vonal != "el" and m:
		opc = []
	_tab(r, 0, 0, 288, 168)
	_cim(r, "KVAK", 1, 1, 286)
	# fülek: ki van fent, ki írt
	for i in 4:
		var t: Kvak = _tobbi[i - 1] if i else null
		var fent: bool = _vonal == "el" and (t == null or t.el)
		var vil: bool = (t.uj if t else _uj) and int(r.t * 2.5) % 2 == 0
		_tab(r, 4 + i * 70, 13, 69, 12, i == _kivel)
		if vil:
			r.p(K.x + 5 + i * 70, K.y + 14, 67, 10, Color("1f3a72"))
		r.p(K.x + 7 + i * 70, K.y + 17, 3, 4, Color("62a052") if fent else Color("8a8890"))
		var n: String = [TARS, "nightmoth", "blauer.elef..", "zsolti83"][i]
		_sz(r, n, 12 + i * 70, 16, Color("f8f8f0") if vil else TINTA if fent else Color("8a8890"))
	# a válaszok alul, fölöttük annyi beszélgetés, amennyi kifér
	var sorhossz: Array = opc.map(func(o): return Betuk.tord(o, 266))
	var also := 166.0
	for l in sorhossz:
		also -= l.size() * 10.0 + 6.0
	if opc.is_empty():
		also = 122.0
	var mag := minf(93.0, also - 30.0)
	r.p(K.x + 4, K.y + 27, 170, mag + 2, SOTET)
	r.p(K.x + 5, K.y + 28, 168, mag, Color("f8f5ea"))
	var sorok: Array = []
	var ki := -1
	for u in chat:
		if u.ki != ki and u.ki != 2:
			sorok.append([["bluem", nev][u.ki], Color("1f3a72") if u.ki == 0 else Color("a8386e"), 0])
		ki = u.ki
		for l in Betuk.tord(u.s, 154):
			sorok.append([l, TINTA if u.ki != 2 else Color("8a8890"), 6 if u.ki != 2 else 0])
	if ir >= 0.0:
		sorok.append([".".repeat(1 + int(ir * 4.0) % 3), Color("a8386e"), 6])
	var fer := int((mag - 3.0) / 11.0)
	var tol := maxi(0, sorok.size() - fer)
	for i in range(tol, sorok.size()):
		_sz(r, sorok[i][0], 9 + sorok[i][2], 31 + (i - tol) * 11, sorok[i][1])
	if _vonal != "el":
		_sz(r, Beall.t("pc_nincs"), 8, 128, SOTET)
		if _vonal != "tarcsaz":
			_tab(r, 98, 142, 92, 16)
			var b := Beall.t("pc_tarcsaz")
			_sz(r, b, 144 - floorf(Iras.szeles(b) / 2.0), 146)
	if _felt >= 0.0 and _kesz_kep and m == null:      # a kép, ahogy odaát látszik
		r.p(K.x + 178, K.y + 27, 106, 67, SOTET)
		r.p(K.x + 179, K.y + 28, 104, 65, Color("d4cfc4"))
		var fm := floorf(65.0 * _felt)
		r.draw_texture_rect_region(_kesz_kep.tex, Rect2(K.x + 179, K.y + 28, 104, fm), Rect2(0, 0, 208, fm * 2.0))
		_sz(r, _nev, 180, 97)
		if _felt < 1.0:
			r.p(K.x + 238, K.y + 98, 45, 5, SOTET)
			r.p(K.x + 239, K.y + 99, roundf(43.0 * _felt), 3, Color("ece8dc"))
	else:      # a béka vár
		r.p(K.x + 214, K.y + 56, 32, 18, Color("62a052")); r.p(K.x + 218, K.y + 48, 10, 10, Color("62a052")); r.p(K.x + 232, K.y + 48, 10, 10, Color("62a052"))
		var pis := fmod(r.t, 3.7) < 0.14
		for x in [221, 235]:
			r.p(K.x + x, K.y + 50, 4, 1 if pis else 6, Color("fffaf0"))
			if not pis:
				r.p(K.x + x + 1, K.y + 52, 2, 3, TINTA)
		r.p(K.x + 221, K.y + 64, 18, 1, Color("2f5c34")); r.p(K.x + 211, K.y + 70, 8, 6, Color("4c8444")); r.p(K.x + 241, K.y + 70, 8, 6, Color("4c8444"))
	_rect.clear()
	var y := also
	for i in opc.size():
		var l: Array = Array(sorhossz[i])
		var h := l.size() * 10.0 + 4.0
		var q := Rect2(K.x + 5, K.y + y, 278, h)
		_rect.append(q)
		r.draw_rect(q, Color(Color("1f3a72") if i == _opcsel else Color("f8f5ea"), _opcbe))
		for j in l.size():
			_sz(r, l[j], 11, y + 3 + j * 10, Color(Color("f8f8f0") if i == _opcsel else TINTA, _opcbe))
		y += h + 2.0

func _cd_ablak(r: Rajz) -> void:
	_tab(r, 176, 118, 108, 46)
	_cim(r, "CD", 178, 120, 104)
	r.p(K.x + 181, K.y + 134, 98, 12, TINTA)
	var u := _zene.get_playback_position()
	_sz(r, "0%d   0:%02d" % [_cdszam, int(u)], 186, 136, Color("8ed06a"))
	for i in 4:
		_tab(r, 182 + i * 25, 149, 21, 12)
	r.p(K.x + 189, K.y + 152, 2, 6, TINTA); r.p(K.x + 191, K.y + 153, 2, 4, TINTA); r.p(K.x + 193, K.y + 154, 2, 2, TINTA)
	r.p(K.x + 214, K.y + 152, 2, 6, TINTA); r.p(K.x + 218, K.y + 152, 2, 6, TINTA)
	r.p(K.x + 239, K.y + 152, 6, 6, TINTA)
	r.p(K.x + 264, K.y + 152, 2, 6, TINTA); r.p(K.x + 266, K.y + 153, 2, 4, TINTA); r.p(K.x + 270, K.y + 152, 2, 6, TINTA)

# --- rajz: a szoba tárgyai ---
func _targy_rajz(r: Rajz) -> void:
	# éjjel a szobában csak a képernyő világít
	if _ejjel:
		var c := Color(0.03, 0.04, 0.14, 0.5)
		r.p(0, 0, 480, 14, c); r.p(0, 194, 402, 76, c); r.p(0, 14, 70, 180, c); r.p(358, 14, 44, 180, c)
		r.p(402, 14, 78, 74, c); r.p(464, 88, 16, 118, c); r.p(402, 206, 78, 64, c)
	if _kint:      # kinyomtatva, bekeretezve
		r.p(371, 15, 26, 38, Color("5c3a22")); r.p(371, 15, 26, 1, Color("a86a38")); r.p(373, 17, 22, 34, Color("f8f5ea"))
		r.draw_texture_rect_region(_vtex, Rect2(374, 18, 20, 32), Rect2(30, 0, 40, 64))
	# modem fényei
	var el := _vonal in ["tarcsaz", "el"]
	r.p(9, 81, 3, 2, Color("8ed06a"))
	for i in range(1, 6):
		if el and (i < 3 and _vonal == "el" or sin(r.t * (17.0 + i * 5.3) + i) > 0.1):
			r.p(9 + i * 5, 81, 3, 2, Color("ff6a62"))
			r.p(8 + i * 5, 80, 5, 4, Color(1.0, 0.4, 0.35, 0.18))
	if (_szamol or _tarcsa > 0.0 and _vonal == "tarcsaz") and int(r.t * 9.0) % 3:
		r.p(38, 134, 4, 2, Color("ffcf78"))
	if _parna > 0.0:
		var y := roundf(lerpf(-50.0, 45.0, _parna))
		if _parna >= 1.0:      # tompán rezeg alatta
			y += roundf(sin(r.t * 40.0) * 0.6)
		r.draw_texture_rect_region(_t, Rect2(-7, y, 66, 46), Rect2(0, 1, 66, 46), Color(0.62, 0.64, 0.84) if _ejjel else Color.WHITE)
	if _boritek >= 0.0:
		var h := Vector2(300, 150).lerp(Vector2(166, 206), _boritek).round()
		r.p(h.x + 3, h.y + 42, 58, 3, Color(0.08, 0.05, 0.08, 0.35 * _boritek))
		r.draw_texture_rect_region(_t, Rect2(h, Vector2(62, 44)), Rect2(68, 3, 62, 44))
	if _cd >= 0.0 and _cdszam == 0:
		# kihúzza a borítékból, aztán a tálcára
		var tl := roundf(18.0 * clampf(_cd * 4.0, 0.0, 1.0) * (1.0 if _cd < 0.98 else 0.0))
		if _cd > 0.0 and tl > 0.0:
			r.p(6, 104, 42, tl * 0.35, Color("8a8890")); r.p(8, 104, 38, tl * 0.25, Color("ccc8c8"))
		var p := Vector2(180, 188).lerp(Vector2(9, 96), smoothstep(0.1, 0.8, _cd)).round()
		var ny := 36.0 if _cd < 0.8 else roundf(lerpf(12.0, 1.0, (_cd - 0.8) / 0.2))
		r.draw_texture_rect_region(_t, Rect2(p.x, p.y, 36, ny), Rect2(131, 3, 36, 36))

func _szoba_rajz(v: Node2D) -> void:
	if _szoba.is_empty():
		return
	_rect.clear()
	for i in _szoba.size():
		var t := Beall.t(_szoba[i])
		var w := Iras.szeles(t) + 8
		var q := Rect2(240.0 - w / 2.0, 250.0 - (_szoba.size() - i) * 16.0, w, 13)
		_rect.append(q)
		Szocetli.rajzol(v, q, t, _opcbe, Color("fffaf0") if i == _opcsel else Color("ece5d3"))
		if i == _opcsel:
			v.draw_rect(Rect2(q.position - Vector2(5, 0), Vector2(3, 13)), Color(Color("e08a2a"), _opcbe))

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if not _szoba.is_empty() or _boritek >= 0.0 or _cdszam > 0:
		return false
	if _ablak == "kep" or _fedo.color.a > 0.3 or _foglalt:
		return true
	if _vonal != "el":
		if _telefon and not _ejjel:
			_alkudozik()
		elif _vonal != "tarcsaz":
			_parna = 1.0
			_tarcsaz()
	elif _kesz_kep == null and not _szamol:      # elindítja a számolást
		_szamol = true
	elif not _opc.is_empty():
		_ablak = "uzenet"
		_kivel_ir(0)
		_dontott.emit(_opcsel)
	elif _alhat:
		_nyit(5)
	return true
