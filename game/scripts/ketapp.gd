class_name Ketapp
extends Node2D
# Hétfő délelőtt Bluem gépén: nyitva van Norbi appja, és ha a játékos akarja, Bluem csinál mellé egyet a céges segéddel (Virág, 2026-12-29).
# Semmi nem kötelező: Norbié használható, a sajátot el sem kell kezdeni, bármikor el lehet jönni. A segéd az első üzenetre ugyanazt a sablont adja,
# mint amit Norbi mutogat (keret, fülek, gomb, 4.2), csak a név helye üres benne. Szóba nem kerül (Virág, 2026-12-30). Ami utána jön, az már Bluemé: melyik ablakban mikor gyullad ki a villany. Minden ablaknak hangja van, az este lejátszható.
# Közben megy a délelőtt: az óra a tálcán és Norbi utoljára frissített száma mutatja.

const KEP := Rect2(16, 14, 448, 206)
const OVE := Rect2(24, 15, 194, 164)
const SEGED := Rect2(16, 181, 448, 27)      # a céges segéd sávja
const KESZ := 5
const NAP0 := 480.0        # a kép ideje 8:00-tól 22:00-ig tart
const NAPH := 840.0
const EG := [[0.0, "a9c3cf"], [0.3, "9fc3d6"], [0.5, "c9b795"], [0.62, "c97a5a"], [0.72, "6a4668"], [0.84, "2b2a52"], [1.0, "181a38"]]
# x, szélesség, magasság, fal, világos él, árnyék, oszlop, sor, tető (0 lapos, 1 cserép, 2 párkány)
const HAZ := [
	[0, 58, 70, "7f8f98", "9aaab0", "5c6a76", 3, 4, 0],
	[58, 44, 40, "c4a062", "dcbc80", "927244", 2, 2, 1],
	[102, 66, 84, "a8846c", "c4a288", "7a5a4c", 4, 4, 2],
	[168, 40, 34, "88a08a", "a4baa2", "627a68", 2, 1, 1],
	[208, 60, 66, "a05c48", "bc7a60", "743e34", 3, 3, 2],
	[268, 36, 52, "9a94a8", "b4aec0", "6e687e", 2, 3, 1]]
const HANG := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21]

var j: Jelenet
var _ora := 527.0          # a valódi idő percben (8:47)
var _t := 0.0
var _elol := 0             # 0: Norbié, 1: Bluemé
var _nyit := [true, false]
# Norbié
var _ful := 0
var _friss := 527.0
var _porog := 0.0
# Bluemé
var _lep := 0              # 0: még semmi, 1: Norbi sablonja, 2: ugyanaz, mögötte este, 3: a kártya nélkül, 4: nem egyszerre, 5: a többi az övé
var _szel := 0.0           # az ablak: 0 akkora, mint Norbié, 1 széles
var _bful := 0
var _bporog := 0.0
var _varido := 1.0
var _ir := 0.0             # mennyi van begépelve
var _var := 0.0            # a segéd dolgozik
var _m := 152.0            # a kép magassága
var _ido := 0.0            # a kép ideje, 0–1
var _kovet := true         # a valódi időt mutatja
var _megy := false
var _huz := false
var _dolgok: Array = []    # {r: Rect2 a kép bal alsó sarkától, mikor, n: hang, mi}
var _rajta := ""
var _fok := 0              # billentyűvel hol tart
var _bill := false
var _zar := false
signal kesz

static func fut(jel: Jelenet) -> void:
	var n := Ketapp.new()
	n.j = jel
	n.z_index = 18
	n.modulate.a = 0.0
	jel.ui.add_child(n)
	n.create_tween().tween_property(n, "modulate:a", 1.0, 0.4)
	jel.bemenet = n._bem
	jel.sugo("sug_ketapp")
	Beall.tetlen = 0.0      # aki eddig Norbit hallgatta, annak is jár az idő
	await n.kesz
	jel.sugo("")
	jel.bemenet = Callable()
	n.queue_free()

func _ready() -> void:
	var i := 0
	for h in HAZ:
		var hez: float = (h[1] - 6.0) / h[6]
		var vez: float = (h[2] - 12.0) / h[7]
		for s in h[7]:
			for o in h[6]:
				var x := roundf(h[0] + 3 + hez * o + (hez - 8) / 2.0)
				var y := roundf(-10.0 - h[2] + 7 + vez * s)
				_dolgok.append({"r": Rect2(x, y, 8, 9), "mikor": 2.0, "n": HANG[clampi(int(-y / 10.0) + o % 2, 0, 9)], "mi": (i * 7 + i / 3) % 9})
				i += 1
	for x in [98, 204]:
		_dolgok.append({"r": Rect2(x - 3, -40, 7, 8), "mikor": 2.0, "n": -5, "mi": -1})

func magatol() -> bool:
	_vege()
	return true

func _vege() -> void:
	if _zar:
		return
	Beall.utcaapp = _lep >= KESZ
	if Beall.utcaapp:      # az utcája hangja este visszajön a lakás zenéjében (lakas.gd, _belekever)
		HangProba.probalta.append(["ding", "", -14.0])
	_zar = true
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.4)
	tw.tween_callback(kesz.emit)

# --- mi hol van ---
func _kr() -> Rect2:      # a rajzolt kép
	return Rect2(_saj().position + Vector2(2, 14), Vector2(304, _m))

func _saj() -> Rect2:
	return Rect2(roundf(lerpf(250.0, 146.0, _szel)), 15, roundf(lerpf(194.0, 308.0, _szel)), 164.0 if _lep < 2 else _m + 16.0)

func _kartya() -> Rect2:      # ahol a sablon áll Bluem ablakában
	return Rect2(_saj().position + Vector2(57 if _lep >= 2 else 0, 0), OVE.size)

func _dr(d: Dictionary) -> Rect2:
	var k := _kr()
	return Rect2(d.r.position + Vector2(k.position.x, k.end.y), d.r.size)

func _abl(w: int) -> Rect2:
	return _saj() if w == 1 else OVE

func _ablakban(w: int) -> Array:
	var a := _abl(w)
	var c: Array = [["x%d" % w, Rect2(a.end.x - 13, a.position.y, 13, 12)]]
	if w == 0:
		for i in 3:
			c.append(["ful%d" % i, Rect2(a.position.x + 4 + i * 62, a.position.y + 15, 62, 13)])
		c.append(["friss", Rect2(a.position.x + 57, a.position.y + 119, 80, 18)])
		return c
	if _var > 0.0:
		return c
	if _lep in [1, 2]:
		var q := _kartya()
		for i in 3:
			c.append(["bful%d" % i, Rect2(q.position.x + 4 + i * 62, q.position.y + 15, 62, 13)])
		c.append(["bfriss", Rect2(q.position.x + 57, q.position.y + 119, 80, 18)])
	if _lep >= 3:
		c.append(["megy", Rect2(a.end.x - 30, a.position.y, 14, 12)])
		for i in _dolgok.size():
			c.append(["d%d" % i, _dr(_dolgok[i]).grow(1)])
	return c

func _celok() -> Array:
	var c: Array = [["ki", Rect2(18, 208, 16, 12)], ["t0", Rect2(38, 208, 18, 12)], ["t1", Rect2(60, 208, 18, 12)]]
	if _nyit[_elol]:
		c = _ablakban(_elol) + c
		if _segedes():
			c.push_front(["kuld", KULD])
	return c

const KULD := Rect2(440, 193, 21, 13)
func _segedes() -> bool:
	return _elol == 1 and _nyit[1] and _lep < KESZ

func _mi_van(p: Vector2) -> String:
	if _segedes() and SEGED.has_point(p):
		return "kuld" if KULD.has_point(p) else ""
	for w in [_elol, 1 - _elol]:
		if _nyit[w] and _abl(w).has_point(p):
			if w != _elol:
				return "elo%d" % w
			for c in _ablakban(w):
				if c[1].has_point(p):
					return c[0]
			return "kep" if w == 1 and _lep >= 3 and _var <= 0.0 and _kr().has_point(p) else ""
	for c in _celok():
		if c[0] in ["ki", "t0", "t1"] and c[1].has_point(p):
			return c[0]
	return ""

# --- bemenet ---
func _bem(e: InputEvent) -> void:
	if _zar or modulate.a < 0.5 or e.has_meta("magatol"):
		return
	Beall.tetlen = 0.0      # a bemenetet itt elnyeljük, a Beall nem látná, hogy a játékos itt van
	if e is InputEventMouse:
		_bill = false
		_rajta = _mi_van(e.position)
		if e is InputEventMouseMotion and _huz:
			_huzas(e.position.x)
		elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if not e.pressed:
				_huz = false
			elif _rajta == "kep":
				_huz = true
				_huzas(e.position.x)
			else:
				_tesz(_rajta)
		return
	if e.is_action_pressed("megse"):
		_vege()
		return
	var kepes: bool = _elol == 1 and _nyit[1] and _lep >= 3
	if e.is_action_pressed("ok"):
		if not _bill:
			_bill = true
			_fokra("friss" if _elol == 0 and _nyit[0] else "kuld")
		_tesz(_rajta)
	elif e.is_action_pressed("fel", true) or e.is_action_pressed("le", true) or (not kepes and (e.is_action_pressed("balra", true) or e.is_action_pressed("jobbra", true))):
		_bill = true
		var c := _celok()
		_fok = posmod(_fok + (-1 if e.is_action("fel") or e.is_action("balra") else 1), c.size())
		_rajta = c[_fok][0]

func _fokra(id: String) -> void:
	var c := _celok()
	_fok = 0
	for i in c.size():
		if c[i][0] == id:
			_fok = i
	_rajta = c[_fok][0]

func _huzas(x: float) -> void:
	_megy = false
	_kovet = false
	_idore(clampf((x - _kr().position.x - 12.0) / 280.0, 0.0, 1.0))

func _tesz(id: String) -> void:
	match id:
		"":
			return
		"ki":
			Beall.hang("kattan", -14.0, 0.8)
			_vege()
		"elo0", "t0":
			_elohoz(0)
		"elo1", "t1":
			_elohoz(1)
		"x0", "x1":
			var w := int(id.right(1))
			_nyit[w] = false
			_huz = false
			if _nyit[1 - w]:
				_elol = 1 - w
			Beall.hang("kattan", -16.0, 0.9)
		"friss":
			Beall.hang("kattan", -14.0, 1.2)
			_friss = _ora
			_porog = 1.0
		"kuld":
			_kuld()
		"bfriss":
			Beall.hang("kattan", -14.0, 1.2)
			_bporog = 1.0
		"megy":
			Beall.hang("kattan", -18.0, 1.3)
			_megy = not _megy
			_kovet = false
			if _megy and _ido > 0.97:
				_ido = 0.0
		_:
			if id.begins_with("bful"):
				_bful = int(id.right(1))
				_bporog = 1.0
				Beall.hang("kattan", -18.0, 1.4)
			elif id.begins_with("ful"):
				_ful = int(id.right(1))
				_porog = 1.0
				Beall.hang("kattan", -18.0, 1.4)
			elif id.begins_with("d"):
				_kapcsol(_dolgok[int(id.substr(1))])

func _elohoz(w: int) -> void:
	_nyit[w] = true
	_elol = w
	_huz = false
	Beall.hang("kattan", -16.0, 1.1)
	if _bill:
		_fokra("friss" if w == 0 else "kuld" if _lep < KESZ else "megy")

func _kuld() -> void:
	if _var > 0.0:
		return
	var sz := Beall.t("as_seg%d" % _lep)
	if _ir < sz.length():
		_ir = sz.length()
		return
	Beall.hang("kattan", -16.0, 1.3)
	_varido = 2.2 if _lep == 0 else 1.5
	_var = _varido if _lep < KESZ - 1 else 0.01
	if _lep == 1:
		create_tween().tween_property(self, "_szel", 1.0, 1.0).set_trans(Tween.TRANS_SINE)

func _lepett() -> void:
	_lep += 1
	_ir = -14.0      # olvassa a választ, aztán ír tovább
	_ora = minf(_ora + 14.0, 775.0)
	if _lep == 2:
		for d in _dolgok:
			d.mikor = _mikor(990.0)
		_kovet = false
		_ido = _mikor(1130.0)
	elif _lep == 4:
		for d in _dolgok:
			d.mikor = randf_range(_mikor(930.0), 0.97)
	if _lep in [3, 4]:      # rögtön meg is nézi
		_kovet = false
		_ido = _mikor(900.0)
		_megy = true
	if _lep == KESZ:
		create_tween().tween_method(func(v: float): _m = roundf(v), _m, 164.0, 0.35)
		if _bill:
			_fokra("megy")
	else:
		Beall.hang("ding", -20.0, 1.5)

# amelyik ég, azt lekapcsolja; amelyik nem, az mostantól ekkor gyullad ki
func _kapcsol(d: Dictionary) -> void:
	_kovet = false
	_ora = minf(_ora + 2.0, 775.0)
	if d.mikor <= _ido:
		d.mikor = 2.0
		Beall.hang("kattan", -20.0, 1.0)
	else:
		d.mikor = _ido
		_szol(d)

func _szol(d: Dictionary) -> void:
	Beall.hang("ding", -19.0, pow(2.0, (d.n - 5) / 12.0))

func _mikor(perc: float) -> float:
	return clampf((perc - NAP0) / NAPH, 0.0, 1.0)

func _idore(uj: float) -> void:
	var db := 0
	for d in _dolgok:
		if d.mikor > _ido and d.mikor <= uj and db < 5:
			_szol(d)
			db += 1
	_ido = uj

func _process(dt: float) -> void:
	_t += dt
	_porog = maxf(0.0, _porog - dt * 2.2)
	_bporog = maxf(0.0, _bporog - dt * 2.2)
	if _nyit[1] and _elol == 1:
		_ora = minf(_ora + dt * 1.2, 775.0)
	else:
		_ora = minf(_ora + dt * 0.1, 775.0)
	if _nyit[1] and _lep < KESZ:
		if _var > 0.0:
			_var -= dt
			if _var <= 0.0:
				_lepett()
		else:
			var regi := int(_ir)
			_ir += dt * 17.0
			if int(_ir) != regi and _ir > 0.0 and _ir < Beall.t("as_seg%d" % _lep).length() and int(_ir) % 2 == 0:
				Beall.hang("betu", -20.0, randf_range(0.9, 1.15))
	if _megy and _nyit[1]:
		_idore(minf(1.0, _ido + dt / 13.0))
		_megy = _ido < 1.0
	elif _bill and not _zar and _elol == 1 and _nyit[1] and _lep >= 3:
		var ir := Input.get_axis("balra", "jobbra")
		if absf(ir) > 0.3:
			_kovet = false
			_idore(clampf(_ido + ir * dt * 0.2, 0.0, 1.0))
	if _kovet:
		_ido = _mikor(_ora)
	if not _bill and _rajta == "" and Input.get_axis("balra", "jobbra") != 0.0:
		_bill = true
	queue_redraw()

# --- rajz ---
func _p(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), roundf(w), roundf(h)), c)

func _ir_k(s: String, x: float, y: float, c: Color, m := 1) -> void:      # középre
	Iras.rajzol(self, s, Vector2(roundf(x - Iras.szeles(s, m) / 2.0), y), c, m)

func _draw() -> void:
	_p(0, 0, 480, 270, Color("15131f"))
	_p(KEP.position.x, KEP.position.y, KEP.size.x, KEP.size.y, Color("2b3a58"))
	# céges háttérkép
	for i in 4:
		_p(236 + i * 9, 132 - i * 7, 200 - i * 34, 7, Color("32446a"))
	Iras.rajzol(self, "Bleibe verbunden.", Vector2(250, 146), Color("4a6090"), 2)
	_p(16, 208, 448, 12, Color("1c2438"))
	_p(16, 220, 448, 5, Color("3a3546"))
	_p(16, 220, 448, 1, Color("57506a"))
	_p(16, 225, 448, 1, Color("0c0b12"))
	for w in [1 - _elol, _elol]:
		if _nyit[w]:
			if w == 0:
				_norbi()
			else:
				_bluem()
	if _segedes():
		_seged()
	_talca()

func _gomb(id: String, r: Rect2, c: Color, vilagos: Color) -> void:
	_p(r.position.x, r.position.y, r.size.x, r.size.y, vilagos if _rajta == id else c)

func _talca() -> void:
	_gomb("ki", Rect2(18, 208, 16, 12), Color("1c2438"), Color("33405f"))
	for q in [[25, 210, 2, 4], [22, 211, 2, 1], [28, 211, 2, 1], [21, 212, 1, 4], [30, 212, 1, 4], [22, 216, 2, 1], [28, 216, 2, 1], [24, 217, 4, 1]]:
		_p(q[0], q[1], q[2], q[3], Color("c8bcae"))
	_gomb("t0", Rect2(38, 208, 18, 12), Color("1c2438"), Color("33405f"))
	_p(42, 210, 10, 8, Color("a8492e"))
	_p(42, 210, 10, 2, Color("d0704c"))
	_gomb("t1", Rect2(60, 208, 18, 12), Color("1c2438"), Color("33405f"))
	if _lep in [1, 2]:      # ugyanaz az ikon, mint Norbié
		_p(64, 210, 10, 8, Color("a8492e"))
		_p(64, 210, 10, 2, Color("d0704c"))
	elif _lep < 1:      # üres lap
		_p(65, 210, 8, 8, Color("e8e2d4"))
		_p(68, 212, 2, 4, Color("4a5a78"))
		_p(67, 213, 4, 2, Color("4a5a78"))
	else:
		_p(64, 210, 10, 8, _eg(_ido))
		_p(65, 214, 3, 4, Color("3a3048"))
		_p(69, 213, 4, 5, Color("4a3a50"))
		_p(70, 215, 1, 1, Color("ffd27a"))
	for w in 2:
		if _nyit[w]:
			_p(43 + w * 22, 219, 8, 1, Color("ffd27a") if w == _elol else Color("6a7490"))
	var o := "%d:%02d" % [int(_ora) / 60, int(_ora) % 60]
	Iras.rajzol(self, o, Vector2(460 - Iras.szeles(o), 210), Color("c8d0e0"))

func _keret(a: Rect2, c: Color, cim: String, w: int) -> void:
	_p(a.position.x + 3, a.position.y + 3, a.size.x, a.size.y, Color(0.05, 0.05, 0.1, 0.45))
	_p(a.position.x, a.position.y, a.size.x, a.size.y, Color("e8e2d4"))
	_p(a.position.x, a.position.y, a.size.x, 12, c if w == _elol else c.darkened(0.25))
	Iras.rajzol(self, cim, a.position + Vector2(6, 2), Color("ffeed0"))
	var x := a.end.x - 13
	if _rajta == "x%d" % w and w == _elol:
		_p(x, a.position.y, 13, 12, Color("c8443c"))
	for i in 5:
		_p(x + 4 + i, a.position.y + 4 + i, 1, 1, Color("ffeed0"))
		_p(x + 8 - i, a.position.y + 4 + i, 1, 1, Color("ffeed0"))

# Norbié rendesen működik, és a saját délutánjára készült: három dologig számol, az ebéd után a másnapi ebédig, és jelöli az ebédidőt.
func _norbi() -> void:
	_keret(OVE, Color("a8492e"), Beall.t("as_abl"), 0)
	_sablon(OVE, _ful, 1020.0 - floorf(_friss), _porog, Beall.t("as_abl4"), "")

# A sablon. Kétszer van a képernyőn, és egyetlen szó a különbség.
func _sablon(a: Rect2, ful: int, ot: float, porog: float, alul: String, e: String) -> void:
	var x := a.position.x
	var y := a.position.y
	_p(x, y + 12, a.size.x, a.size.y - 12, Color("e8e2d4"))
	for i in 3:
		var r := Rect2(x + 4 + i * 62, y + 15, 61, 13)
		_p(r.position.x, r.position.y, r.size.x, r.size.y, Color("f6f1e6") if i == ful else Color("dcd2c0") if _rajta == "%sful%d" % [e, i] else Color("cfc4b2"))
		if i == ful:
			_p(r.position.x, r.position.y, r.size.x, 2, Color("d07a3a"))
		_ir_k(Beall.t("as_abt%d" % i), r.get_center().x, r.position.y + 3, Color("2c2a3a") if i == ful else Color("7a7080"))
	var sz := ot
	var f := "as_abl2"
	if ful == 1:
		sz = ot - 300.0
		f = "as_abl5"
		if sz <= 0.0:
			sz += 1440.0
			f = "as_abl6"
	elif ful == 2:
		sz = ot + 30.0
		f = "as_abl7"
	_ir_k(str(int(sz) + int(porog * porog * 40.0)), x + 97, y + 36, Color("2c2a3a"), 4)
	_ir_k(Beall.t(f), x + 97, y + 76, Color("6a6476"))
	var u := (540.0 - ot) / 540.0
	_p(x + 22, y + 94, 150, 9, Color("c4bcae"))
	_p(x + 22, y + 94, roundf(150 * u), 9, Color("d07a3a"))
	_p(x + 22, y + 101, roundf(150 * u), 2, Color("a85a2c"))
	_p(x + 89, y + 94, 17, 9, Color(0.29, 0.48, 0.47, 0.45))      # az ebédidő
	var g := Rect2(x + 57, y + 119, 80, 18)
	_gomb(e + "friss", g, Color("4a7a78"), Color("5e9490"))
	_p(g.position.x, g.end.y - 2, 80, 2, Color("335856"))
	_ir_k(Beall.t("as_abl3"), x + 97, y + 123, Color("ffeed0"))
	_p(x, a.end.y - 12, a.size.x, 12, Color("d6cdbb"))
	Iras.rajzol(self, alul, Vector2(x + 6, a.end.y - 10), Color("7a7080"))

func _bluem() -> void:
	var a := _saj()
	var sablonos: bool = _lep in [1, 2]
	_keret(a, Color("a8492e") if sablonos else Color("4a5a78"), Beall.t("as_abl" if sablonos else "as_nevtelen"), 1)
	if _var > 0.0 and _lep < KESZ - 1:
		_kod(Rect2(a.position + Vector2(0, 12), a.size - Vector2(0, 12)))
		return
	if _lep >= 2:
		_haz_kep()
	if sablonos:
		_sablon(_kartya(), _bful, 1020.0 - floorf(_ora), _bporog, Beall.t("as_seglab"), "b")
	if _lep >= 3:
		var mx := a.end.x - 26
		if _rajta == "megy":
			_p(mx - 4, a.position.y, 14, 12, Color("6a7ca0"))
		if _megy:
			_p(mx, a.position.y + 3, 2, 6, Color("ffeed0"))
			_p(mx + 4, a.position.y + 3, 2, 6, Color("ffeed0"))
		else:
			for i in 4:
				_p(mx + i, a.position.y + 2 + i, 2, 8 - i * 2, Color("ffeed0"))

# amíg a segéd dolgozik, az ablakban fut a kód; Bluem egy sorát sem írja és nem is olvassa
func _kod(a: Rect2) -> void:
	_p(a.position.x, a.position.y, a.size.x, a.size.y, Color("1e2030"))
	var ossz := int((_varido - _var) * 34.0) + 4
	var fer := int(a.size.y / 7.0) - 1
	var elso := maxi(0, ossz - fer)
	for n in range(elso, ossz):
		var y := a.position.y + 5 + (n - elso) * 7
		_p(a.position.x + 5, y, 6, 3, Color("3c4058"))
		var h := (n * 73 + n / 5 * 31 + _lep * 17) % 97
		if h % 9 == 0:
			continue
		var x: float = a.position.x + 17 + [0, 8, 16, 16, 24, 16, 8][n % 7]
		for q in 2 + h % 4:
			var w := 6 + (h * (q + 3) * 7) % 23
			if x + w > a.end.x - 8:
				break
			_p(x, y, w, 3, [Color("c88a5a"), Color("7fa8a4"), Color("a8a4b8"), Color("b06a78"), Color("8c9c6a")][(h + q * 2) % 5])
			x += w + 4

func _csillag(x: float, y: float, c: Color) -> void:
	for q in [[3, 0, 1, 7], [0, 3, 7, 1], [2, 2, 3, 3], [7, 0, 1, 1]]:
		_p(x + q[0], y + q[1], q[2], q[3], c)

# a céges segéd: fölül, amit válaszolt, alul, amit Bluem kér
func _seged() -> void:
	var a := SEGED
	_p(a.position.x, a.position.y, a.size.x, a.size.y, Color("dcd6ca"))
	_p(a.position.x, a.position.y, a.size.x, 1, Color("f4eee0"))
	_csillag(a.position.x + 6, a.position.y + 3, Color("4a7a78") if _var <= 0.0 or int(_t * 5.0) % 2 else Color("8ab0a8"))
	var v := Beall.t("as_segv%d" % _lep)
	if _var > 0.0:
		v = Beall.t("as_segir") % int(1140.0 * (1.0 - _var / _varido) * (1.0 if _lep == 0 else 0.6))
	Iras.rajzol(self, v, a.position + Vector2(18, 3), Color("3a6462"))
	_p(a.position.x + 4, a.position.y + 12, 416, 13, Color("f8f4ea"))
	var sz := Beall.t("as_seg%d" % _lep).left(maxi(0, int(_ir))) if _var <= 0.0 else ""
	Iras.rajzol(self, sz, a.position + Vector2(9, 14), Color("2c2a3a"))
	if _var <= 0.0 and fposmod(_t, 1.0) < 0.55:
		_p(a.position.x + 10 + Iras.szeles(sz), a.position.y + 14, 1, 9, Color("2c2a3a"))
	_gomb("kuld", KULD, Color("4a5a78"), Color("6a7ca0"))
	for i in 4:
		_p(KULD.position.x + 9 + i, KULD.position.y + 3 + i, 1, 7 - i * 2, Color("ffeed0"))

func _eg(t: float) -> Color:
	for i in range(1, EG.size()):
		if t <= EG[i][0]:
			return Color(EG[i - 1][1]).lerp(Color(EG[i][1]), (t - EG[i - 1][0]) / (EG[i][0] - EG[i - 1][0]))
	return Color(EG[-1][1])

func _korong(p: Vector2, s: int, c: Color) -> void:
	for y in range(-s, s + 1):
		var w := int(sqrt(s * s - y * y + s * 0.6))
		_p(p.x - w, p.y + y, w * 2 + 1, 1, c)

func _vag(k: Rect2, x: float, y: float, w: float, h: float, c: Color) -> void:      # a kép szélén nem lóg ki
	var r := Rect2(k.position.x + roundf(x), k.position.y + roundf(y), w, h).intersection(k)
	if r.has_area():
		draw_rect(r, c)

func _haz_kep() -> void:
	var k := _kr()
	var o := Vector2(k.position.x, k.end.y)
	var eg := _eg(_ido)
	var este := smoothstep(0.52, 0.82, _ido)
	draw_rect(k, eg)
	if este > 0.6:
		for i in 22:
			_p(k.position.x + (i * 67 + 13) % 300, k.position.y + (i * 29 + 5) % 60, 1, 1, Color(0.95, 0.93, 0.85, (este - 0.6) * (1.6 if i % 3 == 0 else 0.9)))
	var nap := _ido / 0.66
	if nap < 1.05:
		_korong(Vector2(k.position.x + 14 + nap * 270, k.position.y + 22 + pow(absf(nap - 0.42) * 1.7, 2.0) * 76.0).round(), 7, Color("fff0c0").lerp(Color("f0885a"), smoothstep(0.6, 1.0, nap)))
	if _ido > 0.74:
		var h := Vector2(k.position.x + 30 + (_ido - 0.74) * 260, k.position.y + 40 - (_ido - 0.74) * 60).round()
		_korong(h, 5, Color("e8e6d8"))
		_korong(h + Vector2(3, -1), 4, eg)
	# lapos felhők, a nappal lassan átmennek
	var fv := eg.lerp(Color("f4e4d0") if _ido < 0.66 else Color("6a5a80"), 0.35)
	for f in [[40, 14, 1.0], [170, 30, 0.7], [250, 10, 1.3]]:
		var x := fposmod(f[0] + _ido * 160.0 * f[2], 360.0) - 50.0
		for q in [[8, 0, 22, 3], [0, 3, 44, 4], [14, -2, 10, 2], [5, 7, 26, 2], [38, 5, 12, 3]]:
			_vag(k, x + q[0], f[1] + q[1], q[2], q[3], fv)
	if _lep >= 3:
		_egen(k, eg)
	# távoli háztetők
	var tav := eg.lerp(Color("4a4660"), 0.42)
	for q in [[40, 40, 74], [96, 30, 92], [160, 60, 64], [190, 20, 88], [246, 40, 80], [150, 5, 100]]:
		_p(o.x + q[0], o.y - q[2], q[1], q[2], tav)
	for h in HAZ:
		_haz(o, h, este)
	# utca
	_p(o.x, o.y - 10, 304, 10, Color("8a8478").lerp(Color("2a2638"), este))
	_p(o.x, o.y - 10, 304, 2, Color("b0a898").lerp(Color("443c50"), este))
	_p(o.x, o.y - 4, 304, 4, Color("5c5a62").lerp(Color("1e1c2c"), este))
	for i in _dolgok.size():
		_dolog(_dolgok[i], i, este)
	# a macska este végigmegy a párkányon
	if _ido > 0.7 and _ido < 0.93:
		var x := o.x + 106 + roundf((_ido - 0.7) / 0.23 * 54.0)
		var l := int(x) % 2
		for q in [[0, -3, 5, 2], [5, -5, 2, 3], [5, -6, 1, 1], [-2, -5, 1, 3], [-1, -3, 1, 1], [l, -1, 1, 1], [4 - l, -1, 1, 1]]:
			_p(x + q[0], o.y - 97 + q[1], q[2], q[3], Color("16121e"))

# Hány perc van ötig: nagy számjegyek az égen, a háztetők mögött. Mindig a valódi időt mutatja, akárhová húzza az ember az estét,
# és ahogy telik a délelőtt, lassan ereszkedik a tetők felé.
var _szamok: Texture2D = load("res://art/fejezet1/ketapp_szamok.png")
func _egen(k: Rect2, eg: Color) -> void:
	var s := str(maxi(0, 1020 - int(_ora)))
	var c := eg.lerp(Color("fff2dc"), 0.62) if eg.get_luminance() < 0.42 else eg.lerp(Color("fffaf0"), 0.8)
	var x := k.position.x + 208.0 - roundf(s.length() * 12.5)
	var y := k.position.y + 11.0 + roundf(clampf((_ora - 527.0) / 248.0, 0.0, 1.0) * 14.0)
	for i in s.length():
		draw_texture_rect_region(_szamok, Rect2(x + i * 25, y, 26, 40), Rect2(int(s[i]) * 26, 0, 26, 40), c)
	Iras.rajzol(self, Beall.t("as_otig"), Vector2(x + s.length() * 25 + 5, y + 30), c)

func _haz(o: Vector2, h: Array, este: float) -> void:
	var ej := Color("241e34")
	var fal := Color(h[3]).lerp(ej, este * 0.72)
	var vil := Color(h[4]).lerp(ej, este * 0.66)
	var arn := Color(h[5]).lerp(ej, este * 0.8)
	var x: float = o.x + h[0]
	var y: float = o.y - 10 - h[2]
	_p(x, y, h[1], h[2], fal)
	_p(x, y, 2, h[2], vil)
	_p(x + h[1] - 3, y, 3, h[2], arn)
	_p(x, o.y - 14, h[1], 4, arn)
	match h[8]:
		0:
			_p(x, y - 2, h[1], 2, arn)
			for q in [[12, 13], [16, 9], [44, 8]]:
				_p(x + q[0], y - 2 - q[1], 1, q[1], arn)
				_p(x + q[0] - 2, y - 1 - q[1], 5, 1, arn)
		1:
			var cs := Color("9a5040").lerp(ej, este * 0.75)
			for i in 6:
				_p(x + i * 2, y - 2 - i * 2, h[1] - i * 4, 2, cs if i % 3 else cs.darkened(0.14))
			_p(x + h[1] - 14, y - 16, 5, 10, arn)
		2:
			_p(x - 1, y - 3, h[1] + 2, 3, vil)
			_p(x - 1, y, h[1] + 2, 1, arn)
			_p(x + 1, o.y - 10 - roundf(h[2] * 0.5), h[1] - 4, 1, vil)

func _dolog(d: Dictionary, i: int, este: float) -> void:
	var r := _dr(d)
	var x := r.position.x
	var y := r.position.y
	var eg: bool = d.mikor <= _ido
	if d.mi < 0:      # utcalámpa
		var osz := Color("3a3444").lerp(Color("17131f"), este)
		_p(x + 3, y + 7, 1, 23, osz)
		_p(x + 2, y + 28, 3, 2, osz)
		_p(x + 1, y + 1, 5, 1, osz)
		_p(x + 1, y + 2, 5, 4, Color("ffe0a0") if eg else Color("8c94a0").lerp(Color("3a3a4c"), este))
		_p(x + 2, y + 6, 3, 1, osz)
		if eg:
			_p(x - 5, y + 30, 17, 1, Color(1.0, 0.82, 0.5, 0.45 * este))
			_p(x - 2, y + 32, 11, 1, Color(1.0, 0.82, 0.5, 0.3 * este))
	else:
		var ker := Color("e0d8c8").lerp(Color("4a4258"), este)
		_p(x, y, 8, 9, ker)
		_p(x - 1, y + 9, 10, 1, ker.darkened(0.25))
		var u: Color = [Color("ffd27a"), Color("ffbe68"), Color("f6e2a4")][i % 3] if eg else Color("5c7080").lerp(Color("1c1a2c"), este)
		if eg and d.mi == 4:
			u = Color("8ab4d8") if int(_t * 0.9 + i) % 3 else Color("7098c4")
		_p(x + 1, y + 1, 6, 7, u)
		if eg:
			_bent(d.mi, x + 1, y + 1, u.darkened(0.62), u.darkened(0.22))
		else:
			_p(x + 1, y + 1, 6, 1, u.darkened(0.25))
			_p(x + 2, y + 3, 1, 3, u.lightened(0.18 * (1.0 - este)))
		_p(x + 3 + (i % 2), y + 1, 1, 7, ker if not eg or d.mi in [0, 3] else Color(ker, 0.0))
	if _rajta == "d%d" % i and _elol == 1:
		draw_rect(Rect2(r.position - Vector2(0.5, 0.5), r.size + Vector2(1, 1)), Color("fff6dc"), false, 1.0)

func _bent(mi: int, x: float, y: float, s: Color, f: Color) -> void:
	match mi:
		1:      # valaki áll
			_p(x + 2, y + 1, 2, 2, s)
			_p(x + 1, y + 3, 4, 4, s)
		2:      # növény
			_p(x + 1, y + 2, 1, 2, s)
			_p(x + 3, y + 1, 1, 4, s)
			_p(x + 2, y + 3, 3, 1, s)
			_p(x + 2, y + 5, 3, 2, s)
		3:      # függöny
			_p(x, y, 1, 7, f)
			_p(x + 5, y, 1, 7, f)
		5:      # macska
			_p(x + 2, y + 4, 3, 3, s)
			_p(x + 2, y + 3, 1, 1, s)
			_p(x + 4, y + 3, 1, 1, s)
		6:      # lógó lámpa
			_p(x + 3, y, 1, 2, s)
			_p(x + 2, y + 2, 3, 1, s)
		7:      # ketten
			_p(x, y + 3, 1, 1, s)
			_p(x, y + 4, 2, 3, s)
			_p(x + 4, y + 2, 2, 2, s)
			_p(x + 3, y + 4, 3, 3, s)
		8:      # könyvespolc
			_p(x, y + 2, 6, 1, s)
			_p(x, y + 5, 6, 1, s)
			_p(x + 1, y + 1, 1, 1, f)
			_p(x + 3, y + 3, 2, 2, f)
