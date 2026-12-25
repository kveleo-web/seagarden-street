class_name Tocsa
extends Node2D
# Tócsák az esőben: szabálytalan foltok, az esőcseppek gyűrűket vetnek rajtuk. Ha valaki belelép, felcsap a víz.

var jel: Jelenet
var helyek: Array = []      # [{x, y, sorok: [[eltolás, szélesség], …]}]
var _gyuruk: Array = []
var _cseppek: Array = []

static func uj(jl: Jelenet, hol: Array) -> Tocsa:
	var t := Tocsa.new()
	t.jel = jl
	var r := RandomNumberGenerator.new()
	r.seed = 88
	for h in hol:
		var sorok: Array = []
		for i in 7:
			var w: float = h[2] * sqrt(1.0 - pow((i - 3) / 3.7, 2.0)) + r.randi_range(-3, 4)
			sorok.append([roundf(-w / 2.0 + r.randi_range(-3, 3)), roundf(w)])
		t.helyek.append({"x": h[0], "y": h[1], "w": h[2], "sorok": sorok})
	t.z_index = 8
	jl.lepett.connect(t._lep)
	return t

func _benne(x: float) -> Dictionary:
	for h in helyek:
		if absf(x - h.x) < h.w * 0.5:
			return h
	return {}

func _lep(f: Node2D) -> void:
	var h := _benne(f.position.x)
	if h.is_empty():
		return
	var gyerek: bool = float(f.get_meta("mag")) < 48.0
	Beall.hang("csepp", -8.0 if gyerek else -14.0, randf_range(1.2, 1.6))
	for i in 12 if gyerek else 6:
		_cseppek.append({"p": Vector2(f.position.x + randf_range(-5, 5), h.y + 2), "v": Vector2(randf_range(-34, 34), randf_range(-62, -22)), "y": h.y + randf_range(0, 5)})
	_gyuruk.append({"p": Vector2(f.position.x, h.y + 3), "t": 0.0, "n": 13.0})

func _process(dt: float) -> void:
	if randf() < dt * 5.0 and not helyek.is_empty():
		var h: Dictionary = helyek.pick_random()
		_gyuruk.append({"p": Vector2(h.x + randf_range(-0.35, 0.35) * h.w, h.y + randf_range(1, 5)), "t": 0.0, "n": 5.0})
	for g in _gyuruk:
		g.t += dt * 1.7
	_gyuruk = _gyuruk.filter(func(g): return g.t < 1.0)
	for c in _cseppek:
		c.v.y += 210.0 * dt
		c.p += c.v * dt
	_cseppek = _cseppek.filter(func(c): return c.v.y < 0.0 or c.p.y < c.y)
	queue_redraw()

func _draw() -> void:
	for h in helyek:
		for i in h.sorok.size():
			draw_rect(Rect2(h.x + h.sorok[i][0], h.y + i, h.sorok[i][1], 1), Color("7d8fa6", 0.5) if i < 1 else Color("5d6c88", 0.42))
	for g in _gyuruk:
		var r: float = 1.0 + g.t * g.n
		for i in 20:
			if (i * 7 + int(g.t * 6.0)) % 5 == 0:
				continue
			var a := i * TAU / 20.0
			draw_rect(Rect2((g.p + Vector2(cos(a) * r, sin(a) * r * 0.3)).round(), Vector2(2, 1)), Color(0.78, 0.84, 0.92, 0.7 * (1.0 - g.t)))
	for c in _cseppek:
		draw_rect(Rect2(c.p.round(), Vector2(1, 2)), Color(0.82, 0.88, 0.96, 0.85))
