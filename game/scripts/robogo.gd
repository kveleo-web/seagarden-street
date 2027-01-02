class_name Robogo
extends Jelenet
# A robogós fiú (Virág, 2026-12-28): Bluem tizenöt, Argoszt sétáltatja. A fiú egyszer odaszól neki, aztán egy nap brahiból fölhívja a vezetékest
# (haz.gd, _robogos), és anyu nagy feneket kerít neki, mert örül, hogy a pattanásos lányra ránézett valaki.
# resz 1: az első séta. resz 2: a második, már anyu meséjével: minden jelnek látszik. A jelek tévesek: a kátyú miatt lassít, a haverjának dudál.
# A robogós jelenet egy hosszú, egyenes utcában van, társasházak előtt (Virág, 2026-12-30: „vhol itt lakott, néha itt mentem el tehát a kutyával”).
# Ezt a játék nem mondja ki: egyforma ablakok vannak, bármelyik lehet az övé.
# Hosszú út (Virág, 2026-12-30: „legyen nagyobb a besétálható táv”): a kaputól a parkig, egy kisvárosban (tools/setaut.py); mögötte a táj rétegekben mozdul.
# Senki nem mondja ki. Ami itt marad belőle: jelek.gd. Kitalált: a mondatok, a kátyú, a haver. Virágé: a séta, a beszólás, a telefon, anyu öröme.

const TALP := 209.0
const KAPU := 346.0
const UT := 252.0
const KATYU := 1660.0
const UTCA := 1500.0      # ennyivel hosszabb az út a hosszú utca miatt (tools/setaut.py, N)
const VILAG := 2620.0 + UTCA
const FU := 2396.0 + UTCA
const PARK := 1764.0 + UTCA      # innen park (Virág, 2026-12-30); később önálló helyszín lehet
const VIDEO := preload("res://art/robogo/video.png")
var _hx := 1880.0           # hol vár a haver: mindig a képen kívül
const SZIN := ["f08a9c", "f4b87a", "f0e08a", "9cd8a4", "8ac4e8", "b8a0e8"]
var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D
var beagyazva := false       # a házból nyílik (haz.gd)
var resz := 1
var _aura := 0.0
var _auracel := 0.0
var _ures := 0.0             # a színek kimennek a képből
var _fiu: Node2D
var _mese: MeseTapeta
var _tavol: Array[Sprite2D] = []
var _haver: Node2D
var _v_fiu := 0.0
var _motor: AudioStreamPlayer
var _fust: Array = []
var _fedo: ColorRect

func _ready() -> void:
	super._ready()
	for q in [["res://art/robogo/eg.png", -13], ["res://art/hazaut/domb.png", -12], ["res://art/hazaut/fak.png", -11]]:
		_tavol.append(hatter(load(q[0]), 1, q[1]))
	for k in 2:      # az út két fele
		var s := hatter(load("res://art/robogo/ut_%d.png" % k))
		s.position.x = k * s.texture.get_width()
	anyu = figura("anyu_nyar", 300, 196)
	anyu.z_index = -4
	var ke := hatter(load("res://art/robogo/kerites.png"), 1, -2)      # a ház kerítése: anyu mögötte jön
	ke.region_enabled = true
	ke.region_rect = Rect2(0, 0, 860, 270)
	Rajz.uj(self, -3, _kapu_rajz)
	Rajz.uj(self, -1, _nyom_rajz)
	_haver = _jarmu("haver_ul", 1)
	_haver.position = Vector2(-900, 214)
	_haver.z_index = -1
	_fiu = _jarmu("robogos_ul", 0)
	_fiu.position = Vector2(-60, UT)
	_fiu.z_index = 4
	Rajz.uj(self, 0, _aura_rajz)
	bluem = figura("bluem_napsz", KAPU, TALP)
	bluem.z_index = 1
	Rajz.uj(self, 2, _kutya_rajz)
	Rajz.uj(self, 3, _levelek)
	Rajz.uj(self, -4, _felirat)
	Rajz.uj(self, 0, _galambok)
	Rajz.uj(self, -5, _utca_rajz)
	Rajz.uj(self, 3, _godor_rajz)
	Rajz.uj(self, 5, _loccs_rajz)
	_mese = MeseTapeta.uj(self, -1)      # a második sétán, amikor a fiú közeledik: a képzelete fölszakítja az utcát
	_kutyahol = Node2D.new()
	add_child(_kutyahol)
	var ulo := Node2D.new()      # a mosógépen ülő helye
	ulo.position = Vector2(1453, 209)
	add_child(ulo)
	_mese.elottuk = [[bluem, Vector2(0, -34), 34.0], [_kutyahol, Vector2(0, -20), 36.0], [_fiu, Vector2(0, -28), 42.0], [ulo, Vector2(0, -32), 34.0]]
	Cselekves.allat(self, "mosogepes", 1453.0, 209.0, true, -1)      # a bolt előtt, a kirakott mosógépen szotyizik
	fenyforras([[Vector2(560, 110), 420.0, Color(1.0, 0.84, 0.6, 0.55)], [Vector2(1600, 110), 460.0, Color(1.0, 0.84, 0.6, 0.5)], [Vector2(2600, 120), 460.0, Color(1.0, 0.84, 0.6, 0.5)], [Vector2(3700, 120), 460.0, Color(1.0, 0.84, 0.6, 0.55)]])
	_feny_be().nap = Vector3(-0.42, 0.28, 0.0001)      # a lámpák itt nem vetnek árnyékot; a napét a napos.gd rajzolja
	_naparnyekok()
	legkor({"feny": Vector2(420, 120), "sugar": Vector2(520, 260), "sotet": 0.12, "por": 0.35}, VILAG)
	kamerat(1.0, 135.0, bluem, int(VILAG))
	_motor = Beall.hurok(self, "robogo")
	_motor.volume_db = -60.0
	Beall.hatterhang("tucsok", -27.0)
	var lap := CanvasLayer.new()
	lap.layer = 9
	add_child(lap)
	_fedo = ColorRect.new()
	_fedo.color = Color(0.03, 0.03, 0.05, 1.0 if beagyazva else 0.0)
	_fedo.size = Vector2(480, 270)
	_fedo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lap.add_child(_fedo)
	_fut()

# mindenkinek a saját körvonala fekszik el a talpa előtt, ugyanabból a napból, mint a házaké
var _kkocka := 8
func _naparnyekok() -> void:
	var fold := [load("res://art/robogo/ut_fold_0.png"), load("res://art/robogo/ut_fold_1.png")]
	Napos.uj(self, func(): return Napos.figurae(bluem), fold)
	Napos.uj(self, func(): return [ARGOSZ, Rect2(_kkocka * 52, 0, 52, 36), _kutyahol.position, -25.0, -1.0, _kbal], fold)
	for j in [_fiu, _haver]:
		Napos.uj(self, func():
			var g: Sprite2D = j.get_child(1)
			return [g.texture, g.region_rect, j.position, -31.0, -1.0, j.scale.x < 0.0] if j.visible else [], fold)
		Napos.uj(self, func():
			var s: Sprite2D = j.get_child(0)
			var w := s.texture.get_width() / 3.0
			var h := float(s.texture.get_height())
			return [s.texture, Rect2(s.frame * w, 0, w, h), j.position, -9.0 - w / 2.0, 36.0 - h / 2.0, j.scale.x < 0.0] if j.visible else [], fold)
	for c in bluem.get_children():
		if c is Arnyek:
			c.visible = false
	Rajz.uj(self, 0, func(r: Rajz):      # a talp alatt árnyékban is egy vékony sáv
		r.p(roundf(bluem.position.x) - 6, bluem.position.y, 12, 1, Color(0.12, 0.1, 0.18, 0.4))
		r.p(roundf(_kx) - 13, _kutyahol.position.y, 25, 1, Color(0.12, 0.1, 0.18, 0.4)))

func _jarmu(nev: String, k: int) -> Node2D:
	var n := Node2D.new()
	var s := Sprite2D.new()
	s.texture = load("res://art/haz/%s.png" % nev)
	s.hframes = 3
	s.position = Vector2(-9, -36)
	n.add_child(s)
	var g := Sprite2D.new()
	g.texture = load("res://art/robogo/robogo.png")
	g.region_enabled = true
	g.region_rect = Rect2(k * 62, 0, 62, 46)
	g.centered = false
	g.position = Vector2(-31, -45)
	n.add_child(g)
	n.set_meta("mag", 50)
	add_child(n)
	return n

func _sotetul(be: bool, _t := 0.6) -> void:
	await Beall.takar(_fedo, be)

# a kutya mindig egy lépéssel előbbre jár, a póráz a kezétől a nyakörvéig lóg
const ARGOSZ := preload("res://art/robogo/argosz.png")
var _kutyahol: Node2D
var _kx := 390.0
var _ky := 0.0
var _kv := 0.0
var _kbal := false
var _kall := 0.0
var _szimat := 0.0
var _szabad := []         # merre szalad, amíg nincs pórázon
var _balra := false       # merre sétálnak: attól, hogy Bluem hátranéz, a kutya nem vált oldalt
var _bx := -1.0
func _merre() -> void:
	var x := bluem.position.x
	if _bx < 0.0 or absf(x - _bx) > 60.0:
		_bx = x
	_bx = maxf(_bx, x) if not _balra else minf(_bx, x)      # a legmesszebb, ameddig arra jutottak
	if absf(x - _bx) > 12.0:
		_balra = not _balra
		_bx = x
func _kutya_rajz(r: Rajz) -> void:
	_merre()
	var fut := not _szabad.is_empty()
	var cel: float = _szabad[0] if fut else bluem.position.x + (-40.0 if _balra else 42.0)
	var regi := _kx
	_szimat = maxf(0.0, _szimat - r.dt)
	if absf(cel - _kx) > 5.0 and _szimat <= 0.0:
		_kv = move_toward(_kv, 185.0 if fut else clampf(absf(cel - _kx) * 5.0, 24.0, 260.0), r.dt * (320.0 if fut else 420.0))
		_kx = move_toward(_kx, cel, _kv * r.dt)
	else:
		_kv = 0.0
		if fut:
			_szabad.pop_front()
			_kv = 60.0
	_ky = move_toward(_ky, 7.0 if fut and _szabad.size() % 2 == 0 else 0.0, r.dt * 14.0)
	if absf(_kx - regi) > 0.05:
		_kbal = _kx < regi
		_kall = 0.0
	else:
		_kall += r.dt
	var k := 8 + int(r.t * 1.6) % 2
	if _szimat > 0.0:
		k = 10 + int(r.t * 5.0) % 2
	elif _kv > 0.0:
		k = 13 + int(_kx / 9.0) % 6 if _kv > 150.0 else int(_kx / 3.4) % 8
		if _kbal:
			k = 13 + 5 - (k - 13) if _kv > 150.0 else 7 - k
	elif _kall > 6.0:
		k = 12
	var y := bluem.position.y + 2.0 + _ky
	_kutyahol.position = Vector2(_kx, y)
	_kkocka = k
	r.draw_set_transform(Vector2(_kx, y), 0.0, Vector2(-1 if _kbal else 1, 1))
	r.draw_texture_rect_region(ARGOSZ, Rect2(-25, -35, 52, 36), Rect2(k * 52, 0, 52, 36))
	r.draw_set_transform(Vector2.ZERO)
	if fut or _elengedve:
		return
	var old := clampf((_kx - bluem.position.x) / 20.0, -1.0, 1.0)      # abban a kezében, amelyik a kutya felé esik; ha hátranéz, az a teste mellett lóg
	var kez := bluem.position + Vector2(roundf(old * (8.0 if (old < 0.0) == bluem.flip_h else 2.0)), -23)
	var nyak := Vector2(_kx + (-6 if _kbal else 6), y - (13 if k in [10, 11] else 19))
	var n := int(maxf(absf(kez.x - nyak.x), absf(kez.y - nyak.y)))
	for i in n:
		var u := float(i) / n
		var q := kez.lerp(nyak, u) + Vector2(0, sin(u * PI) * clampf(14.0 - absf(kez.x - nyak.x) * 0.25, 2.0, 11.0) * clampf(absf(kez.x - nyak.x) / 14.0, 0.0, 1.0))
		r.p(q.x, q.y, 1, 1, Color("6e2430"))

# A park füvén leveszi a pórázt: Argosz körbe-körbe rohan, aztán visszajön és leül mellé.
var _elengedve := false
func _elereszti() -> void:
	allj(bluem)
	bluem.play("nyul")
	await var_(0.5)
	Beall.hang("kattan", -20.0, 1.6)
	allj(bluem)
	_elengedve = true
	_szabad = [FU + 164.0, FU - 166.0, FU + 144.0, FU - 216.0, FU + 104.0, bluem.position.x + 30.0]
	Beall.hang("kutya_orul", -11.0)
	var t := 0.0
	while not _szabad.is_empty():
		t += get_process_delta_time()
		if t > 0.5:
			bluem.flip_h = _kx < bluem.position.x
		if t > 3.4:
			t = 0.6
			Beall.hang("kutya_orul", -14.0, 1.06)
		await get_tree().process_frame
	_kall = 7.0
	await var_(0.9)
	bluem.play("nyul")
	await var_(0.7)
	allj(bluem)
	_elengedve = false

func _szagol() -> void:
	allj(bluem)
	_szimat = 1.7
	await var_(1.7)

func _felirat(r: Rajz) -> void:
	var m := VIDEO.get_size() / Vector2(1, 3)      # bádogtest, világító lap, fényudvar; egyenletesen ég (tools/cegres.py)
	var p := Vector2(1379 + UTCA - roundf(m.x / 2), 133 - roundf(m.y / 2))
	for q in [[0, 1.0], [2, 0.55], [1, 0.95]]:
		r.draw_texture_rect_region(VIDEO, Rect2(p, m), Rect2(Vector2(0, m.y * q[0]), m), Color(1, 1, 1, q[1]))
	Iras.rajzol(r, "TELEFON", Vector2(1982 + UTCA - Iras.szeles("TELEFON") / 2, 139), Color("4a3420"))

# galambok a járdán; ha Argosz vagy a robogó odaér, fölrebbennek, és arrébb leszállnak
var _galamb := []
func _galambok(r: Rajz) -> void:
	if _galamb.is_empty():
		for i in 6:
			_galamb.append({"x": 1600.0 + UTCA + i * 17.0 + i % 2 * 6, "y": 205.0 + (i * 5) % 9, "h": 0.0, "u": -1.0, "x0": 0.0, "x1": 0.0, "bal": i % 2 == 0, "f": i * 0.7, "c": [Color("8c94a8"), Color("a4a8b4"), Color("747c94")][i % 3]})
	for q in _galamb:
		q.f += r.dt
		var tav: float = q.x - _kx
		if _haver.visible and _v_fiu > 0.0 and absf(q.x - _haver.position.x) < absf(tav):
			tav = q.x - _haver.position.x
		if q.u < 0.0 and absf(tav) < 40.0 and (_kv > 0.0 or _v_fiu > 0.0):
			q.u = 0.0
			q.x0 = q.x
			q.x1 = clampf(q.x + randf_range(130.0, 210.0) * (1.0 if tav > 0.0 else -1.0), 1280.0 + UTCA, 2330.0 + UTCA)
			if absf(q.x1 - q.x) < 60.0:
				q.x1 = q.x - signf(tav) * 170.0
			Beall.hang("nesz_papir", -24.0, randf_range(1.5, 1.9))
		var x := roundf(q.x)
		if q.u >= 0.0:
			q.u += r.dt / 1.9
			q.x = lerpf(q.x0, q.x1, smoothstep(0.0, 1.0, q.u))
			q.h = sin(minf(q.u, 1.0) * PI) * 78.0
			q.bal = q.x1 < q.x0
			if q.u >= 1.0:
				q.u = -1.0
				q.h = 0.0
		var y: float = roundf(q.y - q.h)
		var s := -1 if q.bal else 1
		var c: Color = q.c
		var elore := func(a: int, w: int) -> float: return x + a if s > 0 else x - a - w      # a: távolság a közepétől a haladás irányában
		if q.h > 1.0:
			var f := int(q.f * 14.0) % 3
			r.p(elore.call(-4, 8), y - 5, 8, 3, c)
			r.p(elore.call(4, 2), y - 6, 2, 2, c.darkened(0.2))
			r.p(elore.call(-6, 2), y - 5, 2, 2, Color("e4e4e4"))
			r.p(elore.call(-2, 4), y - 5 + [-4, 0, 3][f], 4, [4, 1, 3][f], c.lightened(0.18))
			continue
		r.p(x - 4, q.y, 8, 1, Color(0.2, 0.18, 0.26, 0.35))
		var csip := fmod(q.f, 2.6) < 1.0 and int(q.f * 5.0) % 2 == 0
		r.p(x - 1, y - 1, 1, 1, Color("c86458"))
		r.p(x + 1, y - 1, 1, 1, Color("c86458"))
		r.p(elore.call(-4, 7), y - 5, 7, 4, c)
		r.p(elore.call(-4, 5), y - 4, 5, 1, c.darkened(0.3))
		r.p(elore.call(-6, 2), y - 4, 2, 2, c.darkened(0.3))
		if csip:
			r.p(elore.call(3, 2), y - 3, 2, 2, Color("5a7470"))
			r.p(elore.call(4, 1), y - 1, 1, 1, Color("d8b490"))
		else:
			r.p(elore.call(2, 2), y - 7, 2, 3, Color("5a7470"))
			r.p(elore.call(2, 2), y - 8, 2, 2, c.darkened(0.15))
			r.p(elore.call(4, 1), y - 7, 1, 1, Color("d8b490"))

# a hosszú utca ablakai: megnyomva leengedik vagy fölhúzzák a redőnyt; a második sétán minden háznál megmozdul egy függöny, mielőtt odaér
const HAZAK := [1604.0, 1822.0, 2040.0]
var _redony := {}
func _ablakhely(i: int) -> Vector2:      # i: ház * 6 + emelet * 2 + oldal
	return Vector2(HAZAK[i / 6] + (12.0 if i % 2 == 0 else 124.0), 50.0 + (i % 6) / 2 * 42.0)

func _utca_rajz(r: Rajz) -> void:
	for i in _redony:
		var q: Dictionary = _redony[i]
		q.v = move_toward(q.v, q.cel, r.dt * 0.9)
		var p := _ablakhely(i)
		var m := int(q.v * 24.0)
		r.p(p.x, p.y, 40, 24, Color("3c4a5c"))
		r.p(p.x, p.y, 40, 9, Color("6c8898"))
		for a in [13, 27]:
			r.p(p.x + a, p.y, 1, 24, Color("dcd4c4"))
		for j in m:
			r.p(p.x, p.y + j, 40, 1, Color("d0c4b0") if j % 3 else Color("a4988a"))
	if resz == 2:
		for k in 3:
			var tav := absf(bluem.position.x - HAZAK[k] - 90.0)
			if tav < 150.0:
				var p := _ablakhely(k * 6 + [2, 3, 0][k])
				var rez := roundf(sin(r.t * 1.7 + k * 2.0) * 2.0)
				r.p(p.x + 15, p.y + 3, 6 + rez, 20, Color("d8d0c0"))
				r.p(p.x + 20 + rez, p.y + 3, 1, 20, Color("a89c90"))

func _ablakok() -> void:
	for k in 3:
		for o in 2:
			var i: int = k * 6 + [4, 0, 2][k] + o
			var p := _ablakhely(i)
			diszlet(p.x - 6.0, p.x + 46.0, func():
				if not _redony.has(i):
					_redony[i] = {"v": float(o) if o else 0.4, "cel": float(o)}
				_redony[i].cel = 0.0 if _redony[i].cel > 0.5 else 1.0
				Beall.hang("dobban", -26.0, 1.6), Rect2(p, Vector2(40, 24)))

func _kutyat() -> void:
	if not _hivta:
		_hivta = true
		mond(bluem, "rb_b1", {"auto": 0.9})
	Beall.hang("kutya_orul", -14.0)
	bluem.play("nyul")
	await var_(0.6)
	allj(bluem)

func _fut() -> void:
	diszlet(-100, VILAG + 100, _kutyat, Rect2())
	helyek[-1]["kutya"] = true
	_ablakok()
	await var_(0.4)
	if beagyazva:
		await _sotetul(false, 1.0)
	if resz == 1:
		await _elso()
	else:
		await _masodik()
	if beagyazva:
		await _sotetul(true, 1.0)
	vege.emit(true)

func _varj(kesz: Callable, legfoljebb: float) -> void:
	var t := 0.0
	while not kesz.call() and (t < legfoljebb or not Beall.magatol_be):      # csak az számít, ha áll: aki sétál, azt nem sürgetjük
		if jatekos and absf(_v) > 4.0:
			t = 0.0
		elif not _foglalt:
			t += get_process_delta_time()
		await get_tree().process_frame

func _dudal(db := -15.0, hang := 1.0) -> void:
	for i in 2:
		Beall.hang("robogo_duda", db, hang)
		await var_(0.34)

# Végigmegy az úton a haverjáig. A kátyú előtt mindig lelassít. mellett: Bluem mellett is lépésben megy, amíg odaszól.
var _szolt := true
var _hivta := false
func _jon() -> void:
	var dt := get_process_delta_time()
	_fiu.position.x = kamx() - 60.0
	_haver.position.x = _hx
	_v_fiu = 160.0
	while _fiu.position.x < _hx - 76.0:
		dt = get_process_delta_time()
		var x := _fiu.position.x
		var cel := clampf((_hx - 72.0 - x) * 1.1, 9.0, 160.0)
		if x > KATYU - 130.0 and x < KATYU + 34.0:
			cel = minf(cel, 40.0)
		if not _szolt and x > bluem.position.x - 95.0:
			cel = minf(cel, 30.0)
			if x > bluem.position.x - 46.0:
				_szolt = true
				allj(bluem)
				bluem.flip_h = _fiu.position.x < bluem.position.x
				mond(_fiu, "rb_f1", {"vele": _fiu, "auto": 1.2})
		_v_fiu = move_toward(_v_fiu, cel, dt * 95.0)
		_fiu.position.x += _v_fiu * dt
		await get_tree().process_frame
	_v_fiu = 0.0

func _elhuznak() -> void:      # vissza egyikük sem néz
	_v_fiu = 20.0
	var t := 0.0
	while t < 4.2:
		var dt := get_process_delta_time()
		t += dt
		_v_fiu = move_toward(_v_fiu, 130.0, dt * 60.0)
		_fiu.position.x += _v_fiu * dt
		if t > 0.5:
			_haver.position.x += minf(120.0, (t - 0.5) * 70.0) * dt
		await get_tree().process_frame
	_v_fiu = 0.0
	_fiu.visible = false
	_haver.visible = false

# --- az első séta: egyszer szól oda neki ---
func _elso() -> void:
	iranyit(bluem, 16, 1960, 52)
	for x in [372.0, 798.0, 1264.0, 1484.0, 1808.0, 2238.0, 2488.0, 1758.0 + UTCA]:      # kapuoszlop, a krumplisláda a bolt előtt, lámpaoszlopok
		rejtett(x - 24, x + 24, _szagol, Rect2(x - 8, 140, 18, 62), true)
	sugo("sug_seta")
	_hivta = true
	mond(bluem, "rb_b1", {"auto": 0.9})
	await _varj(func(): return bluem.position.x > 1560.0, 14.0)
	_xmax = bluem.position.x + 170.0
	_hx = bluem.position.x + 520.0
	_szolt = false
	await _jon()
	elenged()
	sugo("")
	allj(bluem)
	bluem.flip_h = false
	kovet = _fiu      # a kép velük marad: Bluem ezt nem hallja
	await var_(1.0)
	await mond(_haver, "rb_f2", {"auto": 0.9})
	await mond(_fiu, "rb_f3", {"vele": _fiu, "auto": 1.1})
	Beall.hang("suttog", -17.0, 1.35)
	await var_(0.7)
	await _elhuznak()
	kovet = bluem
	_auracel = 0.3
	await var_(0.8)
	helyek = helyek.filter(func(h): return h.has("rejtett") or h.has("kutya"))
	var kesz := {"b": false}      # innen a parkig szabad az út, a füvön leveheti a pórázt
	iranyit(bluem, 16, FU + 164.0, 52)
	sugo("sug_seta")
	targy(FU - 60, FU + 40, func():
		await _elereszti()
		kesz.b = true, Rect2(FU - 40, 150, 90, 58), Vector2(FU + 8, 144))
	helyek[-1].fo = true
	await _varj(func(): return kesz.b, 14.0)
	elenged()
	sugo("")
	await var_(0.8)
	bluem.flip_h = true
	await setal(bluem, bluem.position.x - 70.0, 40)
	await var_(0.3)

# --- a második séta: anyu óta mindenben jel van ---
func _masodik() -> void:
	_aura = 0.45
	_auracel = 0.6
	setal(anyu, 316, 24)
	iranyit(bluem, 16, 1750, 52)
	sugo("sug_seta")
	for q in [[700.0, Vector2(700, 230)], [1060.0, Vector2(1060, 240)]]:
		hely(q[0] - 15, q[0] + 15, _jelet, false, true, q[1])
		helyek[-1].fo = true
	await get_tree().create_timer(3.0, false).timeout
	_dudal(-31.0, 0.96)      # valahol messze: „majd dudálok”
	await _varj(func(): return bluem.position.x > 1530.0, 16.0)      # mindig a kátyúnál éri: különben nem lassítana mellette, és nem volna mit félreérteni
	_xmax = maxf(1660.0, bluem.position.x + 60.0)
	_hx = 1880.0 if bluem.position.x > 900.0 else bluem.position.x + 430.0
	await var_(0.8)
	_auracel = 1.0
	_dudal(-22.0)
	_mese.nyilj(Vector2(bluem.position.x - kamx(), 165))
	await var_(1.6)
	_jon()
	while _v_fiu > 0.0 and _fiu.position.x < bluem.position.x - 70.0:
		await get_tree().process_frame
	if jatekos and not _foglalt:
		allj(bluem)
	_foglalt = true
	bluem.flip_h = true
	while _v_fiu > 0.0 and _fiu.position.x < bluem.position.x + 4.0:
		await get_tree().process_frame
	bluem.flip_h = false      # utánafordul
	while _v_fiu > 0.0 and _fiu.position.x < bluem.position.x + 80.0:
		await get_tree().process_frame
	_mese.csukodj()      # elment mellette: mire távolodik, megint csak egy utca van, akármerre járt Bluem
	while _v_fiu > 0.0:
		await get_tree().process_frame
	kovet = _fiu
	await var_(0.6)
	await _dudal()
	await var_(0.4)
	await _dudal(-19.0, 0.86)      # a haver visszadudál
	await var_(0.5)
	_auracel = 0.0
	Beall.robogo = true
	var szo := Node2D.new()
	_szorny_ = szo
	add_child(szo)
	szo.set_meta("szorny", 0.0)
	szorny(szo)
	create_tween().tween_property(self, "_ures", 1.0, 3.0)
	create_tween().tween_method(func(v: float): szo.set_meta("szorny", v), 0.0, 1.0, 2.6)
	await _elhuznak()
	kovet = bluem
	_foglalt = false
	create_tween().tween_method(func(v: float): if not Beall.katyu: szo.set_meta("szorny", v), 1.0, 0.25, 5.0)
	helyek = helyek.filter(func(h): return h.has("rejtett"))
	var haza := {"b": false}
	rejtett(KATYU - 38, KATYU + 42, _katyunal, Rect2(KATYU - 30, 228, 62, 32), true)      # semmi nem jelzi: a kerék kétszer is itt zökkent (Virág, 2026-12-31: nehéz, de megtalálható)
	targy(KAPU - 24, KAPU + 24, func(): haza.b = true, Rect2(326, 156, 42, 44), Vector2(KAPU, 164))
	helyek[-1].fo = true
	await _varj(func(): return haza.b, 20.0)
	elenged()
	sugo("")
	await setal(bluem, KAPU - 28.0, 60)
	bluem.flip_h = true
	await mond(anyu, "rb_a7", {"auto": 1.1})
	if not await Nyel.fut(self, bluem, "rb_ny", 5.0, Vector2(bluem.position.x - kamx(), 146), 1):
		await var_(0.4)
		await mond(anyu, "rb_a8", {"auto": 1.5})
	await var_(1.0)

var _jelek := 0
var _rez := 0.0
var _szorny_: Node2D
func _jelet() -> void:
	bluem.play("nyul")
	_szimat = 1.6
	await var_(0.8)
	allj(bluem)
	_jelek += 1
	_auracel = minf(1.0, _auracel + 0.16)
	Beall.hang("csillam", -22.0)
	await var_(0.7)

func _katyunal() -> void:
	allj(bluem)
	_szimat = 2.0
	await var_(0.8)
	_kavics = 0.0      # belerúg egy kavicsot: ugyanaz a víz fröccsen, mint a kerék alól
	bluem.flip_h = bluem.position.x > KATYU
	Beall.hang("lepes", -18.0, 1.5)
	await get_tree().create_timer(0.5, false).timeout
	_kavics = -1.0
	_loccsan(0.8)
	Beall.katyu = true
	if _szorny_:      # itt mindenkinek lassítania kell: visszajön a színe az utcának
		create_tween().tween_property(self, "_ures", 0.0, 3.5)
		create_tween().tween_method(func(v: float): _szorny_.set_meta("szorny", v), float(_szorny_.get_meta("szorny")), 0.0, 2.0)
	await var_(1.4)

func kamx() -> float:
	return get_viewport().get_camera_2d().get_screen_center_position().x - 240.0

func _process(dt: float) -> void:
	super._process(dt)
	var kx := kamx() if get_viewport().get_camera_2d() else 0.0
	for i in _tavol.size():
		_tavol[i].position.x = kx * [1.0, 0.85, 0.6][i] - (60.0 + kx * 0.02 if i == 0 else 0.0)      # a 60 tartalék: gyors kameramozgásnál se fogyjon el az ég
	_aura = move_toward(_aura, _auracel, dt * (0.3 if _auracel > _aura else 0.16))
	if _fiu == null:
		return
	# a motor hangja a távolsággal és a sebességgel
	var tav := absf(_fiu.position.x - (kamx() + 240.0 if get_viewport().get_camera_2d() else 240.0))
	var szol := _fiu.visible and _fiu.position.x > -50.0 and _fiu.position.x < VILAG + 60.0
	_motor.volume_db = move_toward(_motor.volume_db, lerpf(-15.0, -40.0, clampf(tav / 520.0, 0.0, 1.0)) if szol else -60.0, dt * 60.0)
	_motor.pitch_scale = 0.6 + 0.55 * clampf(_v_fiu / 105.0, 0.0, 1.3)
	for n: Node2D in [_fiu, _haver]:
		var ment: float = n.position.x - n.get_meta("px", n.position.x)
		var v := absf(ment) / maxf(dt, 0.001)
		n.set_meta("px", n.position.x)
		var fazis: float = fposmod(n.get_meta("fazis", 0.0) + dt * (7.0 + minf(v, 160.0) * 0.05), 1.0)      # folyamatosan lép, sebességváltáskor sem ugrik
		n.set_meta("fazis", fazis)
		var rez := 1.0 if fazis < 0.5 and v < 60.0 else 0.0
		var zokken := 2.0 if ment > 0.0 and (absf(n.position.x + 19.0 - KATYU) < 9.0 or absf(n.position.x - 21.0 - KATYU) < 9.0) else 0.0      # előbb az első, aztán a hátsó kerék
		if zokken > 0.0 and n.get_child(1).position.y < -44.0:
			_loccsan(1.0)
		n.get_child(0).position.y = -36.0 + rez
		n.get_child(1).position.y = -45.0 + zokken
	_rez -= dt
	var rant: bool = _fiu.get_child(1).position.y > -44.0
	if szol and tav < 300.0 and _rez <= (0.1 if rant else 0.0):      # a robogó a talpában is érződik; a kátyún rándul egyet, minden alkalommal ugyanott
		_rez = 0.12
		Beall.rezeg(0.12 * (1.0 - tav / 300.0), 0.75 if rant else 0.0, 0.14)
	if szol and randf() < dt * 9.0:
		_fust.append({"p": _fiu.position + Vector2(-28, -6), "t": 0.0})
	modulate = Color.WHITE.lerp(Color(0.7, 0.74, 0.84), _ures * 0.75)

# A kátyúban víz áll: mindenki alól fölcsap, aki beleszalad. A mesetapéta fölött is látszik, mert ez tényleg ott van.
var _loccsok: Array = []
func _loccsan(ero: float) -> void:
	_loccsok.append({"t": 0.0, "e": ero, "m": randi() % 7})
	Beall.hang("csepp", -12.0, 0.7)
	Beall.hang("csepp", -15.0, 0.5)

func _godor_rajz(r: Rajz) -> void:      # a mesetapéta sem tudja betakarni: ugyanaz a kép, soronként kivágva az útból
	if not _mese.visible:
		return
	for i in 19:
		var w := roundf(25.0 * sqrt(1.0 - pow((i - 9.0) / 9.6, 2.0)))
		var h := Rect2(KATYU - w, 234 + i, w * 2.0, 1)
		r.draw_texture_rect_region(UT0, h, h)
const UT0 := preload("res://art/robogo/ut_0.png")
var _kavics := -1.0
func _loccs_rajz(r: Rajz) -> void:
	if _kavics >= 0.0:
		_kavics = minf(1.0, _kavics + r.dt / 0.5)
		var k := bluem.position.lerp(Vector2(KATYU, 245), _kavics) - Vector2(0, sin(_kavics * PI) * 16.0)
		r.p(roundf(k.x), roundf(k.y), 3, 2, Color("e8dcc8"))
		r.p(roundf(k.x), roundf(k.y) + 2, 3, 1, Color("8a7c74"))
	for q in _loccsok:
		q.t += r.dt
		var u: float = q.t / 0.75
		for i in 15:      # cseppek, ívben kétfelé
			var ir := -1.0 if i % 2 else 1.0
			var vx: float = ir * (14.0 + (i * 11 + q.m * 5) % 34)
			var vy: float = 76.0 + (i * 17 + q.m * 3) % 62
			var x: float = KATYU + ir * 9.0 + vx * q.t * q.e
			var y: float = 246.0 - vy * q.t * q.e + 130.0 * q.t * q.t
			if y < 247.0:
				r.p(roundf(x), roundf(y), 2, 4 if i % 2 else 3, Color("f4fcff") if i % 3 == 0 else Color("6cb4d8"))
		if u < 1.0:      # a tócsa gyűrűje, lapos, a gödrön belül marad
			var w := roundf(6.0 + 14.0 * u)
			var c := Color(0.86, 0.95, 0.98, 1.0 - u)
			r.p(KATYU - w * 0.6, 242 - roundf(u * 2.0), w * 1.2, 1, c)
			r.p(KATYU - w * 0.6, 245 + roundf(u * 2.0), w * 1.2, 1, c)
	_loccsok = _loccsok.filter(func(q): return q.t < 1.1)

func _kapu_rajz(r: Rajz) -> void:
	r.draw_texture(KAPUKEP, Vector2(326, 159))
const KAPUKEP := preload("res://art/robogo/kapu.png")

func _nyom_rajz(r: Rajz) -> void:
	if resz == 2:      # keréknyom, és egy letört indexbúra: bárkié lehet
		for i in 76:
			r.p(990 + i * 2, 251 - roundf(sin(i / 76.0 * PI) * 5.0), 2, 1, Color(0.24, 0.22, 0.28, 0.75 if i % 7 < 6 else 0.2))
		r.p(698, 229, 5, 3, Color("8a3a1c"))
		r.p(698, 229, 4, 2, Color("e08a2a"))
		r.p(699, 229, 1, 1, Color("fae0a4"))
	for f in _fust:
		f.t += r.dt
		f.p += Vector2(-9.0, -7.0) * r.dt
		var s := roundf(2.0 + f.t * 3.0)
		r.p(f.p.x - s / 2.0, f.p.y - s / 2.0, s, s, Color(0.78, 0.76, 0.8, 0.34 * (1.0 - f.t / 1.4)))
	_fust = _fust.filter(func(f): return f.t < 1.4)

# amíg azt hiszi, hogy figyelik: halk szivárvány körülötte (Virág, 2026-12-28)
func _aura_rajz(r: Rajz) -> void:
	if _aura <= 0.01:
		return
	var p := bluem.position + Vector2(0, -27)
	for i in SZIN.size():
		var c := Color(SZIN[(i + int(r.t * 0.9)) % SZIN.size()])
		var n := 6 - i
		c.a = 0.13 * _aura
		Ragyogas.fenyfolt(r, p + Vector2(sin(r.t * 0.8 + i) * 2.0, 0), 34 + n * 11, 58 + n * 9, c)
	Ragyogas.szirmok(r, p, Vector2(26, 34), int(9 * _aura), SZIN, 0.8 * _aura)

func _levelek(r: Rajz) -> void:
	for i in 7:      # pihe és egy-egy levél a fákról a patak mellett
		var u := fposmod(r.t * (0.05 + i * 0.006) + i * 0.37, 1.0)
		r.p([150, 96, 238, 1812 + UTCA, 1540, 30, 1884 + UTCA][i] - u * 70.0 + sin(r.t * 1.4 + i) * 8.0, [130, 96, 70, 80, 150, 140, 100][i] + u * 125.0, 2, 1, Color(["f0ead8", "dce4c0", "94ac5c"][i % 3], sin(minf(1.0, u * 1.1) * PI)))
	for i in 5:      # lepkék a parkban
		var p := Vector2(1960 + UTCA + i * 118 + sin(r.t * 0.5 + i * 2.0) * 34.0, 182 + sin(r.t * 1.3 + i) * 9.0).round()
		var f := int(r.t * 9.0 + i) % 2
		r.p(p.x - 1 - f, p.y, 1 + f, 2, [Color("f4ecd0"), Color("e8a040"), Color("9cc0e8")][i % 3])
		r.p(p.x + 1, p.y, 1 + f, 2, [Color("f4ecd0"), Color("e8a040"), Color("9cc0e8")][i % 3])
