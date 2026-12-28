class_name Krem
extends Node2D
# Bluem kézfeje a pulton, rajta egy pötty krém. A játékos elkeni: ahogy gyerekként a párás ablakra rajzolt.
# A krém csak a bőrön fog, és lassan beszívódik. Ha az egész kézfejet bekente, a bőr csillogni kezd, és meleg fény gyűlik
# köré (Virág, 2026-12-27); ezt viszi magával a boltba. Nincs felirat, nincs számláló.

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
var _telt := false
var _feny := 0.0
var _t := 0.0
var _mezo := {}               # 12 képpontos kockák, ahol bőr van: igaz, ha már járt rajta krém
var _csillag: Array = []
var _hang: AudioStreamPlayer
var _kent := 0.0              # milyen gyorsan keni: ettől szól

static func nyit(jel: Jelenet) -> bool:      # igaz, ha egészen elkente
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
	var jo := k._telt
	k.queue_free()
	return jo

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
				var m := Vector2i(x / 12, y / 12)
				_mezo[m] = _mezo.get(m, 0) + 1
	for m in _mezo.keys():      # a kéz szélén a keskeny csíkok nem számítanak
		if _mezo[m] < 60:
			_mezo.erase(m)
		else:
			_mezo[m] = false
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
			if suru > 0.03 and _kep.get_pixel(x, y).a == 0.0:
				_kep.set_pixel(x, y, Color(KREM if y < p.y + r * 0.35 else KREM_SOT, clampf(0.3 + suru * 0.7, 0.0, 1.0)))
				_van.append(v)

func _huz(a: Vector2, b: Vector2) -> void:
	# ha friss krémen megy át, visz belőle magával
	if _kep.get_pixelv(Vector2i(b)).a > 0.0:
		_tart = minf(_tart + a.distance_to(b) * 0.05, 1.0)
	var n := maxi(1, int(a.distance_to(b) / 2.0))
	for i in n + 1:
		_folt(a.lerp(b, float(i) / n).round(), 7.0, _tart * 0.8)
		if _tart > 0.06:
			for v in [Vector2.ZERO, Vector2(5, 0), Vector2(-5, 0), Vector2(0, 5), Vector2(0, -5)]:
				var m := Vector2i((a.lerp(b, float(i) / n) + v) / 12.0)
				if _mezo.has(m):
					_mezo[m] = true
	_tart = maxf(0.0, _tart - a.distance_to(b) * 0.003)
	if not _telt and _mezo.values().count(true) >= _mezo.size() * 0.72:
		_telt = true
		Beall.szol(self, "csillam", -7.0)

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
	for i in int(ceilf(_van.size() * dt * 1.1)):
		if _van.is_empty():
			break
		var q := randi() % _van.size()
		if not _telt and Vector2(_van[q]).distance_to(Vector2(152, 127)) < 11.0:      # a pötty megmarad, amíg van mit elkenni
			continue
		var el := _kep.get_pixelv(_van[q])      # beszívódik: halványul, nem pöttyönként tűnik el
		if el.a > 0.26:
			_kep.set_pixelv(_van[q], Color(el, el.a - 0.25))
			continue
		_kep.set_pixelv(_van[q], Color(0, 0, 0, 0))
		_van[q] = _van[-1]
		_van.pop_back()
	_tex.update(_kep)
	_t += dt
	_feny = move_toward(_feny, 1.0 if _telt else 0.0, dt * 0.6)
	if _telt and randf() < dt * 14.0:
		_csillag.append([Vector2(_bor.keys()[randi() % _bor.size()]), 0.0, randf_range(0.7, 1.3), randi_range(2, 4)])
	for c in _csillag:
		c[1] += dt / c[2]
	_csillag = _csillag.filter(func(c): return c[1] < 1.0)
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
	if _feny > 0.0:
		draw_texture(Ragyogas.folt(400, 230), Vector2(28, 42), Color(1.0, 0.86, 0.6, _feny * (0.2 + 0.03 * sin(_t * 1.6))))
	for c in _csillag:
		Ragyogas.csillan(self, c[0], c[1], Color(1.0, 0.98, 0.86, 0.95), c[3])
	# a másik kéz ujjbegye
	var u := _ujj.round()
	for s in [[-3, 5], [-2, 7], [-1, 8], [0, 8], [1, 8], [2, 8], [3, 7], [4, 6]]:
		draw_rect(Rect2(u + Vector2(-s[1] / 2, s[0]), Vector2(s[1], 1)), Color("e8b896") if s[0] < 1 else Color("daa07c"))
	draw_rect(Rect2(u + Vector2(-2, 5), Vector2(5, 1)), Color("9a644c"))
