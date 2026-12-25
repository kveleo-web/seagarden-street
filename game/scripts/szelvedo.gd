class_name Szelvedo
extends Node2D
# Kilátás a FranChia hátsó üléséről: a szélvédő az ablaktörlővel, előtte a család hátulról, félhomályban.
# Az ablak.gd (átcsúszás) hozza be, és a hatul.gd viszi tovább ugyanazt a képet, vágás nélkül.

const PV := [Vector2(178, 186), Vector2(305, 186)]
const HOSSZ := 125.0
const A0 := 3.08     # parkoló állás
const A1 := 0.55     # a legfelső állás
const FELHOMALY := Color(0.64, 0.64, 0.76)
const FENYBEN := Color(1.0, 0.97, 0.98)
# hol ülnek a képen
const HELY := {
	"nagyi": [Vector2(0, 70), Vector2(81, 70), Vector2(81, 176), Vector2(89, 200), Vector2(93, 236), Vector2(95, 270), Vector2(0, 270)],
	"apu": [Vector2(82, 90), Vector2(204, 90), Vector2(204, 248), Vector2(196, 249), Vector2(196, 270), Vector2(95, 270), Vector2(93, 236), Vector2(89, 200), Vector2(82, 177)],
	"anyu": [Vector2(276, 86), Vector2(397, 86), Vector2(397, 180), Vector2(394, 204), Vector2(390, 238), Vector2(388, 270), Vector2(285, 270), Vector2(285, 249), Vector2(276, 248)],
	"papa": [Vector2(398, 70), Vector2(480, 70), Vector2(480, 270), Vector2(388, 270), Vector2(390, 238), Vector2(394, 204), Vector2(398, 180)],
}

var ritmus := 0.0        # ennyi másodpercenként söpör; 0: nem
var _mat: ShaderMaterial
var _torlo: Node2D
var _fenyek := {}
var _ido := 0.0
var _t0 := -1000.0
var _d := 0.9

func _ready() -> void:
	var uveg := Sprite2D.new()
	uveg.texture = load("res://art/auto/szelvedo_eso.png")
	uveg.centered = false
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/ablaktorlo.gdshader")
	_mat.set_shader_parameter("tiszta", load("res://art/auto/szelvedo.png"))
	_mat.set_shader_parameter("p1", PV[0])
	_mat.set_shader_parameter("p2", PV[1])
	_mat.set_shader_parameter("hossz", HOSSZ)
	_mat.set_shader_parameter("a0", A0)
	_mat.set_shader_parameter("a1", A1)
	uveg.material = _mat
	add_child(uveg)
	_torlo = Node2D.new()
	_torlo.draw.connect(_torlo_rajz)
	add_child(_torlo)
	var tex: Texture2D = load("res://art/auto/alakok.png")
	var csalad := Sprite2D.new()
	csalad.texture = tex
	csalad.centered = false
	csalad.modulate = FELHOMALY
	add_child(csalad)
	# akire Bluem ránéz, az egy kicsit világosabb lesz
	for k in HELY:
		var s := Polygon2D.new()
		s.texture = tex
		s.polygon = PackedVector2Array(HELY[k])
		s.modulate = Color(FENYBEN, 0.0)
		add_child(s)
		_fenyek[k] = s

func ranez(kit: String) -> void:
	var tw := create_tween().set_parallel()
	for k in _fenyek:
		tw.tween_property(_fenyek[k], "modulate:a", 1.0 if k == kit else 0.0, 0.3)

func sopor(d := 0.9) -> void:
	_t0 = _ido
	_d = d
	_mat.set_shader_parameter("t0", _t0)
	_mat.set_shader_parameter("d", d)
	Beall.hang("lepes", -26.0, 0.5)

func _process(dt: float) -> void:
	_ido += dt
	_mat.set_shader_parameter("ido", _ido)
	if ritmus > 0.0 and _ido - _t0 > 2.0 * _d + ritmus:
		sopor(_d)
	_torlo.queue_redraw()

func _torlo_rajz() -> void:
	var t := _ido - _t0
	var f := 0.0
	if t >= 0.0 and t < _d:
		f = t / _d
	elif t >= _d and t < 2.0 * _d:
		f = 1.0 - (t - _d) / _d
	var a := A0 - f * (A0 - A1)
	var dir := Vector2(cos(a), -sin(a))
	var n := Vector2(-dir.y, dir.x)
	for pv in PV:
		_torlo.draw_line(pv, (pv + dir * 48.0).round(), Color("0a0c15"), 2.0)
		_torlo.draw_line((pv + dir * 34.0).round(), (pv + dir * HOSSZ).round(), Color("0a0c15"), 3.0)
		_torlo.draw_line((pv + dir * 34.0 + n).round(), (pv + dir * HOSSZ + n).round(), Color("30354c"), 1.0)
