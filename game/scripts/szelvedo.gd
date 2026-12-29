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

# amit ránézésre a szélvédő rajzából világosítunk ki: a rádió, apunál a tükör is
const TARGY := {"radio": Rect2(206, 198, 68, 30), "tukor": Rect2(213, 36, 55, 16)}
const SZEMEK := [Rect2(230, 46, 6, 2), Rect2(248, 46, 6, 2)]
var _pislog := 0.0
var _kov := 3.0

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
	for k in TARGY:
		var r := Sprite2D.new()
		r.texture = load("res://art/auto/szelvedo.png")
		r.centered = false
		r.region_enabled = true
		r.region_rect = TARGY[k]
		r.position = TARGY[k].position
		r.modulate = Color(1.35, 1.3, 1.25, 0.0)
		add_child(r)
		_fenyek[k] = r
	# apa szeme a tükörben néha pislog
	var sz := Node2D.new()
	sz.draw.connect(func():
		if _pislog > 0.0:
			for r in SZEMEK:
				sz.draw_rect(r, Color("945f4b")))
	add_child(sz)
	_szemek = sz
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

	for nev in ["kek", "piros"]:
		_kint[nev] = fenyreteg("feny_" + nev, nev)
		add_child(_kint[nev])

# A kinti fény a sziluettek szélén (tools/auto_feny.py); mennyi jön be, azt a hatul.gd állítja aszerint, ami kint történik.
const SZIN := {"kek": Color(0.5, 0.7, 0.88), "piros": Color(0.86, 0.26, 0.22)}
var kek := 0.55
var piros := 1.0
var _kint := {}

static func fenyreteg(kep: String, sz: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://art/auto/%s.png" % kep)
	s.centered = false
	s.self_modulate = SZIN[sz]
	return s

func feny_ereje(sz: String) -> float:
	return (0.14 + 0.34 * kek) if sz == "kek" else 0.5 * piros

func ranez(kit: String) -> void:
	var tw := create_tween().set_parallel()
	for k in _fenyek:
		tw.tween_property(_fenyek[k], "modulate:a", 1.0 if k == kit or (k == "tukor" and kit == "apu") else 0.0, 0.3)

var _szemek: Node2D
func pislog() -> void:
	_pislog = 0.16

func sopor(d := 0.9) -> void:
	_t0 = _ido
	_d = d
	_mat.set_shader_parameter("t0", _t0)
	_mat.set_shader_parameter("d", d)
	Beall.hang("lepes", -26.0, 0.5)

func _process(dt: float) -> void:
	_ido += dt
	for sz in _kint:
		_kint[sz].self_modulate.a = feny_ereje(sz)
	_mat.set_shader_parameter("ido", _ido)
	if ritmus > 0.0 and _ido - _t0 > 2.0 * _d + ritmus:
		sopor(_d)
	_torlo.queue_redraw()
	_kov -= dt
	if _kov <= 0.0:
		_kov = randf_range(2.5, 6.0)
		pislog()
	_pislog -= dt
	_szemek.queue_redraw()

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
	_torlo.draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))      # kétszeres képpont, mint a kocsi
	for pv in PV:
		var tov: Vector2 = pv * 0.5
		Kocka.vonal(_torlo, tov.round(), (tov + dir * HOSSZ * 0.5).round(), Color("0a0c15"), 1.0)
		Kocka.vonal(_torlo, (tov + dir * 17.0 + n).round(), (tov + dir * HOSSZ * 0.5 + n).round(), Color("30354c"), 1.0)
