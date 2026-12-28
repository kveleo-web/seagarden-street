class_name Kocka
# Vonal, kör, sokszög kész képpontokból. A játék a képernyő valódi felbontásán mozog (sima mozgás; Virág, 2026-12-28: „ezerszer smoothabb”),
# ezért minden ferde és kerek formát itt kell képpontonként kirakni, különben finomabb lenne a rajznál.

static func vonal(r: CanvasItem, a: Vector2, b: Vector2, c: Color, w := 1.0) -> void:
	var e := 0.5 if w < 1.0 else 1.0      # közeli nézetben fél egység egy képpont
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y)) / e)
	var v := maxf(w, e)
	var volt := Vector2.INF
	for i in n + 1:
		var p := (a.lerp(b, float(i) / maxi(n, 1)) / e - Vector2.ONE * (v / e - 1.0) / 2.0).round() * e
		if p != volt:
			r.draw_rect(Rect2(p, Vector2(v, v)), c)
		volt = p

static func kor(r: CanvasItem, k: Vector2, s: float, c: Color) -> void:
	for y in range(int(floorf(k.y - s)), int(ceilf(k.y + s)) + 1):
		var d := s * s - (y + 0.5 - k.y) * (y + 0.5 - k.y)
		if d > 0.0:
			var x0 := roundf(k.x - sqrt(d))
			r.draw_rect(Rect2(x0, y, roundf(k.x + sqrt(d)) - x0, 1), c)

static func iv(r: CanvasItem, k: Vector2, s: float, c: Color, w := 1.0) -> void:
	var volt := {}
	var n := int(s * 8.0)
	for i in n:
		var p := (k + Vector2.from_angle(TAU * i / n) * s - Vector2.ONE * w / 2.0).round()
		if not volt.has(p):
			volt[p] = true
			r.draw_rect(Rect2(p, Vector2(w, w)), c)

static func sokszog(r: CanvasItem, q: PackedVector2Array, c: Color) -> void:
	var y0 := INF
	var y1 := -INF
	for p in q:
		y0 = minf(y0, p.y)
		y1 = maxf(y1, p.y)
	for y in range(int(floorf(y0)), int(ceilf(y1))):
		var m := y + 0.5
		var xs: Array[float] = []
		for i in q.size():
			var a := q[i]
			var b := q[(i + 1) % q.size()]
			if (a.y <= m) != (b.y <= m):
				xs.append(a.x + (b.x - a.x) * (m - a.y) / (b.y - a.y))
		xs.sort()
		for i in range(0, xs.size() - 1, 2):
			var x := roundf(xs[i])
			if roundf(xs[i + 1]) > x:
				r.draw_rect(Rect2(x, y, roundf(xs[i + 1]) - x, 1), c)
