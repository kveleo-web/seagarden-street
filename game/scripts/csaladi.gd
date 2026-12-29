class_name Csaladi
extends Node2D
# Terrence anyukájának családi fotói közelről (Virág, 2026-12-28). A kép mindig úgy indul, ahogy készült: átlagos arc.
# Ha Bluem nézi, a figyelme lépésről lépésre fölnagyítja a saját vonásait; ha elnéz róla, visszahúzódnak. Ha Terrence nézi, a kép marad, ami.
# Hogy ki nézi, az üvegen tükröződő alakból látszik. Senki nem mondja ki. A képek: tools/csaladi.py.

const KEP := preload("res://art/fejezet3/csaladi.png")
const TUKOR := preload("res://art/fejezet3/csaladi_tukor.png")
const M := Vector2(264, 172)
const P := Vector2(108, 40)
var terrence := false
var kepek: Array = []
var _i := 0
var _t := 0.0
var _be := 0.0
var _n := 0.0      # mennyire nagyította föl, 0–4
var _zar := false
signal kesz

static func fut(j: Jelenet, terri: bool, k: Array) -> void:
	var n := Csaladi.new()
	n.terrence = terri
	n.kepek = k
	n.z_index = 60
	j.ui.add_child(n)
	j.bemenet = n._bem
	await n.kesz
	j.bemenet = Callable()
	n.queue_free()

func _bem(e: InputEvent) -> void:
	if _zar or _t < 0.6:
		return
	if e.is_action_pressed("megse") or e.is_action_pressed("vissza"):
		_zarul()
	elif e.is_action_pressed("ok") or e.is_action_pressed("jobbra") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		_kov()

func _kov() -> void:
	if _i + 1 < kepek.size():
		_i += 1
		_t = 0.0
		_n = 0.0
		Beall.hang("nesz_papir", -18.0, 1.1)
	else:
		_zarul()

func _zarul() -> void:
	_zar = true
	var t := create_tween()
	t.tween_interval(0.0 if terrence else 0.7)
	t.tween_property(self, "modulate:a", 0.0, 0.35)
	t.tween_callback(kesz.emit)

func _process(dt: float) -> void:
	_be = move_toward(_be, 1.0, dt * 3.0)
	_t += dt
	if _t > (3.4 if terrence else 9.0) and not _zar:      # ha senki nem nyúl hozzá, magától lapoz
		_kov()
	if not terrence:      # képről képre hamarabb
		if _zar:
			_n = maxf(0.0, _n - dt * 10.0)
		elif _t > 1.2 / (1 + _i):
			_n = minf(4.0, _n + dt * (1.0 + _i * 0.35 + (0.8 if kepek.size() == 1 else 0.0)))
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.04, 0.03, 0.06, 0.8 * _be))
	for q in [[13, "3a261a"], [12, "6e4a30"], [11, "8a5f3e"], [5, "4a3020"], [4, "d8ccbe"]]:
		draw_rect(Rect2(P - Vector2(q[0], q[0]), M + Vector2(q[0], q[0]) * 2.0), Color(Color(q[1]), _be))
	draw_rect(Rect2(P - Vector2(12, 12), Vector2(M.x + 24, 1)), Color(Color("b98a5c"), _be))
	var y: float = kepek[_i] * M.y
	var k := int(_n)
	var a := smoothstep(0.55, 1.0, _n - k)
	draw_texture_rect_region(KEP, Rect2(P, M), Rect2(M.x * k, y, M.x, M.y), Color(1, 1, 1, _be))
	if a > 0.0:
		draw_texture_rect_region(KEP, Rect2(P, M), Rect2(M.x * (k + 1), y, M.x, M.y), Color(1, 1, 1, _be * a))
	draw_texture_rect_region(TUKOR, Rect2(P, M), Rect2(M.x if terrence else 0.0, 0, M.x, M.y), Color(0.84, 0.92, 1.0, 0.2 * _be))
	for i in 3:      # az üveg csillogása
		Kocka.sokszog(self, PackedVector2Array([P + Vector2(200 + i * 14, 0), P + Vector2(206 + i * 14, 0), P + Vector2(150 + i * 14, 56), P + Vector2(144 + i * 14, 56)]), Color(1, 1, 1, 0.05 * _be))
	if not terrence and kepek.size() > 1:      # amit akkor az anyukája mondott; ha Terrence nézi, ez nincs ott
		var sz := Beall.t("cs_m%d" % kepek[_i])
		var k_ := clampf((_t - 0.9) * 3.0, 0.0, 1.0)
		var sor := sz.split("\n")
		for i in sor.size():
			Iras.rajzol(self, sor[i], Vector2(240 - Iras.szeles(sor[i]) / 2, 231 + i * 13), Color(0.94, 0.9, 0.82, k_), 1, Color(0.05, 0.04, 0.06, k_))
