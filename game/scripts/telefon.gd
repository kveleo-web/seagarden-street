class_name Telefon
extends Node2D
# Bluem telefonja, 26 éves korától mindig nála van (Virág, 2026-12-26). T vagy F, kontrolleren Y, egérrel a kis ikon.
# Anyu hívása, rendelés (a kínálat az évekkel, a növekvő fizetéssel bővül), és térkép a Seagarden Streetig.
# Egyenleg, pontszám nincs. Amit megrendel, arra pár másodpercre átjön helyette a hely, ahová menne (menekules.gd).

const ARU := preload("res://art/vonat/telefon_aru.png")
# [ettől az életkortól, ár, amit hoz]
const KINALAT := [[26, 490, "madar"], [26, 890, "szirom"], [26, 4990, "hang"], [26, 350, "szirom"], [26, 790, "erdo"], [26, 2490, "ho"],
	[30, 12900, "part"], [30, 9990, "viz"], [30, 14900, "csillag"], [30, 39900, "hang"], [30, 3490, "hab"],
	[37, 18900, "szirom"], [37, 420000, "zongora"], [37, 64000, "part"], [37, 28900, "hab"], [37, 89000, "csillag"],
	[41, 74900, "viz"], [41, 189000, "felho"], [41, 32900, "erdo"], [41, 21900, "hold"]]
# hívások: anyu mondja, [válasz, anyu felel], és ha van, folytatás ugyanígy
const HIVAS := {
	26: [["a1", [["a1v1", "a1f1"], ["a1v2", "a1f2"]], "a2", [["a2v1", "a2f1"], ["a2v2", "a2f2"]]], ["b1", [["b1v1", "b1f1"], ["b1v2", "b1f2"]]]],
	30: [["c1", [["c1v1", "c1f1"], ["c1v2", "c1f2"]]], ["d1", [["d1v1", "d1f1"], ["d1v2", "d1f2"]]]],
	37: [["e1", [["e1v1", "e1f1"], ["e1v2", "e1f2"]]], ["f1", [["f1v1", "f1f1"], ["f1v2", "f1f2"]]]],
	41: [["g1", [["g1v1", "g1f1"], ["g1v2", "g1f2"]]], ["h1", [["h1v1", "h1f1"], ["h1v2", "h1f2"]]], ["i1", [["i1v1", "i1f1"], ["i1v2", "i1f2"]]]],
}
static var _hivva := {}      # melyik életkorban hányszor hívta

var j: Jelenet
var ev := 41
var szabad: Callable         # szabad-e most elővenni
var zar: Callable            # a jelenet irányítását fogja meg, engedi el
var hol: Callable            # {u: hol tart az úton 0..1, le: letért-e, ido: szövegkulcs, jel: térerő 0..4, itthon: bool}
var nyitva := false
var _be := 0.0
var _t := 0.0
var _lap := "fo"
var _val := 0
var _hiv := {}               # a hívás állapota: {ki: "csorog"|"anyu"|"valasz"|"vege", sz: szöveg, v: [[válasz, felelet]], n}
var _repul := {}
var _kosz := 0.0
var _hiszam := 0

static func ad(jel: Jelenet, kor: int, sz: Callable, zr: Callable, hl := Callable()) -> Telefon:
	var n := Telefon.new()
	n.j = jel
	n.ev = kor
	n.szabad = sz
	n.zar = zr
	n.hol = hl if hl.is_valid() else func(): return {"u": 0.0, "le": false, "ido": "tf_ut", "jel": 4}
	n.z_index = 60
	jel.ui.add_child(n)
	return n

# a szokásos eset: egy jelenet, ahol Bluem sétál
static func setalva(jel: Jelenet, kor: int, hl := Callable()) -> Telefon:
	return ad(jel, kor, func(): return jel.jatekos != null and not jel._foglalt, func(fog): jel._foglalt = fog, hl)

func _process(dt: float) -> void:
	_t += dt
	j._sugo.visible = _be <= 0.0
	_be = move_toward(_be, 1.0 if nyitva else 0.0, dt * 5.0)
	_kosz = maxf(0.0, _kosz - dt)
	if not _repul.is_empty():
		_repul.t += dt * 1.3
		if _repul.t >= 1.0:
			_repul = {}
	queue_redraw()

func aruk() -> Array:
	var a := []
	for i in KINALAT.size():
		if KINALAT[i][0] <= ev:
			a.append(i)
	a.reverse()      # a legújabb elöl
	return a

func _kinyit() -> void:
	if nyitva or not szabad.call():
		return
	nyitva = true
	zar.call(true)
	_lap = "fo"
	_val = 0
	Beall.hang("kattan", -20.0, 1.6)

func _becsuk() -> void:
	if not nyitva:
		return
	nyitva = false
	_hiszam += 1
	_hiv = {}
	zar.call(false)
	Beall.hang("kattan", -20.0, 1.2)

func _input(e: InputEvent) -> void:
	if not is_visible_in_tree() or get_tree().paused:
		return
	var bal: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if not nyitva:
		if e.is_action_pressed("telefon") or (bal and Rect2(440, 0, 20, 24).has_point(e.position)):
			if szabad.call():
				get_viewport().set_input_as_handled()
				_kinyit()
		return
	if e is InputEventKey or e is InputEventMouse or e is InputEventAction or e is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
	if _be < 0.8:
		return
	if e.is_action_pressed("telefon"):
		_becsuk()
	elif e.is_action_pressed("vissza") or e.is_action_pressed("megse"):
		_visszalep()
	elif e.is_action_pressed("balra"):
		_lep(-1, 0)
	elif e.is_action_pressed("jobbra"):
		_lep(1, 0)
	elif e.is_action_pressed("fel"):
		_lep(0, -1)
	elif e.is_action_pressed("le"):
		_lep(0, 1)
	elif e.is_action_pressed("ok"):
		_ok()
	elif e is InputEventMouse:
		var m := _alatta(e.position)
		if m >= 0:
			_val = m
		if bal:
			if m >= 0:
				_ok()
			elif _lap == "hiv" and Rect2(KEPERNYO.get_center().x - 18, KEPERNYO.end.y - 38, 36, 24).has_point(e.position):
				_visszalep()
			elif not KEPERNYO.grow(8).has_point(e.position) and _lap != "hiv":
				_becsuk()
			elif Rect2(KEPERNYO.position.x, KEPERNYO.end.y - 12, KEPERNYO.size.x, 22).has_point(e.position):
				_visszalep()

func _visszalep() -> void:
	if _lap == "fo":
		_becsuk()
		return
	_hiszam += 1
	_hiv = {}
	_val = ["hiv", "bolt", "terkep"].find(_lap)
	_lap = "fo"
	Beall.hang("kattan", -22.0, 1.4)

func _db() -> int:
	match _lap:
		"fo": return 3
		"bolt": return aruk().size()
		"hiv": return _hiv.v.size() if _hiv.get("ki", "") == "valasz" else 0
	return 0

func _lep(x: int, y: int) -> void:
	var n := _db()
	if n == 0:
		return
	var uj := _val + (x + y * 4 if _lap == "bolt" else x + y)
	if uj >= 0 and uj < n:
		_val = uj
		Beall.hang("kattan", -26.0, 1.8)

func _ok() -> void:
	match _lap:
		"fo":
			Beall.hang("kattan", -20.0, 1.5)
			_lap = ["hiv", "bolt", "terkep"][_val]
			_val = 0
			if _lap == "hiv":
				_hiv_indul()
		"bolt": _rendel()
		"hiv":
			if _hiv.get("ki", "") == "valasz":
				_felel(_val)
			elif _hiv.get("ki", "") == "vege":
				_visszalep()

# --- rendelés ---
func _rendel() -> void:
	if not _repul.is_empty():
		return
	var i: int = aruk()[_val]
	if not i in Beall.vett:
		Beall.vett.append(i)
		Beall.ment()
	_repul = {"i": i, "t": 0.0, "p": _cella(_val).get_center()}
	_kosz = 2.2
	Beall.hang("ertesites", -14.0)
	var mp: float = {26: 10.0, 30: 9.0, 37: 7.5, 41: 6.0}[KINALAT[i][0]]
	Menekules.indul(j, KINALAT[i][2], mp)
	await get_tree().create_timer(0.7, false).timeout
	if nyitva:
		_becsuk()

# --- hívás ---
func _var(t: float, h: int) -> bool:
	await get_tree().create_timer(t, false).timeout
	return h == _hiszam

func _hiv_indul() -> void:
	var h := _hiszam
	_hiv = {"ki": "csorog", "sz": ""}
	if hol.call().jel == 0:
		if await _var(1.4, h):
			_hiv = {"ki": "vege", "sz": "th_nincs"}
		return
	for i in 2:
		Beall.hang("ding", -24.0, 0.6)
		if not await _var(1.3, h):
			return
	if hol.call().get("itthon", false):
		_hiv = {"ki": "anyu", "sz": "th_itt"}
		if await _var(3.2, h):
			_hiv = {"ki": "vege", "sz": "th_itt"}
		return
	var n: int = _hivva.get(ev, 0)
	_hivva[ev] = n + 1
	if n >= HIVAS[ev].size():
		_hiv = {"ki": "vege", "sz": "th_nem" if n % 2 == 0 else "th_film"}
		return
	_hiv = {"ki": "anyu", "lista": HIVAS[ev][n], "n": 0}
	_anyu(h)

func _anyu(h: int) -> void:
	_hiv.ki = "anyu"
	_hiv.sz = "th_" + _hiv.lista[_hiv.n]
	Beall.hang("betu", -14.0, 0.9)
	if not await _var(0.9 + Beall.t(_hiv.sz).length() / Beall.betutempo(), h):
		return
	_hiv.ki = "valasz"
	_hiv.v = _hiv.lista[_hiv.n + 1]
	_val = 0

func _felel(i: int) -> void:
	var h := _hiszam
	var v: Array = _hiv.v[i]
	_hiv.ki = "bluem"
	_hiv.sz = "th_" + v[0]
	if not await _var(1.3, h):
		return
	if hol.call().jel == 0:      # megy a vonat, elmegy a térerő
		_hiv = {"ki": "vege", "sz": "th_szakad"}
		return
	_hiv.ki = "anyu"
	_hiv.sz = "th_" + v[1]
	if _hiv.sz == "th_g1f1" and not Beall.allat:
		_hiv.sz = "th_g1f1b"
	Beall.hang("betu", -14.0, 0.9)
	if not await _var(2.0 + Beall.t(_hiv.sz).length() / Beall.betutempo(), h):
		return
	_hiv.n += 2
	if _hiv.n < _hiv.lista.size():
		_anyu(h)
	else:
		_hiv = {"ki": "vege", "sz": "th_szia"}

# --- rajz ---
const KEPERNYO := Rect2(332, 42, 120, 186)
const SOT := Color("1d1922")
const VIL := Color("ece6d8")

func p(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), w, h), c)

func ir(s: String, x: float, y: float, c: Color, kozep := false) -> void:
	Iras.rajzol(self, s, Vector2(roundf(x - (Iras.szeles(s) / 2.0 if kozep else 0.0)), roundf(y)), c)

func _tor(s: String, w: float) -> Array:
	var ki := [""]
	for szo in s.split(" "):
		var pr: String = (ki[-1] + " " + szo).strip_edges()
		if Iras.szeles(pr) > w and ki[-1] != "":
			ki.append(szo)
		else:
			ki[-1] = pr
	return ki

func _cella(i: int) -> Rect2:
	return Rect2(KEPERNYO.position.x + 4 + (i % 4) * 28, KEPERNYO.position.y + 16 + (i / 4) * 26, 27, 25)

func _alatta(m: Vector2) -> int:
	for i in _db():
		if _hely(i).has_point(m):
			return i
	return -1

func _hely(i: int) -> Rect2:
	match _lap:
		"fo": return Rect2(KEPERNYO.position.x + 8, KEPERNYO.position.y + (40 + i * 37 if ev >= 41 else 44 + i * 40), 104, 34)
		"bolt": return _cella(i)
	return Rect2(24, _valasz_y() + i * 26, 288, 23)

func _valasz_y() -> float:
	return 176.0

func _ar(n: int) -> String:
	var s := str(n)
	var ki := ""
	while s.length() > 3:
		ki = " " + s.right(3) + ki
		s = s.left(-3)
	return s + ki + " Ft"

func _draw() -> void:
	if szabad.call() or nyitva:      # az ikon a szünet jele mellett
		var f := Color(0.95, 0.92, 0.86, 0.85 if Rect2(440, 0, 20, 24).has_point(get_viewport().get_mouse_position()) and Beall.eger else 0.6)
		p(434 if not Beall.eger else 444, 2, 25 if not Beall.eger else 15, 18, Color(0.05, 0.04, 0.08, 0.5))
		p(447, 5, 8, 12, f)
		p(448, 6, 6, 8, Color(0.13, 0.16, 0.24, 0.9))
		p(450, 15, 2, 1, Color(0.13, 0.16, 0.24, 0.9))
		if not Beall.eger:
			ir("Y" if Beall.pad else "Q", 438, 7, f)
	if not _repul.is_empty():
		var u: float = _repul.t
		var h: Vector2 = (_repul.p as Vector2).lerp(Vector2(200, 120), u * u)
		draw_texture_rect_region(ARU, Rect2((h - Vector2(24, 24) * (0.5 + u)).round(), Vector2(48, 48) * (0.5 + u)), Rect2(int(_repul.i) * 24, 0, 24, 24), Color(1, 1, 1, 1.0 - u * u))
	if _be <= 0.0:
		return
	var le := roundf((1.0 - ease(_be, 0.4)) * 250.0)
	draw_set_transform(Vector2(0, le))
	_test()
	var h: Dictionary = hol.call()
	# fejléc: térerő, akku
	for i in 4:
		p(KEPERNYO.position.x + 5 + i * 3, KEPERNYO.position.y + 9 - i * 2, 2, 2 + i * 2, VIL if i < h.jel else Color(1, 1, 1, 0.22))
	p(KEPERNYO.end.x - 16, KEPERNYO.position.y + 3, 11, 6, VIL)
	p(KEPERNYO.end.x - 15, KEPERNYO.position.y + 4, 9, 4, SOT)
	p(KEPERNYO.end.x - 15, KEPERNYO.position.y + 4, 3 if ev == 26 else 6, 4, Color("e0303c") if ev == 26 else Color("62a052"))
	call("_r_" + _lap, h)
	draw_set_transform(Vector2.ZERO)

func _test() -> void:
	var k := KEPERNYO
	var vastag := {26: 12, 30: 9, 37: 6, 41: 4}[ev] as int
	var c := {26: Color("38333f"), 30: Color("d8d0c2"), 37: Color("26222e"), 41: Color("28524f")}[ev] as Color
	var r := Rect2(k.position - Vector2(6, vastag + 4), k.size + Vector2(12, vastag * 2 + 8 + (10 if ev < 37 else 0)))
	p(r.position.x + 3, r.position.y + 4, r.size.x, r.size.y, Color(0, 0, 0, 0.3))
	for i in 4:      # lekerekített sarok
		var b := [4, 2, 1, 0][i] as int
		p(r.position.x + b, r.position.y + i, r.size.x - 2 * b, r.size.y - 2 * i, c)
	p(r.position.x + 4, r.position.y, r.size.x - 8, 1, c.lightened(0.25))
	p(r.position.x, r.position.y + 4, 1, r.size.y - 8, c.lightened(0.18))
	p(r.end.x - 1, r.position.y + 4, 1, r.size.y - 8, c.darkened(0.3))
	p(k.get_center().x - 9, r.position.y + vastag / 2.0 + 1, 18, 2, c.darkened(0.45))
	if ev < 37:
		var g := Vector2(k.get_center().x, k.end.y + 13).round()
		p(g.x - 8, g.y - 5, 16, 10, c.darkened(0.25))
		p(g.x - 7, g.y - 4, 14, 8, c.lightened(0.08))
		p(g.x - 2, g.y - 2, 4, 4, c.darkened(0.35))
	if ev == 26:      # repedés a sarkában
		for i in 9:
			p(r.end.x - 3 - i, r.position.y + 6 + i / 2 + (i % 2), 1, 1, Color("78716a"))
	p(k.position.x, k.position.y, k.size.x, k.size.y, Color("141a2a"))

func _r_fo(_h: Dictionary) -> void:
	var k := KEPERNYO
	for y in range(12, int(k.size.y)):      # háttérkép: tenger este
		var u := y / k.size.y
		p(k.position.x, k.position.y + y, k.size.x, 1, Color("2f5677").lerp(Color("d6929e"), floorf(minf(u * 1.7, 1.0) * 8.0) / 8.0) if u < 0.6 else Color("286e82"))
	for i in 9:
		p(k.position.x + fposmod(i * 37.0 + _t * 4.0, 104.0), k.position.y + 116 + i * 7, 14, 1, Color("6cbcb8"))
	ir(Beall.t("tf_ido41e" if ev >= 41 and j.get("otthoni") == true else "tf_ido%d" % ev), k.get_center().x, k.position.y + 22, VIL, true)
	for i in 3:
		var r := _hely(i)
		var el := i == _val
		p(r.position.x, r.position.y, r.size.x, r.size.y, Color(0.08, 0.1, 0.16, 0.86 if el else 0.6))
		if el:
			p(r.position.x, r.position.y, 2, r.size.y, Color("f6b85a"))
		var q := r.position + Vector2(8, 7)
		var c := [Color("62a052"), Color("c85690"), Color("4aa4aa")][i] as Color
		p(q.x, q.y + 1, 20, 18, c)
		p(q.x + 1, q.y, 18, 20, c)
		match i:
			0:
				p(q.x + 5, q.y + 5, 4, 5, VIL); p(q.x + 7, q.y + 9, 4, 4, VIL); p(q.x + 10, q.y + 11, 5, 4, VIL)
			1:
				p(q.x + 4, q.y + 8, 12, 9, VIL); p(q.x + 7, q.y + 4, 1, 4, VIL); p(q.x + 12, q.y + 4, 1, 4, VIL); p(q.x + 7, q.y + 4, 6, 1, VIL)
			2:
				p(q.x + 7, q.y + 4, 6, 6, VIL); p(q.x + 8, q.y + 10, 4, 3, VIL); p(q.x + 9, q.y + 13, 2, 3, VIL); p(q.x + 9, q.y + 6, 2, 2, c)
		ir(Beall.t(["tf_anyu", "tf_bolt", "tf_terkep"][i]), r.position.x + 36, r.position.y + 13, VIL if el else Color("b2b2bc"))
	if ev >= 41:      # Norbi számlálója ide is eljutott, és ez is frissült (Virág, 2026-12-31)
		p(k.position.x + 4, k.end.y - 27, k.size.x - 8, 26, Color(0.08, 0.1, 0.16, 0.6))
		p(k.position.x + 4, k.end.y - 27, 2, 26, Color("d07a3a"))
		ir(Beall.t("op_v3"), k.position.x + 10, k.end.y - 25, Color("f6b85a"))
		ir(Beall.t("op_2"), k.position.x + 10, k.end.y - 13, Color("b2b2bc"))

func _r_bolt(_h: Dictionary) -> void:
	var k := KEPERNYO
	p(k.position.x, k.position.y + 12, k.size.x, k.size.y - 12, Color("ece6d8"))
	var a := aruk()
	for i in a.size():
		var r := _cella(i)
		p(r.position.x, r.position.y, 27, 25, Color("f6b85a") if i == _val else Color("d8d0c2"))
		p(r.position.x + 1, r.position.y + 1, 25, 23, Color("fffbe6") if i == _val else Color("c4c0b8"))
		draw_texture_rect_region(ARU, Rect2(r.position + Vector2(1, 0), Vector2(24, 24)), Rect2(int(a[i]) * 24, 0, 24, 24))
	var y := k.position.y + 150
	p(k.position.x, y - 2, k.size.x, 38, Color("2b2d41"))
	if _kosz > 0.0:
		ir(Beall.t("tf_uton"), k.get_center().x, y + 10, Color("f6b85a"), true)
		return
	var i: int = a[_val]
	var s := _tor(Beall.t("ta_%d" % i), 114)
	for n in mini(2, s.size()):
		ir(s[n], k.position.x + 4, y + n * 11, VIL)
	ir(_ar(KINALAT[i][1]), k.position.x + 4, y + 23, Color("f6b85a"))
	if i in Beall.vett:
		ir(Beall.t("tf_megint"), k.end.x - 4 - Iras.szeles(Beall.t("tf_megint")), y + 23, Color("8a989e"))

# az út: [x, y] a képernyő bal felső sarkától
const UT := [[22, 34], [30, 52], [27, 72], [42, 88], [66, 94], [78, 112], [76, 132], [94, 146]]
const LE := [[66, 94], [90, 88], [104, 70], [112, 52]]      # a fürdő felé
func _uton(pt: Array, u: float) -> Vector2:
	var q := clampf(u, 0.0, 1.0) * (pt.size() - 1)
	var i := mini(int(q), pt.size() - 2)
	return Vector2(pt[i][0], pt[i][1]).lerp(Vector2(pt[i + 1][0], pt[i + 1][1]), q - i)

func _r_terkep(h: Dictionary) -> void:
	var k := KEPERNYO
	var o := k.position
	p(o.x, o.y + 12, k.size.x, k.size.y - 12, Color("c8dad2"))
	for q in [[4, 60, 20, 26], [50, 30, 34, 30], [84, 104, 32, 22], [6, 112, 40, 26], [40, 140, 28, 10]]:      # erdők
		p(o.x + q[0], o.y + q[1] + 2, q[2], q[3] - 4, Color("a8c49a"))
		p(o.x + q[0] + 3, o.y + q[1], q[2] - 6, q[3], Color("a8c49a"))
	for i in 60:      # folyó
		p(o.x + 6 + i * 0.2 + sin(i * 0.17) * 5.0, o.y + 13 + i * 2.35, 5, 3, Color("6cbcb8"))
	for q in [[16, 28, 14, 12], [96, 46, 14, 8], [86, 140, 16, 12]]:
		p(o.x + q[0], o.y + q[1], q[2], q[3], Color("b2bcb3"))
	for l in [[UT, 0], [LE, 1]]:
		var pt: Array = l[0]
		for i in 70:
			var v := _uton(pt, i / 69.0)
			p(o.x + v.x - 1, o.y + v.y - 1, 3, 3, Color("8a989e") if l[1] == 1 else Color("e08a2a"))
	var cel := o + Vector2(94, 146)
	p(cel.x - 2, cel.y - 9, 5, 5, Color("e0303c"))
	p(cel.x - 1, cel.y - 4, 3, 3, Color("e0303c"))
	p(cel.x, cel.y - 7, 1, 1, VIL)
	var itt := o + (_uton(LE, h.get("leu", 0.0)) if h.le else _uton(UT, h.u))
	if h.jel > 0:
		Kocka.kor(self, itt.round(), 6.0 + 2.0 * sin(_t * 3.0), Color(0.18, 0.34, 0.6, 0.25))
	Kocka.kor(self, itt.round(), 4, VIL)
	Kocka.kor(self, itt.round(), 3, Color("2f5677") if h.jel > 0 else Color("8a989e"))
	p(o.x, k.end.y - 32, k.size.x, 32, Color("2b2d41"))
	ir("Seagarden Street", o.x + 5, k.end.y - 30, VIL)
	ir(Beall.t("tf_ujra" if h.le else "tf_keres" if h.jel == 0 else h.ido), o.x + 5, k.end.y - 16, Color("f6b85a"))

func _r_hiv(_h: Dictionary) -> void:
	var k := KEPERNYO
	p(k.position.x, k.position.y + 12, k.size.x, k.size.y - 12, Color("22283e"))
	# anyu képe: egy virágos bögre, azt tette be
	var c := k.position + Vector2(60, 74)
	var ring := 0.0 if _hiv.get("ki", "") != "csorog" else fposmod(_t * 1.2, 1.0)
	Kocka.kor(self, c, 30 + ring * 8.0, Color(0.38, 0.63, 0.32, 0.25))
	Kocka.kor(self, c, 27, Color("aec6c0"))
	p(c.x - 11, c.y - 12, 20, 24, VIL)
	p(c.x + 6, c.y - 12, 3, 24, Color("bcb3a8"))
	p(c.x + 9, c.y - 7, 6, 2, VIL); p(c.x + 13, c.y - 7, 2, 12, VIL); p(c.x + 9, c.y + 4, 6, 2, VIL)
	for q in [[-7, -5], [-1, 2], [2, -7], [-7, 6]]:
		p(c.x + q[0] - 1, c.y + q[1], 3, 1, Color("c23446")); p(c.x + q[0], c.y + q[1] - 1, 1, 3, Color("c23446"))
	ir(Beall.t("tf_anyu"), k.get_center().x, k.position.y + 24, VIL, true)
	if _hiv.get("ki", "") == "csorog":
		ir(Beall.t("tf_cseng") + ["", ".", "..", "..."][int(_t * 2.0) % 4], k.get_center().x - 20, k.position.y + 118, Color("b2b2bc"))
	p(k.get_center().x - 14, k.end.y - 34, 28, 16, Color("c23446"))
	p(k.get_center().x - 7, k.end.y - 28, 14, 3, VIL)
	p(k.get_center().x - 8, k.end.y - 27, 4, 4, VIL); p(k.get_center().x + 4, k.end.y - 27, 4, 4, VIL)
	# a beszélgetés a telefon mellett
	if _hiv.get("sz", "") != "":
		var en: bool = _hiv.ki == "bluem"
		var sor := _tor(Beall.t(_hiv.sz), 264)
		var m := sor.size() * 13 + 13
		var y0 := 160.0 - m
		p(24, y0, 288, m, Color(0.11, 0.1, 0.14, 0.93))
		p(24 if not en else 310, y0, 2, m, Color("62a052") if not en else Color("f6b85a"))
		for i in sor.size():
			ir(sor[i], 36, y0 + 6 + i * 13, VIL if _hiv.ki != "vege" or _hiv.sz in ["th_itt"] else Color("b2b2bc"))
	if _hiv.get("ki", "") == "valasz":
		for i in _hiv.v.size():
			var r := _hely(i)
			p(r.position.x, r.position.y, r.size.x, r.size.y, Color(0.11, 0.1, 0.14, 0.93) if i != _val else Color("363f60"))
			if i == _val:
				p(r.position.x, r.position.y, 2, r.size.y, Color("f6b85a"))
			ir(Beall.t("th_" + _hiv.v[i][0]), r.position.x + 12, r.position.y + 7, VIL if i == _val else Color("b2b2bc"))
