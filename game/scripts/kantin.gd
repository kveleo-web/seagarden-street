extends Jelenet
# Az 1. fejezet nyitánya: a multis étkező, egy esős őszi hétfő. Bluem egyedül eszik, sietve.
# Minden falatot a játékos ad (Virág, 2026-12-25). A mozdulat falatról falatra gyorsabb, és a terem
# falatonként sötétedik Bluem körül. Aki előre nyom, annak a következő falata rögtön jön.
# Szöveg nincs. Az utolsó falatnál (harsanás) az ablak.gd veszi át a képet.

# minden kép egy egész figura: tányérnál, félúton, szájnál
const KEP := [preload("res://art/kantin/bluem_ul_0.png"), preload("res://art/kantin/bluem_ul_1.png"), preload("res://art/kantin/bluem_ul_2.png")]
# falatonként: [egy mozdulat ideje, amíg rág, mielőtt a keze visszamegy]
const FALATOK := [[0.2, 0.75], [0.17, 0.6], [0.14, 0.45], [0.12, 0.33], [0.1, 0.24], [0.09, 0.2]]
const VONAL := 213.0

var sotet: ShaderMaterial
var _bluem: Sprite2D
var _tukor: ColorRect
var _tm: ShaderMaterial

func _ready() -> void:
	super._ready()
	_kep(preload("res://art/kantin/kantin_uj.png"), Vector2.ZERO)
	add_child(Hatas.uj("zapor", [Rect2(0, 64, 350, 108)], 70, [Color(0.75, 0.83, 0.92, 0.32), Color(0.85, 0.9, 0.97, 0.22)]))
	legkor({"sotet": 0.0, "kod": Vector2(120, 168), "kod_ero": 0.8, "kod_szin": Color(0.5, 0.58, 0.72)}, 352.0, 0)
	_osztas()
	var s := ColorRect.new()
	s.size = Vector2(480, 270)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sotet = ShaderMaterial.new()
	sotet.shader = load("res://shaders/sotet.gdshader")
	s.material = sotet
	add_child(s)
	_lampafeny()
	_bluem = _kep(KEP[0], Vector2(180, 150))
	_kep(preload("res://art/kantin/kantin_asztal.png"), Vector2.ZERO)
	_tukor = ColorRect.new()
	_tukor.position = Vector2(0, VONAL)
	_tukor.size = Vector2(480, 270.0 - VONAL)
	_tukor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tm = ShaderMaterial.new()
	_tm.shader = load("res://shaders/tukor.gdshader")
	_tm.set_shader_parameter("vonal", VONAL)
	_tm.set_shader_parameter("hatar", 0.0)
	_tm.set_shader_parameter("ero", 0.5)
	_tukor.material = _tm
	add_child(_tukor)
	_run()

func _process(dt: float) -> void:
	super._process(dt)
	# közelítéskor a tükörvonal együtt mozog a képpel
	_tm.set_shader_parameter("vonal", roundf(position.y + VONAL * scale.y))
	_tm.set_shader_parameter("mely", 57.0 * scale.y)

func _kep(t: Texture2D, p: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = t
	s.centered = false
	s.position = p
	add_child(s)
	return s

# az ablakosztás és a lámpák az eső előtt
func _osztas() -> void:
	var o := Node2D.new()
	var kep: Texture2D = load("res://art/kantin/kantin_uj.png")
	o.draw.connect(func():
		for x in [0, 70, 140, 210, 280]:
			o.draw_texture_rect_region(kep, Rect2(x, 64, 4, 110), Rect2(x, 64, 4, 110))
		o.draw_texture_rect_region(kep, Rect2(0, 92, 350, 2), Rect2(0, 92, 350, 2))
		for x in [36, 106, 246, 316]:
			o.draw_texture_rect_region(kep, Rect2(x, 64, 1, 14), Rect2(x, 64, 1, 14))
			o.draw_texture_rect_region(kep, Rect2(x - 9, 78, 19, 11), Rect2(x - 9, 78, 19, 11)))
	add_child(o)

# meleg fény Bluem lámpája alatt, lapos, egymásba ülő sávokban
func _lampafeny() -> void:
	var o := Node2D.new()
	o.draw.connect(func():
		for i in 3:
			var f := 9.0 + i * 3.0
			var l := 30.0 + i * 11.0
			var y := 89.0
			while y < 212.0:
				var w := roundf(lerpf(f, l, (y - 89.0) / 123.0))
				o.draw_rect(Rect2(246.0 - w, y, w * 2.0 + 1.0, 1), Color(1.0, 0.76, 0.45, 0.055))
				y += 1.0)
	add_child(o)

# egy nyomás előre is eltárolódik, így lehet kapkodni
var _kert := false
var _figyel := false

func _input(e: InputEvent) -> void:
	if _figyel and not e.is_echo() and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_kert = true
		get_viewport().set_input_as_handled()

func _run() -> void:
	await var_(1.4)
	_figyel = true
	sugo("sug_falat")
	for i in FALATOK.size():
		while not _kert:
			await get_tree().process_frame
		_kert = false
		if i == 0:
			sugo("")
		var f: Array = FALATOK[i]
		var lep := 0.52 / FALATOK.size()
		create_tween().tween_method(func(v: float): sotet.set_shader_parameter("mennyi", v), i * lep, (i + 1) * lep, 0.7)
		_bluem.texture = KEP[1]
		await var_(f[0])
		_bluem.texture = KEP[2]
		if i == FALATOK.size() - 1:
			_figyel = false
			await var_(0.25)
			vege.emit(null)
			return
		await var_(f[1])
		_bluem.texture = KEP[1]
		await var_(f[0])
		_bluem.texture = KEP[0]
		await var_(0.08)
