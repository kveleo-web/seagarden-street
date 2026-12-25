class_name Uborka
extends Node2D
# Anyu uborkasalátája a konyhaasztalon, felülről. Bluem a villával tologatja a szeleteket: egymást is lökik.
# Space: megeszi, ami a villánál van. Amit kirakott, úgy marad, ha visszajön ide. Nincs cél, nincs számláló.

signal _vege
const KOZEP := Vector2(240, 140)
const SUGAR := Vector2(112, 72)
const R := 13.0
static var _szeletek: Array = []      # [{p, m}] a tányéron maradt szeletek, a fejezet végéig

var _bg: Texture2D
var _villa := Vector2(240, 214)
var _a := 0.0
var _kesz := false

static func nyit(jel: Jelenet) -> void:
	var u := Uborka.new()
	jel.ui.add_child(u)
	jel.sugo("sug_uborka")
	await u._vege
	jel.sugo("")
	var tw := u.create_tween()
	tw.tween_property(u, "_a", 0.0, 0.35)
	await tw.finished
	u.queue_free()

func _ready() -> void:
	z_index = -1
	_bg = load("res://art/fejezet1/uborka_tal.png")
	if _szeletek.is_empty():
		var r := RandomNumberGenerator.new()
		r.seed = 1988
		for i in 17:
			var sz := r.randf() * TAU
			var t := sqrt(r.randf()) * 0.8
			_szeletek.append({"p": KOZEP + Vector2(cos(sz), sin(sz)) * SUGAR * t, "m": r.randi() % 4})
		for i in 40:
			_rendez()
	create_tween().tween_property(self, "_a", 1.0, 0.35)

# a szeletek nem csúsznak egymásba (egy kicsit fedhetik egymást), és nem mennek le a tányérról
func _rendez() -> void:
	for i in _szeletek.size():
		for q in range(i + 1, _szeletek.size()):
			var d: Vector2 = _szeletek[q].p - _szeletek[i].p
			var l := d.length()
			if l < R * 1.7:
				var n := d / l if l > 0.1 else Vector2(1, 0)
				_szeletek[i].p -= n * (R * 1.7 - l) * 0.5
				_szeletek[q].p += n * (R * 1.7 - l) * 0.5
	for s in _szeletek:
		var k: Vector2 = (s.p - KOZEP) / SUGAR
		if k.length() > 1.0:
			s.p = KOZEP + k.normalized() * SUGAR

func _process(dt: float) -> void:
	if not _kesz and _a > 0.9:
		var ir := Input.get_vector("balra", "jobbra", "fel", "le")
		if ir.length() > 0.2:
			_villa += ir * 100.0 * dt
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and (Time.get_ticks_msec() - _le_ido > 260 or get_viewport().get_mouse_position().distance_to(_le_hol) > 6.0):
			_villa = _villa.move_toward(get_viewport().get_mouse_position(), 320.0 * dt)
		_villa = _villa.clamp(Vector2(110, 60), Vector2(370, 226))
		for s in _szeletek:
			var d: Vector2 = s.p - _villa
			if d.length() < R + 4.0:
				s.p = _villa + (d.normalized() if d.length() > 0.1 else Vector2(0, -1)) * (R + 4.0)
		for i in 3:
			_rendez()
	modulate.a = _a
	queue_redraw()

var _le_ido := 0
var _le_hol := Vector2.ZERO
func _unhandled_input(e: InputEvent) -> void:
	if _kesz or _a < 0.9:
		return
	# egérrel: húzva tologat, egy rövid kattintás a szeletre megeszi, jobb gomb: elég
	var katt := false
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			_zar()
			get_viewport().set_input_as_handled()
			return
		if e.button_index != MOUSE_BUTTON_LEFT:
			return
		if e.pressed:
			_le_ido = Time.get_ticks_msec()
			_le_hol = e.position
			return
		if Time.get_ticks_msec() - _le_ido > 260 or e.position.distance_to(_le_hol) > 6.0:
			return
		katt = true
	if e.is_action_pressed("ok") or katt:
		var legj := -1
		var ld := 26.0
		for i in _szeletek.size():
			var d: float = _szeletek[i].p.distance_to(_le_hol if katt else _villa)
			if d < ld:
				ld = d
				legj = i
		if legj >= 0:
			_szeletek.remove_at(legj)
			Beall.hang("harsanas", -16.0, randf_range(1.1, 1.3))
			if _szeletek.is_empty():
				_zar()
	elif e.is_action_pressed("megse"):
		_zar()
	else:
		return
	get_viewport().set_input_as_handled()

func _zar() -> void:
	_kesz = true
	_vege.emit()

func _sor(p: Vector2, r: float, lapos: float, c: Color) -> void:
	var h := int(r * lapos)
	for y in range(-h, h + 1):
		var w := roundf(sqrt(maxf(0.0, 1.0 - pow(float(y) / (h + 0.5), 2.0))) * r)
		draw_rect(Rect2(roundf(p.x) - w, roundf(p.y) + y, w * 2.0 + 1.0, 1), c)

func _draw() -> void:
	draw_texture(_bg, Vector2.ZERO)
	for s in _szeletek:
		var p: Vector2 = s.p
		_sor(p + Vector2(2, 3), R, 0.8, Color("a1ada6"))
		_sor(p, R, 0.8, Color("2c6638"))
		_sor(p + Vector2(-1, -1), R - 1.0, 0.8, Color("3f7e44"))
		_sor(p, R - 2.0, 0.8, Color("d8e8c4"))
		_sor(p + Vector2(-1, -1), R - 5.0, 0.8, Color("f0eeb8"))
		# magok: négyféle elrendezés
		for i in 6:
			var a: float = i * TAU / 6.0 + s.m * 0.4
			draw_rect(Rect2((p + Vector2(cos(a) * 5.0, sin(a) * 3.8)).round(), Vector2(2, 1)), Color("7a8c5a") if (i + s.m) % 3 else Color("fffbe6"))
		if s.m % 2 == 0:
			draw_rect(Rect2((p + Vector2(-6, -6)).round(), Vector2(4, 1)), Color("ffffff"))
	# villa: négy ág, nyél lefelé
	var v := _villa.round()
	for x in [-6, -2, 2, 6]:
		draw_rect(Rect2(v + Vector2(x, -4), Vector2(2, 16)), Color("b2b2bc"))
		draw_rect(Rect2(v + Vector2(x + 1, -4), Vector2(1, 16)), Color("7c8094"))
	draw_rect(Rect2(v + Vector2(-6, 12), Vector2(14, 5)), Color("b2b2bc"))
	draw_rect(Rect2(v + Vector2(-4, 17), Vector2(10, 3)), Color("7c8094"))
	draw_rect(Rect2(v + Vector2(-1, 20), Vector2(5, 160)), Color("b2b2bc"))
	draw_rect(Rect2(v + Vector2(3, 20), Vector2(1, 160)), Color("4a4e62"))
