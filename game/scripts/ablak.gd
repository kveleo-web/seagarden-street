class_name Ablak
# Ami az ablakon túl történik (Virág, 2026-12-25: "ablakokban legyenek meglepik"). Ritkán, hang és felirat nélkül: aki kinéz, az látja.
# Minden meglepetés az üvegen belül marad; az osztott ablakot több téglalap adja meg.

const MACSKA := [
	["#........", "#.....#.#", ".#....###", ".########", "..######.", "..#.#.#.#"],
	["#........", "#.....#.#", ".#....###", ".########", "..######.", ".#..#..##"],
	["......#.#", "......###", "......###", ".....###.", "....####.", "#...####.", ".#######."]]
const ROKA := [["........#.", "aa.....###", "aaa#######", ".#######.b", "..#.#..#.."], ["........#.", "aa.....###", "aaa#######", ".#######.b", ".#...##.#."]]
const LUFI := [".rRr.", "rRrrr", "rrrrr", "rrrrr", ".rrr.", "..r..", "..z..", ".z...", "..z..", "...z."]
const GOLYA := [["....ww......", "...www......", "rrwwwwwwwkk.", "...wwwww.rrr"], ["............", "rrwwwwwwwkk.", "...wwwww.rrr", "....www.....", "....kk......"]]

static func uj(j: Node, uveg: Array, mik: Array, z := -9, elso := 4.0) -> Rajz:
	return Rajz.uj(j, z, _rajz, {"uveg": uveg, "mik": mik, "i": 0, "t": -elso})

# egy pont csak akkor látszik, ha üvegre esik
static func _pont(r: Rajz, x: float, y: float, w: float, h: float, c: Color) -> void:
	var q := Rect2(roundf(x), roundf(y), w, h)
	for u: Rect2 in r.d.uveg:
		var m := q.intersection(u)
		if m.has_area():
			r.draw_rect(m, c)

static func _minta(r: Rajz, sorok: Array, hol: Vector2, sz: Dictionary) -> void:
	for y in sorok.size():
		for x in (sorok[y] as String).length():
			if sz.has(sorok[y][x]):
				_pont(r, hol.x + x, hol.y + y, 1, 1, sz[sorok[y][x]])

static func _rajz(r: Rajz) -> void:
	r.d.t += r.dt
	if r.d.t < 0.0:
		return
	var m: Dictionary = r.d.mik[r.d.i % r.d.mik.size()]
	var u: float = r.d.t / float(m.ido)
	if u >= 1.0:
		r.d.i += 1
		r.d.t = -float(m.get("szunet", 7.0))
		return
	var bal: float = r.d.uveg[0].position.x
	var jobb: float = r.d.uveg[-1].end.x
	var y: float = m.get("y", 0.0)
	var c := Color(m.get("c", "0c0f1a"))
	match m.mi:
		"macska":      # végigmegy a párkányon, középen leül, benéz, továbbáll
			var ul := u > 0.36 and u < 0.68
			var x := lerpf(bal - 10.0, (bal + jobb) * 0.5, u / 0.36) if u <= 0.36 else lerpf((bal + jobb) * 0.5, jobb + 2.0, (u - 0.68) / 0.32) if u >= 0.68 else (bal + jobb) * 0.5
			var kep: Array = MACSKA[2] if ul else MACSKA[int(r.t * 6.0) % 2]
			_minta(r, kep, Vector2(roundf(x), y - kep.size()), {"#": c})
			if ul and u > 0.42 and fposmod(r.t, 2.6) > 0.16:
				_pont(r, x + 6, y - 6, 1, 1, Color("f6d36a"))
				_pont(r, x + 8, y - 6, 1, 1, Color("f6d36a"))
		"szem":      # csak két szem a sötétben; pislog, aztán nincs ott
			if u > 0.08 and u < 0.9 and fposmod(r.t, 3.4) > 0.18:
				_pont(r, m.x, y, 1, 1, Color("f6d36a"))
				_pont(r, m.x + 3, y, 1, 1, Color("f6d36a"))
		"vonat":
			for i in 14:
				var x := lerpf(jobb + 4.0, bal - 104.0, u) + i * 7.0
				_pont(r, x, y, 4, 2, Color("fff0c0"))
				_pont(r, x - 2.0, y + 2.0, 7, 1, c)
		"roka":      # megáll, visszanéz, elsurran
			var v := u / 0.45 * 0.5 if u < 0.45 else 0.5 if u < 0.7 else 0.5 + (u - 0.7) / 0.3 * 0.5
			_minta(r, ROKA[int(r.t * 7.0) % 2 if u < 0.45 or u > 0.7 else 0], Vector2(roundf(lerpf(bal - 12.0, jobb + 2.0, v)), y - 5.0), {"#": Color("a44228"), "a": Color("ecdeb8"), "b": Color("5c2018")})
		"lufi":      # elszabadult léggömb: fölfelé, egyre följebb
			_minta(r, LUFI, Vector2(roundf(lerpf(float(m.x), float(m.x) + 22.0, u) + sin(r.t * 1.1) * 3.0), roundf(lerpf(r.d.uveg[0].end.y + 6.0, r.d.uveg[0].position.y - 14.0, u))), {"r": Color(m.get("c", "c23446")), "R": Color("ffb4a0"), "z": Color(1, 1, 1, 0.55)})
		"golya":
			_minta(r, GOLYA[int(r.t * 2.4) % 2], Vector2(roundf(lerpf(bal - 14.0, jobb + 2.0, u)), roundf(y - sin(u * PI) * 12.0)), {"w": Color("eef2ee"), "k": Color("2a3032"), "r": Color("e08a2a")})
		"sarkany":      # papírsárkány, amit senki nem tart
			var h := Vector2(lerpf(bal - 8.0, jobb + 20.0, u), y + sin(r.t * 1.7) * 6.0 - u * 14.0).round()
			for q in range(-4, 5):
				_pont(r, h.x - (4 - absi(q)), h.y + q, (4 - absi(q)) * 2 + 1, 1, Color("e0303c") if q < 0 else Color("f6b85a"))
			for q in 7:
				_pont(r, h.x - 2.0 - q * 2.0, h.y + 5.0 + q + sin(r.t * 5.0 + q) * 1.5, 2, 1, Color("ecdeb8") if q % 2 else Color("4aa4aa"))
		"pok":      # leereszkedik a fonalán, aztán vissza
			var le := sin(u * PI) * float(m.h)
			_pont(r, m.x, r.d.uveg[0].position.y, 1, le, Color(0.8, 0.85, 0.9, 0.45))
			_pont(r, m.x - 1.0, r.d.uveg[0].position.y + le, 3, 2, c)
			_pont(r, m.x - 2.0, r.d.uveg[0].position.y + le + (0.0 if int(r.t * 4.0) % 2 else 1.0), 5, 1, c)
		"hal":      # egy hal kiugrik a vízből
			for q in [0.2, 0.62]:
				var e: float = (u - q) * float(m.ido) / 0.8
				if e > 0.0 and e < 1.0:
					var p := Vector2(float(m.x) + q * 40.0 + e * 13.0, y - sin(e * PI) * 13.0)
					_pont(r, p.x, p.y, 5, 2, Color("c8dad2"))
					_pont(r, p.x - 2.0, p.y + (1.0 if e > 0.5 else -1.0), 2, 2, Color("93b2ae"))
				elif e >= 1.0 and e < 1.9:
					var g := roundf((e - 1.0) * 8.0)
					_pont(r, float(m.x) + q * 40.0 + 14.0 - g, y + 1.0, g * 2.0 + 2.0, 1, Color(1, 1, 1, 0.5 * (1.9 - e)))
		"zseblampa":      # valaki keres valamit odakint
			var x := lerpf(bal - 6.0, jobb + 6.0, u)
			var h := Vector2(x + 12.0 * cos(r.t * 0.9), y + 3.0 * sin(r.t * 1.3))
			for q in range(-3, 4):
				_pont(r, h.x - (5 - absi(q)), h.y + q, (5 - absi(q)) * 2, 1, Color(1.0, 0.95, 0.7, 0.3))
			_pont(r, x, y - 6.0, 2, 2, Color("fff4c4"))

# A határőr a bódé ablakában: könyököl, lélegzik, néha fölnéz, aztán visszaejti a fejét a tenyerébe.
static func hataror(j: Node, z := -9) -> Rajz:
	return Rajz.uj(j, z, func(r: Rajz):
		var o := Vector2(341, 131)
		var kep: Texture2D = r.d.kep
		var s := fposmod(r.t, 11.0)
		var fel := smoothstep(6.0, 6.7, s) * (1.0 - smoothstep(8.8, 10.2, s))      # gyorsan föl, lassan vissza
		var le := 1.0 if sin(r.t * 1.5) > 0.35 else 0.0
		r.draw_texture_rect_region(kep, Rect2(o + Vector2(0, le), Vector2(40, 32 - le)), Rect2(40, 0, 40, 32 - le))
		r.draw_texture_rect_region(kep, Rect2(o + Vector2(roundf(fel * 2.0), roundf(le - fel * 2.0)), Vector2(39 - roundf(fel * 2.0), 23)), Rect2(0, 0, 39 - roundf(fel * 2.0), 23))
		for i in 5:      # a kávéja gőzöl
			var u := fposmod(r.t * 0.28 + i * 0.2, 1.0)
			r.p(o.x + 36.0 + sin(r.t * 1.2 + i * 2.0) * 1.4, o.y + 25.0 - u * 13.0, 1, 1, Color(1, 1, 1, 0.55 * (1.0 - u))), {"kep": load("res://art/auto/hatar_or.png")})
