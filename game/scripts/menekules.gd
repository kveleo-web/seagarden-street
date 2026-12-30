class_name Menekules
extends Node2D
# Amit a telefonon rendelt dolog pár másodpercre odavarázsol a jelenet fölé: tenger, erdő, csillagok, hó…
# Aztán elmúlik, és ott van ugyanaz a hely. Minél drágább, annál nagyobb, és annál hamarabb múlik el.

var mod := "viz"
var hossz := 8.0
var _t := 0.0
var _a := 0.0
var _sz: Array = []

var kint: AnimatedSprite2D      # akit elvisz: ott áll a tenger előtt, ahogy a szobában
var _mas: AnimatedSprite2D
static func indul(j: Jelenet, m: String, mp: float, ki: AnimatedSprite2D = null) -> void:
	for n in j.get_tree().get_nodes_in_group("menekules"):
		n.hossz = minf(n.hossz, n._t + 1.0)
	var n := Menekules.new()
	n.mod = m
	n.hossz = mp
	n.kint = ki
	var l := CanvasLayer.new()
	l.layer = 8
	j.add_child(l)
	l.add_child(n)
	if ki:
		n._mas = AnimatedSprite2D.new()
		l.add_child(n._mas)
		n._koveti()
	n.add_to_group("menekules")

func _ready() -> void:
	var db: int = {"ho": 110, "szirom": 46, "csillag": 120, "hab": 40, "madar": 26, "viz": 26, "erdo": 17, "felho": 12}.get(mod, 0)
	for i in db:
		_sz.append({"x": randf() * 480.0, "y": randf() * 270.0, "v": randf_range(0.5, 1.4), "f": randf() * TAU, "k": randi() % 4})
	if mod == "erdo":
		_sz.sort_custom(func(a, b): return a.v < b.v)

func _process(dt: float) -> void:
	_t += dt
	_a = smoothstep(0.0, 1.6, _t) * (1.0 - smoothstep(hossz - 1.6, hossz, _t))
	_koveti()
	if _t > hossz:
		get_parent().queue_free()
	queue_redraw()

func _koveti() -> void:
	if _mas == null or not is_instance_valid(kint):
		return
	_mas.sprite_frames = kint.sprite_frames
	_mas.animation = kint.animation
	_mas.frame = kint.frame
	_mas.flip_h = kint.flip_h
	_mas.centered = kint.centered
	_mas.offset = kint.offset
	_mas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mas.transform = kint.get_viewport().get_canvas_transform() * kint.global_transform
	_mas.visible = kint.visible
	_mas.modulate.a = _a

func p(x: float, y: float, w: float, h: float, c: Color) -> void:
	c.a *= _a
	draw_rect(Rect2(roundf(x), roundf(y), w, h), c)

# átmenet sávokban, a sávok határa pöttyös
func _sav(y0: float, y1: float, a: Color, b: Color, db := 12) -> void:
	for i in db:
		var e := roundf(lerpf(y0, y1, float(i) / db))
		var v := roundf(lerpf(y0, y1, float(i + 1) / db))
		var c := a.lerp(b, float(i) / (db - 1))
		p(0, e, 480, v - e, c)
		if i > 0:
			c = a.lerp(b, float(i - 1) / (db - 1))
			for x in range(0, 480, 4):
				p(x, e, 2, 1, c)
				p(x + 2, e + 2, 1, 1, c)

func _draw() -> void:
	call("_" + mod)

func _tenger(szint: float, suru: float) -> void:
	for x in range(0, 480, 4):
		var h := szint + roundf(sin(x * 0.03 + _t * 1.3) * 3.0 + sin(x * 0.071 - _t * 0.9) * 2.0)
		p(x, h, 4, 270 - h, Color(0.12, 0.42, 0.52, suru))
		p(x, h, 4, 2, Color(0.77, 0.91, 0.86, 0.75))
		p(x, h + 5, 4, 1, Color(0.42, 0.74, 0.72, 0.4))

func _viz() -> void:      # elönti a szobát
	var szint := 270.0 - 226.0 * smoothstep(0.0, 3.4, _t) * (1.0 - smoothstep(hossz - 2.0, hossz, _t))
	_tenger(szint, 0.6)
	for i in 5:      # fénysugarak a víz alatt
		var x := 60.0 + i * 92.0 + sin(_t * 0.4 + i) * 14.0
		for y in range(int(szint) + 8, 250, 6):
			p(x - (y - szint) * 0.28, y, 12.0 + (y - szint) * 0.09, 6, Color(0.77, 0.91, 0.86, 0.09))
	for s in _sz:
		var y: float = szint + 24.0 + s.y * 0.7
		if y > 262.0:
			continue
		if s.k == 0:
			p(s.x + sin(_t * 2.0 + s.f) * 3.0, szint + fposmod(s.y - _t * 26.0 * s.v, 270.0 - szint + 1.0), 3, 3, Color(0.77, 0.91, 0.86, 0.6))
			continue
		var bal: bool = s.k == 1
		var x: float = fposmod(s.x + _t * 24.0 * s.v * (-1.0 if bal else 1.0), 520.0) - 20.0
		var d := -1.0 if bal else 1.0
		var c := [Color("f6b85a"), Color("f6b85a"), Color("dc5660"), Color("c4e8dc")][s.k] as Color
		y += roundf(sin(_t * 1.6 + s.f) * 3.0)
		p(x - 4, y - 2, 9, 5, c)
		p(x - 3, y - 3, 6, 7, c)
		p(x - d * 7 - 1, y - 2 + (1 if fposmod(_t * 4.0 + s.f, 1.0) < 0.5 else 0), 3, 4, c.darkened(0.2))
		p(x + d * 3, y - 1, 1, 1, Color("1d1922"))

func _part() -> void:      # alkony a parton
	_sav(0, 176, Color(0.29, 0.21, 0.42, 0.9), Color(0.98, 0.66, 0.5, 0.94))
	for i in 9:
		var w := 26.0 - absf(i - 4.0) * absf(i - 4.0) * 1.1
		p(330 - w, 122 + i * 6, w * 2, 6, Color("fff0d0"))
	p(0, 172, 480, 60, Color(0.16, 0.43, 0.51, 0.97))
	for i in 26:
		var y := 174.0 + i * 2.2
		p(330 + sin(_t * 1.4 + i * 1.7) * 7.0 - (18 - i * 0.4), y, 36 - i, 1, Color(1.0, 0.94, 0.82, 0.7))
		p(fposmod(i * 71.0 + _t * 7.0, 500.0) - 20.0, y, 16, 1, Color(0.42, 0.74, 0.72, 0.6))
	for x in range(0, 480, 4):
		var h := 226.0 + roundf(sin(x * 0.02 + _t * 0.8) * 3.0)
		p(x, h, 4, 50, Color("d8c596"))
		p(x, h, 4, 2, Color("ece6d8"))
	for q in [[70, 236, 96], [104, 246, 72]]:      # pálmák
		var len_: float = sin(_t * 0.7 + q[0]) * 2.0
		for i in int(q[2]):
			var u: float = i / float(q[2])
			p(q[0] + u * u * 22.0 + len_ * u, q[1] - i, 5.0 - u * 2.0, 1, Color("2e1e16"))
		var f := Vector2(q[0] + 23.0 + len_, q[1] - q[2])
		for k in 7:
			var sz := -2.9 + k * 0.45
			for i in 36:
				var u := i / 36.0
				var x := f.x + cos(sz) * i * 1.1
				var y := f.y + sin(sz) * i * 0.8 + u * u * 24.0
				p(x, y, 2, 3.0 - u * 2.0, Color("1f4e2e"))
				if i % 2 == 0 and i > 3:      # lelógó levélujjak
					p(x, y + 2, 1, (9 + (i * 5 + k * 3) % 5) * (1.0 - u * 0.7), Color("163a24") if k % 2 else Color("1f4e2e"))
		p(f.x - 2, f.y + 1, 4, 4, Color("4a2e1e"))
		p(f.x + 2, f.y + 3, 3, 3, Color("4a2e1e"))

func _csillag() -> void:
	p(0, 0, 480, 270, Color(0.04, 0.05, 0.12, 0.82))
	for i in 60:      # tejút
		var x := i * 8.3
		p(x, 150.0 - x * 0.2 + sin(i * 1.3) * 10.0, 14, 18, Color(0.57, 0.53, 0.65, 0.09))
	for s in _sz:
		var v := 0.55 + 0.45 * sin(_t * 2.0 * s.v + s.f)
		p(s.x, s.y * 0.86, 1, 1, Color(1.0, 0.98, 0.9, 0.5 + 0.5 * v))
		if s.k == 0 and v > 0.7:
			p(s.x - 1, s.y * 0.86, 3, 1, Color(1.0, 0.96, 0.77, 0.6))
			p(s.x, s.y * 0.86 - 1, 1, 3, Color(1.0, 0.96, 0.77, 0.6))
	for k in 3:      # hullócsillag
		var u := (_t - 1.6 - k * 1.7) / 0.7
		if u > 0.0 and u < 1.0:
			for i in 26:
				p(90.0 + k * 130.0 + (u * 150.0 - i * 2.0), 30.0 + k * 14.0 + (u * 60.0 - i * 0.8), 2, 1, Color(1, 1, 0.9, (1.0 - i / 26.0) * (1.0 - u)))

func _ho() -> void:
	p(0, 0, 480, 270, Color(0.62, 0.7, 0.8, 0.26))
	for s in _sz:
		var x: float = fposmod(s.x + sin(_t * 0.9 + s.f) * 12.0, 480.0)
		var m := 1 + int(s.v * 1.6)
		p(x, fposmod(s.y + _t * 32.0 * s.v, 274.0) - 4.0, m, m, Color(1, 1, 1, 0.95))
	for x in range(0, 480, 4):      # megáll a hó
		var h := smoothstep(0.5, hossz * 0.7, _t) * (20.0 + sin(x * 0.03) * 6.0 + sin(x * 0.011 + 2.0) * 8.0)
		p(x, 270 - h, 4, h, Color("ece6d8"))
		p(x, 270 - h, 4, 2, Color("ffffff"))

func _szirom() -> void:
	p(0, 0, 480, 270, Color(0.85, 0.5, 0.6, 0.14))
	for s in _sz:
		var x: float = fposmod(s.x + _t * 18.0 * s.v + sin(_t * 1.4 + s.f) * 16.0, 500.0) - 10.0
		var y := fposmod(s.y + _t * 24.0 * s.v, 290.0) - 10.0
		var c := Color(["c85690", "f0bba8", "a8386e", "d6929e"][s.k])
		var f := sin(_t * 2.4 + s.f)
		p(x, y, 5, 3 if f > 0.0 else 2, c)
		p(x + 1, y - 1, 3, 1, c)
		p(x + 1, y + 1, 2, 1, c.lightened(0.3))

func _hab() -> void:
	p(0, 0, 480, 270, Color(0.42, 0.74, 0.72, 0.2))
	for s in _sz:
		var r: float = 4.0 + s.v * 9.0
		var x: float = fposmod(s.x + sin(_t * 0.8 + s.f) * 14.0, 480.0)
		var y: float = 280.0 - fposmod(270.0 - s.y + _t * 26.0 * s.v, 300.0)
		Kocka.kor(self, Vector2(x, y).round(), r, Color(0.77, 0.91, 0.86, 0.22 * _a))
		Kocka.iv(self, Vector2(x, y).round(), r, Color(0.77, 0.91, 0.86, 0.8 * _a), 1.0)
		p(x - r * 0.45, y - r * 0.5, 3, 2, Color(1, 1, 1, 0.9))
		p(x + r * 0.3, y + r * 0.4, 2, 1, Color(0.94, 0.6, 0.72, 0.8))

func _erdo() -> void:      # fenyők nőnek a padlóból
	_sav(0, 270, Color(0.1, 0.22, 0.24, 0.66), Color(0.17, 0.3, 0.25, 0.8), 9)
	for s in _sz:
		var m: float = (90.0 + s.v * 100.0) * smoothstep(0.3 + s.f * 0.2, 2.2 + s.f * 0.3, _t)
		var tav: float = clampf((s.v - 0.5) / 0.9, 0.0, 1.0)
		var c := Color("4a6660").lerp(Color("163a24"), tav)
		var alj := 236.0 + tav * 34.0
		p(s.x - 2, alj - 14, 4, 16, Color("2e1e16"))
		var i := 0.0
		while i < m:
			var u := i / maxf(m, 1.0)
			var w := (1.0 - u) * m * 0.24 * (0.7 + 0.5 * fposmod(i / 13.0, 1.0) * -1.0 + 0.3)
			w += float((int(i) * 7 + int(s.x)) % 5)
			p(s.x - w, alj - 12 - i, w * 2.0, 2, c if int(i / 13.0) % 2 == 0 else c.darkened(0.12))
			i += 2.0
	for k in 3:
		p(0, 196 + k * 22, 480, 8, Color(0.7, 0.8, 0.78, 0.1 + 0.05 * sin(_t + k)))

func _madar() -> void:      # a könyv lapjai felröppennek
	p(0, 0, 480, 270, Color(0.96, 0.83, 0.66, 0.16))
	for s in _sz:
		var u: float = _t * 0.2 * s.v
		var x: float = fposmod(s.x + _t * 46.0 * s.v, 540.0) - 30.0
		var y: float = 60.0 + s.y * 0.6 - u * 40.0 + sin(_t * 1.6 + s.f) * 10.0
		var f := sin(_t * 9.0 * s.v + s.f)
		var c := Color("ece6d8")
		for i in 7:
			p(x - i - 1, y - f * i * 0.7, 1, 4, c.darkened(0.12))
			p(x + i, y - f * i * 0.7, 1, 4, c)
		p(x + 2, y - f * 1.5 + 1, 3, 1, Color("78716a"))

func _hang() -> void:      # hangsávokból hegyek
	p(0, 0, 480, 270, Color(0.13, 0.11, 0.22, 0.6))
	for r in 4:
		var c := Color("30294d").lerp(Color("c85690"), r / 3.6)
		for x in range(0, 480, 6):
			var h := absf(sin(x * 0.021 + r * 1.7 + _t * 0.5) * 46.0 + sin(x * 0.083 + _t * (1.6 + r * 0.4)) * 20.0 + sin(x * 0.19 - _t * 3.0) * 8.0) + 8.0
			p(x, 178 + r * 26 - h, 5, h + 100, c.darkened(0.15))
			p(x, 178 + r * 26 - h, 5, 2, c.lightened(0.35))

func _zongora() -> void:      # magától játszik, és nem szól
	p(0, 0, 480, 270, Color(0.06, 0.05, 0.08, 0.72))
	var y0 := 270.0 - 108.0 * smoothstep(0.0, 1.8, _t)
	p(0, y0 - 14, 480, 14, Color("1e1a22"))
	p(0, y0 - 14, 480, 1, Color("4c4b4a"))
	p(0, y0 - 1, 480, 2, Color("6e1a2c"))
	var most := int(_t * 3.4)
	for i in 24:
		var le: bool = (i * 5 + most * 7) % 11 == 0 or (most * 3) % 24 == i
		p(i * 20, y0, 19, 110, Color("d8d0c2") if le else Color("ece6d8"))
		p(i * 20 + 18, y0, 2, 110, Color("9a928a"))
		if le:
			p(i * 20, y0, 19, 5, Color("9a928a"))
	for i in 24:
		if i % 7 in [0, 1, 3, 4, 5]:
			p(i * 20 + 13, y0, 12, 62, Color("16121a"))
			p(i * 20 + 15, y0, 2, 56, Color("38333f"))

func _felho() -> void:      # a felhők fölött
	_sav(0, 270, Color(0.18, 0.34, 0.47, 0.94), Color(0.97, 0.79, 0.68, 0.94))
	for r in 3:
		for i in 4:
			var s: Dictionary = _sz[r * 4 + i]
			var x := fposmod(s.x - _t * (10.0 + r * 22.0), 640.0) - 130.0
			var y := 150.0 + r * 36.0
			var c := Color("d6929e").lerp(Color("fff0d0"), r / 2.0)
			var m := 0.9 + r * 0.45      # nagy, lapos, szabálytalan szélű foltok, mint a puszta egén
			var fel := PackedVector2Array()
			var al := PackedVector2Array()
			for q in [[0, 14], [16, 9], [30, 10], [44, 3], [62, 0], [80, 2], [92, 7], [112, 6], [136, 13], [118, 17], [86, 16], [58, 20], [28, 17]]:
				fel.append((Vector2(x, y) + Vector2(q[0], q[1]) * m).round())
			for q in [[28, 17], [58, 13], [90, 14], [136, 13], [118, 17], [86, 16], [58, 20]]:
				al.append((Vector2(x, y) + Vector2(q[0], q[1]) * m).round())
			Kocka.sokszog(self, fel, Color(c, _a))
			Kocka.sokszog(self, al, Color(c.darkened(0.1), _a))
	var l := roundf(sin(_t * 0.9) * 2.0)      # a szárny
	Kocka.sokszog(self, PackedVector2Array([Vector2(480, 214 + l), Vector2(250, 176 + l), Vector2(238, 160 + l), Vector2(246, 160 + l), Vector2(268, 176 + l), Vector2(480, 190 + l)]), Color(0.71, 0.75, 0.76, _a))
	Kocka.sokszog(self, PackedVector2Array([Vector2(480, 214 + l), Vector2(250, 176 + l), Vector2(480, 204 + l)]), Color(0.54, 0.6, 0.62, _a))
	if fposmod(_t, 1.4) < 0.12:
		p(238, 158 + l, 3, 3, Color("ff6a62"))

func _hold() -> void:
	p(0, 0, 480, 270, Color(0.05, 0.06, 0.13, 0.66))
	var k := Vector2(240, 330.0 - 200.0 * smoothstep(0.0, 4.0, _t)).round()
	for r in [96, 84]:
		Kocka.kor(self, k, r, Color(1.0, 0.96, 0.77, 0.08 * _a))
	Kocka.kor(self, k, 72, Color(0.94, 0.93, 0.72, _a))
	Kocka.kor(self, k + Vector2(-4, -4), 66, Color(1.0, 0.96, 0.8, _a))
	for q in [[-28, -18, 13], [18, 10, 17], [-10, 30, 9], [30, -30, 7], [-40, 14, 6]]:
		Kocka.kor(self, k + Vector2(q[0], q[1]), q[2], Color(0.85, 0.77, 0.59, 0.7 * _a))
		Kocka.kor(self, k + Vector2(q[0] + 2, q[1] + 2), q[2] - 2, Color(0.9, 0.84, 0.66, 0.8 * _a))
