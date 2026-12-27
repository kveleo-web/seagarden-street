class_name TiniTukor
extends Node2D
# A tükör: pattanások (Virág, 2026-12-27: „jobban kellene ábrázolni”). Ki lehet nyomni őket; attól csak pirosabb lesz mind.

signal vege
const HELY := [[Vector2(216, 158), 3], [Vector2(226, 170), 2], [Vector2(263, 104), 2], [Vector2(240, 109), 3], [Vector2(254, 160), 2], [Vector2(280, 154), 3], [Vector2(271, 169), 2], [Vector2(239, 195), 3], [Vector2(252, 193), 2], [Vector2(209, 146), 2]]
const KEP := preload("res://art/haz/tini_tukor.png")
var _all: Array = []      # 0 érett, 1 kinyomva
var _i := 0
var _t := 0.0
var _fr: Array = []
var _be := 0.0
var _zar := false

func _ready() -> void:
	for h in HELY:
		_all.append(0.0)

func _process(dt: float) -> void:
	_t += dt
	_be = move_toward(_be, 0.0 if _zar else 1.0, dt * 2.5)
	modulate.a = _be
	if _zar and _be <= 0.0:
		vege.emit()
		set_process(false)
	for i in _all.size():
		if _all[i] > 0.0:
			_all[i] = minf(1.0, _all[i] + dt * 0.5)
	for f in _fr:
		f[1].y += 120.0 * dt
		f[0] += f[1] * dt
	queue_redraw()

func nyom(e: InputEvent) -> bool:
	if _zar:
		return true
	if e.is_action_pressed("vissza") or e.is_action_pressed("megse"):
		_zar = true
	elif e.is_action_pressed("balra") or e.is_action_pressed("fel"):
		_i = posmod(_i - 1, HELY.size())
	elif e.is_action_pressed("jobbra") or e.is_action_pressed("le"):
		_i = (_i + 1) % HELY.size()
	elif e.is_action_pressed("ok"):
		_nyomd()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if not Rect2(117, 0, 246, 270).has_point(e.position):
			_zar = true
			return true
		for i in HELY.size():
			if HELY[i][0].distance_to(e.position) < 9.0:
				_i = i
				_nyomd()
				return true
	else:
		return false
	return true

func _nyomd() -> void:
	if _all[_i] > 0.0:      # ami már ki van nyomva, onnan kilépünk, ha mind az
		if _all.min() > 0.0:
			_zar = true
		else:
			_i = _all.find(0.0)
		return
	_all[_i] = 0.02
	Beall.hang("csepp", -8.0, 1.9)
	for k in 5:
		_fr.append([HELY[_i][0], Vector2(randf_range(-26, 26), randf_range(-50, -18))])
	if _all.count(0.0) == 0:
		get_tree().create_timer(1.6, false).timeout.connect(func(): _zar = true)

func _kor(p: Vector2, r: float, c: Color, racs := false) -> void:
	for y in range(-int(r), int(r) + 1):
		for x in range(-int(r), int(r) + 1):
			if x * x + y * y <= r * r + 0.6 and not (racs and (int(p.x) + x + int(p.y) + y) % 2):
				draw_rect(Rect2(p.x + x, p.y + y, 1, 1), c)

func _draw() -> void:
	draw_texture(KEP, Vector2.ZERO)
	for i in HELY.size():
		var p: Vector2 = HELY[i][0]
		var r: float = HELY[i][1]
		var k: float = _all[i]
		_kor(p, r + 3.0 + k * 3.0, Color("c8745c"), true)      # a gyulladt udvar
		_kor(p, r + 1.0 + k, Color("c4604e") if k <= 0.0 else Color("b84640"))
		if k <= 0.0:
			_kor(p, r - 1.0, Color("d88068"))
			_kor(p - Vector2(0, 1), r - 2.0, Color("f6eeb0"))
			draw_rect(Rect2(p.x - 1, p.y - r, 1, 1), Color("fffbef"))
		else:
			_kor(p, 1.0, Color("7a2430"))
			draw_rect(Rect2(p.x, p.y + 1, 1, roundf(1 + k * 5.0)), Color("8c2a34"))
	for f in _fr:
		draw_rect(Rect2(f[0].round(), Vector2(1, 1)), Color("f6eeb0"))
	var q: Vector2 = HELY[_i][0]
	if not Beall.eger and not _zar:
		var b := 8.0 + roundf(sin(_t * 4.0) * 0.6)
		for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			draw_rect(Rect2(q + s * b - Vector2(1 if s.x < 0 else 2, 0), Vector2(4, 1)), Color("fffbef"))
			draw_rect(Rect2(q + s * b - Vector2(0, 0 if s.y < 0 else 3), Vector2(1, 4)), Color("fffbef"))
	Iras.sugosor(self, Beall.sugo("sug_tukor"), 472, 255, _be)
