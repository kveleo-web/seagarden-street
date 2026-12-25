extends Node2D
# Az 1. fejezet átcsúszása (Virág választása, 2026-12-25: „ablakból szélvédő”).
# A harsanásra elhalkul a kantin zaja, és az eső felerősödik a nagy ablakfalon. A kép ráközelít egy
# ablaktáblára, és ködön át a FranChia esőáztatta szélvédője lesz belőle, hátulról, Bluem szemmagasságából.
# Az ablaktörlő végigsöpör rajta; a ritmusára Bluem elbóbiskol. Szöveg nincs.
# A szélvédő Virág rajzából készült (art/atcsuszas_pa/szelvedo.png); a tiszta üveg: tools/szelvedo_tiszta.py.

signal vege

var kantin: Node2D            # a kantin jelenete, ezt közelíti
const ABLAK := Vector2(205, 92)   # ennek a táblának a közepére megy a kép
const ESIK := [Rect2(0, 42, 480, 96)]

var _szel: Sprite2D
var _mat: ShaderMaterial
var _torlo: Node2D
var _ido := 0.0
var _t0 := -1000.0

func _ready() -> void:
	_futas()

func _process(dt: float) -> void:
	_ido += dt
	if _mat:
		_mat.set_shader_parameter("ido", _ido)
	if _torlo:
		_torlo.queue_redraw()

func _var(t: float) -> void:
	await get_tree().create_timer(t, false).timeout

func _futas() -> void:
	# 1. a zsongás elhalkul, az eső felerősödik az üvegen
	Beall.hatterhang("eso", -16.0, true)
	var eso := Hatas.uj("eso", ESIK, 80, [Color(0.5, 0.58, 0.58, 0.55), Color(0.86, 0.92, 0.92, 0.5)])
	kantin.add_child(eso)
	await _var(1.4)
	# 2. közelítés az ablaktáblára
	var s := 6.0
	var tw := create_tween().set_parallel()
	tw.tween_property(kantin, "scale", Vector2(s, s), 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(kantin, "position", Vector2(240, 135) - ABLAK * s, 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await _var(2.6)
	# 3. ködön át a szélvédő
	_szel = Sprite2D.new()
	_szel.texture = load("res://art/atcsuszas_pa/szelvedo.png")
	_szel.centered = false
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/ablaktorlo.gdshader")
	_mat.set_shader_parameter("tiszta", load("res://art/fejezet1/szelvedo_tiszta.png"))
	_szel.material = _mat
	_szel.modulate = Color(1, 1, 1, 0)
	_szel.z_index = 5
	add_child(_szel)
	_torlo = Node2D.new()
	_torlo.z_index = 6
	_torlo.draw.connect(_torlo_rajz)
	add_child(_torlo)
	_torlo.modulate = Color(1, 1, 1, 0)
	var tw2 := create_tween().set_parallel()
	tw2.tween_property(_szel, "modulate:a", 1.0, 2.4).set_trans(Tween.TRANS_SINE)
	tw2.tween_property(_torlo, "modulate:a", 1.0, 2.4).set_trans(Tween.TRANS_SINE)
	await tw2.finished
	kantin.visible = false
	Beall.hatterhang("motor", -22.0)
	# 4. az ablaktörlő: egyre lassabb ritmus, közben Bluem elbóbiskol
	for szunet in [1.2, 1.8, 2.6]:
		await _var(szunet)
		_sopor(0.9 if szunet < 2.0 else 1.15)
		await _var(1.8 if szunet < 2.0 else 2.3)
	await _var(1.6)
	vege.emit()

func _sopor(d: float) -> void:
	_t0 = _ido
	_mat.set_shader_parameter("t0", _t0)
	_mat.set_shader_parameter("d", d)
	Beall.hang("lepes", -26.0, 0.5)

func _szog(d: float) -> float:
	var a0 := 3.08
	var a1 := 0.32
	var t := _ido - _t0
	var f := 0.0
	if t >= 0.0 and t < d:
		f = t / d
	elif t >= d and t < 2.0 * d:
		f = 1.0 - (t - d) / d
	f = ease(f, -1.6)   # lassul a fordulóknál
	return a0 - f * (a0 - a1)

func _torlo_rajz() -> void:
	var d: float = _mat.get_shader_parameter("d") if _mat else 0.9
	var a := _szog(d)
	for pv in [Vector2(118, 214), Vector2(292, 214)]:
		var dir := Vector2(cos(a), -sin(a))
		var vege_p: Vector2 = pv + dir * 168.0
		var n := Vector2(-dir.y, dir.x)
		# kar: vékony, sötét; lapát: a külső kétharmad, vastagabb gumi
		_torlo.draw_line(pv.round(), (pv + dir * 60.0).round(), Color("1d1922"), 2.0)
		_torlo.draw_line((pv + dir * 40.0).round(), vege_p.round(), Color("141618"), 3.0)
		_torlo.draw_line((pv + dir * 40.0 + n).round(), (vege_p + n).round(), Color("3a3a3c"), 1.0)
		_torlo.draw_rect(Rect2(pv - Vector2(2, 2), Vector2(5, 5)), Color("1d1922"))
