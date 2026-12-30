extends Node
# A demó gyökere: címkép, menü, szünet, és az 1. fejezet sorrendje.
# kantin -> átcsúszás -> hátul az autóban -> a határ -> FLIDA -> az ovi előtt -> ovi -> otthon -> ma, a plázában (és a boltban)
# -> intermezzo: lift, halasbódé 1987 (a végén a homokvár), folyosó
# (a mostani sorrend: SORREND, lejjebb)
# -> 2. fejezet: német telefon, nyaraló, puszta, a hívás -> a ház (kisiskolás, a rendszerváltás után) -> 3. fejezet: a levél, az óra, a fiús ház, az otthoni gép, a tábor, a szóló, a betárcsázós gép, az évek -> vége.
# Esc / B: szünetmenü. „Vissza a címképhez”: újratölti a jelenetet.

const KANTIN := preload("res://scenes/kantin_01.tscn")
const ATCSUSZAS := preload("res://scenes/atcsuszas_01.tscn")

var _szin: Node
var _sotet: ColorRect
var _menu: Menu
var _cim: Node2D
var _fut := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_szin = Node.new()
	_szin.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_szin)
	var l := CanvasLayer.new(); l.layer = 20; add_child(l)
	_sotet = ColorRect.new()
	_sotet.color = Color(0.03, 0.03, 0.05)
	_sotet.size = Vector2(480, 270)
	_sotet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_child(_sotet)
	var ml := CanvasLayer.new(); ml.layer = 30; add_child(ml)
	_menu = Menu.new()
	ml.add_child(_menu)
	_menu.inditas.connect(_indit)
	_menu.folytatas.connect(_folytat)
	_menu.fomenu.connect(func(): Beall.cimre())
	# tesztelésre: index.html#otthon=3 közvetlenül egy jelenettel indul (a játékos nem látja)
	if OS.has_feature("web"):
		var h := str(JavaScriptBridge.eval("location.hash")).trim_prefix("#")
		if h != "":
			var p := h.split("=")
			_fut = true
			_menu.visible = false
			if p[0] == "tanc":
				await _innentol("level")
				Beall.cimre()
				return
			if p[0] in ["kozjatek", "masodik"]:
				if p[0] == "kozjatek":
					await _kozjatek()
				await _lepes("nemet")
				await _nyaralo()
				Beall.cimre()
				return
			if p[-1] in ["allattal", "allatnelkul"]:      # próbához: megsimogatta-e a kutyát
				Beall.allat = p[-1] == "allattal"
				Beall.patko = Beall.allat
				p.resize(p.size() - 1)
			var n = _uj(p[0])
			if p.size() > 1:
				if p[1] == "csendes":
					n.csendes = true
				elif p[1] in ["fogat", "vissza", "gyorsan", "evek", "patkos", "tuzes", "halas", "nappal", "osszeall", "indul", "ejjel", "masodik", "harmadik", "babaval", "hatul", "allomas", "bent", "targyalo", "este", "robogos"]:
					n.set(p[1], true)
				elif p[1] in ["naplok", "lama", "macska", "ora"]:
					n.lap = p[1]
				elif p[1] == "homok":
					n.csak_homok = true
				elif p[1] == "szenya":
					n.szenya = true
				elif "szavak" in n:
					n.szavak = Array(p[1].split(","))
				else:
					n.feloldas = int(p[1])
			await _jelenet(n)
			Beall.cimre()
			return
	_cimkep()

func _cimkep() -> void:
	_cim = Node2D.new()
	_szin.add_child(_cim)
	var t := Sprite2D.new(); t.texture = load("res://art/auto/hatar.png"); t.centered = false; _cim.add_child(t)
	Ablak.hataror(_cim, 0)
	var k := Sprite2D.new(); k.texture = load("res://art/auto/franchia.png"); k.centered = false; k.position = Vector2(168, 156); k.modulate = Color(0.86, 0.84, 0.94); _cim.add_child(k)
	var r := ColorRect.new(); r.color = Color(0.03, 0.03, 0.06, 0.35); r.size = Vector2(480, 270); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; _cim.add_child(r)
	_cim.add_child(Ceger.new())
	_menu.nyit("cim")
	Beall.hatterhang("motor", -18.0)
	await _vilagosit(1.2)

func _unhandled_input(e: InputEvent) -> void:
	if _fut and (e.is_action_pressed("szunet") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT)) and not get_tree().paused:
		get_tree().paused = true
		_menu.nyit("szunet")
		get_viewport().set_input_as_handled()

func _folytat() -> void:
	_menu.visible = false
	get_tree().paused = false

# Elsötétülés csak a címképnél és a játék végén van; két hely között vágás (Beall.kimerevit, elvag).
func _atmenet(cel: float, t: float) -> void:
	var honnan := _sotet.color.a
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(v: float):
		_sotet.color.a = v
		Beall.uszas = v, honnan, cel, t)
	await tw.finished

func _sotetit(t := 0.8) -> void:
	await _atmenet(1.0, t * 0.75)

func _vilagosit(t := 0.8) -> void:
	if Beall.allokep():
		_sotet.color.a = 0.0
		Beall.uszas = 0.0
		await Beall.elvag()
		return
	await _atmenet(0.0, t * 0.95)

# az elején, sötétben: hanggal érdemes. Bármelyik gombbal továbbléphető.
func _hangsor() -> void:
	var n := Node2D.new()
	_menu.get_parent().add_child(n)
	n.draw.connect(func():
		for i in 2:
			var s := Beall.t(["hang_sor", "hang_sor2"][i])
			Iras.rajzol(n, s, Vector2(240 - Iras.szeles(s) / 2, 122 + i * 20), Color("efe6d0") if i == 0 else Color("8e887c")))
	n.modulate.a = 0.0
	create_tween().tween_property(n, "modulate:a", 1.0, 0.5)
	var ido := 0.0
	while ido < 2.2 and not (ido > 0.6 and Input.is_action_just_pressed("ok")):
		await get_tree().process_frame
		ido += get_process_delta_time()
	var tw := create_tween()
	tw.tween_property(n, "modulate:a", 0.0, 0.4)
	await tw.finished
	n.queue_free()

func _indit() -> void:
	_menu.visible = false
	_fut = true
	Beall.fulesben = false
	AutosJatek.ketten = false
	HangProba.probalta.clear()
	Beall.csend()
	await _sotetit(0.6)
	_cim.queue_free()
	await _hangsor()
	# Fejezetválasztásnál a rendes mentés érintetlen marad, és a döntések tiszta lappal indulnak (átnézés, 2026-12-29).
	_ment = _menu.honnan <= 1
	if _menu.honnan > 1:
		Beall.uj_jatek()
		Beall.mentes_nelkul()
	var allt := false
	if _menu.honnan == 0:      # ott folytatja, ahol abbahagyta
		var allas := Beall.allas_be()
		_ut = allas.get("ut", {})
		if allas.is_empty() or not allas.hol in SORREND:      # sérült vagy ismeretlen mentés: félretesszük, nem írjuk felül
			Beall.allas_felre()
			_ut = {}
			allas = {"hol": "auto"}
		allt = await _innentol(allas.hol)
	elif _menu.honnan == 1:
		Beall.uj_jatek()
		_ut = {}
		allt = await _fejezet()
	elif _menu.honnan == 3:
		_ut = {"robogos": true} if _menu.jelenet == 8 else {}
		allt = await _innentol(["level", "ora", "vendeg", "gep", "tabor", "szolo", "pc", "berlin", "szobam", "panel"][_menu.jelenet])
	else:
		allt = await _innentol({2: "nemet", 4: "haz", 5: "hazateres", 6: "asztal", 7: "vonat", 8: "hivas", 9: "utca"}[_menu.honnan])
	while allt:      # a demó határa: a képeslapról egyenesen folytatható
		if not await _vege(true):
			Beall.cimre()
			return
		allt = await _innentol(SORREND[SORREND.find(DEMO_VEGE) + 1])
	if _ment:
		Beall.allas_torol()
	await _vege()
	Beall.cimre()      # vissza a főcímre

# A játék sorrendje. Minden állomásnál ment, onnan folytatható (Beall.allas_ki).
# Az elejétől az „este” állomásig tart a demó: Terrence üzenete a kantinban, a gyerekkor, Karl, a hazalátogatás, aztán az az este (szerkesztés, 2026-12-29).
# Ami utána jön, a képeslapról folytatható; onnan ugyanaz a hétfő megy tovább, a kihagyott emlékekkel.
# A gyerekkor és a mostani hétfő váltakozik, a ház nem jön egy tömbben (átrendezés a külső átnézések nyomán, 2026-12-29).
# A negyvenes Bluem a gerinc (Virág, 2026-12-29): kisgyerek, hívás, két gép egymás után (tíz és negyvenkettő), aztán ugyanaz a ház háromszor, és az este.
const SORREND := ["auto", "flida", "hazaut", "ovi_kint", "ovi", "seta", "hivas", "konyv1", "otthon", "gep", "delelott", "konyv2", "haza", "haz", "szobam", "setalo", "haz41", "konyv3", "este",
	"jelen", "bolt", "lift", "nemet", "hazszombat", "nyaralo", "level", "ora", "vendeg", "tabor", "szolo", "hazevek", "pc", "evek", "berlin", "vonat", "hazateres", "panel", "asztal", "utca", "lepcsohaz", "lakas", "kor"]
const DEMO_VEGE := "este"
# Bluem hány éves a jelenet elején és a végén. Ami nincs itt, az a jelen (42). Ahol nagyot ugrik az idő, a haja mutatja (hajido.gd).
const KORA := {"auto": [4, 4], "flida": [4, 4], "hazaut": [4, 4], "ovi_kint": [4, 4], "ovi": [4, 4], "otthon": [4, 4], "nyaralo": [5, 42], "haz": [5, 5], "hazszombat": [5, 5], "szobam": [12, 16], "setalo": [16, 41], "hazevek": [16, 18], "level": [42, 17], "ora": [17, 17], "panel": [37, 42], "vendeg": [9, 9], "gep": [10, 10], "tabor": [11, 11],
	"szolo": [15, 17], "pc": [18, 18], "evek": [18, 26], "berlin": [24, 24], "vonat": [26, 26], "hazateres": [30, 37], "haz41": [41, 41]}
var _kora := -1
var _ment := false
var _resz := 0
var _ut := {}      # amit az első fejezet jelenetei egymásnak továbbadnak
func _allomas(nev: String) -> void:
	if _ment:
		Beall.allas_ki(nev, _ut)

func _innentol(nev: String) -> bool:      # igaz, ha a demó végénél megállt
	var i := maxi(0, SORREND.find(nev))
	_resz = _ut.get("resz", 0)      # ha egy jelenet közepén hagyta abba
	while i < SORREND.size():
		_ut["resz"] = _resz
		_allomas(SORREND[i])
		var most: Array = KORA.get(SORREND[i], [42, 42])
		if _resz == 0 and _kora >= 0 and absi(_kora - most[0]) >= 2 and HajIdo.szin(_kora) != HajIdo.szin(most[0]):
			await HajIdo.fut(_menu.get_parent(), _kora, most[0])
		await _lepes(SORREND[i])
		_kora = most[1]
		_resz = 0
		_ut["resz"] = 0
		if SORREND[i] == DEMO_VEGE:      # Terrence telefonja felvillan a sötétben; a címlapon a Folytatás innen visz tovább
			_allomas(SORREND[i + 1])
			return true
		i += 2 if SORREND[i] == "level" else 1      # a levélből az óra elsötétülés nélkül nyílik
	return false

func _lepes(nev: String) -> void:
	match nev:
		"flida":
			_ut.szavak = await _jelenet(_uj("flida"))
		"ovi_kint":
			_ut.koszont = await _jelenet(_uj("ovi_kint"))
		"ovi":
			var o = _uj("ovi")
			o.szavak = _ut.get("szavak", [])
			_ut.ovi = await _jelenet(o)
		"konyv1", "konyv2", "konyv3":      # Bluem a hátizsákjából kilógó könyvet olvassa, két jelenet között (Virág, 2026-12-29)
			var kv = _uj("konyv")
			kv.hanyadik = int(nev.right(1))
			await _jelenet(kv)
		"seta":
			var st = _uj("seta")
			st.kerdez = _ut.get("ovi") == "nem" and not Beall.ugyes
			_ut.neninel = await _jelenet(st)
		"setalo":
			await _jelenet(_uj("setalo"))
		"haza":
			await _jelenet(_uj("haza"))
		"otthon":
			var h = _uj("otthon")
			h.szavak = _ut.get("szavak", [])
			h.szenya = _ut.get("szenya", false)
			h.csendes = _ut.get("ovi") in ["jo", "nem"]
			h.neninel = _ut.get("neninel", "")
			var e = await _jelenet(h)
			_ut.feloldas = 1 if _ut.get("ovi") == "jo" or Beall.ugyes else (2 if e == "jo" else 3)
		"jelen":
			var j = _uj("jelen")
			j.feloldas = _ut.get("feloldas", 1)
			_ut.bolt = await _jelenet(j)
		"bolt":
			if _ut.get("bolt", true):
				var b = _uj("bolt")
				b.feloldas = _ut.get("feloldas", 1)
				await _jelenet(b)
		"lift":
			await _kozjatek()
		"nemet":
			Tuske.van = false
			await _jelenet(_uj("nemet"))
		"nyaralo":
			await _nyaralo()
		"haz":
			var ha = _uj("haz")
			ha.csak = 3
			await _jelenet(ha)
		"hazszombat":
			var hs = _uj("haz")
			hs.innen = 1
			hs.csak = 1
			await _jelenet(hs)
		"hazevek":      # a babák évei és az indulás
			var hv = _uj("haz")
			hv.innen = maxi(_resz, 3)
			await _jelenet(hv)
		"szobam":      # a saját szobája, a tükör, a robogós fiú
			var ha = _uj("haz")
			ha.innen = 2
			ha.csak = 2
			ha.robogos = _ut.get("robogos", false)
			_ut.erase("robogos")
			await _jelenet(ha)
		"hazateres":
			var ht = _uj("hazateres")
			ht.rovid = true
			ht.honnan = _resz
			await _jelenet(ht)
		"haz41":
			var hn = _uj("hazateres")
			hn.honnan = 2
			await _jelenet(hn)
		"level":
			await _level()
		"este":
			var es = _uj("lakas")
			es.demo = true
			await _jelenet(es)
		"kor":
			await _kor()
		"berlin":
			await _jelenet(_uj("berlin"))
			await _jelenet(_uj("berlin_utca"))
		"evek":
			var ev = _uj("ora")
			ev.evek = true
			await _jelenet(ev)
		_:
			await _jelenet(_uj(nev))

# A hétfők köre (Virág, 2026-12-28): reggel fölvesz valamit, a liftben elhúzódnak tőle, az oviban összezárul a kör, este rendel vagy leteszi a telefont.
# Megszakad, ha gyerekként egyedül is örül a kertben; különben két este után, vagy ha nincs kibe kapaszkodnia, három után. Hogy rendelt-e, az nem számít bele:
# amit megvett, az első nap tényleg jó (kor_lift.gd), aztán megszokják. Nincs helyes válasz (átnézés, 2026-12-29).
func _kor() -> void:
	var k: Dictionary = Beall.kor
	if k.is_empty():
		k.merge({"hol": "reggel", "van": ["kabat"], "visel": "zold", "doboz": 1, "este": 0})
	while true:
		_allomas("kor")
		match k.hol:
			"reggel":
				k.visel = await _jelenet(_uj("kor_lakas"))
				k.hol = "lift" if k.get("este", 0) < (2 if Beall.van_kivel() else 3) else "letesz"
			"lift":
				var l = _uj("kor_lift")
				l.visel = k.visel
				l.friss = k.get("friss", "") == k.visel
				if l.friss:
					k.friss = ""
				await _jelenet(l)
				k.hol = "kert"
			"kert":
				k.hol = "kert_utan" if await _jelenet(_uj("kert")) else "este"
			"este":
				var h = _uj("kor_lakas")
				h.reggel = false
				var d := {}
				h.vege.connect(func(_v): d.merge({"mit": h._dontott, "uj": h._megjon}))      # a jelenet utána megszűnik
				await _jelenet(h)
				if d.mit == "rendel":
					k.friss = d.uj
					k.doboz += 1
					if not d.uj in k.van:
						k.van.append(d.uj)
				k["este"] = k.get("este", 0) + 1
				k.hol = "reggel"
			_:      # a vége: ugyanaz a lift
				var v = _uj("kor_lift")
				v.visel = k.visel
				v.veg = "kert" if k.hol == "kert_utan" else "letesz"
				await _jelenet(v)
				Beall.kor = {}
				return

# Időfelirat a jelenet elején: a jelenben mindig ugyanaz a hétfő. Ahol nem tudni, mikor vagyunk, ott nincs (a tábornál szándékosan).
# ahol Bluem még gyerek, vagy közelkép van: ott nem jön elő a robogós érzés
const GYEREK := ["haz.gd", "nyaralo.gd", "puszta.gd", "vendeg.gd", "gep.gd", "tabor.gd", "szolo.gd", "kert.gd", "seta.gd", "setalo.gd", "haza.gd", "ovi.gd", "ovi_kint.gd", "otthon.gd", "flida.gd", "hazaut.gd", "hatul.gd", "kor_lift.gd"]
const MIKOR := {"berlin": "berlin", "kantin": "elso", "auto": "1988", "ovi_kint": "masnap", "jelen": "hetfo", "nemet": "hetfo", "nyaralo": "nyar", "haz": "pentek", "level": "hetfo", "asztal": "hetfo", "delelott": "hetfo", "hivas": "hetfo", "lepcsohaz": "hetfo", "kor_lakas": "hetfo"}
var _mikor: Sprite2D
func _idofelirat(n: Node) -> void:
	var nev: String = n.get_script().resource_path.get_file().get_basename()
	if not MIKOR.has(nev) or (n.get("innen") is int and n.innen > 0):      # a ház későbbi részei nem azon a pénteken vannak
		return
	var f: String = "res://art/cim/%s.png" % MIKOR[nev]
	if not ResourceLoader.exists(f):
		f = "res://art/cim/%s_%s.png" % [MIKOR[nev], Beall.nyelv]
	if is_instance_valid(_mikor):
		_mikor.queue_free()
	var s := Sprite2D.new()
	_mikor = s
	s.texture = load(f)
	s.centered = false
	s.position = Vector2(20, 20) if MIKOR[nev] != "elso" else Vector2(0, 234)      # a focista alatt, sötét sávon
	if nev == "delelott":      # a monitor alatt, különben az ablak szövegére esik
		s.position.y = 228
	_menu.get_parent().add_child(s)
	s.modulate.a = 0.0
	while Beall.allokep():      # amíg az előző hely képe áll, a felirat vár
		await get_tree().process_frame
	if not is_instance_valid(s):
		return
	var tw := s.create_tween()
	tw.tween_property(s, "modulate:a", 1.0, 0.5)
	tw.tween_interval(2.4)
	tw.tween_property(s, "modulate:a", 0.0, 0.9 if MIKOR[nev] != "elso" else 0.05)
	tw.tween_callback(s.queue_free)

func _jelenet(n: Node) -> Variant:
	_szin.add_child(n)
	if Beall.robogo and n is Jelenet and not n is Robogo and not n.get_script().resource_path.get_file() in GYEREK:
		Jelek.elore(n)
	_idofelirat(n)
	var v := {}      # ha már kivilágosodás közben véget ér, az se vesszen el
	n.vege.connect(func(e = null): v["e"] = e, CONNECT_ONE_SHOT)
	await _vilagosit(0.9)
	while not v.has("e"):
		await get_tree().process_frame
	var e = v.e
	await Beall.kimerevit()
	Beall.csend()
	n.queue_free()
	await get_tree().process_frame
	return e

func _fejezet() -> bool:
	# kantin és átcsúszás
	Beall.hatterhang("zsongas", -10.0)
	var k := KANTIN.instantiate()
	_szin.add_child(k)
	_idofelirat(k)
	await _vilagosit(1.2)
	await k.vege
	Beall.hang("harsanas", -2.0)
	Beall.hatterhang("", 0)
	var a = _uj("uvegen_at")
	a.kantin = k
	_szin.add_child(a)
	await a.vege
	# ugyanaz a kép megy tovább, elsötétülés nélkül
	var hatul = _uj("hatul")
	hatul.szel = a.szel
	_szin.add_child(hatul)
	a.queue_free()
	k.queue_free()
	await hatul.vege
	await Beall.kimerevit()
	_ut.szenya = not hatul.evett
	hatul.queue_free()
	Beall.csend()
	return await _innentol("auto")

# 1987: lift, halasbódé, folyosó
func _kozjatek() -> void:
	if _resz >= 2:
		await _jelenet(_uj("folyoso"))
		return
	var li: Node = null
	if _resz == 0:
		li = _uj("lift")
		_szin.add_child(li)
		await _vilagosit(0.9)
		await li.vege
		Beall.pont(1)
	# a hal képe átér a következő jelenetbe, elsötétülés nélkül
	var hb = _uj("halasbode")
	hb.halrol = true
	_szin.add_child(hb)
	if li:
		li.queue_free()
	else:
		_vilagosit(0.9)
	await hb.vege
	Beall.pont(2)
	await Beall.kimerevit()
	Beall.csend()
	hb.queue_free()
	await _jelenet(_uj("folyoso"))

# 2. fejezet: német telefon a folyosón -> nyaraló, anyu kérdése -> póni, fogat vagy marad -> a hívás a jelenben
func _nyaralo() -> void:
	var hova: String = _ut.get("hova", "marad")
	if _resz == 0:
		var ny = _uj("nyaralo")
		ny.koszont = _ut.get("koszont", true)
		hova = await _jelenet(ny)
		_ut["hova"] = hova
		Beall.pont(1)
	if hova != "marad" and _resz < 2:
		var p = _uj("puszta")
		p.fogat = hova == "fogat"
		await _jelenet(p)
	Beall.pont(2)
	var n = _uj("nemet")
	n.vissza = true
	await _jelenet(n)

# A levél és az óra: a kollégák feje átér a következő jelenetbe, elsötétülés nélkül (docs/fejezetek/05-tancora.md)
func _level() -> void:
	var l = _uj("level")
	_szin.add_child(l)
	_idofelirat(l)
	await _vilagosit(0.9)
	await l.vege
	_allomas("ora")
	var o = _uj("ora")
	_szin.add_child(o)
	l.queue_free()
	await o.vege
	await Beall.kimerevit()
	Beall.csend()
	o.queue_free()

func _uj(nev: String) -> Node:
	var n := Node2D.new()
	n.set_script(load("res://scripts/%s.gd" % nev))
	return n

func _vege(folytathato := false) -> bool:      # igaz, ha tovább akar játszani
	_fut = false
	var kp := Koszono.new()      # képeslap: köszönet, alatta a refrén
	kp.folytathato = folytathato
	_szin.add_child(kp)
	await _vilagosit(1.6)
	await kp.vege
	await _sotetit(0.9)
	kp.queue_free()
	_fut = kp.tovabb
	return kp.tovabb
