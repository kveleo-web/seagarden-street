class_name Mutatvany
# A megpiszkálható apróságok jelenetenként. Semmi nem magyarázza őket, és egyik sem kell a továbbjutáshoz.
# Mindegyik a háttérkép egy darabját mozgatja (Targy), vagy egy kis réteget rajzol (Rajz).

# Bluem kinyúl, és a mozdulat közepén történik meg a dolog
static func _nyul(j: Jelenet, fn: Callable) -> void:
	j.jatekos.play("nyul")
	await j.var_(0.4)
	fn.call()
	await j.var_(0.45)
	if j.jatekos:
		j.allj(j.jatekos)

# szétszóródó képpontok: levél, por, víz
static func szor(j: Node, z: int, db: int, honnan: Rect2, vx: Vector2, vy: Vector2, g: float, ido: float, szinek: Array, padlo := 999.0, hossz := 1.0) -> void:
	var r: Array = []
	for i in db:
		r.append({"p": Vector2(randf_range(honnan.position.x, honnan.end.x), randf_range(honnan.position.y, honnan.end.y)), "v": Vector2(randf_range(vx.x, vx.y), randf_range(vy.x, vy.y)), "c": szinek.pick_random(), "f": randf() * TAU, "i": ido * randf_range(0.6, 1.0)})
	var n := Rajz.uj(j, z, func(n: Rajz):
		for a in r:
			if a.p.y < padlo:
				a.v.y += g * n.dt
				a.p += (a.v + Vector2(sin(n.t * 3.0 + a.f) * 9.0, 0)) * n.dt
			var c: Color = a.c
			c.a *= 1.0 - smoothstep(a.i * 0.7, a.i, n.t)
			n.p(a.p.x, a.p.y, hossz if sin(n.t * 5.0 + a.f) > 0.0 else 1.0, 1, c))
	j.get_tree().create_timer(ido, false).timeout.connect(func(): if is_instance_valid(n): n.queue_free())

# --- FLIDA ---
const CICA := [["..........a.a", "a.........aaa", ".a........aaa", ".aaaaaaaaaaa.", "..aaaaaaaaa..", "..a.a...a.a..", ".a...a.a...a."],
	["..........a.a", "a.........aaa", ".a........aaa", ".aaaaaaaaaaa.", "..aaaaaaaaa..", "...aa....aa..", "...aa....aa.."]]

const KUTYA := ["......aaaa....", ".....aaaaada..", "....bbaaaaaacd", "....bbaaaaacc.", "....bb.aaac...", ".....eeeee....", "....aaaaac....", "...aaaaaacc...", "..aaaaaaacc...", "..aaaaaaacc...", ".aaaaaabacc...", ".aaaaabbac....", ".aaaaab.ac....", ".aabbbb.ac....", ".aaaaac.acc..."]
static func flida(j: Jelenet) -> void:
	# a sövényben két szem; ha valaki megrázza a fát, egy macska elszalad
	var cica := {"x": 92.0, "fut": false}
	Rajz.uj(j, -8, func(n: Rajz):
		if not n.d.fut:
			var kozel: float = absf((j as Node).bluem.position.x - 92.0) if j.bluem else 99.0
			if kozel < 60.0 and fposmod(n.t, 3.4) > 0.16:
				n.p(90, 199, 1, 1, Color("d8e8c4"))
				n.p(93, 199, 1, 1, Color("d8e8c4"))
		elif n.d.x > -20.0:
			n.d.x -= 74.0 * n.dt
			n.minta(CICA[int(n.d.x / 5.0) % 2], Vector2(n.d.x, 203), {"a": Color("0a0c15")}, true), cica)
	j.diszlet(28, 62, func(): await _nyul(j, func():
		Beall.hang("lepes", -8.0, 0.6)
		szor(j, 1, 46, Rect2(8, 84, 74, 60), Vector2(-12, 14), Vector2(6, 26), 16.0, 5.0, [Color("c25e36"), Color("a44228"), Color("e08a2a")], 206.0, 2.0)
		cica.fut = true
		Beall.hang("cica", -8.0)), Rect2(8, 78, 76, 74), Vector2(44, 128))
	# Egy kutya a fához kötve, az esőben. A bolt ajtaját nézi. Ha Bluem megsimogatja, hozzábújik, megrázza magát, örül neki,
	# és onnantól őt figyeli; amikor Bluem elindul, utánaugrik, ameddig a póráz engedi.
	Beall.allat = false
	Beall.ment()
	var ku := {"i": 99.0, "simi": false, "utana": 99.0, "ment": false}
	Rajz.uj(j, -7, func(n: Rajz):
		n.d.i += n.dt
		n.d.utana += n.dt
		var i: float = n.d.i
		var bx: float = j.bluem.position.x if j.bluem else 999.0
		if n.d.simi and i > 3.0 and bx > 98.0 and not n.d.ment:
			n.d.ment = true
			n.d.utana = 0.0
			Beall.hang("kutya_nyusz", -13.0, 1.04)
		if bx < 80.0 and i > 3.0:
			n.d.ment = false
		var bujik: bool = i < 1.1
		var raz: bool = i > 1.1 and i < 1.9
		var orul: bool = i < 9.0 or (n.d.simi and bx < 150.0)
		var balra: bool = (orul or n.d.simi) and bx < 58.0
		var sz := {"a": Color("8a5a3a"), "b": Color("64402c"), "c": Color("b88a5c"), "d": Color("1d1520"), "e": Color("c23446")}
		if bujik:      # lehunyja a szemét
			sz.d = sz.b
		var x := 52.0 + (1.0 if raz and int(i * 22.0) % 2 else 0.0)
		var y := 194.0 + (1.0 if fposmod(n.t, 2.6) < 0.5 and not raz else 0.0)
		if bujik:
			x += (-1.0 if balra else 1.0) * roundf(minf(1.0, i * 4.0) * 2.0)
		if i > 2.1 and i < 2.4:
			y = 192.0
		if n.d.utana < 1.2:      # utána, ameddig a póráz engedi
			x += roundf(sin(minf(n.d.utana / 1.2, 1.0) * PI) * 5.0)
			y -= 2.0 * absf(sin(n.d.utana * 8.0))
		for k in 22:      # a póráz a fa és a nyaka között; ha húzza, megfeszül
			n.p(43 + k * (x - 38.8) / 22.0, 196.0 + sin(k / 21.0 * PI) * (2.0 if n.d.utana < 1.2 else 7.0) - k * 0.1, 1, 1, Color("5a3038"))
		n.p(x, 210, 15, 1, Color(0.03, 0.02, 0.07, 0.5))
		n.minta(KUTYA, Vector2(x, roundf(y)), sz, balra)
		var fk := int(n.t * (9.0 if orul else 0.8)) % 2 if orul or fposmod(n.t, 7.0) < 1.5 else 0
		n.p((x + 13 if balra else x - 2), roundf(y) + 13 - fk * 2, 3, 1, sz.b), ku)
	j.targy(58, 84, func(): await _nyul(j, func():
		j.bluem.flip_h = true
		ku.i = 0.0
		ku.simi = true
		Beall.hang("kutya_nyusz", -9.0)
		Beall.allat = true
		Beall.ment()
		await j.var_(1.1)
		Beall.hang("eso", -14.0, 1.9)
		szor(j, 1, 34, Rect2(52, 194, 14, 10), Vector2(-46, 46), Vector2(-44, -6), 130.0, 0.9, [Color("9aa2d0"), Color("c8ccec")], 210.0)
		await j.get_tree().create_timer(0.8, false).timeout
		Beall.hang("kutya_orul", -7.0)), Rect2(46, 190, 24, 21), Vector2(60, 190))
	# bicikli: csenget, és a lámpája felvillan
	var bici := {"i": 9.0}
	Rajz.uj(j, -8, func(n: Rajz):
		n.d.i += n.dt
		if n.d.i > 1.7:
			return
		for x in 34:
			for y in range(-int(x * 0.3) - 1, int(x * 0.3) + 2):
				if (x + y) % 2 == 0 and x < 34.0 * (1.0 - n.d.i / 1.7) + 6.0:
					n.p(137 - x, 194 + y, 1, 1, Color(1.0, 0.92, 0.66, 0.42 * (1.0 - x / 40.0))), bici)
	j.diszlet(138, 162, func(): await _nyul(j, func():
		bici.i = 0.0
		Beall.hang("ding", -9.0, 1.9)
		await j.var_(0.16)
		Beall.hang("ding", -11.0, 1.9)), Rect2(134, 184, 32, 24), Vector2(143, 189))
	# a lámpaoszlop: belerúg, és az egész utca elsötétül; az ablakok egyenként jönnek vissza
	var utca := {"i": 99.0}
	var fenyek := [[10, 168, 7, 5], [52, 171, 4, 5], [96, 159, 4, 5], [96, 171, 4, 5], [104, 171, 4, 5], [108, 136, 4, 4], [142, 173, 4, 5], [113, 112, 10, 5]]
	Rajz.uj(j, -8, func(n: Rajz):
		n.d.i += n.dt
		for i in fenyek.size():
			if n.d.i > 0.05 + i * 0.03 and n.d.i < 1.5 + i * 0.42 and not (n.d.i > 1.3 + i * 0.42 and fposmod(n.d.i, 0.12) < 0.06):
				n.p(fenyek[i][0], fenyek[i][1], fenyek[i][2], fenyek[i][3], Color("161328")), utca)
	j.diszlet(106, 125, func(): await _nyul(j, func():
		Beall.hang("kattan", -4.0, 0.5)
		utca.i = 0.0
		j._neon.visible = false
		await j.var_(4.6)
		if is_instance_valid(j._neon):
			j._neon.visible = true), Rect2(108, 108, 30, 98), Vector2(118, 115))
	# a pult képernyője: a boltban mindenkit néznek; Bluem saját magát látja, és mögötte az őrt
	Rajz.uj(j, -2, func(n: Rajz):
		n.p(204, 165, 9, 7, Color("1f566c"))
		if j.bluem and j.orseg:
			n.p(204 + clampf(j.bluem.position.x / 720.0, 0, 1) * 8, 168, 1, 3, Color("c4e8dc"))
			n.p(204 + clampf(j.orseg.position.x / 720.0, 0, 1) * 8, 167, 1, 4, Color("16303e"))
		if fposmod(n.t, 2.0) < 1.0:
			n.p(212, 165, 1, 1, Color("ff6a62")))
	j.targy(196, 220, func(): await _tevé(j), Rect2(200, 160, 18, 17), Vector2(208, 160))

static func _tevé(j: Jelenet) -> void:
	j.jatekos.flip_h = false
	var sv := SubViewport.new()
	sv.size = Vector2i(120, 84)
	sv.world_2d = j.get_viewport().world_2d
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	j.add_child(sv)
	var k := Camera2D.new()
	k.position = Vector2(228, 184)
	sv.add_child(k)
	k.make_current()
	var keret := Rajz.uj(j.ui, 0, func(n: Rajz):
		n.p(292, 30, 136, 104, Color("1d1922"))
		n.p(294, 32, 132, 100, Color("304248"))
		n.p(294, 32, 132, 2, Color("52666c"))
		n.p(298, 36, 124, 88, Color("0d0b17"))
		n.p(414, 127, 3, 2, Color("ff6a62") if fposmod(n.t, 1.0) < 0.5 else Color("6a1a26")))
	var kep := TextureRect.new()
	kep.texture = sv.get_texture()
	kep.position = Vector2(300, 38)
	kep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type canvas_item;
void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float y = dot(c, vec3(0.3, 0.55, 0.15)) * 1.7;
	float s = floor(UV.y * 84.0);
	float b = mod(s + floor(UV.x * 120.0), 2.0) * 0.12;
	y = floor((y + b) * 4.0) / 4.0;
	COLOR = vec4(mix(vec3(0.05, 0.1, 0.14), vec3(0.72, 0.95, 0.88), clamp(y, 0.0, 1.0)) * (mod(s + floor(TIME * 14.0), 14.0) < 1.0 ? 1.25 : 1.0), 1.0);
}"""
	kep.material = m
	keret.add_child(kep)
	Beall.hang("kattan", -12.0, 1.4)
	await j.var_(1.0)
	j.jatekos.play("nyul")            # integet magának
	await j.var_(1.1)
	j.allj(j.jatekos)
	if j.orseg:
		j.orseg.flip_h = j.bluem.position.x < j.orseg.position.x
	j.sugo("sug_tovabb")
	await j.var_nyomas()
	j.sugo("")
	keret.queue_free()
	sv.queue_free()

# --- az ovi előtt ---
static func ovi_kint(j: Jelenet) -> void:
	# varjak a fán: felrebbennek, körbeszállnak, és visszaülnek
	var v := {"i": 99.0}
	var agak := [[8, 124], [22, 116], [35, 112], [50, 110], [62, 118], [72, 128], [28, 131]]
	Rajz.uj(j, -8, func(n: Rajz):
		n.d.i += n.dt
		for i in agak.size():
			var h := Vector2(agak[i][0], agak[i][1])
			var c := Color("0a0c15")
			var u: float = clampf((n.d.i - i * 0.09) / (6.0 + i * 0.25), 0.0, 1.0)
			if n.d.i > 90.0 or u <= 0.0 or u >= 1.0:
				n.p(h.x, h.y, 4, 2, c)
				n.p(h.x + (3 if fposmod(n.t + i * 1.7, 5.0) < 3.6 else 0), h.y - 1, 2, 2, c)
				n.p(h.x - 1, h.y + 1, 1, 1, c)
				continue
			var a := u * TAU
			var q := h + Vector2(sin(a) * (60.0 + i * 9.0) + sin(a * 2.0) * 20.0, -(1.0 - cos(a)) * (30.0 + i * 3.0))
			var f := int(n.t * 9.0 + i) % 3
			n.p(q.x, q.y, 3, 1, c)
			n.p(q.x - 2, q.y - [2, 0, -1][f], 2, 1, c)
			n.p(q.x + 3, q.y - [2, 0, -1][f], 2, 1, c), v)
	j.diszlet(22, 56, func(): await _nyul(j, func():
		if v.i > 8.0:
			v.i = 0.0
		for i in 5:
			Beall.hang("lepes", -16.0, 1.9 + i * 0.1)
			await j.var_(0.07)), Rect2(0, 96, 84, 108), Vector2(34, 150))
	# az ablakon belül gyerekek bukkannak fel, és integetnek
	var ab := {"i": 99.0}
	Rajz.uj(j, -8, func(n: Rajz):
		n.d.i += n.dt
		for i in 4:
			var u: float = smoothstep(0.2 + i * 0.35, 0.6 + i * 0.35, n.d.i) * (1.0 - smoothstep(4.6 + i * 0.2, 5.0 + i * 0.2, n.d.i))
			var x := 318.0 + i * 13.0
			var y := 173.0 - roundf(u * (13.0 + i % 2 * 3))
			if u <= 0.02:
				continue
			for q in int(173.0 - y):
				var w: float = [3, 5, 7, 7, 7, 5, 4, 8, 10][mini(q, 8)]
				n.p(x - floorf(w / 2.0), y + q, w, 1, Color("4e3440"))
			var k := sin(n.t * 9.0 + i) * 2.0
			if u > 0.9:
				n.p(x + 6 + k, y - 1, 2, 3, Color("4e3440"))
				n.p(x + 5 + k * 0.5, y + 2, 1, 7, Color("4e3440")), ab)
	j.diszlet(318, 352, func(): await _nyul(j, func():
		Beall.hang("kattan", -10.0, 1.3)
		if ab.i > 5.5:
			ab.i = 0.0), Rect2(306, 138, 66, 52), Vector2(338, 146))

	# a másik ablakban egyetlen gyerek áll, háttal a többieknek. Arra megy, amerre Bluem, és azt csinálja, amit ő.
	var tk := {"x": 256.0, "a": 0.0, "kez": 0.0, "nyom": Vector2.ZERO, "ny": 0.0}
	Rajz.uj(j, -8, func(n: Rajz):
		if j.bluem == null:
			return
		var b: Dictionary = n.d
		var kozel: bool = absf(j.bluem.position.x - 256.0) < 52.0
		b.a = move_toward(b.a, 1.0 if kozel else 0.0, n.dt * 1.4)
		b.x = move_toward(b.x, clampf(j.bluem.position.x, 240.0, 272.0), n.dt * 30.0)
		b.kez = maxf(0.0, b.kez - n.dt)
		b.ny = maxf(0.0, b.ny - n.dt * 0.12)
		var c := Color("4e3440")
		var fel: float = roundf(smoothstep(0.0, 1.0, b.a) * 19.0)
		for q in int(fel):
			var w: int = [3, 5, 7, 7, 7, 7, 5, 3, 7, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9][q]
			_uveg(n, b.x - floorf(w / 2.0), 172.0 - fel + q, w, c)
		if b.kez > 0.0 and fel > 17.0:      # a tenyere az üvegen, ott, ahol Bluemé
			_uveg(n, b.x + 6, 158, 3, c)
			_uveg(n, b.x + 5, 159, 5, c)
			_uveg(n, b.x + 5, 160, 4, c)
			for q in 5:
				_uveg(n, b.x + 5, 161 + q, 2, c)
		elif b.ny > 0.0:                    # a lenyomata még ott van egy ideig
			for y in 4:
				for x in 5:
					if (x + y) % 2 == 0:
						_uveg(n, b.nyom.x + x, b.nyom.y + y, 1, Color(1, 1, 1, 0.75 * b.ny)), tk)
	j.targy(222, 246, func(): await _nyul(j, func():
		tk.kez = 1.6
		tk.ny = 1.0
		tk.nyom = Vector2(roundf(tk.x) + 5, 157)), Rect2(224, 138, 62, 38), Vector2(240, 146))

# csak az üvegtáblák területére rajzol: a keretre és az osztóra nem lóg rá semmi
static func _uveg(n: Rajz, x: float, y: float, w: float, c: Color) -> void:
	if y < 140.0 or y > 171.0 or (y >= 150.0 and y < 151.0):
		return
	for i in int(w):
		var px := roundf(x) + i
		if (px >= 233.0 and px < 245.0) or (px >= 247.0 and px < 265.0) or (px >= 267.0 and px < 279.0):
			n.p(px, y, 1, 1, c)

# --- az oviban, a kör előtt ---
static func ovi(j: Jelenet) -> void:
	const P := "res://art/fejezet1/ovi_panel.png"
	# pöttyös labda: elgurul, visszapattan a faltól
	var l := {"x": 330.5, "y": 243.0, "v": 0.0, "f": 0.0, "h": 0.0, "vh": 0.0}
	var kep: Texture2D = load(P)
	Rajz.uj(j, 3, func(n: Rajz):
		n.draw_texture_rect_region(kep, Rect2(320, 233, 22, 22), Rect2(298, 233, 22, 22))
		var b: Dictionary = n.d
		b.v = move_toward(b.v, 0.0, 16.0 * n.dt)
		b.x += b.v * n.dt
		b.f += b.v * n.dt / 10.0
		b.vh -= 260.0 * n.dt
		b.h = maxf(0.0, b.h + b.vh * n.dt)
		if b.h == 0.0 and b.vh < -30.0:
			b.vh *= -0.55
			Beall.hang("lepes", -16.0, 1.4)
		if b.x > 468.0 or b.x < 292.0:
			b.x = clampf(b.x, 292.0, 468.0)
			b.v *= -0.8
			Beall.hang("lepes", -10.0, 1.2)
		n.p(b.x - 8, b.y + 9, 17, 2, Color(0.05, 0.03, 0.08, 0.5))
		for y in range(-9, 10):
			var w := roundf(sqrt(90.0 - y * y))
			n.p(b.x - w, b.y - b.h + y, w * 2 + 1, 1, Color("2f5677"))
			if y < 3:
				n.p(b.x - w, b.y - b.h + y, w * (1.3 if y < -2 else 0.9), 1, Color("4c7490"))
		for i in 6:
			var a: float = b.f + i * TAU / 6.0
			var r := 6.0 if i % 2 else 5.0
			var q := Vector2(cos(a), sin(a)) * r
			n.p(b.x + q.x - 1, b.y - b.h + q.y - 1, 3, 2, Color("dfe9e2")), l)
	j.diszlet(322, 346, func(): await _nyul(j, func():
		l.v = 118.0 if j.bluem.position.x < l.x + 4.0 else -96.0
		l.vh = 90.0
		Beall.hang("lepes", -4.0, 0.9)), Rect2(318, 231, 26, 26), Vector2(330, 236))
	# építőkocka: a zöld lezuhan, aztán vissza lehet tenni
	var z := Targy.uj(j, P, Rect2(357, 231, 12, 14), [[Rect2(378, 231, 12, 13), Vector2(357, 231)]], PackedVector2Array(), 3)
	j.diszlet(350, 372, func(): await _nyul(j, func():
		z.aktiv = true
		var le := z.elt == Vector2.ZERO
		var tw := z.create_tween()
		if le:
			tw.tween_property(z, "elt", Vector2(9, -5), 0.12)
			tw.tween_property(z, "elt", Vector2(20, 9), 0.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			tw.tween_property(z, "elt", Vector2(24, 6), 0.08)
			tw.tween_property(z, "elt", Vector2(27, 9), 0.08)
			tw.tween_callback(func(): Beall.hang("kattan", -6.0, 0.8))
		else:
			tw.tween_property(z, "elt", Vector2(12, -8), 0.3)
			tw.tween_property(z, "elt", Vector2.ZERO, 0.2)
			tw.tween_callback(func(): Beall.hang("kattan", -10.0, 1.2))), Rect2(350, 230, 26, 26), Vector2(363, 233))
	# búgócsiga a polcon: a padlón pörög tovább
	var cs := {"i": 99.0}
	Rajz.uj(j, 1, func(n: Rajz):
		n.d.i += n.dt
		if n.d.i > 7.0:
			return
		var u: float = n.d.i / 7.0
		var x := 404.0 + sin(u * 11.0) * 20.0 * (1.0 - u)
		var y := 222.0 + cos(u * 11.0) * 4.0
		var d := roundf(sin(n.d.i * 24.0) * (0.5 + 3.0 * u * u))
		var c := [Color("e0303c"), Color("f6b85a"), Color("358a98"), Color("62a052")]
		n.p(x - 5, y + 1, 11, 1, Color(0.05, 0.03, 0.08, 0.5))
		for q in 9:
			var w: float = [1, 1, 3, 9, 13, 11, 7, 3, 1][q]
			n.p(x - floorf(w / 2.0) + roundf(d * (8 - q) / 8.0), y - 9 + q, w, 1, c[(int(n.d.i * 20.0) + q) % 4] if q > 2 else Color("ecdeb8")), cs)
	j.diszlet(400, 430, func(): await _nyul(j, func():
		cs.i = 0.0
		Beall.hang("harsanas", -20.0, 2.4)), Rect2(404, 132, 24, 22), Vector2(416, 137))
	# a papírmadarak körberepülnek a terem fölött
	var m := {"i": 99.0}
	Rajz.uj(j, 1, func(n: Rajz):
		n.d.i += n.dt
		var u: float = n.d.i / 7.5
		if u > 1.0:
			return
		for i in 3:
			var a := u * TAU + i * 0.5
			var q := Vector2(338.0 - sin(a) * 150.0 - (1.0 - cos(a)) * 40.0 + i * 16.0, 119.0 + sin(a * 3.0) * 12.0 - i * 5)
			var f := int(n.t * 7.0 + i) % 2
			var c: Color = [Color("eef2ee"), Color("ff6a62"), Color("f6b85a")][i]
			n.p(q.x - 5, q.y - (3 if f else 0), 4, 2, c)
			n.p(q.x + 2, q.y - (3 if f else 0), 4, 2, c.darkened(0.2))
			n.p(q.x - 2, q.y, 5, 1, c), m)
	j.targy(304, 321, func(): await _nyul(j, func():
		m.i = 0.0
		Beall.hang("lepes", -14.0, 1.8)), Rect2(312, 110, 52, 24), Vector2(332, 118))

# A kör után az egész terem az övé (Virág, 2026-12-30: „lehessen további dolgokat csinálni az oviban”). e: ahogy a kör véget ért; szót erről senki nem ejt, csak a gyerekek mozdulata más.
static func ovi_bent(j: Ovi) -> void:
	const P := "res://art/fejezet1/ovi_panel.png"
	# gyűrűpiramis: szétesik; ha jól ment, a kislány segít összerakni
	var g := {"u": 0.0, "d": null}
	var kep: Texture2D = load(P)
	var folt: Texture2D = load("res://art/fejezet1/ovi_folt.png")
	Rajz.uj(j, 3, func(n: Rajz):      # a padló a helyükön (tools/ovi_folt.py)
		if g.d and g.d.aktiv:
			n.draw_texture_rect_region(folt, Rect2(60, 222, 52, 34), Rect2(0, 0, 52, 34))
		if g.u > 0.0:
			n.draw_texture_rect_region(folt, Rect2(122, 222, 30, 34), Rect2(62, 0, 30, 34)))
	const GY := [[131, 227, 11, 5], [131, 232, 11, 4], [129, 236, 14, 4], [127, 240, 18, 4], [125, 244, 22, 4]]
	Rajz.uj(j, 3, func(n: Rajz):
		if n.d.u <= 0.0:
			return
		n.p(135, 230, 2, 18, Color("8f6a42"))
		for q in 5:
			var r_: Array = GY[q]
			var u: float = smoothstep(0.0, 1.0, clampf(n.d.u * 1.6 - q * 0.12, 0.0, 1.0))
			var ir: float = [-26.0, 22.0, -17.0, 13.0, 0.0][q]
			n.draw_texture_rect_region(kep, Rect2(roundf(r_[0] + ir * u), roundf(r_[1] + (246.0 - r_[1]) * u - sin(u * PI) * 9.0), r_[2], r_[3]), Rect2(r_[0], r_[1], r_[2], r_[3])), g)
	j.diszlet(122, 150, func(): await _nyul(j, func():
		var le: bool = g.u < 0.5
		Beall.hang("kattan", -8.0, 1.1)
		var tw := j.create_tween()
		tw.tween_method(func(v): g.u = v, 0.0 if le else 1.0, 1.0 if le else 0.0, 0.7)
		await tw.finished
		Beall.hang("kattan", -12.0, 1.4)
		if le and j.eredmeny == "jo":
			j.a.play("nyul")
			await j.var_(0.8)
			tw = j.create_tween()
			tw.tween_method(func(v): g.u = v, 1.0, 0.0, 0.9)
			await tw.finished
			j.allj(j.a)), Rect2(124, 226, 24, 24), Vector2(136, 228))
	var d := Targy.uj(j, P, Rect2(64, 229, 45, 24), [], PackedVector2Array([Vector2(66, 234), Vector2(73, 234), Vector2(73, 235), Vector2(86, 235), Vector2(86, 236), Vector2(94, 236), Vector2(94, 231), Vector2(107, 231), Vector2(107, 245), Vector2(108, 245), Vector2(108, 248), Vector2(105, 248), Vector2(104, 251), Vector2(103, 253), Vector2(99, 253), Vector2(97, 251), Vector2(96, 248), Vector2(90, 248), Vector2(88, 252), Vector2(87, 253), Vector2(84, 253), Vector2(82, 251), Vector2(81, 248), Vector2(79, 248), Vector2(77, 252), Vector2(76, 253), Vector2(73, 253), Vector2(71, 251), Vector2(70, 248), Vector2(66, 248), Vector2(66, 245), Vector2(70, 245), Vector2(70, 240), Vector2(68, 237), Vector2(66, 235)]), 3)
	g.d = d
	# dömper: elgurul, és nekimegy a gyűrűknek. Az autós fiú odajön: ha jól ment a kör, visszatolja neki; ha nem, elhúzza magának.
	j.diszlet(72, 104, func(): await _nyul(j, func():
		if d.elt.x != 0.0:
			return
		d.aktiv = true
		Beall.hang("dorom", -16.0, 1.6)
		var tw := d.create_tween()
		tw.tween_property(d, "elt:x", 15.0, 0.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		await tw.finished
		if g.u < 0.5:
			Beall.hang("kattan", -6.0, 0.9)
			var t2 := j.create_tween()
			t2.tween_method(func(v): g.u = v, 0.0, 1.0, 0.6)
		if j.eredmeny == "":      # a kör előtt még ül: a dömper magától áll meg
			return
		var jo := j.eredmeny == "jo"
		while j.b.animation == "walk":      # előbb odaér, ahová tartott (Ovi._kerulik)
			await j.get_tree().process_frame
		await j.setal(j.b, 128.0, 34)
		j.b.flip_h = true
		j.b.play("nyul")
		await j.var_(0.4)
		tw = d.create_tween()
		tw.tween_property(d, "elt:x", 0.0 if jo else -46.0, 1.1).set_trans(Tween.TRANS_SINE)
		Beall.hang("dorom", -16.0, 1.5 if jo else 1.2)
		if not jo:
			await j.setal(j.b, 84.0, 34)
			j.b.flip_h = true
		j.allj(j.b)), Rect2(64, 228, 45, 26), Vector2(86, 230))
	# piros telefon a polcon: megcsörren, valaki mond bele valamit, aztán búg
	var tl := {"i": 99.0}
	Rajz.uj(j, 1, func(n: Rajz):
		n.d.i += n.dt
		if n.d.i < 1.5 and fposmod(n.d.i, 0.75) < 0.5:
			var x := 1 if fposmod(n.t, 0.12) < 0.06 else -1
			n.draw_texture_rect_region(kep, Rect2(409 + x, 157, 17, 5), Rect2(409, 157, 17, 5)), tl)
	j.diszlet(404, 432, func(): await _nyul(j, func():
		if tl.i < 5.0:
			return
		tl.i = 0.0
		for i in 2:
			Beall.hang("robogo_cseng", -20.0, 1.5)
			await j.var_(0.75)
		Beall.hang("suttog", -18.0, 1.3)), Rect2(408, 155, 18, 15), Vector2(416, 156))
	# kabátok a fogason: végigfut rajtuk, ahogy elhúzza a kezét
	var kb := {"i": 99.0}
	Rajz.uj(j, -7, func(n: Rajz):
		n.d.i += n.dt
		if n.d.i > 3.0:
			return
		n.p(313, 157, 64, 3, Color("7c7a68"))
		n.p(313, 160, 64, 2, Color("2e4442"))
		n.p(313, 162, 64, 23, Color("4a6660"))
		for i in 6:
			var x: int = 313 + i * 11
			var l := maxf(0.0, n.d.i - i * 0.1)
			var ki := roundf(sin(l * 9.0) * 2.5 * exp(-l * 1.6))
			for s in 4:
				var h: int = [22, 25, 28, 22, 25, 28][i]
				var y0 := 157 + h * s / 4
				var y1 := 157 + h * (s + 1) / 4
				n.draw_texture_rect_region(kep, Rect2(x + roundf(ki * s / 3.0), y0, 8, y1 - y0), Rect2(x, y0, 8, y1 - y0)), kb)
	j.diszlet(314, 334, func(): await _nyul(j, func():
		kb.i = 0.0
		Beall.hang("nesz_dzseki1", -10.0, 1.1)), Rect2(311, 156, 68, 30), Vector2(326, 158))
	# a páralepte ablak: Bluem rajzol rá. Egy tégely, egy csíkos sapka, aztán egy ház; lassan lefolynak.
	var ab := {"i": 99.0, "k": -1}
	const RAJZOK := [["..####..", ".#....#.", "########", "#......#", "#..##..#", "#..##..#", "#......#", "########"], ["...##...", "..####..", ".#....#.", ".######.", "#......#", "########", "..#..#..", "...##..."], ["...##...", "..#..#..", ".#....#.", "########", "#..#...#", "#..###.#", "#....#.#", "#....#.#"]]
	Rajz.uj(j, -8, func(n: Rajz):
		n.d.i += n.dt
		if n.d.k < 0 or n.d.i > 14.0:
			return
		var a: float = 0.75 * (1.0 - smoothstep(9.0, 14.0, n.d.i))
		var m: Array = RAJZOK[n.d.k]
		for y in 8:
			for x in 8:
				if m[y][x] == "#" and (y * 8 + x) / 64.0 < n.d.i / 1.4:
					var f := maxf(0.0, n.d.i - 5.0 - (x * 5 % 7) * 0.4) * (2.0 if y == 7 else 0.0)
					n.p(162 + x * 2, 142 + y * 2, 2, 2 + roundf(minf(f, 7.0)), Color(0.86, 0.94, 1.0, a)), ab)
	j.diszlet(156, 184, func(): await _nyul(j, func():
		ab.k = (ab.k + 1) % 3
		ab.i = 0.0
		for i in 5:
			Beall.hang("nesz_dobol", -26.0, 1.8 + i * 0.05)
			await j.var_(0.26)), Rect2(156, 138, 30, 24), Vector2(170, 144))
	# kaktusz a párkányon: megszúrja, és a kaktusz is összerezzen
	var ka := Targy.uj(j, P, Rect2(62, 144, 12, 20), [[Rect2(78, 144, 12, 20), Vector2(62, 144)]], PackedVector2Array([Vector2(63, 151), Vector2(65, 151), Vector2(65, 146), Vector2(67, 146), Vector2(67, 149), Vector2(69, 149), Vector2(69, 144), Vector2(71, 144), Vector2(71, 152), Vector2(73, 152), Vector2(73, 164), Vector2(63, 164)]), -8)
	ka.alul_all = true
	j.diszlet(58, 71, func(): await _nyul(j, func():
		ka.lok(5.0, 9.0)
		Beall.hang("csippan", -18.0, 1.5)
		var x: float = j.bluem.position.x
		var tw := j.create_tween()
		tw.tween_property(j.bluem, "position:x", x + 4.0, 0.08)
		tw.tween_property(j.bluem, "position:x", x, 0.2)), Rect2(60, 142, 16, 28), Vector2(67, 146))

# --- a sétálóutca (Virág, 2026-12-30: „lehessen további dolgokat csinálni séta közben akár”). Bármelyiket ki lehet hagyni; semmi nem magyarázza őket. ---
static func setalo(j: Jelenet) -> void:
	var m := {"kut": 99.0, "konyv": 99.0, "cipo": 99.0, "ajto": 99.0, "rozsa": 99.0, "ora": 99.0, "suti": 99.0, "foto": 0.0, "kalap": 99.0, "baba": 99.0}
	var f: Texture2D = load("res://art/setalo/feny.png")
	Rajz.uj(j, -8, func(n: Rajz):
		if j.bluem == null:
			return
		var bx: float = j.bluem.position.x
		var a: float = 1.0 - j._nap
		for q in m:
			if q != "foto":
				m[q] += n.dt
		if m.kut < 2.4:      # a kavics karikái a medencében
			for i in 3:
				var u: float = m.kut - 0.35 - i * 0.3
				if u > 0.0 and u < 1.4:
					var w := roundf(4.0 + u * 24.0)
					n.p(250 - w, 183, 3, 1, Color(0.85, 0.94, 1.0, 1.0 - u / 1.4))
					n.p(247 + w, 183, 3, 1, Color(0.85, 0.94, 1.0, 1.0 - u / 1.4))
			if m.kut > 0.3 and m.kut < 0.8:
				var h := sin((m.kut - 0.3) * TAU) * 9.0
				n.p(247, 181 - h, 1, 2, Color("d8ecf4")); n.p(250, 179 - h, 1, 3, Color("d8ecf4")); n.p(253, 181 - h, 1, 2, Color("d8ecf4"))
		if m.konyv < 9.0:      # rálehel az üvegre, és belerajzol egy hullámot
			var pa: float = 0.55 * smoothstep(0.0, 0.8, m.konyv) * (1.0 - smoothstep(5.0, 9.0, m.konyv))
			for y in 13:
				var w := roundf(sqrt(maxf(0.0, 42.0 - (y - 6) * (y - 6))) * 1.9)
				n.p(606 - w, 165 + y, w * 2, 1, Color(0.92, 0.95, 1.0, pa))
			for i in int(clampf((m.konyv - 1.0) * 11.0, 0.0, 17.0)):
				n.p(598 + i, 171 + roundf(sin(i * 0.75) * 2.0), 1, 2, Color("8a5a3c", pa * 1.5))
		if m.cipo < 3.4:      # a kirakati cipők kopognak: egy, kettő, egy-kettő-három
			n.p(683, 172, 44, 9, Color("f0c070", a))
			for i in 3:
				var u: float = fposmod(m.cipo * 2.4 + i * 0.33, 1.0)
				n.draw_texture_rect_region(f, Rect2(686 + i * 13, 173 - roundf(sin(u * PI) * 5.0), 8, 8), Rect2(686 + i * 13, 173, 8, 8), Color(1, 1, 1, a))
		if m.ajto > 1.6 and m.ajto < 5.0:      # valaki fényt gyújt a kapu mögött, visszakopog, és leoltja
			var u: float = smoothstep(1.6, 1.8, m.ajto) * (1.0 - smoothstep(4.4, 4.6, m.ajto))
			n.p(818, 195, 26, 1, Color(1.0, 0.8, 0.45, 0.9 * u))
			Ragyogas.fenyfolt(n, Vector2(831, 199), 44, 12, Color(1.0, 0.8, 0.45, 0.4 * u))
		if m.rozsa < 5.0 or absf(bx - 1040.0) < 56.0:      # a virágok utána fordulnak
			n.p(1028, 166, 34, 16, Color("f0d080", a))
			for i in 5:
				var x := 1029.0 + i * 6.0
				var fej: int = [165, 168, 166, 164, 167][i]
				var d := roundf(clampf((bx - x) / 14.0, -2.0, 2.0) + (sin(m.rozsa * 9.0 + i) * 2.0 * exp(-m.rozsa) if m.rozsa < 5.0 else 0.0))
				for y in range(fej + 4, 182, 4):
					n.draw_texture_rect_region(f, Rect2(x + roundf(d * (182.0 - y) / 14.0), y, 5, mini(4, 182 - y)), Rect2(x, y, 5, mini(4, 182 - y)), Color(1, 1, 1, a))
				n.draw_texture_rect_region(f, Rect2(x + d, fej, 5, 4), Rect2(x, fej, 5, 4), Color(1, 1, 1, a))
		if m.ora < 4.0:      # a mutatók körbeszaladnak: ha most nézi, este lesz, ha tovább, reggel
			for i in 4:
				var o := Vector2([1124, 1135, 1146, 1157][i], [163, 169, 163, 169][i])
				n.p(o.x - 3, o.y - 3, 7, 7, Color("fff6e0", a))
				var e: float = m.ora * m.ora * (2.2 + i * 0.5)
				for r in 3:
					n.p(o.x + sin(e) * r, o.y - cos(e) * r, 1, 1, Color("3a2c30", a))
				n.p(o.x + sin(e / 12.0) * 2.0, o.y - cos(e / 12.0) * 2.0, 1, 1, Color("3a2c30", a))
		if m.suti < 6.0:      # egy kéz elveszi a tortát, aztán visszateszi, egy szelet híján
			var h: float = smoothstep(0.2, 0.9, m.suti) - smoothstep(1.4, 2.1, m.suti) + smoothstep(3.0, 3.6, m.suti) - smoothstep(3.9, 4.5, m.suti)
			var van: bool = m.suti < 0.9 or m.suti > 3.6
			if not van or m.suti > 3.6:
				n.p(1240, 170, 6, 7, Color("f4c884", a))
			if m.suti > 3.6:
				n.p(1240, 172, 4, 5, Color("8a5a3c", a)); n.p(1241, 170, 3, 2, Color("fff6e0", a))
			n.p(1242, 154, 5, 17.0 * h, Color("fff6e0", a)); n.p(1242, 154 + 17.0 * h, 4, 3 if h > 0.05 else 0, Color("d8a078", a))
		if absf(bx - 1354.0) < 66.0:      # az arcképek utánanéznek
			for i in 3:
				var x := 1334.0 + i * 15.0
				var d := clampf(roundf((bx - x - 5.0) / 16.0), -1.0, 1.0)
				n.p(x + 2, 161, 7, 9, [Color("8a9cb8"), Color("b89a80"), Color("7a8c7c")][i] * Color(1, 1, 1, a))
				n.p(x + 4 + d, 163, 3, 3, Color("f0c8a8", a)); n.p(x + 3, 166, 5, 4, Color("5a4a60", a))
			if m.foto > 0.0:
				m.foto = maxf(0.0, m.foto - n.dt * 1.6)
				n.p(1330, 156, 62, 36, Color(1, 1, 1, m.foto))
		if m.kalap < 2.6:      # a középső kalap megemeli magát
			var u: float = sin(clampf(m.kalap / 2.6, 0.0, 1.0) * PI)
			n.p(1460, 173, 12, 7, Color("e8a858", a))
			n.draw_texture_rect_region(f, Rect2(1460, 173 - roundf(u * 7.0), 12, 7), Rect2(1460, 173, 12, 7), Color(1, 1, 1, a))
		if m.baba < 4.0 and j._obol[1] <= 0.0:      # a papírbabák pukedliznek
			for i in 2:
				var x: int = [1719, 1743][i]
				var u: float = roundf(maxf(0.0, sin((m.baba - i * 0.5) * 3.2)) * 3.0)
				n.p(x, 157, 22, 32, Color("f0d070", a))
				n.draw_texture_rect_region(f, Rect2(x, 157 + u, 22, 27), Rect2(x, 157, 22, 27), Color(1, 1, 1, a))
				n.draw_texture_rect_region(f, Rect2(x, 184 + u, 22, 5 - u), Rect2(x, 184, 22, 5 - u), Color(1, 1, 1, a)), m)
	var tesz := func(x0: float, x1: float, r: Rect2, jel: Vector2, fn: Callable) -> void: j.targy(x0, x1, func(): await _nyul(j, fn), r, jel)
	tesz.call(226, 278, Rect2(210, 150, 80, 44), Vector2(250, 176), func():
		m.kut = 0.0
		await j.var_(0.35)
		Beall.hang("csepp", -8.0, 0.7))
	tesz.call(562, 590, Rect2(577, 154, 56, 36), Vector2(606, 160), func():
		m.konyv = 0.0
		Beall.hang("nesz_sohaj", -18.0, 1.3))
	tesz.call(656, 684, Rect2(680, 154, 54, 36), Vector2(706, 166), func():
		m.cipo = 0.0
		for t in [0.21, 0.42, 0.42, 0.21, 0.21, 0.42, 0.21, 0.21, 0.42]:
			Beall.hang("koppan", -20.0, 1.7 + randf() * 0.2)
			await j.var_(t))
	tesz.call(814, 850, Rect2(815, 144, 32, 54), Vector2(831, 160), func():
		if m.ajto < 6.0:
			return
		m.ajto = 0.0
		for i in 2:
			Beall.hang("koppan", -10.0, 0.8)
			await j.var_(0.24)
		await j.var_(1.9)
		for i in 3:
			Beall.hang("koppan", -17.0, 0.55)
			await j.var_(0.3))
	tesz.call(1004, 1032, Rect2(1026, 154, 44, 36), Vector2(1047, 160), func():
		m.rozsa = 0.0
		szor(j, 3, 8, Rect2(1034, 164, 26, 4), Vector2(-8, 8), Vector2(2, 8), 14.0, 3.0, [Color("e05a70"), Color("f4ecf4"), Color("f0c84c")]))
	tesz.call(1094, 1118, Rect2(1116, 154, 60, 36), Vector2(1146, 160), func():
		m.ora = 0.0
		for i in 16:
			Beall.hang("kattan", -24.0, 1.4 + i * 0.05)
			await j.var_(0.2 - i * 0.008))
	tesz.call(1204, 1230, Rect2(1226, 154, 50, 36), Vector2(1250, 164), func():
		m.suti = 0.0
		await j.var_(3.6)
		Beall.hang("koppan", -18.0, 1.5))
	tesz.call(1306, 1332, Rect2(1330, 154, 62, 36), Vector2(1360, 158), func():
		m.foto = 1.0
		Beall.hang("kattan", -8.0, 1.5))
	tesz.call(1420, 1448, Rect2(1444, 154, 46, 36), Vector2(1466, 164), func(): m.kalap = 0.0)
	tesz.call(1696, 1718, Rect2(1718, 154, 48, 40), Vector2(1742, 158), func():
		m.baba = 0.0
		Beall.hang("ding", -22.0, 1.6))

# --- otthon, a konyha ---
static func otthon(j: Jelenet, lk: ShaderMaterial) -> void:
	const P := "res://art/fejezet1/konyha_lampa.png"
	var lampa := Targy.uj(j, P, Rect2(256, 80, 54, 28), [[Rect2(180, 84, 1, 1), Vector2(-9, -9)], [Rect2(312, 76, 54, 26), Vector2(256, 80)]], PackedVector2Array([Vector2(278, 80), Vector2(287, 80), Vector2(291, 86), Vector2(308, 100), Vector2(308, 108), Vector2(257, 108), Vector2(257, 100), Vector2(273, 86)]))
	lampa.alul_all = false
	Rajz.uj(j, -9, func(n: Rajz):      # a zsinór és a fény együtt leng a lámpával
		if not lampa.aktiv:
			return
		lampa.elt.x = lampa.leng * 1.6
		n.p(281, 14, 3, 67, Color("142a28"))
		for y in 66:
			n.p(282 + lampa.elt.x * y / 66.0, 14 + y, 1, 1, Color("1d1922"))
		lk.set_shader_parameter("feny", Vector2(282.0 + lampa.elt.x * 5.0, 150)))
	j.diszlet(291, 299, func(): await _nyul(j, func():
		lampa.lok(9.0, 2.6)
		Beall.hang("kattan", -14.0, 0.7)), Rect2(256, 78, 54, 30), Vector2(268, 104))
	var paprika := Targy.uj(j, P, Rect2(238, 73, 14, 50), [])
	j.diszlet(238, 249, func(): await _nyul(j, func():
		paprika.lok(6.0, 6.0)
		Beall.hang("harsanas", -22.0, 1.8)), Rect2(236, 72, 18, 52), Vector2(245, 76))
	# az óra: a mutatók visszafelé szaladnak, aztán minden megy tovább
	var o := {"i": 99.0}
	Rajz.uj(j, -9, func(n: Rajz):
		n.d.i += n.dt
		if n.d.i > 5.2:
			return
		for y in range(-8, 9):
			var w := roundf(sqrt(70.0 - y * y))
			n.p(306 - w, 61 + y, w * 2 + 1, 1, Color("7c8094"))
		for i in 12:
			n.p(306 + sin(i * TAU / 12.0) * 7.0, 61 - cos(i * TAU / 12.0) * 7.0, 1, 1, Color("30354c"))
		var e: float = -30.0 * smoothstep(0.0, 1.0, n.d.i / 4.0)
		for i in 7:
			n.p(306 + sin(e) * i, 61 - cos(e) * i, 1, 1, Color("131624"))
		for i in 5:
			n.p(306 + sin(e / 12.0 + 4.2) * i, 61 - cos(e / 12.0 + 4.2) * i, 1, 1, Color("131624")), o)
	j.targy(300, 314, func(): await _nyul(j, func():
		o.i = 0.0
		for i in 14:
			Beall.hang("kattan", -20.0, 2.0 - i * 0.05)
			await j.var_(0.05 + absf(i - 7) * 0.03)), Rect2(292, 48, 28, 28), Vector2(306, 52))
	# pirospaprika a polcon: felszáll, és Bluem tüsszent
	var uveg := Targy.uj(j, P, Rect2(341, 103, 6, 12), [[Rect2(333, 96, 1, 1), Vector2(-9, -9)]])
	j.diszlet(328, 346, func(): await _nyul(j, func():
		uveg.lok(4.0, 16.0)
		Beall.hang("kattan", -12.0, 1.7)
		szor(j, 9, 40, Rect2(338, 100, 12, 6), Vector2(-16, 12), Vector2(-6, 14), 12.0, 3.2, [Color("e0303c"), Color("c23446"), Color("e08a2a")])
		await j.var_(0.9)
		if j.bluem:
			var y: float = j.bluem.position.y
			var tw := j.create_tween()
			tw.tween_property(j.bluem, "position:y", y - 5.0, 0.08)
			tw.tween_property(j.bluem, "position:y", y, 0.12)
			Beall.hang("betu", -4.0, 0.35)), Rect2(326, 98, 38, 20), Vector2(344, 101))
	# szódásszifon a hűtő tetején
	j.diszlet(400, 418, func(): await _nyul(j, func():
		Beall.hang("eso", -6.0, 2.4)
		for i in 5:
			szor(j, 9, 12, Rect2(396, 109, 1, 1), Vector2(-86, -50), Vector2(-26, 4), 150.0, 1.1, [Color("c4e8dc"), Color("eef2ee"), Color("6cbcb8")], 229.0, 2.0)
			await j.var_(0.1)), Rect2(395, 104, 14, 24), Vector2(400, 107))

# --- ma, a plázában ---
static func plaza(j: Jelenet) -> void:
	# két mozgólépcső, mint egy igazi plázában: az elülső visz föl, a mögötte lévő hoz le. Mindkettő egyfolytában megy.
	var lep := {"u": 0.0, "le": false}
	Rajz.uj(j, -8, func(n: Rajz):
		n.d.u += n.dt * 34.0
		for i in 9:
			var q := fposmod(n.d.u + i * 13.0, 117.0)
			n.p(100.0 - q * 0.84, 201.0 - q * 0.84 * 0.98, 7, 1, Color("7d8fa6"))
			n.p(100.0 - q * 0.84, 202.0 - q * 0.84 * 0.98, 1, 5, Color("5d6c88"))
		for i in 7:      # a lefelé menő korlátja: a túloldalon ellenkező irányba fut
			var x := 108.0 - fposmod(n.d.u + i * 18.0, 126.0)
			var y := 55.0 + 0.833 * (110.0 - x) - 26.0
			if y > 54.0 and x >= 0.0 and y < 98.0 + 0.833 * x:
				n.p(x, y, 5, 1, Color("7d8fa6")), lep)
	# amíg Bluem lefelé jön, a karzat és az elülső lépcső takarja
	var plaza_kep: Texture2D = load("res://art/fejezet1/plaza_este.png")
	Rajz.uj(j, 5, func(n: Rajz):
		if not n.d.le:
			return
		n.draw_texture_rect_region(plaza_kep, Rect2(0, 0, 150, 54), Rect2(0, 0, 150, 54))
		for x in 104:
			var y := roundf(99.0 + 0.833 * x)
			n.draw_texture_rect_region(plaza_kep, Rect2(x, y, 1, 206.0 - y), Rect2(x, y, 1, 206.0 - y)), lep)
	j.diszlet(86, 116, func():
		await j.setal(j.bluem, 98, 60)
		j.bluem.flip_h = true
		var tw := j.create_tween()
		tw.tween_property(j.bluem, "position", Vector2(-30, 212 - 128 * 0.833), 2.6)
		await tw.finished
		for i in 3:      # fent átsétál a másikhoz
			Beall.hang("lepes", -16.0, 0.9)
			await j.var_(0.24)
		lep.le = true
		j.bluem.position = Vector2(106, 58)
		var tw2 := j.create_tween()
		tw2.tween_property(j.bluem, "position", Vector2(-24, 58 + 130 * 0.833), 2.6)
		await tw2.finished
		lep.le = false
		j.bluem.position = Vector2(-20, j.KINT)
		j.bluem.flip_h = false
		await j.setal(j.bluem, 40, 60), Rect2(0, 96, 106, 112), Vector2(92, 184))
	# a sötét kirakat: ha elalszik a lámpa, Bluem a saját tükörképét látja benne
	var ki := {"a": 0.0, "cel": 0.0}
	Rajz.uj(j, -8, func(n: Rajz):
		n.d.a = move_toward(n.d.a, n.d.cel, n.dt * 3.0)
		if n.d.a <= 0.0 or j.bluem == null:
			return
		n.p(124, 92, 103, 105, Color(0.03, 0.04, 0.09, 0.86 * n.d.a))
		var f: AnimatedSprite2D = j.bluem
		if f.position.x > 118 and f.position.x < 234:
			var at: AtlasTexture = f.sprite_frames.get_frame_texture(f.animation, f.frame)
			var r := at.region
			for s in int(r.size.x):
				var x := roundf(f.position.x - 32.0 + (r.size.x - 1 - s if f.flip_h else s))
				if x > 125 and x < 226:
					n.draw_texture_rect_region(at.atlas, Rect2(x, 133, 1, 64), Rect2(r.position + Vector2(s, 0), Vector2(1, 64)), Color(0.55, 0.62, 0.85, 0.62 * n.d.a)), ki)
	j.targy(150, 214, func(): await _nyul(j, func():
		ki.cel = 1.0 - ki.cel
		Beall.hang("kattan", -8.0)), Rect2(122, 90, 107, 108), Vector2(196, 114))
	# takarítórobot: megáll Bluem előtt, vár; ha meglökik, sértetlenül megfordul, és megy tovább
	var ro := {"x": 520.0, "ir": -1.0, "all": 0.0}
	Rajz.uj(j, 6, func(n: Rajz):
		var b: Dictionary = n.d
		var elol: bool = j.bluem != null and signf(j.bluem.position.x - b.x) == b.ir and absf(j.bluem.position.x - b.x) < 24.0
		b.all = b.all + n.dt if elol else 0.0
		if not elol:
			b.x += b.ir * 17.0 * n.dt
			if b.x < 250.0 or b.x > 620.0:
				b.ir *= -1.0
				b.x = clampf(b.x, 250.0, 620.0)
		var x: float = b.x
		n.p(x - 10, 217, 21, 1, Color(0.02, 0.03, 0.08, 0.5))
		n.p(x - 9, 206, 19, 9, Color("5d6c88"))
		n.p(x - 8, 204, 17, 2, Color("7d8fa6"))
		n.p(x - 9, 213, 19, 2, Color("30354c"))
		n.p(x - 7, 215, 4, 2, Color("131624"))
		n.p(x + 4, 215, 4, 2, Color("131624"))
		for i in 3:
			n.p(x - b.ir * 11 - 1, 212 + i * 2, 3, 1, Color("c8dad2") if int(n.t * 8.0 + i) % 2 else Color("93b2ae"))
		var sz: float = x + b.ir * 5.0
		var pislog: bool = fposmod(n.t, 3.1) < 0.14
		for e in [-2, 2]:
			n.p(sz + e, 208 if not elol or b.all < 1.2 else 207, 2, 1 if pislog else 3, Color("94d2c8")), ro)
	var h: Callable = func(): await _nyul(j, func():
		ro.ir = signf(ro.x - j.bluem.position.x)
		Beall.hang("csippan", -14.0, 1.5))
	j.diszlet(-9, -8, h, Rect2(0, 0, 0, 0))
	var bejegyzes: Dictionary = j.helyek[-1]
	Rajz.uj(j, 0, func(_n: Rajz):      # a hely a robottal együtt mozog
		bejegyzes.x0 = ro.x - 26.0
		bejegyzes.x1 = ro.x + 26.0
		bejegyzes.klikk = Rect2(ro.x - 13, 200, 27, 18)
		bejegyzes.jel = Vector2(ro.x - ro.ir * 5.0, 205))
	# veréb a padon: elrebben, ha odaérnek, később visszajön
	var ve := {"p": Vector2(600, 186), "cel": Vector2(600, 186)}
	Rajz.uj(j, -8, func(n: Rajz):
		var kozel: bool = j.bluem != null and absf(j.bluem.position.x - 604.0) < 34.0
		n.d.cel = Vector2(566, 74) if kozel else Vector2(600, 186)
		var tav: float = n.d.p.distance_to(n.d.cel)
		n.d.p = n.d.p.move_toward(n.d.cel, n.dt * (90.0 if kozel else 30.0))
		var q: Vector2 = n.d.p + (Vector2(roundf(sin(n.t * 0.9) * 3.0), -1.0 if fposmod(n.t, 1.7) < 0.12 else 0.0) if tav < 1.0 else Vector2.ZERO)
		var c := Color("82684a")
		n.p(q.x, q.y, 5, 3, c)
		n.p(q.x + 4, q.y - 2, 3, 3, c.lightened(0.15))
		n.p(q.x + 7, q.y - 1, 1, 1, Color("1d1922"))
		n.p(q.x - 2, q.y, 2, 1, c.darkened(0.3))
		if tav > 1.0:
			n.p(q.x + 1, q.y - (3 if int(n.t * 14.0) % 2 else -2), 3, 3, c.darkened(0.2)), ve)

# --- BOMIDO: parfüm; a permet egy pillanatra alakot vesz fel ---
const ALAKOK := [
	["....#......#....", "...##.....##....", "..##.....##.....", ".####...####....", "...#######......", "....####........", ".....##.........", "....#..#........"],
	[".....######.....", "...##..#..##....", "..#..#.#.#..#...", ".#....###....#..", ".#######.#####..", ".#....###....#..", "..#..#.#.#..#...", "...##..#..##....", ".....######.....", "......#.#.......", ".....#...#......", "....#.....#....."],
	["...........#....", "..........##....", ".........###....", "........####....", ".......#####....", "......######....", ".....#######....", "...........#....", "..###########...", "...#########....", "~~~~~~~~~~~~~~~~"]]
static func bolt(j: Jelenet) -> void:
	var sz := {"db": 0}
	j.targy(100, 172, func(): await _nyul(j, func():
		var kep: Array = ALAKOK[sz.db % 3]
		var c: Color = [Color("ffb4a0"), Color("f6b85a"), Color("94d2c8")][sz.db % 3]
		sz.db += 1
		Beall.illat += 1
		if sz.db == 4:
			j.illatos(j.bluem)
			if j.orseg:      # az őr hátralép tőle
				j.orseg.flip_h = false
				j.setal(j.orseg, 58.0 if j.bluem.position.x > 110.0 else 210.0, 34)
			Beall.hang("nesz_sohaj", -6.0, 1.3)
		Beall.hang("eso", -4.0, 2.8)
		var kezdet: Vector2 = j.bluem.position + Vector2(-12.0 if j.bluem.flip_h else 12.0, -38.0)
		var pontok: Array = []
		for y in kep.size():
			for x in kep[y].length():
				if kep[y][x] != ".":
					for i in 3:
						pontok.append({"h": kezdet + Vector2((x - 8) * 3 + randf_range(0, 3), -62 + (y - 6) * 3 + randf_range(0, 3)), "s": kezdet + Vector2(randf_range(-26, 26), randf_range(-44, 6)), "f": randf() * TAU})
		var n := Rajz.uj(j, 3, func(n: Rajz):
			var ossze := smoothstep(0.5, 1.7, n.t) * (1.0 - smoothstep(3.0, 4.6, n.t))
			var ki := smoothstep(0.0, 0.4, n.t)
			for a in pontok:
				var q: Vector2 = kezdet.lerp(a.s, ki).lerp(a.h, ossze) + Vector2(sin(n.t * 1.7 + a.f) * 2.0, cos(n.t * 1.3 + a.f) * 2.0 - maxf(0.0, n.t - 3.0) * 7.0)
				var e: Color = c
				e.a = 0.85 * (1.0 - smoothstep(3.4, 4.8, n.t))
				n.p(q.x, q.y, 1, 1, e))
		j.get_tree().create_timer(5.0, false).timeout.connect(func(): if is_instance_valid(n): n.queue_free())), Rect2(90, 96, 90, 108), Vector2(134, 112))
	# a lopásgátló kapu: jelez, pedig Bluemnél nincs semmi. Az őr odanéz, és ezután közelebb áll.
	var ka := {"i": 99.0}
	Rajz.uj(j, -8, func(n: Rajz):
		n.d.i += n.dt
		if n.d.i < 2.4 and fposmod(n.d.i, 0.6) < 0.34:
			n.p(74, 149, 4, 4, Color("ff6a62"))
			n.p(75, 150, 2, 2, Color("fff0d0")), ka)
	j.diszlet(62, 90, func(): await _nyul(j, func():
		ka.i = 0.0
		for i in 4:
			Beall.hang("csippan", -9.0, 0.7)
			await j.var_(0.6)
		if j.orseg and not j._kesz:
			await j.setal(j.orseg, clampf(j.bluem.position.x + 34.0, 100.0, 118.0), 24)
			j.orseg.flip_h = true), Rect2(70, 144, 14, 64), Vector2(76, 151))
	# a krémek összevissza állnak: Bluem egyenlő közökre igazítja őket. Egy a végén mégis visszacsúszik.
	var darab := [[294, 6], [301, 6], [310, 7], [323, 6], [331, 7], [345, 6], [354, 6]]      # tools/bolt_polcok.py írja
	var po := {"u": 0.0, "cel": 0.0, "v": 0.0}
	var tex: Texture2D = load("res://art/bolt/bomido_bent.png")
	Rajz.uj(j, -9, func(n: Rajz):
		n.d.u = move_toward(n.d.u, n.d.cel, n.dt * 0.55)
		if n.d.u <= 0.0:
			return
		n.p(294, 145, 73, 15, Color("45303e"))
		n.d.v = n.d.v + n.dt if n.d.u >= 1.0 else 0.0
		var x := 294.0
		for i in darab.size():
			var u: float = smoothstep(i * 0.12, i * 0.12 + 0.28, n.d.u)
			var hol := roundf(lerpf(darab[i][0], x, u))
			if i == 4:
				hol += roundf(smoothstep(1.6, 1.9, n.d.v) * 2.0)
			n.draw_texture_rect_region(tex, Rect2(hol, 145, darab[i][1], 15), Rect2(darab[i][0], 145, darab[i][1], 15))
			x += darab[i][1] + 4.33, po)
	j.diszlet(304, 368, func(): await _nyul(j, func():
		j.bluem.flip_h = false
		po.cel = 1.0 - po.cel
		for i in 7:
			Beall.hang("kattan", -20.0, 1.5 + i * 0.06)
			await j.var_(0.2)), Rect2(290, 98, 80, 108), Vector2(330, 142))
