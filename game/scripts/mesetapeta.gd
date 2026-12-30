class_name MeseTapeta
extends Node2D
# A gyerekszoba mesetapétája (Virág, 2026-12-30: „teljes képernyős akárhova, pixelesen szépen átdolgozva, szimbolizálva a fantáziám triggerelődését”).
# Bármelyik jelenet előhívhatja: `var t := MeseTapeta.uj(self, z)`, aztán `t.nyilj(hely)` és `t.csukodj()`. A „hely” a képernyőn értendő; innen szakad föl a világ, és mögötte ott a tapéta.
# A minta ismétlődik. Egyetlen példánya kel életre, a többi nyomtatott marad. Hogy mikor és miért jön, azt semmi nem mondja ki. A rajz: tools/mesetapeta.py.
const MINTA := preload("res://art/tapeta/minta.png")
const KEPEK := {"agy": preload("res://art/tapeta/agy.png"), "dunyha": preload("res://art/tapeta/dunyha.png"), "ludak": preload("res://art/tapeta/ludak.png"), "torpe": preload("res://art/tapeta/torpe.png"),
	"varkocs": preload("res://art/tapeta/varkocs.png"), "macska": preload("res://art/tapeta/macska.png"), "sun": preload("res://art/tapeta/sun.png")}
const SZELES := 360.0
const KOCKA := {"agy": 60, "dunyha": 44, "ludak": 34, "torpe": 46, "varkocs": 12, "macska": 30, "sun": 22}
# alak, képkocka, hely a mintán: így vannak rányomtatva
const NYOMAT := [["varkocs", 0, 21, 49], ["agy", 0, 118, 12], ["dunyha", 0, 254, 6], ["ludak", 0, 112, 40], ["ludak", 1, 88, 33], ["ludak", 3, 64, 26], ["ludak", 2, 88, 51], ["ludak", 3, 62, 60], ["macska", 0, 254, 224], ["sun", 0, 92, 227],
	["torpe", 1, 206, 230], ["torpe", 3, 189, 229], ["torpe", 0, 172, 231], ["torpe", 2, 155, 229], ["torpe", 1, 138, 230], ["torpe", 3, 121, 231], ["torpe", 0, 104, 229]]
var kik := KEPEK.keys()      # melyik alakok mozdulnak meg; jelenetenként más lehet
var elottuk: Array = []         # [alak, középpont eltolása, félszélesség]: akik a tapéta előtt állnak; körülöttük kifakul, hogy elváljanak tőle (Virág, 2026-12-30)
var _nyit := 0.0
var _cel := 0.0
var _t := 0.0                # mióta van teljesen nyitva
var _x0 := 0.0
var _elo := 0                # az a példány, amelyik életre kel
var _vaszon: Node2D
var _vp: SubViewport
var _lap: Sprite2D
var _dudol: AudioStreamPlayer
var _anyag := ShaderMaterial.new()

static func uj(hova: Node, z: int) -> MeseTapeta:
	var t := MeseTapeta.new()
	t.z_index = z
	hova.add_child(t)
	return t

func _ready() -> void:
	_vp = SubViewport.new()
	_vp.size = Vector2i(480, 270)
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_vp)
	_vaszon = Node2D.new()
	_vaszon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vp.add_child(_vaszon)
	_vaszon.draw.connect(_rajz)
	_anyag.shader = preload("res://shaders/tapeta.gdshader")
	_lap = Sprite2D.new()
	_lap.centered = false
	_lap.texture = _vp.get_texture()
	_lap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lap.material = _anyag
	add_child(_lap)
	visible = false

func nyilj(hely: Vector2, masik := false) -> void:
	_cel = 1.0
	_t = 0.0
	_x0 = _kamx()
	_elo = 1 if masik else 0
	_anyag.set_shader_parameter("kozep", hely)
	Beall.hang("nesz_papir", -15.0, 0.7)
	Beall.hang("csillam", -20.0, 0.8)
	if "torpe" in kik:      # a törpék dudorásznak
		if is_instance_valid(_dudol):
			_dudol.queue_free()
		_dudol = Beall.zene(self, "torpek", -19.0, true)

func csukodj() -> void:
	if _cel > 0.0:
		Beall.hang("nesz_papir", -17.0, 0.9)
	_cel = 0.0
	if is_instance_valid(_dudol):
		var tw := _dudol.create_tween()
		tw.tween_property(_dudol, "volume_db", -50.0, 1.0)
		tw.tween_callback(_dudol.queue_free)

func _kamx() -> float:
	var c := get_viewport().get_camera_2d()
	return c.get_screen_center_position().x - 240.0 if c else 0.0

func _process(dt: float) -> void:
	_nyit = move_toward(_nyit, _cel, dt * (0.62 if _cel > _nyit else 0.85))
	visible = _nyit > 0.0
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if visible else SubViewport.UPDATE_DISABLED
	if not visible:
		return
	if _nyit > 0.45:
		_t += dt
	global_position = Vector2(_kamx(), 0.0)
	_anyag.set_shader_parameter("nyit", smoothstep(0.0, 1.0, _nyit) * 1.02)
	var hol := PackedVector3Array()
	for e in elottuk:
		if is_instance_valid(e[0]) and e[0].is_visible_in_tree() and hol.size() < 4:
			var p: Vector2 = e[0].get_global_transform_with_canvas().origin + e[1]
			hol.append(Vector3(p.x, p.y, e[2]))
	_anyag.set_shader_parameter("halvany", 0.0 if hol.is_empty() else 1.0)
	while hol.size() < 4:
		hol.append(Vector3.ZERO)
	_anyag.set_shader_parameter("alak", hol)
	_vaszon.queue_redraw()

func _tegy(k: String, kocka: int, x: float, y: float) -> void:
	var w: int = KOCKA[k]
	var h: int = KEPEK[k].get_height()
	_vaszon.draw_texture_rect_region(KEPEK[k], Rect2(roundf(x), roundf(y), w, h), Rect2(kocka * w, 0, w, h))

# a dunyhából hulló hó: a nyomtatott példányon áll, az élőn esik
func _ho(x: float, t: float) -> void:
	for i in 34:
		var u := fposmod(i * 0.618 + t * (0.075 + (i % 5) * 0.008), 1.0)
		var p := Vector2(x + 262.0 + fposmod(i * 7.3, 32.0) + sin(u * 9.0 + i) * 3.0 * minf(1.0, u * 4.0) - u * 5.0, 30.0 + u * 90.0).round()
		_vaszon.draw_rect(Rect2(p, Vector2(1, 1) if i % 3 else Vector2(2, 2)), Color("fbfaf4"))

func _rajz() -> void:
	var tol := roundf((_kamx() - _x0) * 0.3)      # a tapéta messzebb van, lassabban csúszik el
	var elso := floori(tol / SZELES)
	for i in range(elso, elso + 3):
		_vaszon.draw_texture(MINTA, Vector2(i * SZELES - tol, 0))
	for i in range(elso - 1, elso + 3):
		if i != _elo:
			for q in NYOMAT:
				_tegy(q[0], q[1], i * SZELES - tol + q[2], q[3])
			_ho(i * SZELES - tol, 0.0)
	var x := _elo * SZELES - tol
	for n in NYOMAT.size():
		var q: Array = NYOMAT[n]
		if q[0] in kik:
			_mozog(q, n, x)
		else:
			_tegy(q[0], q[1], x + q[2], q[3])
	_ho(x, _t * _t / (_t + 1.2) if "dunyha" in kik else 0.0)
	for i in 6 if _t > 0.0 else 0:      # füst a kuglófház kéményéből
		var u := fposmod(_t * 0.22 + i / 6.0, 1.0)
		if _t * 0.22 + i / 6.0 >= 1.0:
			var s := roundf(3.0 + u * 5.0)
			var p := Vector2(x + 335.0 + sin(u * 5.0 + i) * 4.0 + u * 44.0, 128.0 - u * 40.0).round()
			_vaszon.draw_rect(Rect2(p - Vector2(s / 2.0, s / 2.0 - 1.0).floor(), Vector2(s, s - 2.0)), Color("f4f0e2"))
			_vaszon.draw_rect(Rect2(p - Vector2(s / 2.0 - 1.0, s / 2.0).floor(), Vector2(s - 2.0, s)), Color("f4f0e2"))

func _mozog(q: Array, n: int, x: float) -> void:
	var t := maxf(0.0, _t - n * 0.16)      # nem egyszerre ébrednek
	var ind := t * t / (t + 1.2)            # lassan indul el
	match q[0]:
		"agy":
			_tegy("agy", 0, x + q[2] + ind * 13.0, q[3] + sin(t * 1.3) * minf(t, 1.0) * 5.0 - ind * 0.8)
		"dunyha":
			_tegy("dunyha", int(t * 3.4) % 4, x + q[2], q[3])
		"ludak":
			_tegy("ludak", (q[1] + int(t * 4.2)) % 4 if t > 0.0 else q[1], x + q[2] + ind * 30.0, q[3] - ind * 3.0 + sin(t * 2.0 + n) * 1.5)
		"torpe":
			# előbb állnak és dudorásznak, aztán mennek egy darabot; állva is ringanak föl-le, mindenki egy kicsit máskor
			var kor := fposmod(t + 3.4, 8.0)
			var m := (floorf((t + 3.4) / 8.0) - 1.0 + smoothstep(0.0, 1.0, minf(kor / 3.4, 1.0))) * 40.0
			var all := kor >= 3.4 or t <= 0.0
			var ring := roundf(maxf(0.0, sin(_t * 3.9 - n * 0.8)) * 1.6) if all and t > 0.0 else 0.0
			_tegy("torpe", (1 if t > 0.0 else q[1]) if all else (q[1] + int(m / 4.0)) % 4, x + q[2] + m, q[3] - ring)
		"varkocs":      # fölhúzza magához
			var h := maxf(0.0, 134.0 - roundf(ind * 26.0))
			_vaszon.draw_texture_rect_region(KEPEK.varkocs, Rect2(roundf(x) + q[2], q[3], 12, h), Rect2(0, 134.0 - h, 12, h))
		"macska":
			_tegy("macska", int(t * 1.6) % 2, x + q[2], q[3])
		"sun":
			_tegy("sun", 1 if t > 0.8 and fmod(t, 3.4) > 0.6 else 0, x + q[2], q[3])
