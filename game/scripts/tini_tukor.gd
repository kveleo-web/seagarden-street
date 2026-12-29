class_name TiniTukor
extends Node2D
# A tükör: Bluem oldalról áll elé, aztán szembefordul magával (tools/portre.py). Pattanások (Virág, 2026-12-27: „jobban kellene ábrázolni”). Ki lehet nyomni őket; attól csak pirosabb lesz mind.

signal vege
const HELY := [[Vector2(228, 118), 2], [Vector2(252, 122), 2], [Vector2(238, 134), 1], [Vector2(240, 94), 1], [Vector2(258, 112), 1]]      # a kép rácsán, kétképpontonként
const KEP := preload("res://art/haz/tini_tukor.png")
var _all: Array = []      # 0 érett, 1 kinyomva
var _i := 0
var _t := 0.0
var _fr: Array = []
var _be := 0.0
var _zar := false
var _ford := 0.0      # mióta áll itt
const SZEMBE := 1.15      # ekkorra néz szembe
var volt: Array = []

func allas() -> Array:
	return _all.duplicate()

func _ready() -> void:
	_all = volt.duplicate()
	for i in range(_all.size(), HELY.size()):
		_all.append(0.0)

func _process(dt: float) -> void:
	_t += dt
	_ford += dt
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
	elif _kocka() < 2:
		return true      # még fordul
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
			if HELY[i][0].distance_to(e.position) < 8.0:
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
	for k in 3:
		_fr.append([HELY[_i][0], Vector2(randf_range(-26, 26), randf_range(-50, -18))])
	if _all.count(0.0) == 0:
		get_tree().create_timer(1.1, false).timeout.connect(func(): _zar = true)

# 0 oldalról, 1 a fordulás közepe, 2 szemből; amikor elmegy, ugyanígy fordul el
func _kocka() -> int:
	if _zar:
		return 0 if _be < 0.45 else 1 if _be < 0.75 else 2 if _ford > SZEMBE else 0
	return 0 if _ford < SZEMBE - 0.16 else 1 if _ford < SZEMBE else 2

# szabálytalan, lapos folt a portré rácsán: egyik sem egyforma, egyik sem csillog
func _folt(i: int, p: Vector2, r: float, c: Color) -> void:
	for y in range(-int(r), int(r) + 1):
		var bal := roundf((r - absf(y)) * (0.75 + 0.25 * absf(sin(i * 2.7 + y * 1.3))))
		var jobb := roundf((r - absf(y)) * (0.75 + 0.25 * absf(cos(i * 1.9 + y * 0.9))))
		draw_rect(Rect2(p + Vector2(-bal, y) * 2.0, Vector2(bal + jobb + 1.0, 1) * 2.0), c)

func _draw() -> void:
	var k0 := _kocka()
	draw_texture_rect_region(KEP, Rect2(0, 0, 480, 270), Rect2(k0 * 240, 0, 240, 135))
	if k0 == 2:
		if fmod(_ford, 4.3) > 4.18:      # pislog
			for x in [226, 248]:
				draw_rect(Rect2(x, 106, 6, 2), Color("d8a684") if x < 240 else Color("c89674"))
		for i in HELY.size():
			var p: Vector2 = HELY[i][0]
			var r: float = HELY[i][1]
			var k: float = _all[i]
			_folt(i, p, r - 1.0 + roundf(k), Color("cc8a70").lerp(Color("bc6654"), k))
			draw_rect(Rect2(p, Vector2(2, 2)), Color(["c0705a", "b86450", "c47a62"][i % 3]).lerp(Color("a04840"), k))
	for f in _fr:
		draw_rect(Rect2((f[0] / 2.0).round() * 2.0, Vector2(2, 2)), Color("a04840"))
	var q: Vector2 = HELY[_i][0]
	if not Beall.eger and not _zar and k0 == 2:
		var b := 6.0 + roundf(sin(_t * 3.0) * 0.4)
		for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			draw_rect(Rect2(q + s * b - Vector2(0 if s.x < 0 else 2, 0), Vector2(3, 1)), Color("fffbef"))
			draw_rect(Rect2(q + s * b - Vector2(0, 0 if s.y < 0 else 2), Vector2(1, 3)), Color("fffbef"))
	Iras.sugosor(self, Beall.sugo("sug_tukor"), 472, 255, _be)
