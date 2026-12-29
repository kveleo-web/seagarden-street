class_name Ketto
extends Node2D
# Két gondolat egymás mellett, a játékos választ (balra/jobbra + ok, vagy kattintás). Ha nem nyúl hozzá, egy idő után az első lesz.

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
	j.sugo("sug_ketto")
	var i: int = await v._vege
	j.sugo("")
	Beall.hang("kattan", -18.0, 1.4)
	v.queue_free()
	return i

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()
	if _t > Beall.MAGATOL:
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
	for i in 2:
		var s := Beall.t(_k[i])
		var w := Iras.szeles(s) + 14
		var r := Rect2(roundf((156.0 if i == 0 else 324.0) - w / 2.0), 222, w, 17)
		_rect.append(r)
		var akt := i == _sel
		draw_rect(r.grow(1), Color("2a2430"))
		draw_rect(r, Color("f2ecdc") if akt else Color("a39a94"))
		if akt:
			draw_rect(Rect2(r.position + Vector2(0, r.size.y - 2), Vector2(r.size.x, 2)), Color("e08a2a"))
		Iras.rajzol(self, s, r.position + Vector2(7, 5), TINTA)
