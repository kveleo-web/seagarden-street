class_name LevelOlvas
extends Node2D
# Valami, amit Bluem kézbe vesz és elolvas: nagyi kekszesdobozában Käthe levele (hazateres.gd), a gépén Terrence régi blogja (lakas.gd).
# Virág, 2026-12-27: a levél nem olvasható végig, és sosem derül ki, kit szerettek jobban. Itt sem mondja ki semmi.
# lapok: [{"kep": Texture2D, "p": Vector2, "sav": [y, magasság], "sorok": [kulcs, …]}]; sorok nélkül csak nézi.

var lapok: Array = []
var kepernyo := false      # nem papír, hanem monitor
var _l := 0
var _s := 0
var _be := 0.0
var _all := 0.0
var _zar := false
signal kesz
static var most: LevelOlvas      # a nyitott lap
var sotet := false      # valaki lekapcsolta a monitort

static func fut(j: Jelenet, l: Array, monitor := false) -> void:
	var n := LevelOlvas.new()
	n.lapok = l
	n.kepernyo = monitor
	n.z_index = 60
	j.ui.add_child(n)
	most = n
	j.bemenet = n._bem
	await n.kesz
	j.bemenet = Callable()
	most = null
	n.queue_free()

func _bem(e: InputEvent) -> void:
	if _zar or _all < 0.35:
		return
	if e.is_action_pressed("vissza") or e.is_action_pressed("megse"):
		_zarul()
	elif e.is_action_pressed("fel") and _s > 0:
		_s -= 1
		_all = 0.2
	elif e.is_action_pressed("ok") or e.is_action_pressed("le") or e.is_action_pressed("jobbra") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		_all = 0.0
		if _s + 1 < lapok[_l].get("sorok", []).size():
			_s += 1
		elif _l + 1 < lapok.size():
			_l += 1
			_s = 0
			_be = 0.0
			Beall.hang("kattan" if kepernyo else "nesz_papir", -14.0, 1.0)
		else:
			_zarul()

func kikapcsol() -> void:
	if _zar:
		return
	_zar = true
	sotet = true
	Beall.hang("kattan", -8.0, 0.7)
	await get_tree().create_timer(0.9, false).timeout
	_zarul()

func _zarul() -> void:
	_zar = true
	Beall.hang("kattan" if kepernyo else "nesz_papir", -16.0, 0.9)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.35)
	t.tween_callback(kesz.emit)

func _process(dt: float) -> void:
	_be = move_toward(_be, 1.0, dt * 3.0)
	_all += dt
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.04, 0.03, 0.06, 0.82 * (_be if _l == 0 else 1.0)))
	var l: Dictionary = lapok[_l]
	var e := 1.0 - pow(1.0 - _be, 3.0)
	var p: Vector2 = l.p + Vector2(0, roundf((1.0 - e) * (0.0 if kepernyo else 26.0)))
	var m: Vector2 = l.kep.get_size()
	if not kepernyo and _l > 0:
		draw_rect(Rect2(p + Vector2(4, 5), m), Color(0.02, 0.02, 0.04, 0.35 * e))
	draw_texture(l.kep, p, Color(1, 1, 1, e))
	if l.has("rajz"):
		l.rajz.call(self, p)
	if sotet:
		draw_rect(Rect2(p, m), Color("0c0c14"))
		draw_rect(Rect2(p, Vector2(m.x, 1)), Color("2a2c3c"))
	var sorok: Array = l.get("sorok", [])
	if sorok.is_empty():
		return
	if l.has("sav"):      # amelyik sornál tart, az a világos
		var sav: Array = l.sav[_s]
		for r in [Rect2(p, Vector2(m.x, sav[0])), Rect2(p + Vector2(0, sav[0] + sav[1]), Vector2(m.x, m.y - sav[0] - sav[1]))]:
			if r.size.y > 0.0:
				draw_rect(r, Color(0.05, 0.04, 0.08, 0.42 * e))
	var a := clampf(_all * 4.0, 0.0, 1.0) * e
	var t := [""]
	for sz in Beall.t(sorok[_s]).split(" "):
		if t[-1] != "" and Iras.szeles(t[-1] + " " + sz) > 420:
			t.append(sz)
		else:
			t[-1] = (t[-1] + " " + sz).strip_edges()
	for i in t.size():
		Iras.rajzol(self, t[i], Vector2(240 - Iras.szeles(t[i]) / 2, 244 - (t.size() - 1) * 6 + i * 13), Color(0.94, 0.9, 0.82, a), 1, Color(0.05, 0.04, 0.06, a))
