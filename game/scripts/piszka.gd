class_name Piszka
extends Node2D
# Megpiszkálható apróságok olyan jelenetben, ahol Bluem nem sétál (étkező, lift, határ). Egérrel rájuk kattint;
# billentyűvel, karral a nyilak lépnek végig rajtuk, és a kiválasztottat az „ok” mozdítja meg. Amíg nincs kiválasztva semmi,
# a Space a jeleneté marad.

var j: Jelenet
var dolgok: Array = []      # [{r: Rect2 (világ), fn: Callable, a: kész-e újra}]
var el := true
var _sel := -1
var _t := 0.0
var _kilat := 0.0

static func uj(jel: Jelenet) -> Piszka:
	var p := Piszka.new()
	p.j = jel
	jel.ui.add_child(p)
	return p

func be(r: Rect2, fn: Callable, pihen := 1.2) -> void:
	dolgok.append({"r": r, "fn": fn, "p": pihen, "v": 0.0})

func _process(dt: float) -> void:
	_t += dt
	_kilat = move_toward(_kilat, 1.0 if el else 0.0, dt * 2.0)
	for d in dolgok:
		d.v = maxf(0.0, float(d.v) - dt)
	queue_redraw()

func _hol(r: Rect2) -> Rect2:
	var a: Vector2 = j.kepernyo(r.position)
	return Rect2(a, j.kepernyo(r.end) - a)

func _tesz(i: int) -> void:
	if dolgok[i].v > 0.0:
		return
	dolgok[i].v = dolgok[i].p
	dolgok[i].fn.call()

func _input(e: InputEvent) -> void:
	if not el or e.is_echo():
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in dolgok.size():
			if not dolgok[i].has("bill") and _hol(dolgok[i].r).grow(2).has_point(e.position):
				_tesz(i)
				get_viewport().set_input_as_handled()
				return
		_sel = -1
	elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		_sel = posmod(_sel + 1 + (1 if e.is_action_pressed("jobbra") else -1), dolgok.size() + 1) - 1
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("ok") and _sel >= 0 and not dolgok[_sel].has("bill"):
		_tesz(_sel)
		_sel = -1      # a következő Space megint a jeleneté
		get_viewport().set_input_as_handled()

func _draw() -> void:
	for i in dolgok.size():
		var r := _hol(dolgok[i].r)
		var m := get_viewport().get_mouse_position()
		var kozel := Beall.eger and r.grow(26).has_point(m)
		var a := (1.0 if i == _sel or kozel else 0.7) * _kilat
		if dolgok[i].v > 0.0 or not Rect2(4, 4, 472, 262).has_point(r.get_center()):
			continue
		Jelzo.aura(self, r, i == _sel or kozel, a, _t)
		var lat := Jelzo.latszik(i == _sel or kozel, false, Beall.tetlen)
		if lat > 0.0:
			Jelzo.pont(self, r.get_center().round(), i == _sel or kozel, a * lat, _t + i * 0.7)
