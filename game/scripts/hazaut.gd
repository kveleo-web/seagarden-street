extends Jelenet
# Haza Ausztriából, 1988 (Virág, 2026-12-30: „mehet az autóút haza”). A FLIDA és a másnap reggeli ovi között: az út maga az átmenet, vágás nincs benne.
# A kocsi a kép közepén marad, a táj megy mögötte négy rétegben (tools/hazaut.py). A fenyvesből jegenye és akác lesz, a hegyek elmaradnak, közben besötétedik,
# a végén a családi ház utcája úszik be, és a kocsi megáll a kapu előtt. Balra apu rálép, jobbra lassít, Space: a rádió. Magától is hazaér.

const UT := 7000.0
const HA := 4400.0        # a határ
const VEG := 215.0        # itt áll meg: a kapu és a ház egyszerre a képen
const SEB := {"messze": 0.06, "domb": 0.15, "fak": 0.4, "kozel": 1.0}      # ugyanaz: tools/hazaut.py
const KOCSI := Vector2(150, 176)
const ALKONY := Color(0.94, 0.82, 0.86)
const EST := Color(0.36, 0.38, 0.6)
const FEK := 52.0
var u := UT
var _menet := 235.0
var _nap := 0.0           # 0 alkony, 1 este
var _lampa := 0.0
var _retegek := {}
var _ej: Sprite2D
var _kocsi: Sprite2D
var _kerek: AudioStreamPlayer
var _radio: Radio
var _ut := 0.0            # a kerekek
var _kigyult := 0.0       # otthon az ablakok
var _all := false
var _szembe: Array = []

func _ready() -> void:
	super._ready()
	_eg("eg_alkony", -30)
	_ej = _eg("eg_ej", -29)
	Rajz.uj(self, -28, _csillagok)
	for i in SEB.size():
		var nev: String = SEB.keys()[i]
		var n := Node2D.new()
		n.z_index = -22 + i * 2
		add_child(n)
		_retegek[nev] = n
		for k in (2 if nev == "kozel" else 1):
			var s := Sprite2D.new()
			s.texture = load("res://art/hazaut/%s.png" % (nev + "_%d" % k if nev == "kozel" else nev))
			s.centered = false
			s.position.x = k * 3740
			n.add_child(s)
	Rajz.uj(_retegek.domb, 1, _domb_fenyek)
	Rajz.uj(_retegek.fak, 1, _fak_fenyek)
	var to := Sprite2D.new()
	to.texture = load("res://art/hazaut/torony.png")
	to.centered = false
	to.position = Vector2(TORONY - 90.0, -60.0)
	to.z_index = -1      # a mező és a fák mögött
	_retegek.fak.add_child(to)
	Rajz.uj(_retegek.kozel, 1, _kozel_fenyek)
	Rajz.uj(self, -9, _madarak)
	Rajz.uj(self, -6, _arny)
	_kocsi = Sprite2D.new()
	_kocsi.texture = load("res://art/auto/franchia.png")
	_kocsi.centered = false
	_kocsi.flip_h = true
	_kocsi.position = KOCSI
	_kocsi.z_index = -5
	add_child(_kocsi)
	Rajz.uj(self, -4, _kocsi_rajz)
	Rajz.uj(self, 2, _szembejovok)
	_radio = Radio.new()
	_radio.hol = Vector2(240, 30)
	_radio.z_index = 6
	add_child(_radio)
	_radio.adok = [1]
	_radio.szoljon(1)
	Beall.hatterhang("motor", -17.0)
	_moraj = Beall.hurok(self, "morajlas")
	_moraj.volume_db = -60.0
	_kerek = Beall.hurok(self, "kerek")
	_kerek.volume_db = -22.0
	bemenet = Callable()
	_fut()

# A határ után bejön a hazai adó: bemondja magát, és jön a dal (Virág, 2026-12-30). Ha Bluem kikapcsolta a rádiót, csend marad; ha visszakapcsolja, már ez szól.
var _hazai := false
func _hazai_ado() -> void:
	_radio.adok = [0]
	if _radio.be:
		_radio.szoljon(0, 1.1)
		await var_(3.3)
	_radio.adok = [5]
	if _radio.be:
		_radio.szoljon(5)

func _eg(nev: String, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://art/hazaut/%s.png" % nev)
	s.centered = false
	s.z_index = z
	add_child(s)
	return s

func _fut() -> void:
	sugo("sug_hazaut")
	while u > VEG:
		await get_tree().process_frame
	sugo("")
	_all = true
	Beall.hatterhang("", 0.0)
	_kerek.stop()
	Beall.hang("kattan", -16.0, 0.7)      # a motor áll, a rádió még megy: apu hallgatja végig
	create_tween().tween_property(self, "_lampa", 0.0, 0.12)
	Beall.hatterhang("tucsok", -26.0)
	await var_(0.8)
	await _kiszall()
	create_tween().tween_property(self, "_lep", 1.0, 3.2).from(0.0)
	for k in 2:      # bent sorra villanyt gyújtanak
		_kigyult = k + 2.0
		Beall.hang("kattan", -26.0, 1.2)
		await var_(0.8)
	await var_(1.3)
	vege.emit(true)

# A túloldalon szállnak ki, a kocsi mögött állnak föl, és a kapun át mennek be; a kerítés mögött már csak felül látszanak.
func _kiszall() -> void:
	var k := Sprite2D.new()
	k.texture = load("res://art/robogo/kerites.png")
	k.centered = false
	k.position.x = -VEG
	k.z_index = -13
	k.modulate = EST
	add_child(k)
	_nyilik = true
	Rajz.uj(k, 1, func(r: Rajz): r.draw_texture_rect_region(KAPU, Rect2(326, 159, 42.0 - 30.0 * _kapu, 40), Rect2(0, 0, 42, 40)))
	_kocsi.texture = load("res://art/hazaut/kocsi_ures.png")
	Beall.hang("dobban", -15.0, 1.25)
	for q in [["papa_nyar", 262.0, 0.0], ["nagyi_nyar", 246.0, 0.5], ["anyu", 236.0, 1.1], ["bluem", 250.0, 1.2], ["apu_dzseki", 196.0, 1.7]]:
		_bemegy(q[0], q[1], q[2])
	while _bent < 5:
		await get_tree().process_frame

const KAPU := preload("res://art/robogo/kapu.png")
var _kapu := 0.0
var _nyilik := false
var _lep := -1.0          # valaki fölfelé tart a lépcsőházban
var _bent := 0
func _bemegy(nev: String, x: float, mikor: float) -> void:
	var f := figura(nev, x, 236.0)
	f.modulate = EST.lightened(0.08)
	f.z_index = -11
	f.set_meta("hang", -30.0)
	await create_tween().tween_property(f, "position:y", 212.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).finished
	await var_(mikor)
	if nev == "apu_dzseki":
		if _radio.be:
			_radio.ki()
		Beall.hang("dobban", -15.0, 1.2)
	await setal(f, 347.0 - VEG, 40.0)
	if _kapu == 0.0:
		_kapu = 0.01
		Beall.hang("var_kapu", -24.0, 1.4)
		create_tween().tween_property(self, "_kapu", 1.0, 0.4)
	await create_tween().tween_property(f, "position:y", 196.0, 0.3).finished
	f.z_index = -15
	await setal(f, 386.0 - VEG, 42.0)
	if _kigyult < 1.0:
		_kigyult = 1.0
		Beall.hang("kattan", -26.0, 1.2)
	await create_tween().tween_property(f, "modulate:a", 0.0, 0.18).finished
	_bent += 1
	if _bent == 5:
		create_tween().tween_property(self, "_kapu", 0.0, 0.4)

func _unhandled_input(e: InputEvent) -> void:
	if not _all and not e.is_echo() and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		get_viewport().set_input_as_handled()
		_radio.kapcsol()

func _process(dt: float) -> void:
	super._process(dt)
	var cel := 235.0 - 95.0 * Input.get_axis("balra", "jobbra")
	if absf(u - (HA - 160.0)) < 420.0:
		cel = minf(cel, 150.0)      # a határon mindenki lassít
	_menet = move_toward(_menet, cel, dt * 90.0)
	_menet = minf(_menet, sqrt(2.0 * FEK * maxf(u - VEG, 0.0)) + 3.0)
	if u > VEG:
		u = maxf(VEG, u - _menet * dt)
		_ut += _menet * dt
	else:
		_menet = 0.0
	_nap = smoothstep(5300.0, 700.0, u)
	if _lampa == 0.0 and _nap > 0.16 and not _all:
		_lampa = 0.01
		Beall.hang("kattan", -20.0, 1.0)
		create_tween().tween_property(self, "_lampa", 1.0, 0.25)
	_ej.modulate.a = _nap
	for nev in SEB:
		var n: Node2D = _retegek[nev]
		n.position.x = -u * SEB[nev]
		var c := ALKONY.lerp(EST, _nap)
		if nev == "messze":      # a távol az ég színébe olvad
			c = Color(0.8, 0.68, 0.82).lerp(Color(0.33, 0.37, 0.6), _nap)
		n.modulate = c
	_kocsi.modulate = ALKONY.lerp(EST.lightened(0.12), _nap)
	for ci in _ej.get_parent().get_children():
		if ci is Sprite2D and ci.z_index < -28:      # csak az ég
			ci.position.x = -20.0 - u * 0.012
			ci.position.y = -_fel - 2.0      # kis ráhagyás, hogy fölül ne maradjon rés
	if not _hazai and u < HA - 380.0 and (not _radio.be or _radio._t > 13.6 or u < 3000.0):      # a párnát még megvárja
		_hazai = true
		_hazai_ado()
	var kozel := _torony_kozel()
	_radio.zavar = kozel
	_fel = 32.0 * smoothstep(0.0, 1.0, kozel)      # a kép fölnéz a toronyra, aztán vissza; az ég a helyén marad
	position.y = _fel
	_radio.position.y = -_fel
	_moraj.volume_db = lerpf(-60.0, -15.0, sqrt(kozel))
	var h := _menet / 235.0
	_kerek.volume_db = lerpf(-46.0, -18.0, clampf(h, 0.0, 1.0))
	_kerek.pitch_scale = 0.75 + 0.3 * clampf(h, 0.0, 1.5)
	# szembejövők: háromszor, a túloldali sávban
	if _szembe.size() < 3 and u < [5700.0, 3300.0, 1900.0][_szembe.size()]:
		_szembe.append({"x": -190.0, "n": _szembe.size()})
	for q in _szembe:
		if q.x < 700.0:
			q.x += (_menet + 230.0) * dt

# a réteg színe ráülne a lámpafényre: itt kiosztjuk, hogy a fény világos maradjon
func _vil(c: Color, nev: String, a := 1.0) -> Color:
	var m: Color = _retegek[nev].modulate
	return Color(c.r / m.r, c.g / m.g, c.b / m.b, c.a * a)

func _csillagok(r: Rajz) -> void:
	var a := clampf((_nap - 0.6) * 2.5, 0.0, 1.0)
	if a <= 0.0:
		return
	for i in 26:
		r.p((i * 137 + 31) % 480, (i * 53 + 11) % 104, 1, 1, Color(0.86, 0.88, 1.0, a * (0.35 + 0.3 * absf(sin(r.t * 0.7 + i * 1.9)))))

# a falu ablakai és egy vonat, ami egy darabig velünk tart
func _domb_fenyek(r: Rajz) -> void:
	var a := clampf(_nap * 3.0 - 0.4, 0.0, 1.0)
	if a <= 0.0:
		return
	var i := 0
	for q in [[40, 15], [62, 12], [84, 18], [112, 13], [236, 14], [256, 17], [590, 13], [610, 17], [634, 12]]:
		i += 1
		if a * 9.0 > float((i * 5) % 9):
			r.p(q[0] + int(q[1] * 0.55), 165, 2, 2, _vil(Color("f6cc7c"), "domb"))
	var x := 100.0 + u * SEB.domb + (u - 2700.0) * 0.13
	for k in 4:
		var x0 := roundf(x + k * 31)
		r.p(x0, 174, 30, 6, Color("4a4a58"))
		r.p(x0, 174, 30, 1, Color("6c6c7c"))
		for j in 6:
			r.p(x0 + 3 + j * 4, 176, 3, 2, _vil(Color("f6cc7c"), "domb", a))

const TANYA := [2480, 3010]
const TORONY := 760.0      # a víztorony közepe a „fak” rétegen (tools/hazaut.py: WT)
var _moraj: AudioStreamPlayer
var _fel := 0.0
func _torony_kozel() -> float:      # 0..1, ahogy elmennek mellette
	return smoothstep(330.0, 60.0, absf(TORONY - u * SEB.fak - 230.0))

func _fak_fenyek(r: Rajz) -> void:
	var e := pow(maxf(0.0, sin(r.t * 1.5)), 2.0) * smoothstep(0.1, 0.5, _nap)      # lassú piros lámpa az árbocon
	if e > 0.02:
		r.p(TORONY - 1, -57, 3, 3, _vil(Color("ff4a3c").lerp(Color("5a2830"), 1.0 - e), "fak"))
		Ragyogas.fenyfolt(r, Vector2(TORONY, -54), 110, 100, Color(1.0, 0.2, 0.16, 0.42 * e))
	for x in TANYA:
		for q in [[42, 130], [70, 156]]:
			r.p(x + q[0], q[1], 12, 11, _vil(Color("e8a850"), "fak"))
			r.p(x + q[0], q[1], 12, 4, _vil(Color("f6cc7c"), "fak"))
			r.p(x + q[0] + 5, q[1], 1, 11, Color("5a4030"))
			Ragyogas.fenyfolt(r, Vector2(x + q[0] + 6, q[1] + 6), 30, 24, Color(1.0, 0.72, 0.4, 0.22))

func _kozel_fenyek(r: Rajz) -> void:
	if u > 5400.0:
		Iras.rajzol(r, "FLIDA", Vector2(6180 - Iras.szeles("FLIDA", 2) / 2, 122), Color("f8e0ea"), 2)
	elif u > 4600.0:
		Iras.rajzol(r, "GRENZE", Vector2(5248 - Iras.szeles("GRENZE", 2) / 2, 123), Color("f0ece0"), 2)
	if absf(u - HA + 340.0) < 700.0:      # a határ tetője alatt és a fülkében ég a villany
		var x := HA - 340.0
		for k in [40, 118, 196]:
			r.p(x + k, 98, 32, 2, _vil(Color("eef4ff"), "kozel"))
			Ragyogas.fenyfolt(r, Vector2(x + k + 16, 104), 90, 40, Color(0.8, 0.9, 1.0, 0.16 + 0.2 * _nap))
		r.p(x + 114, 144, 40, 30, _vil(Color("e8b060"), "kozel"))
		r.p(x + 114, 144, 40, 9, _vil(Color("f6d08c"), "kozel"))
		r.p(x + 133, 144, 2, 30, Color("8c94a4"))
		var o := Color("3a3040")      # az őr szemből, a kivilágított ablakban
		r.p(x + 119, 160, 12, 14, o)
		r.p(x + 121, 158, 8, 2, o)
		r.p(x + 122, 150, 6, 8, o)
		r.p(x + 121, 148, 8, 3, o)
		Ragyogas.fenyfolt(r, Vector2(x + 134, 160), 90, 50, Color(1.0, 0.76, 0.45, 0.24))
	if _kigyult >= 1.0:
		var m := func(c: Color) -> Color: return _vil(c, "kozel")
		HazFeny.lampa(r, m)
		HazFeny.lepcso(r, m, _lep if _lep < 1.0 else -1.0)
		for i in int(_kigyult) - 1:
			var q: Array = [HazFeny.LENT, HazFeny.FENT][i]
			HazFeny.ablak(r, q, m)
			Ragyogas.fenyfolt(r, Vector2(q[0] + q[2] / 2, q[1] + 20), 70, 46, Color(1.0, 0.75, 0.42, 0.34))
	if u < 700.0 and not _nyilik:
		r.draw_texture(KAPU, Vector2(326, 159))

func _madarak(r: Rajz) -> void:      # varjak húznak haza
	var x := 520.0 - (UT - u) * 0.17
	if x < -80.0:
		return
	for i in 9:
		var p := Vector2(x + absf(i - 3) * 11.0 + i % 2 * 3, 44.0 + (i - 3) * 5.0 + sin(r.t * 1.1 + i) * 2.0).round()
		var f := int(r.t * 5.0 + i * 0.7) % 3
		r.p(p.x, p.y, 2, 1, Color("1e1c30"))
		r.p(p.x - 2, p.y - [1, 0, -1][f], 2, 1, Color("1e1c30"))
		r.p(p.x + 2, p.y - [1, 0, -1][f], 2, 1, Color("1e1c30"))

func _arny(r: Rajz) -> void:
	r.p(KOCSI.x + 8, 233, 144, 6, Color(0.1, 0.09, 0.18, 0.42))
	r.p(KOCSI.x + 20, 239, 120, 2, Color(0.1, 0.09, 0.18, 0.3))
	if _lampa > 0.0:      # a lámpa fénye elöl az úton, hátul a piros
		var e := _lampa * (0.3 + 0.7 * _nap)
		Ragyogas.fenyfolt(r, Vector2(70, 231), 240, 26, Color(1.0, 0.92, 0.7, 0.5 * e))
		Ragyogas.fenyfolt(r, Vector2(104, 228), 120, 16, Color(1.0, 0.94, 0.76, 0.5 * e))

func _kereke(r: Rajz, k: Vector2, m: Color) -> void:
	Kocka.kor(r, k, 5.0, Color("787a96") * m)
	Kocka.kor(r, k, 2.4, Color("23263a") * m)
	for i in 4:
		var p := (k + Vector2.from_angle(-_ut / 10.5 + i * TAU / 4.0) * 4.0 - Vector2(0.5, 0.5)).round()
		r.p(p.x, p.y, 1, 1, Color("23263a") * m)

func _kocsi_rajz(r: Rajz) -> void:
	for x in [40.0, 130.0]:
		_kereke(r, KOCSI + Vector2(x, 50), _kocsi.modulate)
	if _lampa > 0.0:
		r.p(KOCSI.x + 7, KOCSI.y + 31, 5, 5, Color(1.0, 0.97, 0.84, _lampa))
		Ragyogas.fenyfolt(r, KOCSI + Vector2(6, 33), 46, 34, Color(1.0, 0.92, 0.66, 0.5 * _lampa))
		var fek := 1.0 if u < 620.0 else 0.45
		r.p(KOCSI.x + 152, KOCSI.y + 30, 4, 6, Color(1.0, 0.24, 0.2, _lampa * fek))
		Ragyogas.fenyfolt(r, KOCSI + Vector2(155, 33), 40, 34, Color(1.0, 0.2, 0.2, 0.5 * _lampa * fek))

const AUTO := preload("res://art/hazaut/szembe.png")
func _szembejovok(r: Rajz) -> void:      # csomag nélküli kocsik, jobbra mennek
	for q in _szembe:
		if q.x > 660.0:
			continue
		var p := Vector2(q.x, 200)
		var m := ALKONY.lerp(EST, _nap)
		r.p(p.x + 8, p.y + 57, 144, 6, Color(0.1, 0.09, 0.18, 0.42))
		r.draw_texture_rect_region(AUTO, Rect2(p + Vector2(0, 6), Vector2(160, 58)), Rect2(0, q.n * 64 + 6, 160, 58), m)
		var e := 0.4 + 0.6 * _nap
		r.p(p.x + 148, p.y + 31, 5, 5, Color("fff6d6"))
		Ragyogas.fenyfolt(r, p + Vector2(154, 33), 60, 40, Color(1.0, 0.92, 0.66, 0.6 * e))
		Ragyogas.fenyfolt(r, p + Vector2(236, 56), 170, 22, Color(1.0, 0.92, 0.7, 0.45 * e))
		Ragyogas.fenyfolt(r, p + Vector2(4, 33), 34, 30, Color(1.0, 0.2, 0.2, 0.4 * e))
