class_name HajIdo
extends Sprite2D
# Két kor között Bluem hátulról, közelről: a hajszínei végigfutnak a haján (Virág, 2026-12-28: az időrendre „valami okos megoldás”).
# Előre a tövétől a vége felé nő, visszafelé a végétől a tövéig. Közben vele nő vagy kisebbedik a válla és a ruhája. Évszám és szöveg nincs.
# Kattintásra, gombra azonnal továbbmegy.

const LAP := preload("res://art/kozben/hatulrol.png")
# [ettől az életkortól, négy árnyalat]; a sorrend Virágé (CLAUDE.md, hajszín)
const HAJ := [[0, "6e5c3c 9a8250 c4a866 e6cf90"], [12, "4e3e2e 6e5c3c 957c52 b89c68"], [17, "6a3c24 9a5c34 c4844a e2ac6c"], [18, "3a2c22 544032 705844 8c7258"],
	[19, "6a1016 9c1a20 cc2c2c ee5a44"], [20, "3a1c1c 5a2622 783326 92442e"], [21, "2e1e18 463026 624434 7e5c46"], [22, "6e5c3c 9a8250 c4a866 e6cf90"],
	[24, "140e12 2a1a1c 422a28 624238"], [25, "6e5c3c 9a8250 c4a866 e6cf90"], [26, "3a1c1c 5a2622 783326 a04c32"], [27, "6a1c18 922c20 b8442a d86a3c"], [28, "2e1e18 463026 624434 7e5c46"],
	[29, "121018 1e1a22 2e2a36 48445a"], [32, "5a1a1a 86261e b03c26 d4603a"], [35, "121018 1e1a22 2e2a36 48445a"], [37, "2e1610 4a2218 6a3220 8a4a2c"],
	[38, "5a1a1a 86261e b03c26 d4603a"], [39, "6e5c3c 9a8250 c4a866 e6cf90"], [40, "5c1c18 8c2c1c b8482a de7440"]]
const RUHA := [[0, "5a1620 8a2430 b43a40 d45c54"], [11, "1c3a48 285464 3a7480 5c989c"], [18, "2c3450 3e4a6c 56668a 7a8cac"], [24, "4a1236 761e50 a43068 cc5484"],
	[25, "2c3450 3e4a6c 56668a 7a8cac"], [30, "2e1420 4a1c2c 6e2a3a 94444c"], [37, "24405a 34587a 4c7898 78a0b8"], [40, "2a3024 3e4632 586244 7c8660"]]

static func fut(szulo: Node, tol: int, ig: int) -> void:
	var n := HajIdo.new()
	szulo.add_child(n)
	await n._fut(tol, ig)
	n.queue_free()

static func szin(kor: int) -> String:
	var c := ""
	for s in HAJ:
		if kor >= s[0]:
			c = s[1]
	return c

var _tovabb := false
func _fut(tol: int, ig: int) -> void:
	centered = false
	texture = LAP
	region_enabled = true      # egy képernyőnyi; a lapot a shader választja
	region_rect = Rect2(0, 0, 480, 270)
	z_index = 90
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var kep := Image.create(48, 8, false, Image.FORMAT_RGB8)
	for k in 48:
		for q in 2:
			var c := ""
			for s in [HAJ, RUHA][q]:
				if k >= s[0]:
					c = s[1]
			for i in 4:
				kep.set_pixel(k, q * 4 + i, Color(c.get_slice(" ", i)))
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/hajido.gdshader")
	m.set_shader_parameter("szinek", ImageTexture.create_from_image(kep))
	m.set_shader_parameter("tol", float(tol))
	m.set_shader_parameter("ig", float(ig))
	m.set_shader_parameter("be", 0.0)
	material = m
	var h := AudioStreamPlayer.new()
	h.stream = load("res://hang/nesz_dzseki1.wav")
	h.volume_db = -20.0
	h.pitch_scale = 0.55
	add_child(h)
	h.play()
	await _megy("be", 0.0, 1.0, 0.25)
	await _megy("u", 0.0, 1.0, 0.75 + 0.022 * absf(ig - tol))
	await _megy("be", 1.0, 1.0, 0.15)
	_tovabb = false
	await Beall.kimerevit(true)      # innen vágás a következő helyre; az előző hely állóképe se villanjon vissza a haj után

func _megy(mi: String, a: float, b: float, ido: float) -> void:
	var t := 0.0
	while t < ido and not _tovabb:
		t += get_process_delta_time()
		material.set_shader_parameter(mi, lerpf(a, b, clampf(t / ido, 0.0, 1.0)))
		await get_tree().process_frame
	material.set_shader_parameter(mi, b)

func _input(e: InputEvent) -> void:
	if not e.is_echo() and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_tovabb = true
		get_viewport().set_input_as_handled()
