extends Node2D
# Az 1. fejezet átcsúszása: az étkező ablakából a szélvédő (Virág választása, 2026-12-25: „ablakból szélvédő”).
# A harsanásra elhalkul a kantin zaja, a terem sötétbe borul Bluem körül, csak a háta mögötti esős
# ablaktábla marad világos. Az uborkaszeletek lassan felszállnak a tányérról. A kép ráközelít az ablakra, és ködön át a FranChia esőáztatta szélvédője lesz belőle, hátulról, Bluem szemmagasságából.
# Szöveg nincs. A szélvédő: szelvedo.gd; Virág eredeti rajza megvan (art/atcsuszas_pa/szelvedo.png).

signal vege

var kantin: Node2D            # a kantin jelenete, ezt közelíti
const ABLAK := Vector2(247, 128)   # ennek a táblának a közepére megy a kép
const ESIK := [Rect2(214, 64, 62, 108)]

var szel: Szelvedo
var _szel_n: Node2D
var _ido := 0.0

func _ready() -> void:
	_futas()

func _process(dt: float) -> void:
	_ido += dt
	if _szel_n and kantin.visible:
		_szel_n.queue_redraw()

func _var(t: float) -> void:
	await get_tree().create_timer(t, false).timeout

func _futas() -> void:
	# 1. a zsongás elhalkul, az eső felerősödik az üvegen
	Beall.hatterhang("eso", -16.0, true)
	var eso := Hatas.uj("zapor", ESIK, 40, [Color(0.8, 0.87, 0.95, 0.5), Color(0.9, 0.94, 1.0, 0.35)])
	kantin.add_child(eso)
	kantin.move_child(eso, 2)
	var sot: ShaderMaterial = kantin.sotet
	create_tween().tween_method(func(v: float): sot.set_shader_parameter("mennyi", v), 0.52, 1.0, 1.0).set_trans(Tween.TRANS_SINE)
	_szeletek()
	await _var(1.5)
	# 2. közelítés az ablaktáblára
	var s := 6.0
	var tw := create_tween().set_parallel()
	tw.tween_property(kantin, "scale", Vector2(s, s), 2.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(kantin, "position", Vector2(240, 135) - ABLAK * s, 2.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await _var(1.5)
	# 3. ködön át a szélvédő
	szel = Szelvedo.new()
	szel.z_index = 5
	szel.modulate = Color(1, 1, 1, 0)
	add_child(szel)
	var tw2 := create_tween()
	tw2.tween_property(szel, "modulate:a", 1.0, 1.4).set_trans(Tween.TRANS_SINE)
	await tw2.finished
	kantin.visible = false
	Beall.hatterhang("motor", -20.0)
	# 4. az első söprés; innen a hatul.gd viszi tovább ugyanezt a képet
	await _var(0.2)
	szel.sopor()
	await _var(0.8)
	vege.emit()

# az uborkaszeletek: apró, lapos korongok, mind a tányérról indul, más-más ütemben forog
func _szeletek() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 1988
	var db: Array = []
	for i in 13:
		db.append({"x": r.randf_range(-6, 6), "t": i * 0.16 + r.randf() * 0.1, "v": r.randf_range(9, 17), "s": r.randf_range(-9, 9), "f": r.randf() * TAU, "p": r.randf_range(0.7, 1.5)})
	var n := Node2D.new()
	var t0 := _ido
	n.draw.connect(func():
		for d in db:
			var t: float = _ido - t0 - d.t
			if t <= 0.0:
				continue
			var e := minf(t / 1.5, 1.0)
			var p := Vector2(237.0 + d.x + d.s * t * 0.6 + sin(t * 0.9 + d.f) * 3.0, 181.0 - d.v * t * (0.4 + 0.6 * e)).round()
			var m := absf(cos(t * d.p + d.f))      # lapjával vagy élével látszik
			var h := 2 if m < 0.33 else (4 if m < 0.7 else 6)
			var k := Color("3f7d3c")
			var b := Color("b9d58a")
			if h == 2:
				n.draw_rect(Rect2(p - Vector2(3, 1), Vector2(6, 1)), b)
				n.draw_rect(Rect2(p - Vector2(3, 0), Vector2(6, 1)), k)
				continue
			var f := h / 2
			n.draw_rect(Rect2(p + Vector2(-2, -f), Vector2(4, h)), k)
			n.draw_rect(Rect2(p + Vector2(-3, -f + 1), Vector2(6, h - 2)), k)
			n.draw_rect(Rect2(p + Vector2(-2, -f + 1), Vector2(4, h - 2)), b)
			if h == 6:
				n.draw_rect(Rect2(p + Vector2(-1, -1), Vector2(1, 1)), Color("e6edc0"))
				n.draw_rect(Rect2(p + Vector2(0, 1), Vector2(1, 1)), Color("e6edc0")))
	kantin.add_child(n)
	_szel_n = n
