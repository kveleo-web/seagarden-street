class_name AutosJatek
extends Node2D
# KUMOROM GT: Terrence saját autós játéka a laptopján, félkészen (Virág, 2026-12-30). Nincs cél, pont és vége: út van, rádió van, egy traktor van.
# Ahol még nem rajzolta meg a világot, ott rács és üres doboz áll; az út azon is átmegy, és visszaér az elejére.
# Az egész egy 384x200-as nézetben készül egész képpontokra, így a közeledő tárgyak is egy rácson maradnak.

const W := 384
const H := 200
const LAT := 84              # a látóhatár sora
const HOSSZ := 2700.0
const URES := 1960.0         # innen nincs kész
const FELUT := 225.0
const LAP := {"jegenye": Rect2(0, 0, 40, 128), "akac": Rect2(40, 0, 96, 104), "traktor": Rect2(352, 0, 72, 72), "panel": Rect2(0, 128, 96, 112),
	"kocka": Rect2(96, 128, 64, 64), "megallo": Rect2(160, 128, 96, 112), "karo": Rect2(256, 128, 10, 34)}
const TABLA := [[260.0, "Szottyok 8"], [760.0, "Dömpös 21"], [1240.0, "Patyvamos 34"], [1720.0, "Libibest 12"], [2420.0, "Libibest 12"]]
var kep: Texture2D = load("res://art/lakas/autos.png")
var eg: Texture2D = load("res://art/lakas/autos_eg.png")
var cim: Texture2D = load("res://art/lakas/autos_cim.png")
var _nez: SubViewport
var _v: Node2D
var _s := 40.0
var _x := 0.42               # -1 és 1 között az út
var _korm := 0.0
var _seb := 0.0
var _irany := 0.0            # merre fordult eddig az út
var _trak := 330.0
var _targyak: Array = []
var _katyuk: Array = []
var _dob := 0.0
var _t := 0.0
var _kezben := 99.0          # mióta nem kormányoz senki; addig a kocsi magától megy
var _eger := NAN
var _szam := 0
var _zene: Array = []
var _motor: AudioStreamPlayer
var _kavics := 0.0
var _be := 0.0
var _zar := false
signal kesz
static var most: AutosJatek
# A rácsos részen egyetlen lámpa ég, és alatta egyetlen alak áll, készen megrajzolva: Bluem. Fölveszi, és onnantól ketten ülnek a kocsiban;
# Bluem átteszi az adót, Libibest pedig végre fogyni kezd. Szöveg és magyarázat nincs róla (Claude meglepetése, 2026-12-30).
const NALA := 2612.0
const ALLJ := NALA - 27.0
static var ketten := false
var _alak: SpriteFrames = load("res://art/fejezet1/bluem_felnott.tres")
var _fel := 0                # 0: még messze, 1: áll és megvárja, 2: továbbmentek
var _ft := 0.0
var _lib := 12

static func fut(j: Jelenet, szam := 0) -> int:
	var n := AutosJatek.new()
	n._szam = szam
	n.z_index = 18
	most = n
	j.ui.add_child(n)
	j.bemenet = n._bem
	j.sugo("sug_autos")
	await n.kesz
	j.bemenet = Callable()
	j.sugo("")
	most = null
	var k := n._szam
	n.queue_free()
	return k

func _ready() -> void:
	_nez = SubViewport.new()
	_nez.size = Vector2i(W, H)
	_nez.disable_3d = true
	_nez.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_nez.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_nez)
	_v = Node2D.new()
	_nez.add_child(_v)
	_v.draw.connect(_vilag)
	var g := RandomNumberGenerator.new()
	g.seed = 34
	var z := 30.0
	while z < URES - 30.0:      # a fák csoportosan állnak, köztük üres mező
		var o := -1.0 if g.randf() < 0.5 else 1.0
		for i in g.randi_range(1, 4):
			_targyak.append([z + i * g.randf_range(11.0, 19.0), o * g.randf_range(1.5, 2.6), "jegenye" if g.randf() < 0.5 else "akac", 0.0])
		if g.randf() < 0.3:
			_targyak.append([z + 20.0, -o * g.randf_range(2.6, 3.6), "panel", 0.0])
		z += g.randf_range(38.0, 90.0)
	z = 20.0
	while z < URES:
		_targyak.append([z, 1.16, "karo", 0.0])
		_targyak.append([z, -1.16, "karo", 0.0])
		z += 60.0
	_targyak.append([980.0, 1.75, "megallo", 0.0])
	_targyak.append([1500.0, -1.9, "akac", 74.0])      # ez valamiért a levegőben maradt
	for q in [[1330.0, -1.8], [1660.0, 1.7], [1800.0, -1.6], [1900.0, 1.9], [1925.0, -2.3]]:
		_targyak.append([q[0], q[1], "kocka", 0.0])
	z = URES + 40.0
	while z < HOSSZ:
		_targyak.append([z, (-1.0 if g.randf() < 0.5 else 1.0) * g.randf_range(1.5, 3.0), "drot", 0.0])
		z += g.randf_range(28.0, 70.0)
	for q in TABLA:
		_targyak.append([q[0], 1.62, "tabla", 0.0, q[1]])
	for q in [[190.0, 0.4], [540.0, -0.35], [690.0, 0.5], [1120.0, 0.35], [1410.0, -0.5], [1590.0, 0.4]]:
		_katyuk.append(q)
	for n in ["lakas_triphop", "lakas_progmetal"]:
		_zene.append(Beall.zene(self, n, -60.0, true))
	_motor = Beall.hurok(self, "autos_motor")
	_seb = 40.0
	if ketten:
		_fel = 2
		_lib = 11

const BESZALL := 2.6
func _bem(e: InputEvent) -> void:
	if _zar or _be < 0.7:
		return
	if e.is_action_pressed("vissza") or e.is_action_pressed("megse"):
		_zarul()
	elif e.is_action_pressed("ok") or e.is_action_pressed("fel") or e.is_action_pressed("le"):
		_szam = 1 - _szam      # a másik adó
		Beall.hang("kattan", -14.0, 1.5)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and not Rect2(40, 8, 400, 226).has_point(e.position):
			_zarul()
		elif e.pressed and Rect2(376, 22, 54, 20).has_point(e.position):
			_szam = 1 - _szam
			Beall.hang("kattan", -14.0, 1.5)
		else:
			_eger = clampf((e.position.x - 240.0) / 110.0, -1.0, 1.0) if e.pressed else NAN
	elif e is InputEventMouseMotion and not is_nan(_eger):
		_eger = clampf((e.position.x - 240.0) / 110.0, -1.0, 1.0)

func _zarul() -> void:
	_zar = true
	for z in _zene:
		z.create_tween().tween_property(z, "volume_db", -60.0, 0.5)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_callback(kesz.emit)

func _iv(z: float) -> float:
	return sin(z * TAU * 3.0 / HOSSZ) * 0.7 + sin(z * TAU * 8.0 / HOSSZ + 1.0) * 0.5 if z < URES else sin(z * TAU * 3.0 / HOSSZ) * 0.35

func _process(dt: float) -> void:
	_t += dt
	_be = move_toward(_be, 1.0, dt * 2.5)
	var k := Input.get_axis("balra", "jobbra")
	if not is_nan(_eger):
		k = _eger
		Beall.tetlen = 0.0
	if absf(k) > 0.1:
		_kezben = 0.0
		Beall.tetlen = 0.0
	else:
		_kezben += dt
	var trd := fposmod(_trak - _s, HOSSZ)
	if _kezben > 3.0:      # a kocsi a sávjában marad, és kikerüli a traktort
		k = clampf(((-0.42 if trd < 95.0 or trd > HOSSZ - 20.0 else 0.42) - _x) * 3.0, -0.7, 0.7)
	_korm = lerpf(_korm, k, 1.0 - exp(-dt * 7.0))
	var iv := _iv(_s)
	var cel := [58.0, 86.0][_szam] as float
	if absf(_x) > 1.0:
		cel *= 0.45
	if trd < 34.0 and trd > 12.0 and absf(_x - 0.45) < 0.5:      # a traktor mögött marad, amíg ki nem kerüli
		cel = 20.0
		_seb = minf(_seb, 34.0)
	_seb = move_toward(_seb, cel, dt * (26.0 if cel > _seb else 70.0))
	if _fel == 0 and _s > ALLJ - 90.0 and _s < ALLJ + 1.0:      # lassít, és megáll mellette
		_korm = lerpf(_korm, clampf((0.5 - _x) * 3.0, -0.8, 0.8), 1.0 - exp(-dt * 9.0))
		_seb = minf(_seb, sqrt(maxf(0.0, ALLJ - _s) * 110.0) + 1.5)
		if _s > ALLJ - 0.4:
			_fel = 1
	if _fel == 1:
		_seb = 0.0
		_korm = 0.0
		var ftk := _ft
		_ft += dt
		if ftk < BESZALL and _ft >= BESZALL:
			Beall.hang("dobban", -10.0, 1.35)
		if _ft > BESZALL + 0.9:
			_fel = 2
			_lib = 11
			ketten = true
	elif _fel == 2 and _ft > 0.0:
		var ftk := _ft
		_ft += dt
		if ftk < BESZALL + 3.6 and _ft >= BESZALL + 3.6:      # átteszi az adót
			_szam = 1 - _szam
			Beall.hang("kattan", -14.0, 1.5)
	_x = clampf(_x + (_korm * 1.5 - iv * 0.32) * dt * _seb / 58.0 + (iv * 0.32 * dt * _seb / 58.0 if _kezben > 3.0 else 0.0), -1.7, 1.7)
	var elozo := _s
	_s = fposmod(_s + _seb * dt, HOSSZ)
	_irany += iv * _seb * dt
	_trak = fposmod(_trak + 20.0 * dt, HOSSZ)
	_dob = maxf(0.0, _dob - dt * 3.0)
	if ketten:
		for q in TABLA:
			if q[1] == "Libibest 12" and elozo + 16.0 <= q[0] and _s + 16.0 > q[0] and _s > elozo:
				_lib = maxi(1, _lib - 1)
	for q in _katyuk:
		if elozo + 26.0 <= q[0] and _s + 26.0 > q[0] and absf(_x - q[1]) < 0.26 and _s > elozo:
			_dob = 1.0
			Beall.hang("dobban", -8.0, 0.8)
	_kavics -= dt * _seb
	if absf(_x) > 1.0 and _kavics < 0.0:
		_kavics = 7.0
		Beall.rezeg(0.05, 0.22, 0.09)      # lement az aszfaltról
		Beall.hang("lepes", -18.0, randf_range(0.5, 0.8))
	for i in 2:
		_zene[i].volume_db = move_toward(_zene[i].volume_db, (-7.0 if i == _szam else -60.0) if not _zar else -60.0, dt * (60.0 if i == _szam else 45.0))
	_motor.pitch_scale = 0.55 + _seb / 110.0
	_motor.volume_db = -24.0 if not _zar else -60.0
	if Beall.tetlen > (40.0 if _fel == 2 and _ft == 0.0 else 75.0) and not _zar:
		_zarul()
	_v.queue_redraw()
	queue_redraw()

func _p(dz: float) -> float:
	return 20.0 / maxf(dz, 0.1)

func _kozep(dz: float, p: float) -> float:
	return W / 2.0 + _iv(_s + 60.0) * dz * dz * 0.0011 / (1.0 + dz * 0.0045) - _x * 0.72 * FELUT * p

func _r(x: float, y: float, w: float, h: float, c: Color) -> void:
	_v.draw_rect(Rect2(roundf(x), roundf(y), roundf(w), h), c)

func _vilag() -> void:
	# ég és a víztorony, ami sosem jön közelebb
	var ex := int(fposmod(_irany * 0.35, 512.0))
	_v.draw_texture(eg, Vector2(-ex, LAT - 95))
	_v.draw_texture(eg, Vector2(512 - ex, LAT - 95))
	var tx := fposmod(250.0 - _irany * 0.35, 512.0) - 60.0
	_v.draw_texture_rect_region(kep, Rect2(roundf(tx), LAT - 48, 28, 49), Rect2(272, 130, 28, 49))
	for i in 64:      # távoli fasor
		var fx := fposmod(i * 8.0 - _irany * 0.45, 512.0) - 20.0
		var m := 3.0 + float((i * 37) % 7) * 0.8 + (4.0 if (i * 13) % 9 == 0 else 0.0)
		_r(fx, LAT - m, 9, m + 1, Color("3a3056"))
	for y in range(LAT, H):
		var p := (y - LAT + 0.6) / float(H - LAT)
		var dz := _p(p)
		var v := fposmod(_s + dz, HOSSZ)
		var sav := int(v / 9.0) % 2 == 0
		var f := FELUT * p
		var kx := _kozep(dz, p)
		var tav := clampf((dz - 120.0) / 500.0, 0.0, 1.0)
		if v > URES:      # idáig jutott
			_r(0, y, W, 1, Color("15132a"))
			var elo := fposmod(_s + _p((y - LAT + 1.6) / float(H - LAT)), HOSSZ)
			if int(v / 24.0) != int(elo / 24.0):
				_r(0, y, W, 1, Color("4a4a86"))
			else:
				for i in range(-9, 10):
					if absi(i) > 1:
						_r(kx + i * f * 0.8, y, 1, 1, Color("3c3c72"))
			_r(kx - f, y, 2 if p > 0.3 else 1, 1, Color("7a84d0"))
			_r(kx + f, y, 2 if p > 0.3 else 1, 1, Color("7a84d0"))
			continue
		_r(0, y, W, 1, (Color("3b3a4c") if sav else Color("363548")).lerp(Color("54405e"), tav))
		_r(kx - f * 1.12, y, f * 2.24, 1, Color("6a5a5e").lerp(Color("6a4a64"), tav))
		_r(kx - f, y, f * 2.0, 1, (Color("4a4860") if sav else Color("474459")).lerp(Color("5c4666"), tav))
		var vv := maxf(1.0, f * 0.028)
		_r(kx - f * 0.94, y, vv, 1, Color("b8aeb0"))
		_r(kx + f * 0.94 - vv, y, vv, 1, Color("b8aeb0"))
		if int(v / 7.0) % 3 == 0:
			_r(kx - vv / 2.0, y, vv, 1, Color("d8ccc0"))
		for q in _katyuk:
			var d := absf(v - q[0]) / 3.2
			if d < 1.0:
				var kw := f * 0.17 * sqrt(1.0 - d * d)
				_r(kx + q[1] * f - kw, y, kw * 2.0, 1, Color("26243a") if v < q[0] + 1.6 else Color("5e5a72"))
	# tárgyak hátulról előre
	var sor: Array = []
	for q in _targyak:
		var dz := fposmod(q[0] - _s, HOSSZ)
		if dz > 15.0 and dz < 640.0:
			sor.append([dz, q])
	var td := fposmod(_trak - _s, HOSSZ)
	if td > 15.0 and td < 640.0:
		sor.append([td, [_trak, 0.45, "traktor", 0.0]])
	var nd := fposmod(NALA - _s, HOSSZ)
	if nd > 15.0 and nd < 640.0:
		sor.append([nd + 0.5, [NALA, 1.36, "lampa", 0.0]])
		if _fel < 2 and _ft < BESZALL:
			sor.append([nd, [NALA, 1.17, "alak", 0.0]])
	sor.sort_custom(func(a, b): return a[0] > b[0])
	var kocsi := false
	for q in sor:
		if not kocsi and q[0] < 25.0:
			kocsi = true
			_kocsi()
		_targy(q[0], q[1])
	if not kocsi:
		_kocsi()
	if _t < 4.2:      # a cím, amíg el nem indul
		var a := 1.0 if _t < 3.6 else 0.0
		if a > 0.0:
			_v.draw_texture(cim, Vector2(67, 14))
	# melyik adó szól
	_r(334, 6, 44, 13, Color(0.07, 0.06, 0.13, 0.8))
	Iras.rajzol(_v, ["88.1", "99.4"][_szam], Vector2(339, 9), Color("ffc46a"))
	for i in 3:
		var m := roundf(1.0 + absf(sin(_t * (5.0 + i * 1.7) + i)) * 5.0)
		_r(366 + i * 3, 15 - m, 2, m, Color("ffc46a"))

func _targy(dz: float, q: Array) -> void:
	var p := _p(dz)
	var x: float = _kozep(dz, p) + q[1] * FELUT * p
	var y := LAT + p * (H - LAT)
	var m := p * 1.5
	var tav := Color.WHITE.lerp(Color(0.86, 0.62, 0.78), clampf((dz - 80.0) / 400.0, 0.0, 1.0))
	match q[2]:
		"tabla":      # nyíl alakú útjelző
			var fel: String = q[4] if not q[4].begins_with("Lib") else "Libibest %d" % _lib
			var sz := Iras.szeles(fel)
			var w: float = (sz + 16) * m * 1.25
			var h: float = 20.0 * m * 1.25
			var y0: float = y - 68.0 * m
			_r(x - w * 0.3, y0 + h, maxf(1.0, 3 * m), y - y0 - h, Color("5c607c"))
			_r(x + w * 0.25, y0 + h, maxf(1.0, 3 * m), y - y0 - h, Color("5c607c"))
			for i in int(maxf(2.0, h)):
				var u := absf(i / maxf(1.0, h - 1.0) * 2.0 - 1.0)
				_r(x - w / 2.0, y0 + i, w + (1.0 - u) * h * 0.5, 1, Color("2f6a5c") if u < 0.86 else Color("e8e2d4"))
			if p > 0.06:
				var k := m * 1.25
				_v.draw_set_transform(Vector2(roundf(x - w / 2.0 + 7 * k), roundf(y0 + 5.5 * k)), 0.0, Vector2(k, k))
				Iras.rajzol(_v, fel, Vector2.ZERO, Color("f4efe2"))
				_v.draw_set_transform(Vector2.ZERO)
		"lampa":      # az egyetlen lámpa, ami már ég
			for i in 3:
				var fw := (92.0 - i * 26.0) * m
				var fh := maxf(1.0, roundf((13.0 - i * 4.0) * m))
				for j in int(fh):
					var u := (j + 0.5) / fh * 2.0 - 1.0
					var hw := fw * sqrt(1.0 - u * u)
					_r(x - 20 * m - hw, y - fh / 2.0 + j, hw * 2.0, 1, Color(0.95, 0.62, 0.36, 0.17))
			_r(x, y - 92 * m, maxf(1.0, 3 * m), 92 * m, Color("8a6a6e"))
			_r(x - 16 * m, y - 94 * m, 19 * m, maxf(1.0, 3 * m), Color("8a6a6e"))
			_r(x - 19 * m, y - 92 * m, 13 * m, maxf(1.0, roundf(4 * m)), Color("ffe2a0"))
		"alak":
			var kk := m if m < 0.86 else 1.0
			var moz := "idle"
			var kocka := int(_t * 1.6) % 2
			if _fel == 0 and dz < 170.0 and dz > 40.0:      # int
				moz = "nyul"
				kocka = [6, 7, 8, 7][int(_t * 5.0) % 4]
			elif _ft > 0.5:
				moz = "walk"
				kocka = int(_ft * 9.0)
				x -= (_ft - 0.5) * 34.0
			var tx := _alak.get_frame_texture(moz, kocka % _alak.get_frame_count(moz))
			_v.draw_texture_rect(tx, Rect2(roundf(x - 32 * kk), roundf(y - 61 * kk), -roundf(64 * kk), roundf(64 * kk)), false, Color(1.0, 0.93, 0.86) if dz < 200.0 else tav)
		"drot":      # ide még kerül valami
			var w := roundf(46.0 * m)
			var h := roundf(70.0 * m)
			var c := Color("6a72c0") if dz < 300.0 else Color("4a4a86")
			for r in [Rect2(x - w / 2.0, y - h, w, 1), Rect2(x - w / 2.0, y - 1, w, 1), Rect2(x - w / 2.0, y - h, 1, h), Rect2(x + w / 2.0, y - h, 1, h)]:
				_r(r.position.x, r.position.y, r.size.x, roundf(r.size.y), c)
			for i in int(minf(w, h)):
				_r(x - w / 2.0 + i * w / minf(w, h), y - h + i * h / minf(w, h), 1, 1, c)
		_:
			var r: Rect2 = LAP[q[2]]
			var n := (r.size * m).round()
			if n.x < 1.0 or n.y < 1.0:
				return
			_v.draw_texture_rect_region(kep, Rect2(Vector2(roundf(x - n.x / 2.0), roundf(y - n.y - q[3] * m)), n), r, tav if q[2] != "kocka" else Color.WHITE)
			if q[2] == "traktor" and fposmod(_t, 0.9) < 0.45:
				_r(x - 3 * m, y - n.y + 4 * m, maxf(1.0, 6 * m), roundf(maxf(1.0, 6 * m)), Color("ffb03c"))

func _kocsi() -> void:
	var p := 0.8
	var x := W / 2.0 + _x * 0.28 * FELUT * p
	var y := LAT + p * (H - LAT) + 4.0
	var ug := roundf(absf(sin(_dob * PI)) * 5.0) + (1.0 if int(_t * _seb * 0.16) % 3 == 0 else 0.0) + (roundf(absf(sin(_t * 31.0)) * 2.0) if absf(_x) > 1.0 else 0.0)
	_r(x - 30, y - 3, 60, 4, Color(0.05, 0.04, 0.1, 0.5))
	var k := 1 + (1 if _korm > 0.3 else -1 if _korm < -0.3 else 0)
	_v.draw_texture_rect_region(kep, Rect2(roundf(x) - 36, roundf(y) - 47 - ug, 72, 48), Rect2(136 + k * 72, 0, 72, 48))
	var fx := roundf(x) - 36 + (k - 1) * 2
	var fy := roundf(y) - 47 - ug
	for q in [[27.0, Color("3a2a2c"), Color("5a4038")]] + ([[39.0, Color("a83a24"), Color("d4603a")]] if ketten or _ft >= BESZALL else []):      # ahogy hátulról látszanak: raszta és vörös haj
		_r(fx + q[0], fy + 10, 6, 9, q[1])
		_r(fx + q[0] + 1, fy + 9, 4, 1, q[1])
		_r(fx + q[0] + 1, fy + 11, 1, 6, q[2])
		_r(fx + q[0] + 4, fy + 13, 1, 5, q[2])

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.04, 0.03, 0.06, 0.88 * _be))
	# a laptop
	draw_rect(Rect2(40, 8, 400, 226), Color("1d1b28"))
	draw_rect(Rect2(40, 8, 400, 1), Color("4c4862"))
	draw_rect(Rect2(40, 8, 1, 226), Color("38354a"))
	draw_rect(Rect2(238, 12, 3, 2), Color("35324a"))
	draw_rect(Rect2(28, 234, 424, 5), Color("2b2938"))
	draw_rect(Rect2(28, 234, 424, 1), Color("56526e"))
	for s in 3:      # a billentyűk teteje, a képernyő fényében
		for i in 26:
			draw_rect(Rect2(34 - s * 5 + i * (16 + s * 0) + (s * 3) % 7, 243 + s * 9, 14, 7), Color("22202c") if (i + s) % 5 else Color("272433"))
			draw_rect(Rect2(34 - s * 5 + i * 16 + (s * 3) % 7, 243 + s * 9, 14, 1), Color("4a4058").lerp(Color("2b2938"), s * 0.3))
	draw_texture(_nez.get_texture(), Vector2(48, 18), Color(1, 1, 1, _be))
