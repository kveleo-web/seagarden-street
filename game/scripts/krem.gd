class_name Krem
extends Node2D
# Bluem kézfeje a pulton, rajta egy pötty krém. A játékos elkeni: ahogy gyerekként a párás ablakra rajzolt.
# A krém csak a bőrön fog, és lassan beszívódik. Nincs értékelve, nincs cél.

signal _vege
const BOR := ["7a5446", "946654", "9a644c", "c08666", "daa07c", "e8b896"]
const KREM := Color("fffbe6")
const KREM_SOT := Color("f0eeb8")

var _alap: Texture2D
var _bor := {}
var _kep: Image
var _tex: ImageTexture
var _ujj := Vector2(150, 128)
var _van: Array = []          # a krémes képpontok
var _tart := 0.0              # mennyi krém van még az ujján
var _a := 0.0
var _kesz := false
var _hang: AudioStreamPlayer
var _kent := 0.0              # milyen gyorsan keni: ettől szól

static func nyit(jel: Jelenet) -> void:
	var k := Krem.new()
	jel.ui.add_child(k)
	jel.sugo("sug_krem")
	Beall.hang("tegely_le", -8.0)
	await k._vege
	jel.sugo("")
	Beall.hang("tegely_ra", -8.0)
	var tw := k.create_tween()
	tw.tween_property(k, "_a", 0.0, 0.4)
	await tw.finished
	k.queue_free()

func _ready() -> void:
	z_index = -1
	_hang = Beall.hurok(self, "krem")
	_alap = load("res://art/bolt/kez_krem.png")
	var im := _alap.get_image()
	im.convert(Image.FORMAT_RGBA8)
	for y in range(80, 236):
		for x in range(86, 372):
			if im.get_pixel(x, y).to_html(false) in BOR:
				_bor[Vector2i(x, y)] = true
	_kep = Image.create(480, 270, false, Image.FORMAT_RGBA8)
	_folt(Vector2(150, 128), 9.0, 1.0)
	_folt(Vector2(156, 124), 6.0, 1.0)
	_tex = ImageTexture.create_from_image(_kep)
	create_tween().tween_property(self, "_a", 1.0, 0.35)

func _folt(p: Vector2, r: float, suru: float) -> void:
	for y in range(int(p.y - r), int(p.y + r) + 1):
		for x in range(int(p.x - r), int(p.x + r) + 1):
			var v := Vector2i(x, y)
			if not _bor.has(v) or Vector2(x, y).distance_to(p) > r:
				continue
			if suru * 16.0 > Para.BAYER[(y % 4) * 4 + x % 4] + 0.5 and _kep.get_pixel(x, y).a == 0.0:
				_kep.set_pixel(x, y, KREM if y < p.y + r * 0.35 else KREM_SOT)
				_van.append(v)

func _huz(a: Vector2, b: Vector2) -> void:
	# ha friss krémen megy át, visz belőle magával
	if _kep.get_pixelv(Vector2i(b)).a > 0.0:
		_tart = minf(_tart + a.distance_to(b) * 0.05, 1.0)
	var n := maxi(1, int(a.distance_to(b) / 2.0))
	for i in n + 1:
		_folt(a.lerp(b, float(i) / n).round(), 7.0, _tart * 0.8)
	_tart = maxf(0.0, _tart - a.distance_to(b) * 0.006)

func _process(dt: float) -> void:
	if not _kesz and _a > 0.9:
		var regi := _ujj
		var ir := Input.get_vector("balra", "jobbra", "fel", "le")
		if ir.length() > 0.2:
			_ujj += ir * 110.0 * dt
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_ujj = get_viewport().get_mouse_position()
			if regi.distance_to(_ujj) > 60.0:
				regi = _ujj
		_ujj = _ujj.clamp(Vector2(88, 84), Vector2(370, 232))
		if regi != _ujj:
			_huz(regi, _ujj)
			_kent = minf(1.0, _kent + regi.distance_to(_ujj) * 0.03)
	# amíg van krém az ujján, cuppog; ahogy beszívódik, elhalkul
	_kent = move_toward(_kent, 0.0, dt * 3.0)
	_hang.volume_db = linear_to_db(0.0001 + _kent * (0.15 + 1.0 * _tart) * _a)
	# beszívódik
	for i in int(ceilf(_van.size() * dt * 0.28)):
		if _van.is_empty():
			break
		var q := randi() % _van.size()
		_kep.set_pixelv(_van[q], Color(0, 0, 0, 0))
		_van[q] = _van[-1]
		_van.pop_back()
	_tex.update(_kep)
	modulate.a = _a
	queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if not _kesz and _a > 0.9 and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT)):
		_kesz = true
		get_viewport().set_input_as_handled()
		_vege.emit()

func _draw() -> void:
	draw_texture(_alap, Vector2.ZERO)
	draw_texture(_tex, Vector2.ZERO)
	# a másik kéz ujjbegye
	var u := _ujj.round()
	for s in [[-3, 5], [-2, 7], [-1, 8], [0, 8], [1, 8], [2, 8], [3, 7], [4, 6]]:
		draw_rect(Rect2(u + Vector2(-s[1] / 2, s[0]), Vector2(s[1], 1)), Color("e8b896") if s[0] < 1 else Color("daa07c"))
	draw_rect(Rect2(u + Vector2(-2, 5), Vector2(5, 1)), Color("9a644c"))
