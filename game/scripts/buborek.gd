class_name Buborek
extends Node2D
# Beszéd a saját pixelbetűkkel: lapos, sötét folt világos betűvel, körvonal nélkül, kis farok a beszélő felé.
# A betűk egyenként jönnek elő, halk betűhanggal. Idegen nyelvű mondat: szürkébb, halványabb.
# A vázlat-jel egy apró, tompa sárga pont a jobb felső sarokban (Virág átírja a mondatokat).
# Space / A / kattintás: ha még ír, kiírja; ha kész, bezárja (kivéve az önjáró buborékot).

signal kesz

const PAD_X := 6
const PAD_Y := 5
const MAXW := 168
const JEL := Color("b59a78")
const KITOLT := Color(0.11, 0.085, 0.12, 0.92)
const SZOVEG := Color("ffe9c4")
const IDEGEN_KITOLT := Color(0.11, 0.085, 0.12, 0.8)
const IDEGEN_SZOVEG := Color("a9a2b0")
const VAZLAT := Color("c9a65a")
const TABLA_KITOLT := Color("ffeed0")
const TABLA_SZOVEG := Color("7a2450")

# sötét panel, a színe enyhén a jelenethez igazodik (Virág, 2026-12-30)
const LAP := Color("241a30")
const SAROK := [5, 3, 2, 1, 1]
static var _hely_szin := Color("6a5a80")      # a jelenet színe a beszélő körül
static var _mikor := -100000
static var _hol := 0
var _uj := false
var _hullam := 0.0

var _sorok := PackedStringArray()
var _osszes := 0
var _lathato := 0.0
var _w := 0
var _h := 0
var _farok_x := 0.0
var _idegen := false
var _tabla := false
var _neman := false      # felolvasott mondat: a betűk hangja kimarad
var _vazlat := true
var _auto := -1.0
var _var_ido := 0.0
var _zar := false
var _kiirva := false
var _utolso_hang := 0
var _alpha := 0.0
var _sima := ""        # a teljes szöveg egy sorban (az írásjeleknél megáll egy pillanatra)
var _megall := 0.0

# anchor: a beszélő feje fölötti pont (képernyő-koordináta).
func mond(szoveg: String, anchor: Vector2, opt := {}) -> void:
	_idegen = opt.get("idegen", false)
	_tabla = opt.get("tabla", false)
	_neman = opt.get("neman", false)
	_vazlat = opt.get("vazlat", true)
	_auto = opt.get("auto", -1.0)
	if _auto > 0.8 and not _neman:      # olvasni kell, nem várni; a hosszú mondat többet kap
		_auto = maxf(0.8, minf(_auto, 0.55 + szoveg.length() * 0.018))
	_uj = not _tabla
	_sorok = Panelbetu.tord(szoveg, opt.get("szeles", 196)) if _uj else Betuk.tord(szoveg, MAXW)
	_osszes = 0
	_sima = "".join(_sorok)
	_w = 0
	for s in _sorok:
		_osszes += s.length()
		_w = max(_w, Panelbetu.szeles(s) if _uj else Betuk.szelesseg(s))
	_w += PAD_X * 2
	_h = _sorok.size() * Betuk.SORMAGASSAG + PAD_Y * 2 - 2
	if _uj:
		_w = maxi(_w + 12, 44)
		_h = _sorok.size() * Panelbetu.SOR + 14
		_hullam = randf() * 6.0
		mer(self, anchor)
	var x: float = clamp(anchor.x - _w / 2.0, 4.0, 476.0 - _w)
	var y: float = anchor.y - _h - (0.0 if _tabla else 9.0 if _uj else 5.0)
	y = max(y, 4.0)
	position = Vector2(round(x), round(y))
	_farok_x = clamp(anchor.x - float(opt.get("tolt", 0.0)) - position.x, 12.0 if _uj else 5.0, _w - (13.0 if _uj else 6.0))
	_vele = opt.get("vele")
	_lathato = 0.0
	_kiirva = false
	z_index = 50
	var tw := create_tween()
	tw.tween_property(self, "_alpha", 1.0, 0.16)
	tw.parallel().tween_property(self, "position:y", position.y, 0.12).from(position.y + 2)
	queue_redraw()
	await kesz

# menet közben is a beszélőnél marad
var _vele: Node2D
func _kovet() -> void:
	var j := get_parent().get_parent() as Jelenet if get_parent() else null
	if j == null or not is_instance_valid(_vele):
		return
	var a: Vector2 = j.fej(_vele)
	position.x = roundf(clampf(a.x - _w / 2.0, 4.0, 476.0 - _w))
	_farok_x = clampf(a.x - position.x, 12.0 if _uj else 5.0, _w - (13.0 if _uj else 6.0))

func _process(delta: float) -> void:
	if _vele != null:
		_kovet()
	if _zar:
		return
	if _lathato < _osszes:
		if _megall > 0.0:
			_megall -= delta
			return
		var elozo := int(_lathato)
		_lathato = min(_lathato + delta * Beall.betutempo(), float(_osszes))
		var n := int(_lathato)
		# beszédritmus: vesszőnél, pontnál rövid szünet
		if n > elozo and n < _osszes and n - 1 < _sima.length():
			var ch := _sima[n - 1]
			if ch in ",;–":
				_megall = 0.07
			elif ch in ".!?…":
				_megall = 0.17
		if n - _utolso_hang >= 2:
			_utolso_hang = n
			if not _neman:
				Beall.hang("betu", -16.0, (0.82 if _idegen else 1.0) * randf_range(0.96, 1.04))
		if _lathato >= _osszes:
			_kiirva = true
		queue_redraw()
	elif _auto >= 0.0:
		_var_ido += delta
		if _var_ido >= _auto:
			bezar()
	elif _alpha < 1.0:
		queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if _zar:
		return
	if _auto >= 0.0:      # önjáró mondat: tovább lehet nyomni, ha közben mást úgysem lehet csinálni; a kimondottat nem
		var j := get_parent().get_parent() as Jelenet if get_parent() else null
		if j == null or _neman or j.jatekos == null or not j._foglalt or j.bemenet.is_valid():
			return
	var nyom: bool = e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if not nyom:
		return
	get_viewport().set_input_as_handled()
	if _lathato < _osszes:
		_lathato = _osszes
		_kiirva = true
		queue_redraw()
	else:
		bezar()

func bezar() -> void:
	if _zar:
		return
	_zar = true
	var tw := create_tween()
	tw.tween_property(self, "_alpha", 0.0, 0.12)
	await tw.finished
	kesz.emit()
	queue_free()

func _set_a(c: Color) -> Color:
	c.a *= _alpha
	return c

func _draw() -> void:
	if _sorok.is_empty():
		return
	if _uj:
		_panel()
		return
	var ki := _set_a(TABLA_KITOLT if _tabla else (IDEGEN_KITOLT if _idegen else KITOLT))
	var ko := _set_a(JEL)
	var sz := _set_a(TABLA_SZOVEG if _tabla else (IDEGEN_SZOVEG if _idegen else SZOVEG))
	var w := _w
	var h := _h
	var ny := 1.0 if _zar or _alpha >= 1.0 else smoothstep(0.0, 1.0, _alpha)      # a farkától nyílik ki
	draw_rect(Rect2(roundf(_farok_x * (1.0 - ny)), 0, roundf(w * ny), h), ki)
	if not _tabla:
		var fx := int(_farok_x)
		for i in 3:
			draw_rect(Rect2(fx - 2 + i, h + i, 5 - 2 * i, 1), ki)
	# vázlat-jel
	if _vazlat and not _tabla:
		draw_rect(Rect2(w - 5, 3, 2, 2), _set_a(VAZLAT))
	# szöveg
	var maradt := int(_lathato)
	for i in _sorok.size():
		if maradt <= 0:
			break
		var s: String = _sorok[i]
		var lw := Betuk.szelesseg(s)
		var x := int((w - lw) / 2.0)
		Iras.rajzol(self, s, Vector2(x, PAD_Y + i * Betuk.SORMAGASSAG), sz, 1, Color(0, 0, 0, 0), maradt)
		maradt -= s.length()
	# "tovább" jel, ha bemenetre vár
	if _kiirva and _auto < 0.0:
		draw_rect(Rect2(w - 8, h - 4, 3, 1), ko)
		draw_rect(Rect2(w - 7, h - 3, 1, 1), ko)

# a jelenet színe: pár képpont a beszélő körül, hogy a panel odatartozzon
static func mer(n: Node, p: Vector2) -> void:
	var f := n
	while f != null and not f is Jelenet:
		f = f.get_parent()
	var hely := f.get_instance_id() if f else 0
	if DisplayServer.get_name() == "headless" or (hely == _hol and Time.get_ticks_msec() - _mikor < 12000):      # egy helyen ritkán kell mérni, a kép visszaolvasása drága
		return
	_hol = hely
	_mikor = Time.get_ticks_msec()
	var kep := n.get_viewport().get_texture().get_image()
	if kep == null or kep.is_empty():
		return
	var m := Vector2(kep.get_size()) / Vector2(480, 270)
	var o := Vector3.ZERO
	var suly := 0.0
	for i in 7:
		for k in 5:
			var q := (p + Vector2(i * 26 - 78, k * 20 - 60)).clamp(Vector2.ZERO, Vector2(479, 269)) * m
			var c := kep.get_pixelv(Vector2i(q))
			var w := 0.05 + c.s * c.v
			o += Vector3(c.r, c.g, c.b) * w
			suly += w
	o /= suly
	_hely_szin = Color(o.x, o.y, o.z)

func _panel() -> void:
	var ny := 1.0 if _zar or _alpha >= 1.0 else smoothstep(0.0, 1.0, _alpha)      # a farkától nyílik ki
	var w := maxi(int(roundf(_w * ny)), 24)
	var bal := clampf(roundf(_farok_x * (1.0 - ny)), 0.0, _w - w)
	lap(self, Rect2(bal, 0, w, _h), clampf(_farok_x - bal, 12.0, w - 12.0), _alpha, _hullam)
	var beti := SZOVEG.lightened(0.25)
	if _idegen:
		beti = beti.lerp(szinek()[0], 0.32)
	if ny < 0.7:
		return
	if _vazlat:
		draw_rect(Rect2(_w - 8, 4, 2, 2), _set_a(VAZLAT))
	var maradt := int(_lathato)
	for i in _sorok.size():
		if maradt <= 0:
			break
		var s: String = _sorok[i]
		Panelbetu.rajzol(self, s, Vector2(roundf((_w - Panelbetu.szeles(s)) / 2.0), 9 + i * Panelbetu.SOR), _set_a(beti), maradt)
		maradt -= s.length()
	if _kiirva and _auto < 0.0:
		for i in 3:
			draw_rect(Rect2(_w - 13 + i, _h - 7 + i, 5 - 2 * i, 1), _set_a(szinek()[1]))

# a panel lapja bármelyik _draw()-ból; fx: hol a farok a lap bal szélétől (NAN: nincs)
static func lap(ci: CanvasItem, r: Rect2, fx: float, a := 1.0, hullam := 0.0) -> void:
	var paros := szinek()
	var alap := Color(paros[0], a)
	var also := Color(paros[0].darkened(0.3), a)
	var el := Color(paros[1], a)
	var w := int(r.size.x)
	var h := int(r.size.y)
	var p := r.position
	var be := func(y: int) -> int: return SAROK[y] if y < 5 else SAROK[h - 1 - y] if y > h - 6 else 0
	for y in h:      # a perem és a vetett árnyék csak ott, ahol kilátszik: áttűnéskor se rakódjanak egymásra
		var b: int = be.call(y)
		var c: int = maxi(b, 1) + (1 if y < 4 or y > h - 5 else 0)
		if y == 0 or y == h - 1:
			ci.draw_rect(Rect2(p + Vector2(b, y), Vector2(w - 2 * b, 1)), el)
		else:
			ci.draw_rect(Rect2(p + Vector2(b, y), Vector2(c - b, 1)), el)
			ci.draw_rect(Rect2(p + Vector2(w - c, y), Vector2(c - b, 1)), el)
	for x in range(1, w - 1):      # oszloponként: fönt a lap, alul a sötétebb, hullámos szélű sáv
		var sz := mini(x, w - 1 - x)
		var t := 5 if sz < 2 else 4 if sz < 3 else 3 if sz < 4 else 2 if sz < 5 else 1
		t = mini(t, h / 2)
		while t < 6 and x < maxi(be.call(t), 1) + (1 if t < 4 else 0) or t < 6 and w - 1 - x < maxi(be.call(t), 1) + (1 if t < 4 else 0):
			t += 1
		var m := int(5.5 + 1.7 * sin(x / 17.0 + hullam) + 1.1 * sin(x / 6.5 + hullam * 2.0))
		var v := maxi(t, h - m)
		ci.draw_rect(Rect2(p + Vector2(x, t), Vector2(1, mini(v, h - t) - t)), alap)
		if h - t > v:
			ci.draw_rect(Rect2(p + Vector2(x, v), Vector2(1, h - t - v)), also)
	var arny := Color(0.08, 0.04, 0.12, 0.34 * a)
	for y in range(3, h + 3):
		var b: int = be.call(y - 3)
		var c: int = be.call(y) if y < h else 0
		if y >= h:
			ci.draw_rect(Rect2(p + Vector2(b + 2, y), Vector2(w - 2 * b, 1)), arny)
		else:
			ci.draw_rect(Rect2(p + Vector2(w - c, y), Vector2(maxf(0.0, 2 - b + c), 1)), arny)
	if is_nan(fx):
		return
	var d := 1 if fx < w / 2.0 else -1      # a farok a beszélő felé hajlik
	for i in 8:
		var szel: int = [10, 9, 7, 6, 5, 3, 2, 1][i]
		var fk: int = int(fx) - szel / 2 + d * [3, 3, 2, 2, 1, 1, 0, 0][i]
		var q := Vector2(p.x + fk, p.y + h - 1 + i)
		ci.draw_rect(Rect2(q, Vector2(szel, 1)), also if i < 7 else el)
		if i > 0:
			ci.draw_rect(Rect2(q - Vector2(1, 0), Vector2(1, 1)), el)
			ci.draw_rect(Rect2(q + Vector2(szel, 0), Vector2(1, 1)), el)

# a lap és a perem színe
static func szinek() -> Array:
	var te := clampf(_hely_szin.s * 1.15, 0.3, 0.62)
	var h := _hely_szin.h
	return [Color.from_hsv(h, te, 0.24).lerp(LAP, 0.3), Color.from_hsv(h, te * 0.7, 0.84).lerp(Color("ffd9a0"), 0.3)]
