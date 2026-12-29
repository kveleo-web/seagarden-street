extends Jelenet
# Hazafelé, esőben (Virág, 2026-12-29: „hasonló áttűnések kössék a core memorykat”). Az ovi utáni séta párja, visszafelé: Bluem felnőttként jön az irodából,
# egy busz elhúz előtte, és mire elment, kislány, a körút helyén pedig a családi ház utcája van. Vágás nincs.
# Az ablakokban már az látszik, ami bent jön: két tévé, egy antenna. Amelyik szinten tiszta a kép, a másikon havazik (haz.gd).

const VARRAT := 880.0     # balra a ház utcája, jobbra a körút képének az eleje
const KAPU := 346.0
const KAPUKEP := preload("res://art/robogo/kapu.png")
const HOSSZ := 312.0
const EST := Color(0.36, 0.38, 0.6)
var bluem: AnimatedSprite2D
var _kicsi := false
var _busz := 99999.0      # az eleje; balra megy
signal _itthon

func _ready() -> void:
	super._ready()
	var h := hatter(load("res://art/robogo/utca.png"))
	h.modulate = EST
	h.z_index = -10
	var u := Sprite2D.new()
	u.texture = load("res://art/utca/korut.png")
	u.centered = false
	u.region_enabled = true
	u.region_rect = Rect2(0, 0, 440, 270)
	u.position.x = VARRAT
	u.z_index = -10
	add_child(u)
	var ke := hatter(load("res://art/robogo/kerites.png"), 1, -3)
	ke.modulate = EST
	Rajz.uj(self, -4, func(r: Rajz) -> void: r.draw_texture(KAPUKEP, Vector2(326, 159), EST))
	Rajz.uj(self, -5, _fenyek)
	add_child(Hatas.uj("zapor", [Rect2(0, 0, VARRAT + 440.0, 210)], 260, [Color(0.72, 0.78, 0.9, 0.2), Color(0.82, 0.86, 0.95, 0.13)]))
	bluem = figura("felnott", VARRAT + 150.0, 206, true)
	Hatizsak.ad(bluem)
	Parafuggony.uj(self, VARRAT, 460.0, [Color("343e68"), Color("7c7698"), Color("4c4c68")])      # ugyanaz a pára, mint odafelé
	Rajz.uj(self, 5, func(r: Rajz) -> void: Seta.oszlop(r, VARRAT + 70.0))      # ugyanaz az oszlop, mint odafelé
	Rajz.uj(self, 6, _busz_rajz)
	kamerat(1.0, 135.0, bluem, int(VARRAT) + 440)
	Beall.hatterhang("eso", -14.0)
	Beall.hatterhang("varos", -14.0, true)
	_indul()

func _indul() -> void:
	iranyit(bluem, KAPU - 6.0, VARRAT + 180.0, 34)
	hely(KAPU - 14.0, KAPU + 14.0, func(): _itthon.emit(), true, true, Vector2(KAPU, 150))
	helyek[-1].fo = true
	sugo("sug_jar")
	while bluem.position.x > VARRAT + 46.0:
		await get_tree().process_frame
	_busz = _k_jobb() + 10.0
	Beall.hang("busz_el", -7.0)
	await _itthon
	elenged()
	sugo("")
	Beall.hatterhang("", 0.0, true)
	await setal(bluem, KAPU, 40)
	vege.emit(true)

func _k_jobb() -> float:
	return get_viewport().get_canvas_transform().affine_inverse().origin.x + 480.0

func _process(dt: float) -> void:
	super._process(dt)
	if bluem == null or _busz > 9999.0:
		return
	_busz -= 235.0 * dt
	if not _kicsi and _busz + HOSSZ * 0.45 < bluem.position.x:
		_no()
	if _busz < _k_jobb() - 1600.0:
		_busz = 99999.0

func _no() -> void:
	_kicsi = true
	var regi := bluem
	var x := minf(regi.position.x, VARRAT - 14.0)
	var uj := figura("bluem", x, 209, true)
	Parafuggony.csere(self, regi, uj, 0.5)
	bluem = uj
	kovet = uj
	var cel := _cel
	var fut := _lendul
	iranyit(uj, KAPU - 6.0, VARRAT - 14.0, 48)      # kicsinek futósabb
	_cel = cel
	_lendul = fut
	Beall.hatterhang("", 0.0, true)

func _fenyek(r: Rajz) -> void:
	# lent papáék, fönt anyuék: hol az egyik kép tiszta, hol a másik
	var fent := fmod(r.t, 7.4) < 3.9
	for q in [[134, 58, 34, 11, "tv", fent], [56, 58, 34, 11, "lampa", true], [134, 122, 30, 10, "tv", not fent], [56, 122, 30, 10, "lampa", true]]:
		var x: int = q[0]
		var y: int = q[1]
		var m: int = q[2]
		if q[4] == "lampa":
			r.p(x, y, 30, m, Color("e8a850"))
			r.p(x, y, 30, 9, Color("f6cc7c"))
			r.p(x, y, 7, m, Color("c47c3c"))
			r.p(x + 24, y, 6, m, Color("c47c3c"))
			r.p(x + 11, y + m - 12, 6, 12, Color("7a4628"))      # valaki áll bent
			r.p(x + 12, y + m - 17, 4, 5, Color("7a4628"))
		else:
			var u := int(r.t * (3.0 if q[5] else 11.0))
			var sz := [Color("5c7cc4"), Color("6c90cc"), Color("5070b4"), Color("8098c0")] if q[5] else [Color("8c92a4"), Color("a8aebc"), Color("747a90"), Color("9aa0b0")]
			r.p(x, y, 30, m, (sz[(u * 7 + u / 3) % 4] as Color).darkened(0.35))
			r.p(x + 4, y + m - 17, 17, 14, Color("20202c"))
			r.p(x + 5, y + m - 16, 15, 11, sz[u % 4])
			if q[5]:
				r.p(x + 5, y + m - 9, 15, 4, Color("3c8a54"))
				r.p(x + 9 + u % 5, y + m - 12, 2, 5, Color("e8d8b0"))
			else:
				for i in 12:
					r.p(x + 5 + (i * 7 + u * 5) % 15, y + m - 16 + (i * 5 + u * 3) % 11, 1, 1, Color("e8ecf4") if i % 2 else Color("4c5064"))
		r.p(x + 14, y, 2, m, Color("3a2838"))
		r.p(x, y + q[3], 30, 2, Color("3a2838"))
	r.p(215, 125, 9, 18, Color("e8b060"))
	r.p(226, 125, 9, 18, Color("e8b060"))
	for q in [[71, 78, 0.22], [71, 140, 0.24], [149, 78, 0.12], [149, 140, 0.12]]:
		Ragyogas.fenyfolt(r, Vector2(q[0], q[1]), 60, 34, Color(1.0, 0.75, 0.42, q[2]) if q[0] < 100 else Color(0.55, 0.7, 1.0, q[2]))
	Ragyogas.fenyfolt(r, Vector2(225, 194), 70, 14, Color(1.0, 0.72, 0.4, 0.2))
	for x in [231, 639]:      # a körút lámpái
		Ragyogas.fenyfolt(r, Vector2(VARRAT + x - 12, 66), 40, 24, Color(1.0, 0.9, 0.65, 0.4))
		Ragyogas.fenyfolt(r, Vector2(VARRAT + x - 12, 196), 110, 28, Color(1.0, 0.85, 0.6, 0.18))

# régi, szögletes városi busz: az eleje bal oldalt
func _busz_rajz(r: Rajz) -> void:
	if _busz > 9999.0:
		return
	var x := roundf(_busz)
	var y := 112.0 + (1.0 if int(r.t * 9.0) % 5 == 0 else 0.0)
	r.p(x + 4, 246, HOSSZ - 8, 4, Color(0.05, 0.05, 0.1, 0.55))
	r.p(x + 3, y, HOSSZ - 6, 4, Color("c8c0b0"))
	r.p(x, y + 4, HOSSZ, 124, Color("d8d0bc"))
	r.p(x, y + 4, HOSSZ, 3, Color("f0e8d4"))
	r.p(x, y + 72, HOSSZ, 44, Color("2c5c8c"))
	r.p(x, y + 72, HOSSZ, 3, Color("4c84b4"))
	r.p(x, y + 116, HOSSZ, 12, Color("1c3450"))
	r.p(x + HOSSZ - 4, y + 7, 4, 109, Color("8c8674"))
	r.p(x + 3, y + 14, 25, 48, Color("22304a"))      # a vezető ablaka
	r.p(x + 6, y + 17, 6, 42, Color("3c5474"))
	r.p(x + 15, y + 32, 9, 9, Color("141a2a"))
	r.p(x + 12, y + 41, 15, 21, Color("141a2a"))
	r.p(x + 34, y + 9, 60, 11, Color("16140f"))
	Iras.rajzol(r, "HUNTÁZIA", Vector2(x + 40, y + 11), Color("f4b83c"))
	var a := x + 34
	for i in 7:
		if i == 0 or i == 4:      # ajtó
			r.p(a, y + 24, 34, 88, Color("16263c"))
			for k in 2:
				r.p(a + 2 + k * 16, y + 26, 14, 56, Color("e8b868"))
				r.p(a + 2 + k * 16, y + 26, 14, 8, Color("f8dc9c"))
				r.p(a + 2 + k * 16, y + 86, 14, 23, Color("28486c"))
		else:
			r.p(a, y + 24, 34, 40, Color("26221e"))
			r.p(a + 2, y + 26, 30, 36, Color("e8b868"))
			r.p(a + 2, y + 26, 30, 8, Color("f8dc9c"))
			if i != 5:      # utasok, háttal a fénynek
				var o: int = [0, 6, 13, 3, 0, 0, 9][i]
				var m: int = [0, 0, 4, 1, 0, 0, -3][i]
				r.p(a + 5 + o, y + 38 + m, 8, 9, Color("4a3230"))
				r.p(a + 6 + o, y + 37 + m, 6, 1, Color("4a3230"))
				r.p(a + 2 + o, y + 47 + m, 15, 15 - m, Color("5a3c38"))
		a += 39
	for k in [52.0, HOSSZ - 74.0]:
		r.p(x + k - 3, y + 104, 36, 24, Color("101826"))
		for j in 26:
			var f := roundf(sqrt(maxf(0.0, 169.0 - pow(j - 12.5, 2))))
			r.p(x + k + 15 - f, 224 + j, f * 2, 1, Color("16161e"))
		for j in 12:
			var f := roundf(sqrt(maxf(0.0, 36.0 - pow(j - 5.5, 2))))
			r.p(x + k + 15 - f, 231 + j, f * 2, 1, Color("7c8494"))
	r.p(x, y + 98, 4, 8, Color("fff0b8"))
	r.p(x + HOSSZ - 3, y + 90, 3, 9, Color("e04038"))
	Ragyogas.fenyfolt(r, Vector2(x - 26, 232), 90, 24, Color(1.0, 0.92, 0.7, 0.3))
	Ragyogas.fenyfolt(r, Vector2(x + HOSSZ * 0.5, 252), HOSSZ, 18, Color(1.0, 0.75, 0.4, 0.16))
	for i in 10:      # fölcsapott víz a kerekeknél
		var u := fmod(r.t * 3.0 + i * 0.37, 1.0)
		for k in [70.0, HOSSZ - 56.0]:
			r.p(roundf(x + k + 12.0 + u * 26.0 + i), roundf(248.0 - sin(u * PI) * (6.0 + i % 4)), 2, 1, Color(0.75, 0.82, 0.95, 0.6 * (1.0 - u)))
