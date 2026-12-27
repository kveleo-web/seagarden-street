class_name Homokvar
extends Node2D
# A halasbódé után: apu elment, a két lapát ott maradt. Bluem egyedül próbál várat építeni (Virág, 2026-12-25:
# „kellene valami, amiből kijön, hogy egyedül mennyire nem vagyok talpraesett”).
# A homok tényleg homok: oszlopokból áll, és ami meredek, leomlik. Szárazon rögtön; vizesen egy kicsit megáll, aztán az is.
# Nem lehet jól csinálni, és ezt semmi nem mondja ki.

signal vege
const FOLD := 226.0
const BAL := 128
const SZEL := 210
const HELY := [Vector2(168, 214), Vector2(96, 132), Vector2(398, 150), Vector2(424, 106)]
const TER := [Rect2(130, 170, 190, 100), Rect2(56, 100, 74, 110), Rect2(326, 112, 154, 158), Rect2(366, 92, 114, 34)]

var jel: Jelenet
var _hatter: Texture2D = load("res://art/intermezzo/homokvar.png")
var _targyak: Texture2D = load("res://art/intermezzo/homok_targyak.png")
var _a := 0.0
var _t := 0.0
var _este := 0.0
var _hol := 0
var _valaszt := false
var _tele := 0                 # hány lapátnyi homok van a vödörben (0–2)
var _vizes := false
var _viz := 0.0                # víz a vödörben
var _vodor := Vector2(60, 118)
var _fejjel := false
var _kez := Vector2(420, 300)
var _marok := false            # homok a lapáton
var _nagy := Vector2(338, 132)
var _nagy_dol := 0.0
var _tornyok := 0
var _tett := 0
var _hivta := 0
var _h := PackedFloat32Array()
var _arny := PackedFloat32Array()    # a torony oldalának árnyéka, amíg áll
var _nedves := PackedFloat32Array()
var _all := 0.0                # még ennyi ideig áll a torony
var _omlik := 9999.0           # eddig ért el az omlás a kezdőponttól
var _omlas_x := 0.0
var _szemek: Array = []

static func nyit(j: Jelenet) -> void:
	var h := Homokvar.new()
	h.jel = j
	j.ui.add_child(h)
	await h.vege
	var tw := h.create_tween()
	tw.tween_property(h, "_a", 0.0, 0.9)
	await tw.finished
	h.queue_free()

const ALKAR := Vector2(220, 196)

func _ready() -> void:
	z_index = -1
	_h.resize(SZEL)
	_arny.resize(SZEL)
	_nedves.resize(SZEL)
	for i in SZEL:
		_h[i] = 3.0 + 4.0 * exp(-pow((i - 100) / 46.0, 2.0)) + sin(i * 0.31) * 0.8
	create_tween().tween_property(self, "_a", 1.0, 0.7)
	await jel.var_(1.0)
	_jatek()

func _jatek() -> void:
	while _tornyok < 3 and _tett < 11:
		jel.sugo("sug_homok" if _tett < 3 else "")
		_valaszt = true
		var i: int = await _valasztott
		jel.sugo("")
		_tett += 1
		create_tween().tween_property(self, "_este", minf(1.0, _tett / 9.0), 1.5)
		match i:
			0: await _lapatol()
			1: await _vodorrel()
			2: await _apue()
			3: await _anyu()
		if _tornyok > 0 and _hivta > 0:
			await _teso()
	await _teso()
	await jel.var_(1.2)
	await jel.mond(null, "i_h3", {"hol": Vector2(400, 88), "auto": 2.2})
	# leteszi a lapátot a kupac mellé
	_marok = false
	await _kezhez(Vector2(180, 118), 1.0)
	Beall.hang("lepes", -8.0, 0.6)
	await jel.var_(0.3)
	_letette = true
	create_tween().tween_property(self, "_este", 1.35, 2.4)
	await jel.var_(2.6)
	vege.emit()

var _letette := false
signal _valasztott(i)
func _unhandled_input(e: InputEvent) -> void:
	if not _valaszt:
		return
	if e is InputEventMouse:
		var r := -1
		for i in [3, 1, 2, 0]:
			if TER[i].has_point(e.position):
				r = i
				break
		if r < 0:
			return
		_hol = r
		if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			return
	elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		var sor := [1, 0, 2, 3]
		_hol = sor[posmod(sor.find(_hol) + (-1 if e.is_action_pressed("balra") else 1), 4)]
		return
	elif not e.is_action_pressed("ok"):
		return
	_valaszt = false
	get_viewport().set_input_as_handled()
	_valasztott.emit(_hol)

func _mozdit(mit: String, hova: Vector2, t: float) -> void:
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, mit, hova, t)
	await tw.finished

# a lapát hegye megy a megadott pontra (a rajzon a hegy a (8, 40) pontban van)
func _kezhez(p: Vector2, t: float) -> void:
	await _mozdit("_kez", p - Vector2(8, 40), t)

func _magas(x: float) -> float:
	return _h[clampi(int(x) - BAL, 0, SZEL - 1)]

func _lapatol() -> void:
	if _tele >= 2:      # a teli vödörről lepereg
		await _kezhez(Vector2(200, FOLD - 6), 0.6)
		_marok = true
		await _kezhez(Vector2(104, 112), 0.7)
		_marok = false
		_szor(Vector2(100, 122), 26, 16.0)
		await _mozdit("_kez", Vector2(420, 300), 0.6)
		return
	await _kezhez(Vector2(196 + _tele * 26, FOLD - 4), 0.6)
	Beall.hang("as", -8.0, randf_range(0.94, 1.06))
	for i in SZEL:
		_h[i] = maxf(1.0, _h[i] - 5.0 * exp(-pow((i + BAL - 196 - _tele * 26) / 12.0, 2.0)))
	_marok = true
	await _kezhez(Vector2(100, 108), 0.8)
	_marok = false
	_szor(Vector2(98, 116), 16, 7.0)
	Beall.hang("eso", -14.0, 1.4)
	_tele += 1
	_vizes = _vizes or _viz > 0.0
	_viz = 0.0
	await _mozdit("_kez", Vector2(420, 300), 0.5)

func _vodorrel() -> void:
	if _tele == 0:      # üresen: vízért megy; mire visszaér, a fele kilöttyen
		await _mozdit("_vodor", Vector2(150, 34), 1.1)
		Beall.hang("csepp", -2.0, 0.8)
		await jel.var_(0.4)
		_viz = 1.0
		var tw := create_tween()
		tw.tween_property(self, "_vodor", Vector2(60, 118), 1.6).set_trans(Tween.TRANS_SINE)
		for i in 5:
			await jel.var_(0.28)
			Beall.hang("csepp", -12.0, 1.4 + i * 0.1)
			_viz -= 0.13
			_szor(_vodor + Vector2(35, 26), 7, 12.0, true)
		await tw.finished
		return
	var cx: float = 224.0 + [0.0, -26.0, 22.0][_tornyok % 3]
	await _mozdit("_vodor", Vector2(cx - 35, 96), 0.7)
	_fejjel = true
	Beall.hang("vodor", -6.0)
	await _mozdit("_vodor", Vector2(cx - 35, FOLD - minf(_magas(cx), 16.0) - 82), 0.25)
	await jel.var_(0.5)
	# a torony: alul szélesebb, mert a vödör fejjel lefelé van
	var m := 58.0 if _tele >= 2 else 32.0
	var alap := minf(_magas(cx), 16.0)
	for i in SZEL:
		var d := absf(i + BAL - cx)
		if d < 27.0:
			_h[i] = alap + (m + (6.0 if m > 40.0 and posmod(int(i + BAL - cx) + 20, 12) < 7 else 0.0) if d < 20.0 else m * (27.0 - d) / 7.0)
			_arny[i] = 1.0
			_nedves[i] = 1.0 if _vizes else 0.0
	_all = 2.6 if _vizes and _tele >= 2 else 0.7
	_omlik = 0.0
	_omlas_x = cx + (24.0 if _tornyok % 2 == 0 else -24.0)
	_tele = 0
	_vizes = false
	await _mozdit("_vodor", Vector2(cx - 35, 40), 0.7)
	_fejjel = false
	create_tween().tween_property(self, "_vodor", Vector2(60, 118), 0.8).set_trans(Tween.TRANS_SINE)
	while _all > 0.0:
		await get_tree().process_frame
	Beall.hang("omlik", -7.0)
	await jel.var_(2.1)
	_tornyok += 1

# apu lapátja nehéz: megemeli, megbillen, és rázuhan arra, ami már megvan
func _apue() -> void:
	var haza := _nagy
	await _mozdit("_nagy", haza + Vector2(-20, -34), 0.9)
	for i in 3:
		await _mozdit("_nagy", haza + Vector2(-20 + [5, -6, 3][i], -34 + [2, 3, 7][i]), 0.22)
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(self, "_nagy", Vector2(214, 128), 0.38)
	await tw.finished
	Beall.hang("lepes", 0.0, 0.35)
	Beall.hang("omlik", -8.0, 1.25)
	for i in range(80, 150):
		_h[i] = minf(_h[i], 5.0 + sin(i * 0.5))
		_arny[i] = 0.0
	_szor(Vector2(232, FOLD - 8), 40, 34.0)
	await jel.var_(1.0)
	await _mozdit("_nagy", haza, 1.3)

# Virág, 2026-12-25: ezt papa és nagyi mondja a hátuk mögül, az asztaltól. Bluem sosem akart testvért, anyu sem akart neki;
# egyikük sem felel rá, Bluem csak igazít egyet a homokon.
var _mondta := false
func _teso() -> void:
	if _mondta:
		return
	_mondta = true
	await jel.var_(0.7)
	await jel.mond(null, "i_h4", {"hol": Vector2(452, 262), "auto": 1.6})
	await jel.mond(null, "i_h5", {"hol": Vector2(300, 262), "auto": 1.6})
	await _kezhez(Vector2(218, FOLD - 10), 0.8)
	_szor(Vector2(222, FOLD - 6), 12, 9.0)
	Beall.hang("eso", -14.0, 1.6)
	await jel.var_(0.5)
	await _mozdit("_kez", Vector2(420, 300), 0.7)

func _anyu() -> void:
	_hivta += 1
	await jel.mond(null, "i_h1" if _hivta == 1 else "i_h1b", {"hol": Vector2(236, 238), "auto": 0.9})
	if _hivta == 1:
		await jel.var_(0.5)
		await jel.mond(null, "i_h2", {"hol": Vector2(412, 88), "auto": 1.1})
	else:
		await jel.var_(2.2)      # nem jön válasz

func _szor(p: Vector2, db: int, szel: float, viz := false) -> void:
	for i in db:
		_szemek.append({"p": p + Vector2(randf_range(-szel, szel), randf_range(-3, 3)), "v": Vector2(randf_range(-22, 22), randf_range(-34, 6)), "c": Color("94d2c8") if viz else [Color("ecdeb8"), Color("d8c596"), Color("b8a172")].pick_random()})

func _process(dt: float) -> void:
	_t += dt
	dt = minf(dt, 0.05)
	if _all > 0.0:
		_all -= dt
	elif _omlik < 400.0:
		_omlik += dt * 34.0
		if randf() < dt * 30.0 and _omlik < 60.0:
			_szor(Vector2(_omlas_x + (-_omlik if _omlas_x > 224.0 else _omlik) * 0.6, FOLD - 30), 2, 4.0)
	# a meredek oldal lepereg; csak ott, ameddig az omlás már elért
	for kor in 7:
		for i in range(1, SZEL):
			if _all > 0.0 or absf(i + BAL - _omlas_x) > _omlik:
				continue
			var d := _h[i] - _h[i - 1]
			var eng := 1.1 if _nedves[i] > 0.5 else 0.26 + 0.34 * fposmod(sin(floorf(i / 5.0) * 12.9) * 43.7, 1.0)      # rögösen, nem egyenes lejtőn áll meg
			if absf(d) > eng:
				var q := (absf(d) - eng) * 0.24 * signf(d)
				_h[i] -= q
				_h[i - 1] += q
	for i in SZEL:
		if _all <= 0.0 and absf(i + BAL - _omlas_x) < _omlik:
			_arny[i] = maxf(0.0, _arny[i] - dt * 1.3)
			_nedves[i] = maxf(0.0, _nedves[i] - dt * 0.35)
	for s in _szemek:
		s.v.y += 190.0 * dt
		s.p += s.v * dt
	_szemek = _szemek.filter(func(s): return s.p.y < FOLD + 4.0 or s.v.y < 0.0)
	modulate = Color(1, 1, 1, _a) * Color(1, 1, 1).lerp(Color(0.62, 0.46, 0.62), minf(_este, 1.4))
	modulate.a = _a
	queue_redraw()

func _kep(p: Vector2, r: Rect2) -> void:
	draw_texture_rect_region(_targyak, Rect2(p.round(), r.size), r)

func _homok() -> void:
	# árnyék: jobbra, felénk
	for i in SZEL:
		var m := _h[i] - 6.0
		if m > 3.0:
			draw_rect(Rect2(BAL + i + roundf(m * 0.55), FOLD - 1, 1, 2.0 + m * 0.12), Color("9c8962"))
	for i in SZEL:
		var x := BAL + i
		var m := roundf(_h[i]) - 6.0
		if m < 1.0:
			continue
		var bal := (_h[maxi(i - 4, 0)] + _h[maxi(i - 7, 0)]) * 0.5
		var jobb := (_h[mini(i + 4, SZEL - 1)] + _h[mini(i + 7, SZEL - 1)]) * 0.5
		var lejt := (jobb - bal) + sin(i * 0.7) * 1.2 + sin(i * 0.23) * 1.6      # bal felől süt a nap
		var also := FOLD + roundf(3.0 * sin(PI * i / SZEL)) + (1.0 if i % 7 < 3 else 0.0)
		var f := Color("ecdeb8") if lejt > 2.2 else Color("d8c596") if lejt > -2.2 else Color("b8a172")
		var s := Color("d8c596") if lejt > 2.2 else Color("b8a172") if lejt > -2.2 else Color("9c8962")
		if _arny[i] > 0.05:      # a torony sima fala: három függőleges sáv
			var e := (x - (_omlas_x - (24.0 if _omlas_x > 224.0 else -24.0))) / 27.0
			f = Color("ecdeb8") if e < -0.4 else Color("d8c596") if e < 0.35 else Color("b8a172")
			s = f
		if _nedves[i] > 0.0:
			f = f.lerp(Color("86775a"), 0.6 * _nedves[i])
			s = s.lerp(Color("6e6450"), 0.6 * _nedves[i])
		# felül világosabb, lefelé rücskös határral sötétebb
		var hatar := roundf(m * (0.45 + 0.16 * sin(x * 0.19) + 0.09 * sin(x * 0.53)))
		draw_rect(Rect2(x, also - m, 1, m), s)
		draw_rect(Rect2(x, also - m, 1, hatar), f)
		draw_rect(Rect2(x, also - m, 1, 1), f.lightened(0.3))
		if (i * 37) % 11 == 0 and m > 8.0:
			draw_rect(Rect2(x, also - m + 3 + (i * 13) % int(m - 5.0), 2, 1), Color("fffbe6"))
		elif (i * 29) % 13 == 0 and m > 8.0:
			draw_rect(Rect2(x, also - m + 3 + (i * 17) % int(m - 5.0), 2, 1), Color("86775a"))

# Katica: az ásó nyelén mászik. Ha Bluem az ásóhoz nyúl, felrebben; a kész toronyra átül, amíg az áll.
var _katica := Vector2(-10, 60)
var _kat_u := 0.0
func _katica_rajz() -> void:
	var dt := minf(get_process_delta_time(), 0.05)
	_kat_u += dt
	var otthon: bool = _nagy.distance_to(Vector2(338, 132)) < 2.0
	var cel := _nagy + Vector2(66, 69).lerp(Vector2(98, 33), 0.5 + 0.5 * sin(_kat_u * 0.22))
	if _all > 0.6:
		cel = Vector2(_omlas_x + (24.0 if _omlas_x < 224.0 else -24.0), FOLD - _magas(_omlas_x + (24.0 if _omlas_x < 224.0 else -24.0)) + 4.0)
	elif not otthon:
		cel = Vector2(330.0 + sin(_kat_u * 1.3) * 40.0, 60.0 + cos(_kat_u * 1.9) * 14.0)
	if _letette:
		cel = Vector2(500, 20)
	var szall := _katica.distance_to(cel) > 2.0
	_katica = _katica.move_toward(cel, dt * (90.0 if szall else 12.0))
	var p := (_katica + (Vector2(sin(_kat_u * 9.0) * 2.0, cos(_kat_u * 7.0) * 2.0) if szall else Vector2.ZERO)).round()
	if szall:
		var f := 1.0 if int(_kat_u * 24.0) % 2 else 0.0
		draw_rect(Rect2(p.x - 2, p.y - 1 - f, 2, 1), Color("fffbe6"))
		draw_rect(Rect2(p.x + 3, p.y - 1 - f, 2, 1), Color("fffbe6"))
	draw_rect(Rect2(p.x, p.y, 3, 2), Color("e0303c"))
	draw_rect(Rect2(p.x + 1, p.y - 1, 2, 1), Color("ff6a62"))
	draw_rect(Rect2(p.x + (3 if cos(_kat_u * 0.22) > 0.0 else -1), p.y, 1, 2), Color("1d1520"))
	draw_rect(Rect2(p.x + 1, p.y, 1, 1), Color("1d1520"))

func _draw() -> void:
	draw_texture(_hatter, Vector2.ZERO)
	# a víz csillog
	for i in 26:
		var y := 42.0 + (i * 17) % 38
		if fposmod(_t * 0.5 + i * 0.37, 1.0) < 0.4:
			draw_rect(Rect2(roundf(150.0 + sin(i * 9.1) * (14.0 + (y - 40.0) * 0.7)), y, 2 + (i * 5) % 6, 1), Color("fffbe6"))
	for q in 7:      # a tárgyak árnyéka jobbra, felénk esik
		draw_rect(Rect2(_vodor.x + 24 + q * 3, 199 + q, 44 - q * 2, 1), Color(0.36, 0.26, 0.24, 0.4 if _vodor.y > 100.0 else 0.0))
	_homok()
	var r := Rect2(70 if _tele >= 2 else 0, 0, 70, 90)
	if _fejjel:
		r = Rect2(0, 32, 70, 58)
		draw_texture_rect_region(_targyak, Rect2(_vodor.round() + Vector2(0, 24), Vector2(70, -58)), r)
	else:
		var billeg := Vector2(0, sin(_t * 9.0) * 1.5) if _viz > 0.0 and _vodor.y < 116.0 else Vector2.ZERO
		_kep(_vodor + billeg, r)
		if _tele == 1:
			for y in 7:
				var w := 21.0 - absf(y - 3) * 4.0
				draw_rect(Rect2(_vodor.x + 35 - w, _vodor.y + 21 + y, w * 2, 1), Color("b8a172") if y > 3 else Color("d8c596"))
		elif _viz > 0.0:
			for y in 6:
				var w := (24.0 - absf(y - 2) * 5.0) * _viz
				draw_rect(Rect2(_vodor.x + 35 - w, _vodor.y + billeg.y + 22 + y, w * 2, 1), Color("4aa4aa") if y else Color("94d2c8"))
	_kep(_nagy, Rect2(270, 0, 130, 130))
	_katica_rajz()
	for s in _szemek:
		draw_rect(Rect2((s.p as Vector2).round(), Vector2(2 if int(s.p.x) % 3 == 0 else 1, 1)), s.c)
	if _letette:      # a kis lapát ott marad a kupac mellett, a kéz nincs
		_kep(Vector2(166, 108), Rect2(0, 92, 124, 37))
	elif _kez.y < 270.0:
		_kep(_kez, Rect2(140, 0, 130, 130))
		# az alkar folytatása a kép alja felé: ugyanaz a három sáv (árnyék, bőr, fény), ahogy a rajzon véget ér
		for sav in [[90, 97, "e8b896"], [97, 111, "daa07c"], [111, 118, "c08666"]]:
			var a: Vector2 = _kez + Vector2(130, sav[0])
			var b: Vector2 = _kez + Vector2(130, sav[1])
			draw_colored_polygon(PackedVector2Array([a, a + ALKAR, b + ALKAR, b]), Color(sav[2]))
		if _marok:
			for y in 9:
				var w := 14.0 - absf(y - 6) * 2.0
				draw_rect(Rect2((_kez + Vector2(20 - w * 0.7, 26 + y)).round(), Vector2(roundf(w * 1.6), 1)), Color("ecdeb8") if y < 3 else Color("d8c596"))
	if _valaszt:
		for i in 4:
			Jelzo.pont(self, HELY[i], i == _hol, _a, _t)
