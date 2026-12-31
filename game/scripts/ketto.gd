class_name Ketto
extends Node2D
# Két gondolat egymás mellett, a játékos választ (balra/jobbra + ok, vagy kattintás). Megvárja (Virág, 2026-12-31).

signal _vege(i)
const TINTA := Color("2a2430")
var _k: Array
var _sel := 0
var _t := 0.0
var _rect: Array = []

static func valaszt(j: Jelenet, kulcsok: Array) -> int:
	var v := Ketto.new()
	v._k = kulcsok
	v.z_index = 40
	j.ui.add_child(v)
	Buborek.mer(v, Vector2(240, 200))
	j.sugo("sug_ketto")
	var i: int = await v._vege
	j.sugo("")
	Beall.hang("kattan", -18.0, 1.4)
	v.queue_free()
	return i

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()
	if _t > Beall.MAGATOL and Beall.magatol_be:
		_t = -INF
		_vege.emit(0)

func _unhandled_input(e: InputEvent) -> void:
	if _t < 0.3:
		return
	if e.is_action_pressed("balra"):
		_sel = 0
	elif e.is_action_pressed("jobbra"):
		_sel = 1
	elif e.is_action_pressed("ok"):
		_vege.emit(_sel)
	elif e is InputEventMouse:
		for i in _rect.size():
			if _rect[i].grow(4).has_point(e.position):
				_sel = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_vege.emit(i)
	else:
		return
	get_viewport().set_input_as_handled()

func _draw() -> void:
	_rect.clear()
	var sz := Buborek.szinek()
	for i in 2:
		var s := Beall.t(_k[i])
		var w := Panelbetu.szeles(s) + 22
		var akt := i == _sel
		var r := Rect2(roundf((140.0 if i == 0 else 340.0) - w / 2.0), 214.0 - (2.0 if akt else 0.0), w, 24)
		_rect.append(r)
		var lap: Color = Color("fff1d6") if akt else sz[0]
		for q in [[Vector2(2, 3), 0, Color(0.08, 0.04, 0.12, 0.34)], [Vector2.ZERO, 0, Color("e08a2a") if akt else sz[1].darkened(0.35)], [Vector2.ZERO, 1, lap]]:
			for y in range(q[1], 24 - q[1] * (3 if akt else 1)):
				var m: int = mini(y, 23 - y)
				var b: int = maxi([4, 2, 1, 1][m] if m < 4 else 0, q[1]) + (1 if q[1] and m < 3 else 0)
				draw_rect(Rect2(r.position + q[0] + Vector2(b, y), Vector2(w - 2 * b, 1)), q[2])
		Panelbetu.rajzol(self, s, r.position + Vector2(11, 7), TINTA if akt else Color("fff0d2").darkened(0.18))
