class_name Nyel
extends Node2D
# Lenyelt mondat (Virág, 2026-12-27): Bluemben feljön, amit mondana, betűnként. Lenyomva tartva visszafogja, de a szorítás elfárad,
# újra és újra rá kell fogni. Ha feljön az egész, kimondja. Amit lenyel, attól a következő nehezebb. Mérce, pontszám nincs.

signal _kesz(lenyelte)
var j: Jelenet
var f: Node2D
var hol := Vector2.ZERO
var _sz := ""
var _p := 0.1
var _g := 1.0
var _t := 0.0
var _hossz := 6.0
var _volt := false
var _a := 0.0
var _tart := false
var _veg := 0        # 1 lenyelte, 2 kimondta
var _y := 0.0

# igaz, ha lenyelte; ha kimondta, a mondat végét is megvárja
static func fut(jel: Jelenet, fig: Node2D, kulcs: String, hossz := 6.0, pont := Vector2.ZERO) -> bool:
	var n := Nyel.new()
	n.j = jel
	n.f = fig
	n.hol = pont
	n._sz = Beall.t(kulcs)
	n._hossz = hossz
	n._y = fig.position.y
	jel.ui.add_child(n)
	jel.sugo("sug_nyel")
	var le: bool = await n._kesz
	jel.sugo("")
	fig.position.y = n._y
	n.queue_free()
	if le:
		Beall.nyelt += 1
	else:
		await jel.mond_szoveg(null, n._sz, {"hol": n._pont(), "auto": 1.0})
	return le

func _pont() -> Vector2:
	return hol if hol != Vector2.ZERO else j.fej(f)

func _input(e: InputEvent) -> void:
	if _veg == 0 and (e.is_action("ok") or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)):
		_tart = e.is_pressed()
		get_viewport().set_input_as_handled()

func _process(dt: float) -> void:
	_t += dt
	if _veg:
		_a -= dt * 3.0
		if _veg == 1:
			_p = maxf(0.0, _p - dt * 3.0)
		if _a <= 0.0:
			_kesz.emit(_veg == 1)
			set_process(false)
		queue_redraw()
		return
	_a = minf(1.0, _a + dt * 4.0)
	_g = move_toward(_g, 0.0 if _tart else 1.0, dt / (1.25 if _tart else 0.45))
	_p += dt * (0.33 + 0.035 * mini(Beall.nyelt, 9)) - (dt * 1.5 * sqrt(_g) if _tart else 0.0)
	_p = maxf(0.0, _p)
	if _tart and not _volt:
		_volt = true
		Beall.hang("nesz_sohaj", -14.0, 1.5)
	f.position.y = _y - roundf(clampf(_p, 0.0, 1.0) * 1.4)      # a mellkasa emelkedik vele
	if _p >= 1.0:
		_veg = 2
		_a = 0.3
	elif _t > _hossz and (_p < 0.45 or _t > _hossz * 2.0) and _volt:
		_veg = 1
		Beall.hang("csepp", -8.0, 0.55)
	queue_redraw()

func _draw() -> void:
	var n := int(ceil(clampf(_p, 0.0, 1.0) * _sz.length()))
	if n <= 0:
		return
	var s := _sz.left(n)
	var w := Iras.szeles(s) + 10
	var p := _pont()
	var x := roundf(clampf(p.x - Iras.szeles(_sz) / 2.0 - 5, 4, 470 - Iras.szeles(_sz)))
	var y := roundf(p.y - 14.0 - clampf(_p, 0.0, 1.0) * 6.0 + (6.0 if _veg == 1 else 0.0))
	draw_rect(Rect2(x, y, w, 15), Color(0.11, 0.085, 0.12, 0.62 * _a))
	draw_rect(Rect2(roundf(p.x) - 1, y + 15, 3, 2), Color(0.11, 0.085, 0.12, 0.62 * _a))
	Iras.rajzol(self, s, Vector2(x + 5, y + 4), Color(1.0, 0.91, 0.77, (0.55 + 0.4 * _p) * _a))
