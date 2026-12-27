extends Jelenet
# 3. fejezet, eleje: egy hétfői levél. A játékos írja, és az ő keze küldi el rosszul: egy emlékeztető elviszi a kurzort,
# és ami az előbb még betű volt, az most a Küldés gomb. Aki résen van, az végigírja; akkor a melléklet marad le.
# A kollégák egyenként állnak föl a paraván mögül, ahogy elolvassák. A fejükből lesz a lányok sora (ora.gd).

const HELYEK := [190.0, 228.0, 266.0, 304.0, 342.0, 380.0]
const LENT := 168.0
const FENT := 139.0
const KEPER := Vector2(172, 102)
const CIMZETTEK: Array[int] = [24, 31, 26]
# a levél négy félmondatból áll, mindegyikből három közül lehet választani; bármelyik bármelyikkel értelmes
const RESZEK := [["lv_a1", "lv_a2", "lv_a3"], ["lv_b1", "lv_b2", "lv_b3"], ["lv_c1", "lv_c2", "lv_c3"], ["lv_d1", "lv_d2", "lv_d3"]]
const FAJLOK := ["lv_f0", "lv_f1", "lv_f2", "lv_f3"]
const TINTA := Color("22283e")
const LAP := Color("ece6d8")

var _fej: Array = []
var _irt := 0
var _szoveg := ""              # amit eddig kiválasztott
var _hatar := [0]              # hol kezdődnek a félmondatok a szövegben
var _allapot := "ir"           # ir | lista | elm | ment | vissza | vege
var _mezo := 0                 # hol a kurzor: 0 szöveg, 1 melléklet, 2 Küldés, 3 címzett
var _lista: Array = []         # a nyitott lista sorai (szövegkulcsok)
var _lista_mi := ""            # resz | csat | cim
var _sor := 0
var _cim := 0
var _csat := 0
var _gomb2 := 0                # két gomb közül melyik (emlékeztető, elküldött levél)
var _fok := 0                  # 0: a levél, 1…: az asztal tárgyai
var _villan := 0.0
var _olvasta := 0
var _gyors := false
var _csend := false
var _elmdb := 0
var _okt: Oktatas             # a kötelező oktatás, ha épp fut
var _oktdb := 0
var _pfok := 0                 # a próbalevél: 0 átveszi, 1 jelenti
var _pt := 0.0
var _sotet: ColorRect
var _hatso: ColorRect
var _also: ColorRect
var _elol: Sprite2D
var _tenger: Sprite2D
var _eso: Node2D
var _illat := 0.0
var _t := 0.0
var _repul := -1.0
var _level: Array = []         # lehulló levelek: [hely, idő]
var _goz: Array = []
var _cetli := -1.0
var _lap := -1.0
var _permet := -1.0
var _targyak := [
	[Rect2(8, 102, 44, 56), _noveny], [Rect2(342, 38, 38, 42), _naptar], [Rect2(436, 101, 24, 23), func(): _cetli = maxf(_cetli, 0.0)],
	[Rect2(431, 211, 24, 22), _bogre], [Rect2(459, 209, 17, 25), _parfum]]

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet3/iroda_hatter.png"), 1, -12)
	_tenger = hatter(load("res://art/fejezet3/ablak_tenger.png"), 1, -11)
	_tenger.position = Vector2(8, 38)
	_tenger.modulate.a = 0.0
	var eso: Node2D = Hatas.uj("zapor", [Rect2(8, 38, 116, 114)], 18, [Color(0.75, 0.83, 0.92, 0.32), Color(0.85, 0.9, 0.97, 0.22)])
	eso.z_index = -11
	Leng.fenyek(self, load("res://art/fejezet3/iroda_hatter.png"), Rect2i(8, 38, 116, 114), -11)
	Ablak.uj(self, [Rect2(8, 38, 56, 58), Rect2(68, 38, 56, 58), Rect2(8, 98, 56, 54), Rect2(68, 98, 56, 54)], [{"mi": "lufi", "ido": 15.0, "x": 84.0}, {"mi": "pok", "ido": 10.0, "x": 100.0, "h": 46.0, "c": "1e2224"}, {"mi": "golya", "ido": 11.0, "y": 78.0}], -11, 7.0)
	add_child(eso)
	_eso = eso
	Rajz.uj(self, -10, _ablakkeret)
	for i in 6:
		var a := Tancos.Alak.new(null, -9)
		a.position = Vector2(HELYEK[i], LENT)
		a.set_meta("a", kollega(i))
		a.set_meta("cel", LENT)
		a.set_meta("mag", 76)
		a.modulate = Color(0.72, 0.78, 0.86)
		add_child(a)
		_fej.append(a)
	_elol = hatter(load("res://art/fejezet3/iroda_elol.png"), 1, -8)
	Rajz.uj(self, -7, _kepernyo)
	if patkos:
		Beall.patko = true
	if Beall.patko:      # aki a pusztán minden akadályt átugratott, annak itt a nyoma; senki nem szól róla
		_targyak.append([Rect2(372, 236, 22, 24), _patko_szol])
	Rajz.uj(self, 3, _aprosag)
	_sotet = ColorRect.new()
	_sotet.color = Color(0.03, 0.03, 0.05, 0.0)
	_sotet.size = Vector2(480, 270)
	_sotet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sotet.z_index = 5
	add_child(_sotet)
	_hatso = _sotet.duplicate()      # a fal a fejek mögött előbb sötétedik el, így a fejek végig látszanak
	_hatso.z_index = -10
	add_child(_hatso)
	var also := ColorRect.new()      # a végén a fejek a sötét fölé kerülnek; a testüket a paraván helyett ez takarja
	also.color = Color(0.03, 0.03, 0.05, 1.0)
	also.position = Vector2(0, 84)
	also.size = Vector2(480, 186)
	also.mouse_filter = Control.MOUSE_FILTER_IGNORE
	also.z_index = 7
	also.visible = false
	add_child(also)
	_also = also
	Beall.hatterhang("zsongas", -20.0)
	Beall.hatterhang("eso", -26.0, true)
	bemenet = _bem
	for i in (2 if halas else 4 if tuzes else 0):      # próbához
		_hozzair(RESZEK[i][0])
		_irt = _szoveg.length()
	if gyorsan:
		_oktdb = 3
	if halas:
		_oktdb = 1
		_irt = _hatar[1] + 4
	if tuzes:
		_oktdb = 2
		_elmdb = 2
		_irt = _hatar[3] + 8
		_oktat()
	elif not halas:
		_nyit("resz")

func _hozzair(k: String) -> void:
	if _szoveg != "" and _hatar.size() == 2:
		_szoveg += " "
	_szoveg += Beall.t(k)
	_hatar.append(_szoveg.length())

# hányadik félmondatnál tart, és abból mennyi van kész (0–1)
func _tart() -> Array:
	var i := _hatar.size() - 2
	return [i, float(_irt - _hatar[i]) / maxf(1.0, _hatar[i + 1] - _hatar[i])]

func _teljes() -> bool:
	return _hatar.size() == RESZEK.size() + 1 and _irt >= _szoveg.length()

func _nyit(mi: String) -> void:
	_lista_mi = mi
	_lista = {"resz": RESZEK[mini(_hatar.size() - 1, 3)], "csat": FAJLOK, "cim": ["lv_cim0", "lv_cim1", "lv_cim2"]}[mi]
	_sor = {"resz": 0, "csat": _csat, "cim": _cim}[mi]
	_allapot = "lista"
	sugo("sug_lista")

func _listaszoveg(i: int) -> String:
	var t := Beall.t(_lista[i])
	if _lista_mi == "cim":
		return t + " · %d" % CIMZETTEK[i]
	return t.trim_prefix(",").strip_edges()

func _valaszt(i: int) -> void:
	Beall.hang("kattan", -14.0, 1.3)
	match _lista_mi:
		"resz":
			_hozzair(_lista[i])
			_mezo = 0
		"csat":
			_csat = i
		"cim":
			_cim = i
	_lista = []
	_allapot = "ir"
	_villan = 0.0
	sugo("sug_level")

func _listaba(e: InputEvent) -> bool:
	if e is InputEventMouse:
		for i in _lista.size():
			if _listasor(i).has_point(e.position):
				_sor = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_valaszt(i)
				return true
		return false
	if e.is_action_pressed("fel") or e.is_action_pressed("le"):
		_sor = posmod(_sor + (1 if e.is_action_pressed("le") else -1), _lista.size())
		_fok = 0
		Beall.hang("betu", -16.0, 0.8)
		return true
	if e.is_action_pressed("ok") and not e.is_echo() and _fok == 0:
		_valaszt(_sor)
		return true
	return false

static func kollega(i: int) -> Dictionary:
	var a: Dictionary = Tancos.bluem(1.0)
	a.haj = ["", "bob", "copf", "", "bob", "konty"][i]
	a.hajsz = [["2c241e", "43362a", "5a4938"], ["8c7a52", "b8a172", "d8c596"], ["1e1520", "2e1f2c", "45303e"], ["6e6450", "86775a", "9c8962"], ["3a1c1c", "5a2622", "783326"], ["2a2a2c", "3a3a3c", "4c4b4a"]][i]
	a.ruha = [["2e3a54", "3e4c6a", "52628a"], ["b2b2bc", "d2d7cc", "fffbe6"], ["26483e", "34584a", "4a6c5a"], ["57534e", "78716a", "9a928a"], ["5c2034", "9c2438", "b8434e"], ["2e4452", "3e5a6a", "527484"]][i]
	return a

# a levél háromszor szakad félbe egy kötelező oktatás miatt; közben megy az idő
func _oktat() -> void:
	_allapot = "okt"
	_fok = 0
	sugo("sug_okt")
	_okt = Oktatas.nyit(self, ["meg", "hal", "tuz"][_oktdb])
	_oktdb += 1
	await _okt.kesz
	_okt = null
	_allapot = "ir"
	_villan = 0.0
	sugo("sug_level")

# a cég próbalevele: gépelés közben ugrik föl, és a szóköz épp az „Átveszem” gombon van. Az oktatás a jelentésért is jár.
func _proba() -> void:
	_allapot = "proba"
	_fok = 0
	_pfok = 0
	_pt = _t
	Beall.hang("ding", -8.0, 1.15)
	sugo("sug_valaszt")

func _probal(jelent: bool) -> void:
	_allapot = "probavege"
	_pfok = 1 if jelent else 0
	sugo("")
	Beall.hang("ding" if jelent else "harsanas", -10.0, 1.6 if jelent else 0.7)
	await var_(2.6)
	_oktat()

func _pgomb(i: int) -> Rect2:
	return Rect2(KEPER.x + 40 + i * 86, KEPER.y + 78, 78, 14)

func _probabem(e: InputEvent) -> void:
	if _allapot != "proba" or _t - _pt < 0.12:
		return
	if e is InputEventMouseButton:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for i in 2:
				if _pgomb(i).has_point(e.position):
					_probal(i == 1)
					return
	elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		_pfok = 1 - _pfok
		Beall.hang("betu", -16.0, 0.8)
	elif e.is_action_pressed("ok") and not e.is_echo():
		_probal(_pfok == 1)

func _bem(e: InputEvent) -> void:
	if _okt:
		_okt.bem(e)
		return
	if _allapot.begins_with("proba"):
		_probabem(e)
		return
	if _allapot == "lista" and _listaba(e):
		return
	if _allapot == "ment":
		_mentbem(e)
		return
	if _allapot == "elm":
		_elmbem(e)
		return
	var kat: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if kat:
		for i in _targyak.size():
			if _targyak[i][0].has_point(e.position):
				_targyak[i][1].call()
				return
		if _allapot == "lista" or not Rect2(166, 95, 258, 131).has_point(e.position):
			return
		_fok = 0
		var y: float = e.position.y - KEPER.y
		_mezo = 3 if y < 30.0 and y > 16.0 else 0 if y < 92.0 else 2 if e.position.x < KEPER.x + 78 else 1
		_hasznal()
	elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		_fok = posmod(_fok + (1 if e.is_action_pressed("jobbra") else -1), _targyak.size() + 1)
		Beall.hang("betu", -18.0, 0.7)
	elif _allapot == "ir" and (e.is_action_pressed("fel") or e.is_action_pressed("le")):
		_fok = 0
		var rend := [3, 0, 1, 2]
		_mezo = rend[posmod(rend.find(_mezo) + (1 if e.is_action_pressed("le") else -1), 4)]
		Beall.hang("betu", -18.0, 0.9)
	elif e.is_action_pressed("ok") and not e.is_echo():
		if _fok > 0:
			_targyak[_fok - 1][1].call()
		elif _allapot == "ir":
			_hasznal()

func _hasznal() -> void:
	match _mezo:
		0: _ir()
		1: _nyit("csat")
		2: _elkuld()
		3: _nyit("cim")

func _ir() -> void:
	if _irt >= _szoveg.length():
		if _hatar.size() <= RESZEK.size():
			_nyit("resz")
		else:
			_mezo = 2      # kész a levél
		return
	_irt = mini(_irt + 4, _szoveg.length())
	_villan = 0.0
	Beall.hang("betu", -8.0, randf_range(0.85, 1.15))
	var t := _tart()
	var hol: float = t[0] + t[1]
	if _elmdb < 2 and hol >= [2.0, 3.0][_elmdb]:
		_elmdb += 1
		_allapot = "elm"
		_gomb2 = 0
		sugo("sug_valaszt")
		Beall.hang("ding", -9.0, 1.3)
	elif _oktdb < 3 and hol >= [1.3, 1.65, 3.6][_oktdb]:
		if _oktdb == 1:
			_proba()
		else:
			_oktat()
	elif _irt >= _szoveg.length():
		_ir()

# az emlékeztető: a Rendben után a kurzor a Küldésen marad; aki elhalasztja, visszakapja a szövegét
func _elmbem(e: InputEvent) -> void:
	var i := -1
	if e is InputEventMouseButton:
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Rect2(166, 95, 258, 131).has_point(e.position):
			i = 1 if _elmgomb(1).has_point(e.position) else 0
	elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		_gomb2 = 1 - _gomb2
		Beall.hang("betu", -16.0, 0.8)
	elif e.is_action_pressed("ok") and not e.is_echo():
		i = _gomb2
	if i < 0:
		return
	_allapot = "ir"
	_mezo = 2 if i == 0 else 0
	sugo("sug_level")
	Beall.hang("kattan", -12.0, 1.4)

func _elmgomb(i: int) -> Rect2:
	return Rect2(KEPER.x + 11 + i * 72, KEPER.y + 93, [62, 72][i], 14)

func _mentgomb(i: int) -> Rect2:
	return Rect2(KEPER.x + 164, KEPER.y + 79 + i * 15, 73, 13)

func _mentbem(e: InputEvent) -> void:
	if _olvasta == 0:
		return
	if e is InputEventMouse:
		for i in 2:
			if _mentgomb(i).has_point(e.position):
				_gomb2 = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_visszahiv(i)
				return
	elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra") or e.is_action_pressed("fel") or e.is_action_pressed("le"):
		_gomb2 = 1 - _gomb2
		Beall.hang("betu", -16.0, 0.8)
	elif e.is_action_pressed("ok") and not e.is_echo():
		_visszahiv(_gomb2)

func _elkuld() -> void:
	_allapot = "ment"
	_gomb2 = 0
	sugo("")
	Beall.hang("harsanas", -16.0, 1.7)
	_repul = 0.0
	await var_(1.9)
	sugo("sug_vissza")
	for i in 6:
		if _allapot != "ment":
			return
		_olvasott(1 + i / 2)
		if i < 4:
			_fej[[2, 4, 0, 5][i]].set_meta("cel", FENT)
		if i == 1:      # aki először fölállt, átszól a paraván fölött
			mond(_fej[2], "lv_r%d" % _csat if _teljes() else "lv_r_ures" if _irt == 0 else "lv_r_fel", {"auto": 1.4})
		await var_([1.5, 1.6, 1.5, 1.3, 1.3, 2.4][i])
	if _allapot == "ment":
		_visszahiv(2)           # ha a játékos kivár, a többi magától elolvassa

func _olvasott(n: int) -> void:
	_olvasta = mini(CIMZETTEK[_cim], _olvasta + n)
	Beall.hang("csippan", -20.0, randf_range(0.9, 1.2))

# 0: visszavonja, 1: küld még egyet, 2: nem csinál semmit; mindenki mindhárom után föláll
func _visszahiv(mit: int) -> void:
	_allapot = "vissza"
	_mit = mit
	bemenet = func(_e): pass
	sugo("")
	Beall.hang("kattan", -8.0, 1.2)
	await var_(1.1 if mit < 2 else 0.2)
	if mit < 2:
		Beall.hang("ding", -5.0)
	await var_(0.5)
	while _olvasta < CIMZETTEK[_cim]:
		_olvasott(2)
		await var_(0.07)
	for i in 6:
		_fej[i].set_meta("cel", FENT)
	await var_(1.0)
	Beall.hatterhang("", 0)
	Beall.hatterhang("", 0, true)
	await var_(0.7)
	bemenet = Callable()
	await mond(_fej[4], ["lv_kerdes", "lv_kerdes1", "lv_kerdes2"][mit], {"auto": 1.6})
	bemenet = func(_e): pass
	await var_(0.7)
	_allapot = "vege"
	Beall.hang("kattan", -10.0, 0.6)
	create_tween().tween_property(_eso, "modulate:a", 0.0, 0.5)
	var tw := create_tween()
	tw.tween_property(_hatso, "color:a", 1.0, 0.7)
	tw.parallel().tween_property(_elol, "modulate", Color(0, 0, 0, 1), 0.7)
	await tw.finished
	_also.visible = true
	for a in _fej:
		a.z_index = 6
	_sotet.color.a = 1.0
	await var_(0.5)
	vege.emit(null)

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_villan += dt
	if _repul >= 0.0:
		_repul += dt
	for i in 6:
		var a: Tancos.Alak = _fej[i]
		var c: float = a.get_meta("cel")
		if a.position.y != c:
			a.position.y = move_toward(a.position.y, c, dt * maxf(14.0, absf(c - a.position.y) * 7.0))
		var p := Tancos._teljes({"f": -90.0, "k1": 4.0, "a1": 6.0, "k2": 4.0, "a2": 6.0})
		if a.position.y < LENT - 2.0 or a.tex == null:
			a.rajz(p, a.get_meta("a"))
	_illat = maxf(0.0, _illat - dt)
	_tenger.modulate.a = move_toward(_tenger.modulate.a, 1.0 if _illat > 0.0 else 0.0, dt * 0.9)

# --- a képernyő ---
func _kepernyo(r: Rajz) -> void:
	var o := KEPER
	var a := AKT if _allapot in ["ir", "lista", "elm", "okt", "proba", "probavege"] else HAT
	if _allapot == "vege":
		return
	r.p(o.x, o.y, 246, 114, Color("30354c"))
	r.p(o.x + 6, o.y + 4, 234, 106, LAP)
	r.p(o.x + 6, o.y + 4, 234, 12, Color("3e5a6a"))
	Iras.rajzol(r, Beall.t("lv_uj" if a == AKT else "lv_elkuldve"), o + Vector2(11, 6), LAP)
	var ido := Beall.t(["lv_ido", "lv_ido2", "lv_ido3", "lv_ido4"][_oktdb if _okt == null else _oktdb - 1])
	Iras.rajzol(r, ido, o + Vector2(235 - Iras.szeles(ido), 6), Color("a1ada6"))
	var x := o.x + 11
	Iras.rajzol(r, Beall.t("lv_cim"), Vector2(x, o.y + 20), Color("78716a"))
	var nev := Beall.t("lv_cim%d" % _cim) + " · %d" % CIMZETTEK[_cim]
	var nx := x + Iras.szeles(Beall.t("lv_cim")) + 6
	r.p(nx - 2, o.y + 18, Iras.szeles(nev) + 5, 11, Color("94d2c8"))
	Iras.rajzol(r, nev, Vector2(nx, o.y + 20), TINTA)
	if a == AKT and _mezo == 3 and _fok == 0:
		r.p(nx - 2, o.y + 28, Iras.szeles(nev) + 5, 1, Color("e08a2a"))
	Iras.rajzol(r, Beall.t("lv_targy") + " " + Beall.t("lv_statusz"), Vector2(x, o.y + 32), Color("57534e"))
	r.p(x, o.y + 43, 224, 1, Color("bcb3a8"))
	# a szöveg: szavanként törve, a teljes szöveg szerint, hogy írás közben ne ugráljon
	var sorok := Betuk.tord(_szoveg, 222)
	var kur := Vector2(x, o.y + 48)
	var db := 0
	var ossz := 0
	for q in sorok:      # hányadik sorban tart
		if _irt <= ossz + q.length():
			break
		ossz += q.length() + 1
		db += 1
	db = mini(db, sorok.size() - 1)
	# nyitott listánál följebb gördül, hogy az utolsó sor látsszon
	var gord := maxi(0, db - 1) if _allapot == "lista" and _lista_mi != "cim" else 0
	var maradt := _irt
	for i in sorok.size():
		var n := clampi(maradt, 0, sorok[i].length())
		if n > 0 and i >= gord:
			Iras.rajzol(r, sorok[i], Vector2(x, o.y + 48 + (i - gord) * 11), TINTA, 1, Color(0, 0, 0, 0), n)
		if i == db:
			kur = Vector2(x + Iras.szeles(sorok[i].substr(0, n)) + 1, o.y + 48 + (i - gord) * 11)
		maradt -= sorok[i].length() + 1
	if _allapot in ["ir", "lista"] and _mezo == 0 and _fok == 0 and fposmod(_villan, 0.9) < 0.5:
		r.p(kur.x, kur.y - 1, 1, 9, Color("c23446"))
	if a == AKT:
		var cs := Beall.t("lv_mell") + " " + Beall.t(FAJLOK[_csat])
		Iras.rajzol(r, cs, Vector2(o.x + 86, o.y + 97), Color("9a928a") if _csat == 0 else Color("3e5a6a"))
		if _mezo == 1 and _fok == 0:
			r.p(o.x + 86, o.y + 106, Iras.szeles(cs), 1, Color("e08a2a"))
		_gomb(r, Rect2(o.x + 11, o.y + 93, 62, 14), Beall.t("lv_kuld"), _mezo == 2 and _fok == 0)
	else:
		r.p(x, o.y + 80, 224, 1, Color("bcb3a8"))
		Iras.rajzol(r, Beall.t("lv_olvasta"), Vector2(x, o.y + 84), Color("78716a"))
		for i in CIMZETTEK[_cim]:
			var hx := x + 50 + (i % 12) * 8
			var hy := o.y + 83 + (i / 12) * 9
			var rend := (i * 7 + 3) % int(CIMZETTEK[_cim])
			var be := rend < _olvasta
			r.p(hx + 1, hy, 4, 6, Color("e08a2a") if be else Color("bcb3a8"))
			r.p(hx, hy + 1, 6, 4, Color("e08a2a") if be else Color("bcb3a8"))
		if _allapot == "ment" and _olvasta > 0:
			for i in 2:
				_gomb(r, _mentgomb(i), Beall.t(["lv_visszahiv", "lv_ujra"][i]), _gomb2 == i)
	if _allapot == "elm":
		_ablak(r, Rect2(o.x + 8, o.y + 50, 170, 60), "lv_elm", ["lv_elm2"])
		for i in 2:
			_gomb(r, _elmgomb(i), Beall.t(["lv_rendben", "lv_kesobb"][i]), _gomb2 == i)
	if _allapot == "lista":
		for i in _lista.size():
			var q := _listasor(i)
			if i == 0:
				r.p(q.position.x + 2, q.position.y + 2, q.size.x, q.size.y * _lista.size(), Color(0.1, 0.1, 0.16, 0.35))
			r.p(q.position.x, q.position.y, q.size.x, q.size.y, Color("fff0d0") if i == _sor and _fok == 0 else Color("fffbe6"))
			if i == _sor and _fok == 0:
				r.p(q.position.x, q.position.y, 3, q.size.y, Color("e08a2a"))
			Iras.rajzol(r, _listaszoveg(i), q.position + Vector2(7, 3), TINTA)
	if _allapot == "proba":
		_ablak(r, Rect2(o.x + 32, o.y + 34, 180, 64), "lv_pr", ["lv_pr1", "lv_pr2"])
		for i in 2:
			_gomb(r, _pgomb(i), Beall.t(["lv_pr_be", "lv_pr_nem"][i]), _pfok == i)
	if _allapot == "probavege":
		_ablak(r, Rect2(o.x + 32, o.y + 34, 180, 46), "ok_fej", ["lv_pr3", ["lv_pr4", "lv_pr5"][_pfok]])
	if _allapot == "vissza" and _mit == 1:
		_ablak(r, Rect2(o.x + 30, o.y + 28, 200, 48), "lv_visszahivva", Array(Betuk.tord(Beall.t("lv_ujraszoveg"), 186)))
	if _allapot == "vissza" and _mit == 0:
		_ablak(r, Rect2(o.x + 30, o.y + 28, 200, 48), "lv_visszahivva", Array(Betuk.tord(Beall.t("lv_visszahivva2"), 186)))

# a lista helye: a félmondatok a szöveg alatt, a fájlok a gombsor fölött, a címzettek a mező alatt
func _listasor(i: int) -> Rect2:
	var n := _lista.size()
	var w := 0
	for k in n:
		w = maxi(w, Iras.szeles(_listaszoveg(k)))
	var x := KEPER.x + 11
	var y := KEPER.y + 72
	if _lista_mi == "csat":
		x = KEPER.x + 84
		y = KEPER.y + 93 - n * 12
	elif _lista_mi == "cim":
		x = KEPER.x + 50
		y = KEPER.y + 30
	return Rect2(x, y + i * 12, w + 14, 12)

const AKT := 0
const HAT := 1
func _ablak(r: Rajz, q: Rect2, cim: String, sorok: Array) -> void:
	r.p(q.position.x + 3, q.position.y + 3, q.size.x, q.size.y, Color(0.1, 0.1, 0.16, 0.35))
	r.p(q.position.x, q.position.y, q.size.x, q.size.y, Color("fff0d0"))
	r.p(q.position.x, q.position.y, q.size.x, 12, Color("a85a1e"))
	Iras.rajzol(r, Beall.t(cim), q.position + Vector2(5, 2), Color("fff0d0"))
	for i in sorok.size():
		Iras.rajzol(r, Beall.t(sorok[i]), q.position + Vector2(6, 18 + i * 11), TINTA)

func _gomb(r: Rajz, q: Rect2, s: String, fok: bool) -> void:
	r.p(q.position.x, q.position.y, q.size.x, q.size.y, Color("3e5a6a") if fok else Color("bcb3a8"))
	if fok:
		r.p(q.position.x, q.position.y + q.size.y - 2, q.size.x, 2, Color("e08a2a"))
	Iras.rajzol(r, s, q.position + Vector2(roundf((q.size.x - Iras.szeles(s)) / 2.0), 3), LAP if fok else Color("57534e"))

# --- az asztal és ami rajta van ---
func _noveny() -> void:
	if _level.size() < 7:
		_level.append([Vector2([14, 45, 22, 38, 33, 19, 30][_level.size()], [124, 126, 114, 116, 122, 132, 110][_level.size()]), 0.0])
	Beall.hang("betu", -20.0, 0.5)

var _argosz: Texture2D = load("res://art/haz/haz_allatok.png")
var _patko_t := 9.0
var _mit := 0
var patkos := false      # próbához
var gyorsan := false     # próbához: oktatások nélkül
var halas := false       # próbához: rögtön a próbalevél előtt
var tuzes := false       # próbához: rögtön a tűzvédelmi oktatás
func _patko_szol() -> void:
	_patko_t = 0.0
	Beall.hang("ding", -12.0, 1.7)
	for i in 9:      # vágta, messziről
		await get_tree().create_timer(0.24 if i % 3 == 2 else 0.12).timeout
		Beall.hang("lepes", -10.0 - i * 1.6, [0.62, 0.7, 0.56][i % 3])

func _bogre() -> void:
	Beall.hang("csepp", -14.0, 0.8)
	for i in 5:
		_goz.append([Vector2(441 + randf_range(-4, 4), 212), -i * 0.22])

func _parfum() -> void:
	_permet = 0.0
	_illat = 4.5
	Beall.hang("eso", -20.0, 2.6)

# minden lap alatt ugyanaz a hétfő van
func _naptar() -> void:
	_lap = 0.0
	Beall.hang("harsanas", -22.0, 1.4)

func _ablakkeret(r: Rajz) -> void:
	if _tenger.modulate.a <= 0.0:
		return
	r.p(64, 34, 4, 122, Color("1e2224"))
	r.p(8, 96, 116, 2, Color("1e2224"))
	var x := 130.0 - fposmod(_t * 14.0, 170.0)      # sirály
	if x > 10.0 and x < 118.0:
		var c := Color(1, 1, 1, _tenger.modulate.a)
		var f := 1 if fposmod(_t, 0.7) < 0.35 else -1
		r.p(x, 60, 3, 1, c)
		r.p(x - 3, 60 - f, 3, 1, c)
		r.p(x + 3, 60 - f, 3, 1, c)

func _aprosag(r: Rajz) -> void:
	if _allapot == "vege":
		return
	if Beall.patko:
		_patko_t += r.dt
		var b := roundf(sin(_patko_t * 14.0) * 2.5 * maxf(0.0, 1.0 - _patko_t))
		r.p(374, 256, 18, 2, Color(0.1, 0.05, 0.05, 0.45))
		r.draw_texture_rect_region(Etel.LAP, Rect2(374 + b, 237, 18, 20), Rect2(0, 52, 18, 20))
	if Beall.allat:      # Argosz fényképe a táblán
		r.p(442, 190, 22, 19, Color(0.03, 0.04, 0.1, 0.45))
		r.p(441, 189, 22, 19, Color("ece6da"))
		r.p(443, 191, 18, 13, Color("7fa06a"))
		r.p(443, 191, 18, 5, Color("a9c4cc"))
		r.draw_texture_rect_region(_argosz, Rect2(444, 191, 17, 13), Rect2(13 * 32 + 14, 5, 17, 13))
		r.p(451, 187, 3, 3, Color("c23446"))
	for l in _level:
		l[1] += r.dt
		var t: float = minf(l[1], 2.0)
		var v: Vector2 = l[0]
		var y := lerpf(v.y, 155.0, (t / 2.0) * (t / 2.0))
		r.p(v.x + sin(t * 5.0) * 4.0, y, 5, 1, Color("3f7e44"))
		r.p(v.x + 1 + sin(t * 5.0) * 4.0, y - 1, 3, 1, Color("62a052"))
	for g in _goz.duplicate():
		g[1] += r.dt
		if g[1] > 1.6:
			_goz.erase(g)
		elif g[1] > 0.0:
			r.p(g[0].x + sin(g[1] * 4.0 + g[0].x) * 2.0, g[0].y - g[1] * 13.0, 2, 2, Color(0.9, 0.9, 0.92, 0.5 * (1.0 - g[1] / 1.6)))
	if _permet >= 0.0 and _permet < 1.2:
		_permet += r.dt
		for i in 16:
			var q := Vector2(464 - (i * 37 % 23) * _permet * 1.6 - 4, 211 - (i * 23 % 17) * _permet * 1.4)
			r.p(q.x, q.y, 1, 1, Color(0.85, 0.97, 0.94, 1.0 - _permet / 1.2))
	if _cetli >= 0.0:      # leesik, és az asztal szélén marad
		_cetli += r.dt
		r.p(438, 102, 20, 20, Color("263248"))
		var u := minf(_cetli / 1.5, 1.0)
		var hx := 438.0 - 22.0 * u + sin(u * 11.0) * 7.0 * (1.0 - u)
		var hy := lerpf(104.0, 232.0, u * u)
		r.p(hx, hy, 20, lerpf(18.0, 8.0, u), Color("f6b85a"))
		r.p(hx, hy + lerpf(15.0, 7.0, u), 20, lerpf(3.0, 1.0, u), Color("e08a2a"))
	if _lap >= 0.0 and _lap < 1.6:
		_lap += r.dt
		var hy := 48.0 + _lap * _lap * 40.0
		var hh := clampf(83.0 - hy, 0.0, 30.0)      # a paraván mögé hullik
		r.p(344 + sin(_lap * 5.0) * 6.0, hy, 34, hh, Color("d8d0c2"))
		if hh > 16.0:
			r.p(346 + sin(_lap * 5.0) * 6.0, hy + 13, 3, 3, Color("e0303c"))
	if _repul >= 0.0 and _repul < 1.5:      # a levél kirepül a képernyőből, át a paraván fölött
		var u := _repul / 1.5
		repulo(r, Vector2(212.0 + u * 300.0, 190.0 - sin(u * PI * 0.62) * 150.0), 1.0)
	if _fok > 0 and _allapot in ["ir", "lista"]:
		var q: Rect2 = _targyak[_fok - 1][0]
		var c := Color(1, 0.98, 0.9, 0.9)
		for s in [q.position, Vector2(q.end.x - 4, q.position.y), Vector2(q.position.x, q.end.y - 1), Vector2(q.end.x - 4, q.end.y - 1)]:
			r.p(s.x, s.y, 4, 1, c)
		for s in [q.position, Vector2(q.end.x - 1, q.position.y), Vector2(q.position.x, q.end.y - 4), Vector2(q.end.x - 1, q.end.y - 4)]:
			r.p(s.x, s.y, 1, 4, c)

const REPULO := ["..........aa", ".......aaaa.", "....aaaaab..", ".aaaaaabb...", "aaaaabbb....", "..bbbbb.....", "....bb......"]
static func repulo(r: Rajz, hol: Vector2, a: float, balra := false) -> void:
	r.minta(REPULO, hol.round(), {"a": Color(1.0, 0.98, 0.9, a), "b": Color(0.7, 0.7, 0.74, a)}, balra)
