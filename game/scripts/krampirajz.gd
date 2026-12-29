class_name KrampiRajz
extends Node2D
# Anyu megkéri Bluemet, hogy rajzolja le Krampuszt, amikor már nincs meg (Virág, 2026-12-28: így volt).
# Fénykép után, zsírkrétával. Akárhogy húzza a játékos, Krampusz lesz belőle, a kertben, ahogy szeretik. Aki nem rajzol, leteszi a krétát.
# Ha a gyerekkori rajzát annak idején megmutatta, annak a hátoldalát kapja: halványan átüt a papíron, amíg Krampusz el nem fedi.

const W := 56
const H := 32
const HOL := Vector2(8, 4)
signal kesz
var _be := 0.0
var _t := 0.0
var _zar := false
var _foto: Texture2D = load("res://art/dupla/haz_krampusz.png")
var _rajz: Texture2D = load("res://art/haz/krampi_rajz.png")
var _van := PackedByteArray()
var _db := 0
var _k := Vector2(20, 12)
var _regi := Vector2(-1, -1)
var _nesz := 0.0
var _maga := 0.0      # mióta rajzol magától

static func fut(j: Jelenet) -> void:
	var n := KrampiRajz.new()
	n.position = Vector2(206, 52)
	n.z_index = 60
	n.modulate.a = 0.0
	j.ui.add_child(n)
	j.bemenet = n._bem
	Beall.hang("nesz_papir", -12.0, 1.0)
	j.sugo("sug_krampi")
	var z: int = j._sugo.z_index      # a súgó a lap fölött marad
	j._sugo.z_index = 61
	await n.kesz
	j.bemenet = Callable()
	j.sugo("")
	j._sugo.z_index = z
	Beall.krampi = n._db >= W * H * 0.4      # amit félig megcsinált, azt is kiteszik
	n.queue_free()

func _ready() -> void:
	_van.resize(W * H)

func _bem(e: InputEvent) -> void:
	if _zar or _be < 1.0:
		return
	var melle := false
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		melle = not Rect2(-12, -12, 264, 174).has_point(to_local(e.position))
	if melle or e.is_action_pressed("megse"):
		_zarul()

func _zarul() -> void:
	_zar = true
	var t := create_tween()
	t.tween_interval(0.9 if _db == W * H else 0.0)
	t.tween_callback(func(): Beall.hang("nesz_papir", -14.0, 0.9))
	t.tween_property(self, "modulate:a", 0.0, 0.4)
	t.tween_callback(kesz.emit)

func _process(dt: float) -> void:
	_t += dt
	_nesz -= dt
	queue_redraw()
	_be = move_toward(_be, 1.0, dt * 2.0)
	if _zar:
		return
	modulate.a = _be
	if _be < 1.0:
		return
	var huz := Input.is_action_pressed("ok")
	if Beall.tetlen > Beall.MAGATOL - 15.0:      # senki nem nyúl hozzá: Bluem magától rajzolni kezd, ide-oda satírozva
		_maga += dt
		huz = true
		_k = Vector2((0.5 - 0.5 * cos(_maga * 5.0)) * (W - 1), clampf(_maga * 3.2 + 1.5 * sin(_maga * 1.7), 0.0, H - 1))
	elif Beall.eger:
		var e := (to_local(get_global_mouse_position()) - HOL) / 4.0
		huz = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Rect2(-3, -3, W + 6, H + 6).has_point(e)
		_k = e.clamp(Vector2.ZERO, Vector2(W - 1, H - 1))
	else:
		_k = (_k + Vector2(Input.get_axis("balra", "jobbra"), Input.get_axis("fel", "le")) * 34.0 * dt).clamp(Vector2.ZERO, Vector2(W - 1, H - 1))
	if huz:
		_vonal(_k)
	else:
		_regi = Vector2(-1, -1)

func _vonal(c: Vector2) -> void:
	var a := _regi if _regi.x >= 0.0 else c
	var n := maxi(1, ceili(a.distance_to(c)))
	var uj := 0
	for i in n + 1:
		var q := a.lerp(c, float(i) / n).round()
		for y in range(-3, 4):
			for x in range(-3, 4):
				var v := Vector2i(q) + Vector2i(x, y)
				if x * x + y * y < 12 and v.x >= 0 and v.x < W and v.y >= 0 and v.y < H and not _van[v.y * W + v.x]:
					_van[v.y * W + v.x] = 1
					uj += 1
	_db += uj
	_regi = c
	if uj > 0 and _nesz <= 0.0:
		_nesz = 0.13
		Beall.hang("nesz_papir", -24.0, 1.5 + 0.2 * sin(_t * 7.0))
	if _db > W * H * 0.86:      # a maradékot már magától
		_van.fill(1)
		_db = W * H
		_zarul()

func _draw() -> void:
	draw_rect(Rect2(-position, Vector2(480, 270)), Color(0.04, 0.03, 0.06, 0.8))
	# a fénykép: még eleven, a kertben
	var f := Vector2(-150, 10)
	draw_rect(Rect2(f + Vector2(4, 5), Vector2(112, 124)), Color(0.02, 0.02, 0.04, 0.4))
	draw_rect(Rect2(f, Vector2(112, 124)), Color("e6dfd0"))
	draw_rect(Rect2(f + Vector2(0, 122), Vector2(112, 2)), Color("bcb2a2"))
	var k := Rect2(f + Vector2(7, 7), Vector2(98, 96))
	draw_rect(k, Color("9cb4bc"))
	draw_rect(Rect2(k.position + Vector2(0, 34), Vector2(98, 20)), Color("d8d2c0"))      # kerítés
	for x in 9:
		draw_rect(Rect2(k.position + Vector2(8 + x * 11, 34), Vector2(2, 20)), Color("a8a292"))
	draw_rect(Rect2(k.position + Vector2(0, 54), Vector2(98, 42)), Color("6c8a54"))
	draw_rect(Rect2(k.position + Vector2(0, 84), Vector2(98, 12)), Color("587644"))
	for q in [[6, 62], [17, 73], [80, 60], [88, 78], [70, 90], [30, 91]]:
		draw_rect(Rect2(k.position + Vector2(q[0], q[1]), Vector2(3, 2)), Color("84a266"))
	draw_texture_rect_region(_foto, Rect2(k.position + Vector2(1, -2), Vector2(96, 96)), Rect2(0, 0, 48, 48))
	# a papír, alatta a kréták
	var m := Vector2(W, H) * 4.0
	draw_rect(Rect2(HOL + Vector2(-2, -1), m + Vector2(10, 10)), Color(0.02, 0.02, 0.04, 0.4))
	draw_rect(Rect2(HOL - Vector2(4, 4), m + Vector2(8, 8)), Color("ece4d2"))
	draw_rect(Rect2(HOL + Vector2(-4, m.y + 3), Vector2(m.x + 8, 1)), Color("bcb2a2"))
	if Beall.rajza == 1 and Beall.rajz.size() == W * H:
		for y in H:
			for x in W:
				if Beall.rajz[y * W + W - 1 - x] != Beall.rajz[0]:
					draw_rect(Rect2(HOL + Vector2(x, y) * 4.0, Vector2(4, 4)), Color("ddd2be"))
	for y in H:
		for x in W:
			if _van[y * W + x]:
				draw_texture_rect_region(_rajz, Rect2(HOL + Vector2(x, y) * 4.0, Vector2(4, 4)), Rect2(x * 2, y * 2, 2, 2))
	if _be >= 1.0 and not _zar:      # a kréta
		var h := (HOL + _k * 4.0).round() + Vector2(2, 2)
		for i in 9:
			draw_rect(Rect2(h + Vector2(i * 2, -i * 2 - 3), Vector2(4, 4)), Color("2e2a36") if i < 2 else Color("b8443e") if i < 8 else Color("7c2c34"))
