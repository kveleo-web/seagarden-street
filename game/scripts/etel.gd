class_name Etel
extends Node2D
# Két étel közelről (Virág, 2026-12-25). "salata": franciasaláta hatalmas salátalevélen, körben kaszinótojás: Bluem a tojásokat eszi le róla.
# "tej": az óvodai tálca, banános és epres tej; egyet lehet választani, a másikat elviszi valaki. Nyomva tartva fogy.

signal kesz
const LAP := preload("res://art/etelek.png")
const TOJAS := [Vector2(84, 132), Vector2(140, 184), Vector2(236, 204), Vector2(334, 186), Vector2(392, 136)]
const POHAR := [Vector2(178, 74), Vector2(258, 74)]
var j: Jelenet
var mod := "salata"
var _a := 0.0
var _t := 0.0
var _megvan := []         # megevett tojások
var _hol := 2
var _visz := -1           # épp a szája felé tartó tojás
var _p := Vector2.ZERO
var _szabad := false
var _melyik := -1
var _ki := 0.0            # a másik pohár elmegy
var _le := 0.0            # mennyi fogyott
var _emel := 0.0
var _korty := 0.0

static func nyit(jel: Jelenet, m: String) -> void:
	var n := Etel.new()
	n.j = jel
	n.mod = m
	n._hol = 0 if m == "tej" else 2
	n.z_index = 4
	jel.ui.add_child(n)
	jel.sugo("sug_valaszt")
	var be := n.create_tween()
	be.tween_property(n, "_a", 1.0, 0.45)
	await be.finished
	n._szabad = true
	await n.kesz
	jel.sugo("")
	var tw := n.create_tween()
	tw.tween_property(n, "_a", 0.0, 0.45)
	await tw.finished
	n.queue_free()

func _process(dt: float) -> void:
	_t += dt
	modulate.a = _a
	if mod == "tej" and _melyik >= 0 and not _szabad:
		_ki = minf(1.0, _ki + dt * 1.1)
		var isz := (Input.is_action_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) and _le < 1.0
		_emel = move_toward(_emel, 1.0 if isz else 0.0, dt * 3.5)
		if isz and _emel > 0.8:
			_le = minf(1.0, _le + dt * 0.4)
			_korty -= dt
			if _korty <= 0.0:
				_korty = 0.42
				Beall.hang("csepp", -8.0, 0.55 + _le * 0.25)
			if _le >= 1.0:
				_vege()
	queue_redraw()

func _vege() -> void:
	await j.var_(0.9)
	kesz.emit()

func _unhandled_input(e: InputEvent) -> void:
	if not _szabad:
		return
	var hany := 2 if mod == "tej" else TOJAS.size()
	var nyom := e.is_action_pressed("ok")
	if e is InputEventMouse:
		for i in hany:
			var q := Rect2(POHAR[i], Vector2(44, 72)) if mod == "tej" else Rect2(TOJAS[i] - Vector2(30, 24), Vector2(60, 48))
			if q.has_point(e.position) and not i in _megvan:
				_hol = i
				nyom = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		var ir := -1 if e.is_action_pressed("balra") else 1
		for q in hany:
			_hol = posmod(_hol + ir, hany)
			if not _hol in _megvan:
				break
	if nyom and not _hol in _megvan:
		get_viewport().set_input_as_handled()
		_szabad = false
		if mod == "tej":
			_melyik = _hol
			j.sugo("sug_iszik")
		else:
			_eszik()

func _eszik() -> void:
	_visz = _hol
	_megvan.append(_hol)
	_p = TOJAS[_hol]
	var tw := create_tween()
	tw.tween_property(self, "_p", _p + Vector2(0, -8), 0.18)
	tw.tween_property(self, "_p", Vector2(240, 310), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tw.finished
	_visz = -1
	for i in 3:
		Beall.hang("harsanas", -15.0 - i * 3.0, 0.62 - i * 0.04)
		await j.var_(0.2)
	if _megvan.size() >= 3:
		await j.mond(null, "h_tojas", {"hol": Vector2(120, 34), "auto": 1.4})
		kesz.emit()
		return
	while _hol in _megvan:
		_hol = posmod(_hol + 1, TOJAS.size())
	_szabad = true

func _draw() -> void:
	if mod == "tej":
		draw_rect(Rect2(0, 0, 480, 270), Color(0.05, 0.05, 0.1, 0.72))
		draw_texture_rect_region(LAP, Rect2(140, 120, 200, 44), Rect2(0, 84, 200, 44))
		for i in [1, 0] if _melyik == 0 else [0, 1]:
			_pohar(i)
		return
	draw_texture(preload("res://art/fejezet1/franciasalata.png"), Vector2.ZERO)
	for i in TOJAS.size():
		if not i in _megvan:
			_tojas(TOJAS[i], i == _hol and _szabad)
		else:      # a levélen ott marad a helye
			draw_rect(Rect2(TOJAS[i] + Vector2(-9, 2), Vector2(5, 1)), Color("fff4c4"))
			draw_rect(Rect2(TOJAS[i] + Vector2(3, 5), Vector2(3, 1)), Color("fffbe6"))
	if _visz >= 0:
		_tojas(_p, false)

func _tojas(p: Vector2, fok: bool) -> void:
	draw_texture_rect_region(LAP, Rect2((p - Vector2(30, 24) - Vector2(0, 3 if fok else 0)).round(), Vector2(60, 48)), Rect2(0, 0, 60, 48))
	if fok:
		Jelzo.pont(self, p + Vector2(0, -32), true, 1.0, _t)

func _pohar(i: int) -> void:
	var p: Vector2 = POHAR[i]
	var le := 0.0
	if _melyik >= 0:
		if i == _melyik:
			p = p.lerp(Vector2(218, 74 + 26 * _emel), smoothstep(0.0, 1.0, _ki))
			le = _le
		else:
			p.x += smoothstep(0.1, 1.0, _ki) * (320.0 if i == 1 else -320.0)
	p = p.round()
	draw_texture_rect_region(LAP, Rect2(p, Vector2(44, 72)), Rect2(60, 0, 44, 72))
	var sor := 106.0 + i * 46.0
	var d := roundf(le * 50.0)
	if le < 1.0:
		draw_texture_rect_region(LAP, Rect2(p + Vector2(0, 14 + d), Vector2(44, 58 - d)), Rect2(sor, 14 + d, 44, 58 - d))
		var b := roundf(le * 3.0)
		draw_texture_rect_region(LAP, Rect2(p + Vector2(3 + b, 9 + d), Vector2(39 - b * 2, 11)), Rect2(sor + 3, 9, 39, 11))
	if _melyik < 0 and i == _hol and _szabad:
		Jelzo.pont(self, p + Vector2(22, -9), true, 1.0, _t)
