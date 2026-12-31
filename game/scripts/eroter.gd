class_name Eroter
extends CanvasLayer
# Ha szörnyalak vagy démonná nőtt árnyék van a képen (Virág, 2026-12-27): alig hallható dübörgés, fülledt nyomás, rezgő neonköd
# és ritka, egy-két képpontos csúszás. Az alakkal együtt jön, és elmúlik, ahogy az visszahúzódik. A feliratokhoz nem ér.

const HANG := -13.0
var forras: Array = []
var ero := 0.0
var _t := 0.0
var _rez := 0.0
var _kov := 1.5
var _csusz := 0.0
var _lap: ColorRect
var _hang: AudioStreamPlayer
var _fesz: AudioStreamPlayer      # nagyfeszültség: ami tompán feszíti a fejét (tools/feszultseg_hang.py)

# A morajlás él (Virág, 2026-12-28: „titokzatos, távoli erő”): hullámokban jön, néha egészen elhallgat, és sosem ugyanúgy.
# Időnként búg egyet, megreccsen, és sistergésbe fullad (tools/eroter_hang.py).
var _hullam := 0.4
var _hcel := 1.0
var _hido := 4.0
var _mely := 1.0
var _esemeny := 5.0
var _lanc: Array = []
func _morajlik(dt: float) -> void:
	_hido -= dt
	if _hido < 0.0:
		_hido = randf_range(3.0, 11.0)
		_hcel = 0.0 if randf() < 0.22 else randf_range(0.35, 1.25)      # van, hogy egyszerűen nincs ott
		_mely = randf_range(0.8, 1.06)
	_hullam = move_toward(_hullam, _hcel, dt * 0.22)
	_hang.pitch_scale = move_toward(_hang.pitch_scale, _mely, dt * 0.025)
	_esemeny -= dt
	if _esemeny > 0.0 or ero < 0.25:
		return
	if _lanc.is_empty():
		_lanc = [["bzz", "shh"], ["brrt"], ["bzz", "brrt", "shh"], ["shh"], ["brrt", "bzz"], ["bzz"]].pick_random().duplicate()
	var e: String = _lanc.pop_front()
	var tavol := randf_range(0.0, 7.0)      # hol közelebbről, hol messziről
	Beall.hang("ero_" + e, linear_to_db(maxf(0.001, minf(ero, 1.8) * minf(Beall.nyomas(), 1.8))) - {"bzz": 17.0, "brrt": 19.0, "shh": 20.0}[e] - tavol, randf_range(0.82, 1.1))
	if _lanc.is_empty():
		_esemeny = randf_range(7.0, 21.0)
	else:
		_esemeny = {"bzz": 2.3, "brrt": 0.7, "shh": 3.0}[e] * randf_range(0.8, 1.3)

func _ready() -> void:
	layer = 5      # a jelenet fölött, a feliratok (10) alatt
	_lap = ColorRect.new()
	_lap.size = Vector2(480, 270)
	_lap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lap.material = ShaderMaterial.new()
	_lap.material.shader = load("res://shaders/eroter.gdshader")
	_lap.visible = false
	add_child(_lap)

func _mennyi(f) -> float:
	if not is_instance_valid(f) or not f.is_inside_tree() or not f.is_visible_in_tree():
		return 0.0
	if f.has_meta("szorny"):      # a jelenet mondja meg, mennyire szörny még
		return f.get_meta("szorny")
	if f is AnimatedSprite2D:
		if not f.sprite_frames.resource_path.ends_with("_arny.tres"):
			return 0.0      # már ember
		return f.modulate.a * (1.0 - f.frame / 11.0 if f.animation == "emberre" else 1.0)
	var s = f.material.get_shader_parameter("suru")
	return f.material.get_shader_parameter("demon") * f.modulate.a * minf(1.0, s if s != null else 1.0)

func _process(dt: float) -> void:
	var cel := 0.0
	for f in forras:
		cel = maxf(cel, _mennyi(f))
	cel *= 1.0 - 0.8 * Beall.burok      # a fülhallgató alatt alig éri el
	ero = move_toward(ero, cel, dt * (0.7 if cel > ero else 0.9))
	_lap.visible = ero > 0.01
	if not _lap.visible:
		if _hang and _hang.playing:
			_hang.stop()
			_fesz.stop()
		return
	if _hang == null:
		_hang = Beall.hurok(self, "eroter")
		_fesz = Beall.hurok(self, "feszultseg")
	elif not _hang.playing:
		_hang.play()
		_fesz.play()
	var ny := Beall.nyomas()      # a hangulat beállítása
	_morajlik(dt)
	_hang.volume_db = linear_to_db(maxf(0.0001, ero * _hullam * minf(ny, 1.8))) + HANG
	_fesz.volume_db = linear_to_db(maxf(0.0001, pow(minf(ero, 2.4) / 1.6, 1.4) * (0.35 + 0.65 * _hullam) * minf(ny, 1.8))) - 13.0      # későn jön, és akkor nagyon
	_fesz.pitch_scale = 0.94 + 0.05 * minf(ero, 2.4)
	_t += dt
	_rez -= dt
	if _rez <= 0.0 and ero > 0.35 and ny > 0.0:      # a morajlást a tenyere előbb érzi, mint a füle
		_rez = 0.4
		Beall.rezeg(0.0, minf(0.22, ero * _hullam * 0.12), 0.38)
	_kov -= dt
	_csusz -= dt
	if _kov < 0.0:
		_kov = randf_range(1.3, 3.4) / ny
		_csusz = randf_range(0.05, 0.1) * maxf(1.0, ny * 0.8) if Beall.hangulat > 0 else 0.0
		_lap.material.set_shader_parameter("sav", Vector2(randi_range(20, 220), randi_range(2, 7) * (2 if ny > 1.0 else 1)))
		_lap.material.set_shader_parameter("csuszas", (1.0 if randf() < 0.7 else 2.0) * maxf(1.0, ny) * (1.0 if randf() < 0.5 else -1.0))
	elif _csusz < 0.0:
		_lap.material.set_shader_parameter("csuszas", 0.0)
	_lap.material.set_shader_parameter("ero", ero * ny)
	_lap.material.set_shader_parameter("ido", _t)
