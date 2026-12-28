class_name Ragyogas
extends RefCounted
# Halk derengés és szirmok. A külföldiek jó szaga: néhány halvány, lassú szirom körülöttük (Virág, 2026-12-25).
# A felnövő Bluem körül ugyanez fény: meleg, tágas, évről évre nagyobb.

const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
static var _kepek := {}

# pöttyösen elfogyó ovális, egyszer rajzoljuk meg
static func folt(w: int, h: int) -> Texture2D:
	var k := Vector2i(w, h)
	if not _kepek.has(k):
		var im := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var d := Vector2((x + 0.5) / w * 2.0 - 1.0, (y + 0.5) / h * 2.0 - 1.0).length()
				var e := clampf(1.0 - d, 0.0, 1.0) * 3.0
				var fok := floorf(e + (BAYER[(y % 4) * 4 + x % 4] + 0.5) / 16.0) / 3.0
				if fok > 0.0:
					im.set_pixel(x, y, Color(1, 1, 1, fok))
		_kepek[k] = ImageTexture.create_from_image(im)
	return _kepek[k]

# közeli nézetben raszter nélkül, sok halk lépcsővel, a képernyő képpontjain
static func _finom(w: int, h: int) -> Texture2D:
	var k := Vector3i(w, h, 2)
	if not _kepek.has(k):
		var im := Image.create(w * 2, h * 2, false, Image.FORMAT_RGBA8)
		for y in h * 2:
			for x in w * 2:
				var e := clampf(1.0 - Vector2((x + 0.5) / w - 1.0, (y + 0.5) / h - 1.0).length(), 0.0, 1.0)
				im.set_pixel(x, y, Color(1, 1, 1, ceilf(e * e * (3.0 - 2.0 * e) * 14.0) / 14.0))
		_kepek[k] = ImageTexture.create_from_image(im)
	return _kepek[k]

static func fenyfolt(r: Rajz, kozep: Vector2, w: int, h: int, c: Color) -> void:
	if Dupla.be:
		r.draw_texture_rect(_finom(w, h), Rect2((kozep * 2.0 - Vector2(w, h)).round() / 2.0, Vector2(w, h)), false, c)
		return
	r.draw_texture(folt(w, h), (kozep - Vector2(w, h) / 2.0).round(), c)

# négyágú csillanás: kinyílik és elfogy; u: 0..1
static func csillan(r: CanvasItem, p: Vector2, u: float, c: Color, nagy := 3) -> void:
	var n := int(roundf(sin(u * PI) * nagy))
	var q := p.round()
	r.draw_rect(Rect2(q, Vector2.ONE), c)
	for i in range(1, n + 1):
		var e := Color(c, c.a * (1.0 - float(i) / (n + 1.0)))
		for v in [Vector2(i, 0), Vector2(-i, 0), Vector2(0, i), Vector2(0, -i)]:
			r.draw_rect(Rect2(q + v, Vector2.ONE), e)

# n szirom sodródik lefelé egy pont körül; f: eltolás, hogy ne egyszerre mozogjanak
static func szirmok(r: Rajz, kozep: Vector2, sugar: Vector2, n: int, szinek: Array, a: float, f := 0.0) -> void:
	for i in n:
		var u := fposmod(r.t * (0.055 + 0.012 * (i % 3)) + i * 0.381 + f, 1.0)
		var p := kozep + Vector2(sin(i * 2.4 + f * 9.0) * sugar.x + sin(r.t * 0.7 + i * 1.9 + f) * 7.0, (u - 0.5) * 2.0 * sugar.y)
		var c := Color(szinek[i % szinek.size()])
		c.a = a * sin(u * PI)
		var fordul := int(fposmod(r.t * 0.8 + i * 0.7, 4.0))
		var x := roundf(p.x)
		var y := roundf(p.y)
		match fordul:      # a szirom forog esés közben
			0:
				r.p(x, y, 4, 1, c)
				r.p(x + 1, y + 1, 3, 1, c)
			1:
				r.p(x, y, 2, 2, c)
				r.p(x + 1, y + 2, 2, 1, c)
			2:
				r.p(x, y + 1, 3, 1, c)
			3:
				r.p(x, y, 1, 2, c)
				r.p(x + 1, y + 1, 1, 2, c)
