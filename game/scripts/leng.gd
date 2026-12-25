class_name Leng
# A háttérrajz egy darabját mozgatja: függöny, kabát, zászló, kötél, bója. Ugyanaz a rajz, csak soronként (vagy
# oszloponként) egy-egy képponttal eltolva. A darab körül két képpont margó legyen a háttérből, így nem marad lyuk.

# lóg: fölül áll, lefelé egyre jobban leng. lobog: oszloponként hullámzik (zászló, drapéria). ring: egyben, föl-le (víz)
static func uj(j: Node, tex: Texture2D, darabok: Array, mod := "log", ero := 2.0, gyors := 1.1, z := -9) -> Rajz:
	return Rajz.uj(j, z, _rajz, {"tex": tex, "db": darabok, "mod": mod, "ero": ero, "gyors": gyors})

static func _rajz(r: Rajz) -> void:
	var ero: float = r.d.ero
	for i in r.d.db.size():
		var d: Rect2 = r.d.db[i]
		var f: float = r.t * float(r.d.gyors) + (i + 1) * 1.7
		if r.d.mod == "log":
			var szel := 0.55 + 0.45 * sin(r.t * 0.31 + i * 0.6)      # hol erősebb, hol alig
			for y in range(0, int(d.size.y), 2):
				var u := y / d.size.y
				_resz(r, Rect2(d.position + Vector2(0, y), Vector2(d.size.x, minf(2.0, d.size.y - y))), Vector2(roundf(sin(f - u * 1.4) * ero * u * szel), 0))
		elif r.d.mod == "lobog":
			for x in range(0, int(d.size.x), 3):
				_resz(r, Rect2(d.position + Vector2(x, 0), Vector2(minf(3.0, d.size.x - x), d.size.y)), Vector2(0, roundf(sin(f - x * 0.13) * ero)))
		else:
			_resz(r, d, Vector2(0, roundf(sin(f) * ero)))

static func _resz(r: Rajz, q: Rect2, el: Vector2) -> void:
	r.draw_texture_rect_region(r.d.tex, Rect2(q.position + el, q.size), q)

# Kivilágított ablakok a messzi házakon: hol az egyikben oltják el a villanyt, hol a másikban; az egyikben tévé kékül.
# A foltokat a rajzból keresi ki: kicsi, meleg fényű téglalapok a megadott kereten belül.
static func fenyek(j: Node, tex: Texture2D, keret: Rect2i, z := -9) -> Rajz:
	var kep := tex.get_image()
	if kep.is_compressed():
		kep.decompress()
	var meleg := func(p: Vector2i) -> bool:
		if not keret.has_point(p):
			return false
		var c := kep.get_pixelv(p)
		return c.a > 0.5 and c.r > 0.72 and c.r - c.b > 0.12 and c.g > 0.5
	var volt := {}
	var ab := []
	for y in range(keret.position.y, keret.end.y):
		for x in range(keret.position.x, keret.end.x):
			var p := Vector2i(x, y)
			if volt.has(p) or not meleg.call(p):
				continue
			var q := Rect2i(p, Vector2i.ONE)
			var sor := [p]
			volt[p] = true
			var n := 0
			while not sor.is_empty():
				var a: Vector2i = sor.pop_back()
				n += 1
				q = q.expand(a).expand(a + Vector2i.ONE)
				for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					if not volt.has(a + d) and meleg.call(a + d):
						volt[a + d] = true
						sor.append(a + d)
			if q.size.x <= 6 and q.size.y <= 7 and n >= 4 and n == q.size.x * q.size.y:
				ab.append([Rect2(q), kep.get_pixel(maxi(q.position.x - 1, 0), q.position.y)])
	return Rajz.uj(j, z, _feny_rajz, {"ab": ab})

static func _feny_rajz(r: Rajz) -> void:
	for i in r.d.ab.size():
		var q: Rect2 = r.d.ab[i][0]
		if i % 5 == 2:      # tévé
			var v := floorf(r.t * 3.0 + i)
			var e := 0.55 + 0.3 * sin(v * 2.3) * sin(v * 0.7)
			r.p(q.position.x, q.position.y, q.size.x, q.size.y, Color(0.42, 0.6, 0.85).lerp(r.d.ab[i][1], 1.0 - e))
		elif sin(r.t * 0.13 + i * 2.1) + 0.5 * sin(r.t * 0.31 + i) < -0.55:
			r.p(q.position.x, q.position.y, q.size.x, q.size.y, r.d.ab[i][1])
		elif i % 4 == 1:      # valaki elmegy az ablak előtt
			var u := fposmod(r.t * 0.09 + i * 0.37, 1.0) * 6.0
			if u < 1.0 and q.size.x > 2.0:
				r.p(q.position.x + floorf(u * (q.size.x - 1.0)), q.position.y + 1.0, 1, q.size.y - 1.0, r.d.ab[i][1])
