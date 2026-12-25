class_name Csocso
extends RefCounted
# A Bleibe játéksarka a folyosó üvegfala mögött: mozgásra fölkapcsol a lámpája, és a csocsó magában játszik egy gólig.

static func uj(j: Jelenet, mikor: Callable) -> Rajz:
	return Rajz.uj(j, -9, func(r: Rajz):
		if r.d.t < 0.0:
			if not mikor.call():
				return
			r.d.t = 0.0
			Beall.hang("kattan", -10.0, 0.7)
		r.d.t += r.dt
		var t: float = r.d.t
		var g := minf(t, 3.4)
		if t > 0.6:
			r.p(620, 98, 100, 107, Color(1.0, 0.9, 0.6, 0.2 if t > 0.8 or fposmod(t, 0.1) < 0.05 else 0.05))
		for i in 5:      # öt rúd, mindkét csapat narancsban
			var x := 648.0 + i * 8.0
			var e := roundf(sin(g * (5.0 + i) + i * 2.0) * 2.0)
			r.p(x - 1, 164 + e, 3, 3, Color("e08a2a"))
			r.p(x - 1, 169 + e, 3, 3, Color("e08a2a"))
			r.p(x - 1, 155 + e, 3, 4, Color("22283e"))
		if int(g / 0.45) > r.d.n:
			r.d.n = int(g / 0.45)
			Beall.hang("lepes" if r.d.n < 7 else "ding", -15.0, 1.5 + (r.d.n % 3) * 0.2 if r.d.n < 7 else 0.9)
		r.p(664.0 + sin(g * 4.1) * 17.0 if g < 3.4 else 685.0, 167.0 + sin(g * 6.3) * 3.0, 2, 2, Color("fffbe6")), {"t": -1.0, "n": 0})
