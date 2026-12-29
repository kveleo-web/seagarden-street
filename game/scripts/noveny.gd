class_name Noveny
extends Node2D
# Két hét Bluem polcán (Virág, 2026-12-28): a kapott növény elszárad a krémek és parfümök közt. Naponta kerül oda valami új, a növényhez senki nem ér.
# Két évvel később egy kaktusz jön (kaktusz = true): annak öt hete van, a cserepe ecsettartó lesz, és már senki nem telefonál.
# Az elsőnél telefonál Terrence anyukája. Kiírva semmi nincs. Gombra a következő nap jön, magától is halad. Képek: tools/panel.py.

const POLC := preload("res://art/panel/polc.png")
const KEP := preload("res://art/panel/noveny.png")
const UVEG := preload("res://art/panel/uvegek.png")
# [melyik, x]: ebben a sorrendben kerülnek oda
const SOR := [[2, 96], [0, 58], [4, 372], [6, 142], [1, 420], [3, 330], [7, 20], [8, 172], [5, 300], [9, 214], [0, 456], [6, 396], [2, 350]]
const NAPOK := 14
const KAKT := preload("res://art/panel/kaktusz.png")
var kaktusz := false
var _nap := 0
var _u := 0.0
var _be := 0.0
var _sor := -1
var _st := 0.0
var _zar := false
signal kesz

static func fut(j: Jelenet, kakt := false) -> void:
	var n := Noveny.new()
	n.kaktusz = kakt
	n.z_index = 60
	j.ui.add_child(n)
	j.bemenet = n._bem
	await n.kesz
	j.bemenet = Callable()
	n.queue_free()

func _bem(e: InputEvent) -> void:
	if _zar or _be < 1.0:
		return
	if e.is_action_pressed("ok") or e.is_action_pressed("jobbra") or e.is_action_pressed("megse") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		if _nap < NAPOK:
			_u = maxf(_u, 1.0)
		elif _st > 0.5:
			_st = 99.0

func _process(dt: float) -> void:
	_be = move_toward(_be, 1.0, dt * 1.6)
	if _be >= 1.0 and not _zar:
		if _nap < NAPOK:
			_u += dt / (0.62 if kaktusz else 1.15)
			if _u >= 1.0:
				_u = 0.0
				_nap += 1
				if _nap <= SOR.size() and not kaktusz:
					Beall.hang("koppan", -17.0, 1.5 + (_nap % 4) * 0.2)
				if _nap == NAPOK:
					_telefon()
		else:
			_st += dt
	queue_redraw()

func _telefon() -> void:
	await get_tree().create_timer(1.6, false).timeout
	if kaktusz:
		await get_tree().create_timer(1.2, false).timeout
		_ki()
		return
	Beall.hang("ertesites", -10.0)
	await get_tree().create_timer(1.4, false).timeout
	for i in 4:
		_sor = i
		_st = 0.0
		while _st < 1.5 + (0.9 if i == 2 else 0.0):
			await get_tree().process_frame
	_ki()

func _ki() -> void:
	_zar = true
	await create_tween().tween_property(self, "modulate:a", 0.0, 0.8).finished
	kesz.emit()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.03, 0.03, 0.05, _be))
	var c := Color(1, 1, 1, _be)
	draw_texture(POLC, Vector2.ZERO, c)
	for i in (SOR.size() if kaktusz else mini(_nap, SOR.size())):
		if SOR[i][1] < 200 or SOR[i][1] > 280:
			_uveg(i, c)
	# a növényt lassan odébb tolják
	var x := 240.0 + minf(_nap, 9) * 2.0
	var al := clampi(int(_nap / 3.0), 0, 4)
	if kaktusz:
		draw_texture_rect_region(KAKT, Rect2(roundf(x) - 45, 97, 90, 110), Rect2((4 if _nap >= 12 else mini(3, int(_nap / 3.0))) * 90, 0, 90, 110), c)
	else:
		draw_texture_rect_region(KEP, Rect2(roundf(x) - 65, 57, 130, 150), Rect2(al * 130, 0, 130, 150), c)
	for i in (SOR.size() if kaktusz else mini(_nap, SOR.size())):
		if SOR[i][1] >= 200 and SOR[i][1] <= 280:
			_uveg(i, c)
	if _nap < NAPOK:      # estére sötét lesz
		var e := smoothstep(0.55, 0.85, _u) * (1.0 - smoothstep(0.93, 1.0, _u))
		draw_rect(Rect2(0, 0, 480, 270), Color(0.05, 0.05, 0.16, 0.62 * e))
	if _sor >= 0:
		var s := Beall.t("pn_v%d" % (_sor + 1))
		var a := clampf(_st * 4.0, 0.0, 1.0)
		Iras.rajzol(self, s, Vector2(240 - Iras.szeles(s) / 2, 244), Color(1.0, 0.86, 0.6, a) if _sor % 2 == 0 else Color(0.94, 0.9, 0.82, a), 1, Color(0.05, 0.04, 0.06, a))

func _uveg(i: int, c: Color) -> void:
	var esik := 0.0
	if i == _nap - 1 and not kaktusz:
		esik = roundf(maxf(0.0, 1.0 - _u * 7.0) * 10.0)
	draw_texture_rect_region(UVEG, Rect2(SOR[i][1] - 22, 127 - esik, 44, 80), Rect2(SOR[i][0] * 44, 0, 44, 80), c)
