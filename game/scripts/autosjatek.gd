class_name AutosJatek
extends Node2D
# CYBERCHEM RALLY: Terrence saját autós játéka a laptopján, félkészen (Virág, 2026-12-31: „kitalált kemikáliákkal tankolós álomszerű gta”).
# Három út megy egymás mellett, közöttük a szántó: oda megy, ahová akar, és körbeér. Négy kút van; amit ott tankol, az a kocsitól kiindulva végigfut a tájon,
# aztán elfogy. Nincs cél, pont és vége, senkit nem lehet elütni.
# Terrence átgondolt, tervezős ember (Virág, 2026-12-31): az ő játéka az egész Bleibe-világ ellenpontja, ebben nincs hiba és frissítős vicc. Minden szernek oka van:
#   lilán: fölemeli, ami az út mentén áll, így át lehet látni a másik útra; hexaméz: lassít, de kétszer annyi ideig tart, és elsimítja a kátyút;
#   pehelysav: a kocsi a föld fölött megy, ezzel lehet a szántón átvágni; nulladin: a kész táj helyén a tervrajzot mutatja.
# Ami nincs kész, az kitűzve, vonalasan áll.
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
const UTAK := 3
const KOZ := 5.0             # ennyi fél útszélesség két út között
# [hely, út, szer]: 1 lilán, 2 hexaméz, 3 pehelysav, 4 nulladin
const KUTAK := [[430.0, 0, 1], [1010.0, 2, 3], [1290.0, 0, 2], [1450.0, 1, 4], [1890.0, 0, 3], [620.0, 1, 2]]
const KUTX := 1.72
const SZER := ["", "ar_lilan", "ar_hexa", "ar_pehely", "ar_nulla"]
const LE := [Color("ffc46a"), Color("c07cf0"), Color("ffb42e"), Color("e6f2ff"), Color("58e0b8")]
const MOSAS := [Color(1, 1, 1), Color(0.8, 0.82, 1.45), Color(1.35, 1.02, 0.55), Color(1.12, 1.25, 1.42), Color(1, 1, 1)]
const TART := 34.0           # ennyi másodpercig bírja egy tank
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
var _kem := 0                # ami a tankban van
var _ekem := 0               # ami előtte volt; a kettő határa a kocsitól a látóhatárig fut
var _front := 9999.0
var _uzem := 0.0
var _tolt := 0.0
var _kut := -1
var _szf := Color.WHITE
var _fekez := false
var _gorgo := 0.0            # egérrel a görgő a gázpedál: fölfelé gáz, lefelé fék
var _bugy := 0.0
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
	for q in [[1800.0, -1.6], [1860.0, -1.7], [1900.0, 1.9], [1925.0, -2.3]]:      # a kész rész vége felé egyre több a kitűzött, de még meg nem rajzolt ház
		_targyak.append([q[0], q[1], "drot", 0.0])
	z = URES + 40.0
	while z < HOSSZ:
		_targyak.append([z, (-1.0 if g.randf() < 0.5 else 1.0) * g.randf_range(1.5, 3.0), "drot", 0.0])
		z += g.randf_range(28.0, 70.0)
	for q in TABLA:
		_targyak.append([q[0], 1.62, "tabla", 0.0, q[1]])
	for u in [1, 2]:      # a másik két út: az egyiket házak kísérik, a másikon csak jegenye van és egy megálló
		var kx: float = u * KOZ
		z = 45.0
		while z < URES - 40.0:
			var o := -1.0 if g.randf() < 0.5 else 1.0
			if u == 1 and g.randf() < 0.55:
				_targyak.append([z, kx + o * g.randf_range(1.8, 2.3), "panel", 0.0])
			else:
				for i in g.randi_range(1, 5):
					_targyak.append([z + i * 15.0, kx + o * (1.5 if u == 2 else g.randf_range(1.5, 2.3)), "jegenye" if u == 2 else "akac", 0.0])
			z += g.randf_range(60.0, 120.0)
		z = 20.0
		while z < URES:
			_targyak.append([z, kx + 1.16, "karo", 0.0])
			_targyak.append([z, kx - 1.16, "karo", 0.0])
			z += 60.0
	_targyak.append([1600.0, 2 * KOZ - 1.7, "megallo", 0.0])
	for q in KUTAK:      # a kút körül üres a placc
		_targyak = _targyak.filter(func(t): return t[2] in ["karo", "tabla"] or absf(t[0] - q[0]) > 34.0 or absf(t[1] - q[1] * KOZ - KUTX) > 1.3)
		_targyak.append([q[0], q[1] * KOZ + KUTX, "kut", 0.0, q[2]])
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
	elif e.is_action_pressed("ok"):
		_szam = 1 - _szam      # a másik adó
		Beall.hang("kattan", -14.0, 1.5)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_gorgo = clampf(_gorgo + (0.5 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -0.5), -1.0, 1.0)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and not Rect2(40, 8, 400, 226).has_point(e.position):
			_zarul()
		elif e.pressed and Rect2(376, 22, 54, 20).has_point(e.position):
			_szam = 1 - _szam
			Beall.hang("kattan", -14.0, 1.5)
		else:
			_eger = clampf((e.position.x - 240.0) / 110.0, -1.0, 1.0) if e.pressed else NAN
			_fekez = e.pressed and e.position.y > 188.0      # a kocsi alá nyomva: fék
	elif e is InputEventMouseMotion and not is_nan(_eger):
		_eger = clampf((e.position.x - 240.0) / 110.0, -1.0, 1.0)
		_fekez = e.position.y > 188.0

# A két ravasz külön: a jobb gáz, a bal fék, és annyira, amennyire húzza.
func _pedal() -> float:
	var v := Input.get_action_strength("fel") - Input.get_action_strength("le")
	for d in Input.get_connected_joypads():
		v += maxf(0.0, Input.get_joy_axis(d, JOY_AXIS_TRIGGER_RIGHT)) - maxf(0.0, Input.get_joy_axis(d, JOY_AXIS_TRIGGER_LEFT))
	if _fekez:
		v = -1.0
	elif v == 0.0:
		v = _gorgo
	return clampf(v, -1.0, 1.0) if absf(v) > 0.08 else 0.0

func _ut() -> int:
	return posmod(roundi(_x / KOZ), UTAK)
func _lx() -> float:      # az éppen legközelebbi úthoz képest
	return _x - roundf(_x / KOZ) * KOZ
func _elter() -> float:      # a kocsi ennyivel ül odébb a képen; két út között középen nulla
	var l := _lx()
	return 0.28 * l if absf(l) < 1.2 else signf(l) * 0.336 * (KOZ / 2.0 - absf(l)) / (KOZ / 2.0 - 1.2)

# Megállt egy kút mellett: megtelik, és ami belement, onnan indul el a tájon.
func _tankol(dt: float, ped: float) -> void:
	var volt := _kut
	_kut = -1
	for i in KUTAK.size():
		var q: Array = KUTAK[i]
		if q[1] == _ut() and absf(fposmod(q[0] - _s + 100.0, HOSSZ) - 125.0) < 24.0 and _lx() > 0.25 and _lx() < 2.4:
			_kut = i
	if _kut < 0 or _seb > 3.0 or ped > 0.0 or _tolt < 0.0:
		_tolt = 0.0
		return
	if volt != _kut:
		_tolt = 0.0
	var elott := _tolt
	_tolt += dt
	_bugy -= dt
	if _tolt < 1.9 and _bugy < 0.0:
		_bugy = 0.16
		Beall.hang("csepp", -16.0, 0.45 + _tolt * 0.22)
		Beall.rezeg(0.06 + _tolt * 0.05, 0.0, 0.12)
	if elott < 1.9 and _tolt >= 1.9:
		Beall.hang("kattan", -10.0, 0.8)
		_valt(KUTAK[_kut][2])
func _valt(k: int) -> void:
	_uzem = TART * (2.0 if k == 2 else 1.0) if k else 0.0
	if k == _kem:
		return
	_ekem = _kem
	_kem = k
	_front = 0.0
func _itt(dz: float) -> int:
	return _kem if dz < _front else _ekem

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
	var ped := _pedal()
	if absf(k) > 0.1 or ped != 0.0:
		_kezben = 0.0
		Beall.tetlen = 0.0
	else:
		_kezben += dt
	var ut := _ut()
	var lx := _lx()
	var trd := fposmod(_trak - _s, HOSSZ) if ut == 0 else 9999.0
	if _kezben > 3.0:      # a kocsi a sávjában marad, és kikerüli a traktort
		k = clampf(((-0.42 if trd < 95.0 or trd > HOSSZ - 20.0 else 0.42) - lx) * 3.0, -0.7, 0.7)
	_korm = lerpf(_korm, k, 1.0 - exp(-dt * 7.0))
	var iv := _iv(_s)
	var cel := [58.0, 86.0][_szam] as float
	if absf(lx) > 1.0 and _kem != 3:
		cel *= 0.62
	cel *= 1.0 + maxf(0.0, ped) * 0.45
	if _kem == 2:      # a mézben minden lassabb
		cel *= 0.5
	if ped < 0.0:
		cel *= 1.0 + ped
		_seb = move_toward(_seb, 0.0, dt * -ped * 60.0)
	if _tolt > 0.0 and _tolt < 1.9 and ped <= 0.0:      # amíg folyik, áll
		cel = 0.0
	if trd < 34.0 and trd > 12.0 and absf(lx - 0.45) < 0.5:      # a traktor mögött marad, amíg ki nem kerüli
		cel = 20.0
		_seb = minf(_seb, 34.0)
	_seb = move_toward(_seb, cel, dt * (26.0 if cel > _seb else 70.0))
	if _fel == 0 and ut == 0 and absf(lx) < 1.6 and _s > ALLJ - 90.0 and _s < ALLJ + 1.0:      # lassít, és megáll mellette
		_korm = lerpf(_korm, clampf((0.5 - lx) * 3.0, -0.8, 0.8), 1.0 - exp(-dt * 9.0))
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
	_x = fposmod(_x + KOZ / 2.0 + (_korm * 1.5 - iv * 0.32) * dt * _seb / 58.0 + (iv * 0.32 * dt * _seb / 58.0 if _kezben > 3.0 else 0.0), KOZ * UTAK) - KOZ / 2.0      # a harmadik út után megint az első jön
	_tankol(dt, ped)
	_front += dt * (60.0 + _front * 1.6)
	if _kem:
		_uzem -= dt * (0.0 if _seb < 1.0 else 1.0)      # állva nem fogy
		if _uzem <= 0.0:
			_valt(0)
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
		if elozo + 26.0 <= q[0] and _s + 26.0 > q[0] and ut == 0 and not _kem in [2, 3] and absf(lx - q[1]) < 0.26 and _s > elozo:
			_dob = 1.0
			Beall.hang("dobban", -8.0, 0.8)
	_kavics -= dt * _seb
	if absf(lx) > 1.0 and _kem != 3 and _kavics < 0.0:
		_kavics = 7.0
		Beall.rezeg(0.05, 0.22, 0.09)      # lement az aszfaltról
		Beall.hang("lepes", -18.0, randf_range(0.5, 0.8))
	for i in 2:
		_zene[i].volume_db = move_toward(_zene[i].volume_db, (-7.0 if i == _szam else -60.0) if not _zar else -60.0, dt * (60.0 if i == _szam else 45.0))
		_zene[i].pitch_scale = move_toward(_zene[i].pitch_scale, [1.0, 0.94, 0.8, 1.06, 1.0][_kem], dt * 0.12)
	_motor.pitch_scale = 0.55 + _seb / 110.0
	_motor.volume_db = -24.0 if not _zar else -60.0
	if Beall.tetlen > (40.0 if _fel == 2 and _ft == 0.0 else 75.0) and not _zar:
		_zarul()
	_v.queue_redraw()
	queue_redraw()

func _p(dz: float) -> float:
	return 20.0 / maxf(dz, 0.1)

func _kozep(dz: float, p: float) -> float:
	return W / 2.0 + _iv(_s + 60.0) * dz * dz * 0.0011 / (1.0 + dz * 0.0045) - (_x - _elter()) * FELUT * p

var _lebeg := 0.0
func _kozel(d: float) -> float:      # a körbeérő világban a rövidebbik irány
	return fposmod(d + KOZ * UTAK / 2.0, KOZ * UTAK) - KOZ * UTAK / 2.0

func _r(x: float, y: float, w: float, h: float, c: Color) -> void:
	_v.draw_rect(Rect2(roundf(x), roundf(y), roundf(w), h), Color(c.r * _szf.r, c.g * _szf.g, c.b * _szf.b, c.a))

func _vilag() -> void:
	# ég és a víztorony, ami sosem jön közelebb
	var ex := int(fposmod(_irany * 0.35, 512.0))
	_szf = MOSAS[_itt(700.0)]
	if _itt(700.0) == 4:      # a nulladintól a táj visszaadja a színét: csak a vonalak maradnak
		_r(0, 0, W, LAT, Color("15132a"))
		for i in 5:
			_r(0, LAT - 6 - i * i * 4, W, 1, Color("26264e"))
	else:
		_v.draw_texture(eg, Vector2(-ex, LAT - 95), _szf)
		_v.draw_texture(eg, Vector2(512 - ex, LAT - 95), _szf)
	var tx := fposmod(250.0 - _irany * 0.35, 512.0) - 60.0
	_v.draw_texture_rect_region(kep, Rect2(roundf(tx), LAT - 48, 28, 49), Rect2(272, 130, 28, 49), _szf)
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
		var kx0 := _kozep(dz, p)
		var ku := roundf((_x - _elter()) / KOZ)      # a kamerához legközelebbi út
		var kx := kx0 + ku * KOZ * f
		var szer := _itt(dz)
		_szf = MOSAS[szer]
		var tav := clampf((dz - 120.0) / 500.0, 0.0, 1.0)
		if v > URES or szer == 4:      # idáig jutott
			_r(0, y, W, 1, Color("15132a"))
			var elo := fposmod(_s + _p((y - LAT + 1.6) / float(H - LAT)), HOSSZ)
			if int(v / 24.0) != int(elo / 24.0):
				_r(0, y, W, 1, Color("4a4a86"))
			else:
				for i in range(-10, 11):
					if posmod(i, 5) > 1 and posmod(i, 5) < 4:
						_r(kx + i * f, y, 1, 1, Color("3c3c72"))
			for i in range(-1, 2):
				var ox := kx + i * KOZ * f
				_r(ox - f, y, 2 if p > 0.3 else 1, 1, Color("7a84d0") if szer != 4 else Color("58e0b8"))
				_r(ox + f, y, 2 if p > 0.3 else 1, 1, Color("7a84d0") if szer != 4 else Color("58e0b8"))
			continue
		_r(0, y, W, 1, (Color("3b3a4c") if sav else Color("363548")).lerp(Color("54405e"), tav))
		var vv := maxf(1.0, f * 0.028)
		for i in [-2, -1, 1, 2, 0]:
			var ox := kx + float(i) * KOZ * f
			if ox + f * 1.12 < 0.0 or ox - f * 1.12 > W:
				continue
			_r(ox - f * 1.12, y, f * 2.24, 1, Color("6a5a5e").lerp(Color("6a4a64"), tav))
			_r(ox - f, y, f * 2.0, 1, (Color("4a4860") if sav else Color("474459")).lerp(Color("5c4666"), tav))
			if absi(i) > 1:
				continue
			_r(ox - f * 0.94, y, vv, 1, Color("b8aeb0"))
			_r(ox + f * 0.94 - vv, y, vv, 1, Color("b8aeb0"))
			if int(v / 7.0) % 3 == 0:
				_r(ox - vv / 2.0, y, vv, 1, Color("d8ccc0"))
		for q in KUTAK:      # a kút előtti placc
			if absf(v - q[0]) < 15.0:
				var ox := kx + _kozel(q[1] * KOZ - ku * KOZ) * f
				_r(ox + f * 1.0, y, f * 1.5, 1, Color("5c5a72") if sav else Color("575569"))
		kx = kx + _kozel(-ku * KOZ) * f      # kátyú csak az első úton van
		for q in _katyuk:
			var d := absf(v - q[0]) / 3.2
			if d < 1.0:
				var kw := f * 0.17 * sqrt(1.0 - d * d)
				_r(kx + q[1] * f - kw, y, kw * 2.0, 1, Color("26243a") if v < q[0] + 1.6 else Color("5e5a72"))
	_szf = Color.WHITE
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
	if nd > 15.0 and nd < 640.0 and _kem != 4:
		sor.append([nd + 0.5, [NALA, 1.36, "lampa", 0.0]])
		if _fel < 2 and _ft < BESZALL:
			sor.append([nd, [NALA, 1.17, "alak", 0.0]])
	sor.sort_custom(func(a, b): return a[0] > b[0])
	var kocsi := false
	for q in sor:
		if not kocsi and q[0] < 25.0:
			kocsi = true
			_kocsi()
		if kocsi and not q[1][2] in ["lampa", "alak"] and absf(_kozel(q[1][1] - _x)) < 0.75:      # ami épp a kamera és a kocsi közé esne
			continue
		_targy(q[0], q[1])
	if not kocsi:
		_kocsi()
	if _t < 4.2:      # a cím, amíg el nem indul
		var a := 1.0 if _t < 3.6 else 0.0
		if a > 0.0:
			_v.draw_texture(cim, Vector2(67, 14))
	_szf = Color.WHITE
	if _kem == 3:      # pehelysav: valami száll, és nem esik le
		for i in 34:
			var u := fposmod(i * 47.3 + _t * (5.0 + i % 4 * 2.0), 210.0)
			var px := fposmod(i * 83.7 + sin(_t * 0.7 + i) * 9.0 - _irany * 0.6, float(W))
			if 210.0 - u < _front:
				_r(px, 205.0 - u, 2 if i % 3 else 1, 1 if i % 2 else 2, Color("f4f8ff"))
	# melyik adó szól
	_r(334, 6, 44, 13, Color(0.07, 0.06, 0.13, 0.8))
	Iras.rajzol(_v, ["88.1", "99.4"][_szam], Vector2(339, 9), Color("ffc46a"))
	for i in 3:
		var m := roundf(1.0 + absf(sin(_t * (5.0 + i * 1.7) + i)) * 5.0)
		_r(366 + i * 3, 15 - m, 2, m, Color("ffc46a"))

func _targy(dz: float, q: Array) -> void:
	var p := _p(dz)
	var szer := _itt(dz)
	var x: float = _kozep(dz, p) + (_kozel(q[1] - _x) + _x) * FELUT * p
	if x < -140.0 * p * 1.5 - 40.0 or x > W + 140.0 * p * 1.5 + 40.0:
		return
	_szf = MOSAS[szer]
	var y := LAT + p * (H - LAT)
	var m := p * 1.5
	var tav := Color.WHITE.lerp(Color(0.86, 0.62, 0.78), clampf((dz - 80.0) / 400.0, 0.0, 1.0))
	if szer == 1 and q[2] in ["jegenye", "akac", "panel", "megallo", "karo"]:      # lilán: ami eddig állt, az lebeg
		y -= (24.0 + 12.0 * sin(_t * 0.8 + q[0])) * m * (2.2 if q[2] != "karo" else 0.7)
	var mi: String = q[2]
	if szer == 4 and mi in ["jegenye", "akac", "panel", "megallo", "kocka"]:
		mi = "drot"
	match mi:
		"kut":
			var kr := Rect2(304, 128, 120, 100)
			var kn := (kr.size * m).round()
			if kn.x < 2.0:
				_szf = Color.WHITE
				return
			var bal := Vector2(roundf(x - kn.x / 2.0), roundf(y - kn.y))
			_v.draw_texture_rect_region(kep, Rect2(bal, kn), kr, tav)
			_szf = Color.WHITE
			var le: Color = LE[q[4]]
			for kx in [31.0, 75.0]:      # a két üveghenger: ezt messziről is látni
				var szint := roundf(24.0 * m) * (1.0 if _kut < 0 or KUTAK[_kut][0] != q[0] else 1.0 - 0.45 * clampf(_tolt / 1.9, 0.0, 1.0))
				var ay := bal.y + roundf(70.0 * m)
				_r(bal.x + kx * m, ay - szint, maxf(1.0, 14.0 * m), maxf(1.0, szint), le)
				_r(bal.x + kx * m, ay - szint, maxf(1.0, 4.0 * m), maxf(1.0, szint), le.lightened(0.45))
				if m > 0.25:
					for i in 3:
						var u := fposmod(_t * 0.5 + i * 0.37 + kx, 1.0)
						_r(bal.x + (kx + 5.0 + i * 3.0) * m, ay - u * szint, maxf(1.0, 2 * m), maxf(1.0, roundf(2 * m)), le.lightened(0.7))
			var nev := Beall.t(SZER[q[4]])
			_r(bal.x, bal.y + 3 * m, kn.x, maxf(1.0, roundf(15 * m)), le.darkened(0.62))
			if p > 0.07:
				var kk := m * 1.3
				_v.draw_set_transform(Vector2(roundf(x - Iras.szeles(nev) * kk / 2.0), roundf(bal.y + 5.0 * m)), 0.0, Vector2(kk, kk))
				Iras.rajzol(_v, nev, Vector2.ZERO, le.lightened(0.35))
				_v.draw_set_transform(Vector2.ZERO)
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
			_v.draw_texture_rect_region(kep, Rect2(Vector2(roundf(x - n.x / 2.0), roundf(y - n.y - q[3] * m)), n), r, tav * _szf if q[2] != "kocka" else Color.WHITE)
			_szf = Color.WHITE
			if q[2] == "traktor" and fposmod(_t, 0.9) < 0.45:
				_r(x - 3 * m, y - n.y + 4 * m, maxf(1.0, 6 * m), roundf(maxf(1.0, 6 * m)), Color("ffb03c"))

func _kocsi() -> void:
	var p := 0.8
	var x := W / 2.0 + _elter() * FELUT * p
	_szf = Color.WHITE
	var y := LAT + p * (H - LAT) + 4.0
	var ug := roundf(absf(sin(_dob * PI)) * 5.0) + (1.0 if int(_t * _seb * 0.16) % 3 == 0 else 0.0) + (roundf(absf(sin(_t * 31.0)) * 2.0) if absf(_lx()) > 1.0 and _seb > 4.0 and _kem != 3 else 0.0)
	_lebeg = move_toward(_lebeg, 1.0 if _kem == 3 else 0.0, 0.012)
	ug += roundf(_lebeg * (13.0 + 3.0 * sin(_t * 1.1)))
	_r(x - 30, y - 3, 60, 4, Color(0.05, 0.04, 0.1, 0.5))
	var k := 1 + (1 if _korm > 0.3 else -1 if _korm < -0.3 else 0)
	_v.draw_texture_rect_region(kep, Rect2(roundf(x) - 36, roundf(y) - 47 - ug, 72, 48), Rect2(136 + k * 72, 0, 72, 48))
	if _kem and _seb > 3.0:      # a kipufogóból látszik, mi van benne, és hogy fogy
		var le: Color = LE[_kem]
		for i in ceili(5.0 * clampf(_uzem / (TART * (2.0 if _kem == 2 else 1.0)), 0.0, 1.0)):
			var u := fposmod(_t * 1.5 + i * 0.2, 1.0)
			var n := roundf(2.0 + u * 7.0)
			_r(roundf(x) + 13 + roundf(u * 12.0) - _korm * u * 14.0, roundf(y) - 9 - ug + roundf(u * 12.0), n, roundf(n * 0.6), Color(le, 0.75 if u < 0.6 else 0.35))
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
