extends Jelenet
# Intermezzo: a badacsonyi halasbódé, 1987. Bluem négyéves. Nagyi kis falatokat szed ki a halból, hogy ne legyen
# benne szálka; a szemből sütő napban mindenki sötét alak, fénycsíkkal a szélén (Virág, 2026-12-25). Anyu és apu arrébb vitatkoznak: Bluem egy-egy szót ért.
# Falatonként sűrűsödik a vita, és lejjebb megy a nap. Nincs választás, és senki nem magyaráz meg semmit.

const FALAT := [Vector2(174, 116), Vector2(236, 120), Vector2(198, 104), Vector2(214, 134), Vector2(186, 130)]
const HELY := Vector2(206, 206)
var bluem: AnimatedSprite2D
var nagyi: AnimatedSprite2D
var papa: AnimatedSprite2D
var anyu: AnimatedSprite2D
var apu: AnimatedSprite2D
var _este: CanvasModulate
var _viz: Node2D
var _kozel: Node2D
var _t := 0.0
var _hal: Texture2D = load("res://art/intermezzo/hal_papiron.png")
var _ettem := 0
var _falat := Vector2.ZERO
var _van := false
var _lehet := false
var _uborka := false
var _ellenfeny: Array = []
const NAP_X := 168.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/intermezzo/halasbode.png"))
	_viz = Node2D.new()
	_viz.z_index = -9
	_viz.draw.connect(_viz_rajz)
	add_child(_viz)
	papa = figura("papa_nyar", 158, 210)
	nagyi = figura("nagyi_nyar", 194, 211)
	bluem = figura("bluem", 226, 213, true)
	apu = figura("apu_nyar", 296, 209)
	anyu = figura("anyu_nyar", 324, 209, true)
	for f in [papa, nagyi, bluem, apu, anyu]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/ellenfeny.gdshader")
		f.material = m
		_ellenfeny.append(f)
	_este = CanvasModulate.new()
	_este.color = Color(1.0, 0.97, 0.92)
	add_child(_este)
	_kozel = Node2D.new()
	_kozel.modulate.a = 0.0
	_kozel.draw.connect(_kozel_rajz)
	ui.add_child(_kozel)
	ui.move_child(_kozel, 0)
	_fut()

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	for f in _ellenfeny:
		f.material.set_shader_parameter("jobbrol", 1.0 if f.position.x < NAP_X else -1.0)
		f.material.set_shader_parameter("ero", _este.color.g)
	_viz.queue_redraw()
	_kozel.queue_redraw()

# csillogás a nap útján
func _viz_rajz() -> void:
	for i in 26:
		var fel := fposmod(_t * 0.35 + i * 0.381, 1.0)
		var y := 142 + (i * 7) % 42
		var x := 168.0 + sin(i * 2.4) * (8.0 + (y - 140) * 0.55)
		if fel < 0.55:
			_viz.draw_rect(Rect2(roundf(x), y, 3 + i % 5, 1), Color("ffffff" if i % 3 else "f8d88a"))

func _kozel_rajz() -> void:
	_kozel.draw_texture(_hal, Vector2.ZERO)
	# ahonnan nagyi már kivett egy falatot
	for i in _ettem + (1 if _van else 0):
		if i < FALAT.size():
			_darab(FALAT[i], Color("d8c596"), Color("b8a172"))
	if _van:
		_darab(_falat + Vector2(1, 2), Color("b8a172"), Color("b8a172"))
		_darab(_falat, Color("ffffff"), Color("d8c596"))
	if _uborka:
		# a félbevágott uborka helye üres
		_kozel.draw_rect(Rect2(254, 194, 96, 26), Color("fffbe6"))

func _darab(p: Vector2, c: Color, a: Color) -> void:
	for s in [[-4, -5, 9], [-3, -8, 16], [-2, -9, 19], [-1, -10, 20], [0, -9, 20], [1, -10, 19], [2, -8, 17], [3, -7, 13], [4, -4, 8]]:
		_kozel.draw_rect(Rect2(p.round() + Vector2(s[1], s[0]), Vector2(s[2], 1)), c if s[0] < 3 else a)
	for x in [-5, 0, 5]:
		_kozel.draw_rect(Rect2(p.round() + Vector2(x, -2), Vector2(1, 4)), a)

func _unhandled_input(e: InputEvent) -> void:
	if _lehet and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_lehet = false
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(e)

func _fut() -> void:
	Beall.hatterhang("plaza", -26.0)
	await var_(2.2)
	nagyi.play("nyul")
	await var_(1.2)
	bluem.play("nyul")
	await var_(1.0)
	allj(nagyi)
	allj(bluem)
	await mond(apu, "i_v1", {"auto": 0.8})
	await var_(0.5)
	create_tween().tween_property(_kozel, "modulate:a", 1.0, 0.6)
	await var_(1.0)
	_vita()
	for i in FALAT.size():
		# nagyi kiszed egy falatot, és odateszi elé
		_falat = FALAT[i]
		_van = true
		var tw := create_tween()
		tw.tween_property(self, "_falat", HELY, 0.9).set_trans(Tween.TRANS_SINE)
		await tw.finished
		sugo("sug_hal" if i < 2 else "")
		_lehet = true
		while _lehet:
			await get_tree().process_frame
		_van = false
		_ettem += 1
		Beall.hang("betu", -8.0, 0.6)
		create_tween().tween_property(_kozel, "self_modulate", Color(1.0 - _ettem * 0.03, 0.96 - _ettem * 0.06, 0.94 - _ettem * 0.07), 0.8)
		await var_(0.7)
	sugo("")
	_uborka = true
	Beall.hang("harsanas", -3.0)
	await var_(1.0)
	_vitanak_vege = true
	_este.color = Color(0.86, 0.66, 0.66)
	apu.position.x = 350
	apu.set_meta("hol", apu.position)
	apu.flip_h = false
	anyu.flip_h = true
	create_tween().tween_property(_kozel, "modulate:a", 0.0, 0.8)
	await var_(2.4)
	await mond(apu, "i_v4", {"auto": 0.9})
	anyu.flip_h = false
	await var_(0.6)
	anyu.flip_h = true
	await setal(apu, 392, 26)
	nagyi.play("nyul")
	await var_(1.6)
	allj(nagyi)
	create_tween().tween_property(_este, "color", Color(0.5, 0.38, 0.5), 2.6)
	await var_(1.8)
	Beall.hatterhang("", 0)
	Beall.hang("ding", -4.0)
	await var_(0.8)
	vege.emit(null)

var _vitanak_vege := false
# a hangjuk fölülről jön be, egyre sűrűbben
func _vita() -> void:
	var i := 0
	while not _vitanak_vege:
		await var_(maxf(0.4, 2.6 - _ettem * 0.5))
		if _vitanak_vege or _ettem >= FALAT.size():
			return
		await mond(null, ["i_v1", "i_v2", "i_v1", "i_v3"][i % 4], {"hol": Vector2(330 if i % 2 else 160, 34), "auto": 0.7})
		i += 1
