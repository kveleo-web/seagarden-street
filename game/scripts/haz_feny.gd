class_name HazFeny
# A családi ház esti fényei kívülről (tools/robogo.py rajza fölé). A hazaut.gd és a haza.gd használja. m: a réteg színét kiegyenlítő függvény.

const FENT := [492, 70, 38, 32, 11]      # x, y, széles, magas, redőny
const FENT_JOBB := [578, 70, 38, 32, 17]
const LENT := [494, 128, 34, 23, 5]

static func ablak(r: Rajz, q: Array, m: Callable, c := Color("e8a850"), fuggony := Color("f8dc9c")) -> void:
	var b: int = (q[2] - 1) / 3 - 2
	for k in 3:
		var x: int = q[0] + 2 + k * (q[2] - 1) / 3
		r.p(x, q[1] + q[4] + 2, b, q[3] - q[4] - 4, m.call(c))
		r.p(x, q[1] + q[4] + 2, b, 5, m.call(fuggony))

# Az üvegtégla mögött ég a villany. alak 0..1: valaki megy föl a lépcsőn, csak kockákra esett folt látszik belőle; -1: senki.
static func lepcso(r: Rajz, m: Callable, alak := -1.0) -> void:
	var f := Vector2(lerpf(420.0, 444.0, alak), lerpf(134.0, 84.0, alak))
	for a in 6:
		for b in 8:
			var p := Vector2(roundf(412 + a * 6.5), roundf(69 + b * 6.6))
			var d := p + Vector2(2.5, 2.5) - f
			var bent := alak >= 0.0 and (absf(d.x) < 7.5 and d.y > -4.0 and d.y < 26.0 or absf(d.x) < 4.0 and d.y > -12.0 and d.y <= -4.0)
			var c: Color = [Color("e8b866"), Color("f0c878"), Color("dca858")][(a * 5 + b * 3) % 3]
			r.p(p.x, p.y, 5, 5, m.call(Color("8a5a38") if bent else c))
			r.p(p.x, p.y, 5, 1, m.call(Color("a8744a") if bent else Color("fae4a8")))
	Ragyogas.fenyfolt(r, Vector2(431, 95), 90, 90, Color(1.0, 0.78, 0.45, 0.26))

static func lampa(r: Rajz, m: Callable) -> void:      # a sarkon, a bejárat fölött
	r.p(385, 122, 5, 2, m.call(Color("4a4450")))
	r.p(386, 124, 4, 4, m.call(Color("fae4a8")))
	Ragyogas.fenyfolt(r, Vector2(386, 130), 64, 70, Color(1.0, 0.8, 0.5, 0.34))
	Ragyogas.fenyfolt(r, Vector2(366, 192), 90, 14, Color(1.0, 0.76, 0.45, 0.24))
