class_name Robogo
extends Jelenet
# A robogós fiú (Virág, 2026-12-28): Bluem tizenöt, Argoszt sétáltatja. A fiú egyszer odaszól neki, aztán egy nap brahiból fölhívja a vezetékest
# (haz.gd, _robogos), és anyu nagy feneket kerít neki, mert örül, hogy a pattanásos lányra ránézett valaki.
# resz 1: az első séta. resz 2: a második, már anyu meséjével: minden jelnek látszik. A jelek tévesek: a kátyú miatt lassít, a haverjának dudál.
# Hosszú út (Virág, 2026-12-30: „legyen nagyobb a besétálható táv”): a kaputól a falu széléig, a szalmabálákig (tools/setaut.py); mögötte a táj rétegekben mozdul.
# Senki nem mondja ki. Ami itt marad belőle: jelek.gd. Kitalált: a mondatok, a kátyú, a haver. Virágé: a séta, a beszólás, a telefon, anyu öröme.

const TALP := 209.0
const KAPU := 346.0
const UT := 252.0
const KATYU := 1330.0
const VILAG := 2620.0
const BALA := 2396.0
const FESZEK := Vector2(1653, 64)
var _hx := 1504.0           # hol vár a haver: mindig a képen kívül
const SZIN := ["f08a9c", "f4b87a", "f0e08a", "9cd8a4", "8ac4e8", "b8a0e8"]
var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D
var beagyazva := false       # a házból nyílik (haz.gd)
var resz := 1
var _aura := 0.0
var _auracel := 0.0
var _ures := 0.0             # a színek kimennek a képből
var _fiu: Node2D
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
	hatter(load("res://art/robogo/ut.png"))
	anyu = figura("anyu_nyar", 300, 200)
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
	Rajz.uj(self, -4, _golyak)
	Rajz.uj(self, 0, _tyukok)
	fenyforras([[Vector2(560, 110), 420.0, Color(1.0, 0.84, 0.6, 0.55)], [Vector2(1240, 110), 420.0, Color(1.0, 0.84, 0.6, 0.5)], [Vector2(1950, 120), 460.0, Color(1.0, 0.84, 0.6, 0.5)], [Vector2(2450, 120), 380.0, Color(1.0, 0.84, 0.6, 0.55)]])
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
var _kx := 390.0
var _ky := 0.0
var _kv := 0.0
var _kbal := false
var _kall := 0.0
var _szimat := 0.0
var _szabad := []         # merre szalad, amíg nincs pórázon
func _kutya_rajz(r: Rajz) -> void:
	var fut := not _szabad.is_empty()
	var cel: float = _szabad[0] if fut else bluem.position.x + (-40.0 if bluem.flip_h else 42.0)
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
	r.p(_kx - 17, y - 1, 32, 2, Color(0.2, 0.18, 0.26, 0.4))
	r.draw_set_transform(Vector2(_kx, y), 0.0, Vector2(-1 if _kbal else 1, 1))
	r.draw_texture_rect_region(ARGOSZ, Rect2(-25, -35, 52, 36), Rect2(k * 52, 0, 52, 36))
	r.draw_set_transform(Vector2.ZERO)
	if fut or _elengedve:
		return
	var kez := bluem.position + Vector2(-8 if bluem.flip_h else 8, -23)
	var nyak := Vector2(_kx + (-6 if _kbal else 6), y - (13 if k in [10, 11] else 19))
	var n := int(maxf(absf(kez.x - nyak.x), absf(kez.y - nyak.y)))
	for i in n:
		var u := float(i) / n
		var q := kez.lerp(nyak, u) + Vector2(0, sin(u * PI) * clampf(14.0 - absf(kez.x - nyak.x) * 0.25, 2.0, 11.0) * clampf(absf(kez.x - nyak.x) / 14.0, 0.0, 1.0))
		r.p(q.x, q.y, 1, 1, Color("6e2430"))

# A bálánál leveszi a pórázt: Argosz körbe-körbe rohan, aztán visszajön és leül mellé.
var _elengedve := false
func _elereszti() -> void:
	allj(bluem)
	bluem.play("nyul")
	await var_(0.5)
	Beall.hang("kattan", -20.0, 1.6)
	allj(bluem)
	_elengedve = true
	_szabad = [2560.0, 2230.0, 2540.0, 2180.0, 2500.0, bluem.position.x + 30.0]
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

# gólyák az oszlopon: a közelben kelepelnek, hátravetett fejjel
var _kelep := 0.0
var _kelep_var := 0.0
func _golyak(r: Rajz) -> void:
	_kelep_var -= r.dt
	if absf(bluem.position.x - FESZEK.x) < 150.0 and _kelep_var <= 0.0:
		_kelep_var = 9.0
		_kelep = 1.8
	var volt := int(_kelep * 11.0)
	_kelep = maxf(0.0, _kelep - r.dt)
	if int(_kelep * 11.0) != volt:
		Beall.hang("koppan", -25.0, 1.9)
	for i in 2:
		var p := FESZEK + Vector2(-9 + i * 14, 0)
		var s := 1 if i == 0 else -1
		var fel := _kelep > 0.0 and (i == 0 or _kelep < 1.2)
		for l in 2:
			r.p(p.x + l * 3, p.y - 7, 1, 7, Color("c8503c"))
		r.p(p.x - 3, p.y - 14, 9, 7, Color("f0ece0"))
		r.p(p.x - 3, p.y - 9, 9, 2, Color("c4b8b4"))
		r.p(p.x - 6 if s > 0 else p.x + 3, p.y - 11, 6, 4, Color("2a2630"))
		var nx := p.x + (5 if s > 0 else -3)
		r.p(nx, p.y - 21, 2, 8, Color("f0ece0"))
		var nyit := int(_kelep * 22.0) % 2 if fel else 0
		if fel:
			r.p(nx - s, p.y - 23, 3, 3, Color("f0ece0"))
			r.p(nx - s, p.y - 31, 1, 8, Color("d85a40"))
			r.p(nx - s * (1 + nyit), p.y - 31, 1, 7, Color("d85a40"))
		else:
			r.p(nx, p.y - 23, 3, 3, Color("f0ece0"))
			r.p(nx + (3 if s > 0 else -7), p.y - 22, 7, 1, Color("d85a40"))

# tyúkok a kerítés előtt; ha Argosz odaér, szétszaladnak
var _tyuk := []
func _tyukok(r: Rajz) -> void:
	if _tyuk.is_empty():
		for i in 4:
			_tyuk.append({"x": 1540.0 + i * 19.0, "y": 206.0 + (i * 5) % 9, "c": [Color("f0e8d8"), Color("a8562e"), Color("c87a3c"), Color("5a3a34")][i], "v": 0.0, "bal": i % 2 == 0, "f": randf() * 3.0})
	for q in _tyuk:
		var tav: float = q.x - _kx
		if _haver.visible and absf(q.x - _haver.position.x) < absf(tav):
			tav = q.x - _haver.position.x - 30.0      # a robogó elől is
		if absf(tav) < 46.0 and absf(q.v) < 8.0 and (_kv > 0.0 or _v_fiu > 0.0):
			q.v = 95.0 * (1.0 if tav > 0.0 else -1.0) * randf_range(0.7, 1.1)
			if randf() < 0.4:
				Beall.hang("pinty", -24.0, 0.55)
		q.v = move_toward(q.v, 0.0, r.dt * 60.0)
		q.f += r.dt * (1.0 + absf(q.v) * 0.14)
		q.x = clampf(q.x + q.v * r.dt, 1430.0, 1890.0)
		if absf(q.v) > 4.0:
			q.bal = q.v < 0.0
		elif fmod(q.f, 5.0) < r.dt:
			q.bal = not q.bal
		var s := -1 if q.bal else 1
		var x := roundf(q.x)
		var y: float = q.y - (int(q.f * 3.0) % 2 * 2 if absf(q.v) > 20.0 else 0)
		var csip := absf(q.v) < 4.0 and fmod(q.f, 2.4) < 0.9 and int(q.f * 5.0) % 2 == 0
		r.p(x - 5, q.y, 10, 1, Color(0.2, 0.18, 0.26, 0.35))
		r.p(x - 1, y - 2, 1, 2, Color("d8a03c"))
		r.p(x + 1, y - 2, 1, 2, Color("d8a03c"))
		r.p(x - 4, y - 7, 8, 5, q.c)
		r.p(x - 4, y - 3, 7, 1, (q.c as Color).darkened(0.25))
		r.p(x - s * 5 - (1 if s < 0 else 0), y - 10, 3, 5, (q.c as Color).darkened(0.15))
		var fx := x + s * 4 - (1 if s < 0 else 0)
		if csip:
			r.p(fx, y - 5, 3, 3, q.c)
			r.p(fx + s * 2, y - 2, 1, 2, Color("e0a83c"))
		else:
			r.p(fx - s, y - 11, 3, 6, q.c)
			r.p(fx - s, y - 13, 3, 2, Color("d0383c"))
			r.p(fx - s + (3 if s > 0 else -2), y - 10, 2, 1, Color("e0a83c"))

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
	while not kesz.call() and t < legfoljebb:      # csak az számít, ha áll: aki sétál, azt nem sürgetjük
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
				mond(_fiu, "rb_f1", {"auto": 1.2})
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
	iranyit(bluem, 16, 1880, 52)
	for x in [372.0, 1186.0, 1652.0]:      # kapuoszlop, vaskapu, villanyoszlop
		rejtett(x - 24, x + 24, _szagol, Rect2(x - 8, 140, 18, 62), true)
	sugo("sug_seta")
	_hivta = true
	mond(bluem, "rb_b1", {"auto": 0.9})
	await _varj(func(): return bluem.position.x > 1400.0, 14.0)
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
	await mond(_fiu, "rb_f3", {"auto": 1.1})
	Beall.hang("suttog", -17.0, 1.35)
	await var_(0.7)
	await _elhuznak()
	kovet = bluem
	_auracel = 0.3
	await var_(0.8)
	helyek = helyek.filter(func(h): return h.has("rejtett") or h.has("kutya"))
	var kesz := {"b": false}      # innen a falu széléig szabad az út, a báláknál leveheti a pórázt
	iranyit(bluem, 16, 2560, 52)
	sugo("sug_seta")
	targy(BALA - 60, BALA + 40, func():
		await _elereszti()
		kesz.b = true, Rect2(BALA - 40, 156, 80, 52), Vector2(BALA - 30, 170))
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
	iranyit(bluem, 16, 1420, 52)
	sugo("sug_seta")
	for q in [[700.0, Vector2(700, 230)], [1060.0, Vector2(1060, 240)]]:
		hely(q[0] - 15, q[0] + 15, _jelet, false, true, q[1])
		helyek[-1].fo = true
	await get_tree().create_timer(3.0, false).timeout
	_dudal(-31.0, 0.96)      # valahol messze: „majd dudálok”
	await _varj(func(): return _jelek >= 2 or bluem.position.x > 1200.0, 16.0)
	_xmax = maxf(1330.0, bluem.position.x + 60.0)
	_hx = 1504.0 if bluem.position.x > 900.0 else bluem.position.x + 430.0
	await var_(0.8)
	_auracel = 1.0
	_dudal(-22.0)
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
	add_child(szo)
	szo.set_meta("szorny", 0.0)
	szorny(szo)
	create_tween().tween_property(self, "_ures", 1.0, 3.0)
	create_tween().tween_method(func(v: float): szo.set_meta("szorny", v), 0.0, 1.0, 2.6)
	await _elhuznak()
	kovet = bluem
	_foglalt = false
	create_tween().tween_method(func(v: float): szo.set_meta("szorny", v), 1.0, 0.25, 5.0)
	helyek = helyek.filter(func(h): return h.has("rejtett"))
	var haza := {"b": false}
	targy(KATYU - 38, KATYU + 42, _katyunal, Rect2(KATYU - 30, 228, 62, 32), Vector2(KATYU, 236), true)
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
	Beall.hang("csepp", -18.0, 0.8)
	await var_(0.9)

func kamx() -> float:
	return get_viewport().get_camera_2d().get_screen_center_position().x - 240.0

func _process(dt: float) -> void:
	super._process(dt)
	var kx := kamx() if get_viewport().get_camera_2d() else 0.0
	for i in _tavol.size():
		_tavol[i].position.x = kx * [1.0, 0.85, 0.6][i] - (kx * 0.02 if i == 0 else 0.0)
	_aura = move_toward(_aura, _auracel, dt * (0.3 if _auracel > _aura else 0.16))
	if _fiu == null:
		return
	# a motor hangja a távolsággal és a sebességgel
	var tav := absf(_fiu.position.x - (kamx() + 240.0 if get_viewport().get_camera_2d() else 240.0))
	var szol := _fiu.visible and _fiu.position.x > -50.0 and _fiu.position.x < VILAG + 60.0
	_motor.volume_db = move_toward(_motor.volume_db, lerpf(-15.0, -40.0, clampf(tav / 520.0, 0.0, 1.0)) if szol else -60.0, dt * 60.0)
	_motor.pitch_scale = 0.6 + 0.55 * clampf(_v_fiu / 105.0, 0.0, 1.3)
	var t := Time.get_ticks_msec() / 1000.0
	for q in [[_fiu, _v_fiu], [_haver, 0.0]]:
		var rez := 1.0 if fposmod(t * (7.0 + q[1] * 0.05), 1.0) < 0.5 and q[1] < 60.0 else 0.0
		var zokken := 2.0 if q[1] > 0.0 and absf(q[0].position.x - KATYU + 60.0) < 12.0 and q[0] == _fiu else 0.0
		q[0].get_child(0).position.y = -36.0 + rez
		q[0].get_child(1).position.y = -45.0 + zokken
	if szol and randf() < dt * 9.0:
		_fust.append({"p": _fiu.position + Vector2(-28, -6), "t": 0.0})
	modulate = Color.WHITE.lerp(Color(0.7, 0.74, 0.84), _ures * 0.75)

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
	for i in 7:      # pihe és egy-egy levél a diófáról
		var u := fposmod(r.t * (0.05 + i * 0.006) + i * 0.37, 1.0)
		r.p([436, 540, 566, 1800, 1200, 30, 1750][i] - u * 70.0 + sin(r.t * 1.4 + i) * 8.0, [130, 96, 70, 80, 150, 140, 100][i] + u * 125.0, 2, 1, Color(["f0ead8", "dce4c0", "94ac5c"][i % 3], sin(minf(1.0, u * 1.1) * PI)))
	for i in 5:      # lepkék a falu szélén
		var p := Vector2(1960 + i * 118 + sin(r.t * 0.5 + i * 2.0) * 34.0, 182 + sin(r.t * 1.3 + i) * 9.0).round()
		var f := int(r.t * 9.0 + i) % 2
		r.p(p.x - 1 - f, p.y, 1 + f, 2, [Color("f4ecd0"), Color("e8a040"), Color("9cc0e8")][i % 3])
		r.p(p.x + 1, p.y, 1 + f, 2, [Color("f4ecd0"), Color("e8a040"), Color("9cc0e8")][i % 3])
