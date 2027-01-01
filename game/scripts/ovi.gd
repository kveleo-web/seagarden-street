class_name Ovi
extends Jelenet
# Panelovi, másnap, borús reggel: alacsony födém, neoncső, műanyag játékok. Kör a szőnyegen; az óvónő a hétvégéről kérdez.
# Bluem két félből rakja össze, amit mond (Mondat). A másodiknál könnyen kiferdül. A harmadiknál megvannak
# a saját befejezései abból, amit a boltban észrevett, de a többiek beszéde kiszorítja őket.
# Ha helyre teszi, ez az 1. feloldás.

var bluem: AnimatedSprite2D
var ovono: AnimatedSprite2D
var a: AnimatedSprite2D
var b: AnimatedSprite2D
var c: AnimatedSprite2D

var _cso: Villodzas
var eredmeny := ""      # hogyan ért véget a kör; addig üres

# amit Bluem a FLIDA-ban észrevett; ezekből tudja elmagyarázni, mi történt
var szavak: Array = []
const VEG := {"w_nyitva": "v_nyitva", "w_egyforma": "v_egyforma", "w_sok_betu": "v_sokbetu",
	"w_kosar": "v_kosar", "w_eper": "v_eper", "w_virag": "v_virag", "w_csillog": "v_csillog"}
const MAGYARAZAT := ["w_nyitva", "w_egyforma", "w_sok_betu"]
const JO := ["v_nyitva", "v_egyforma", "v_sokbetu", "v_kiprobalo"]

# hol lóg, milyen hosszú madzagon, melyik dísz (tools/ovi_diszek.py), hátrébb van-e
const DISZEK := [[72.0, 30.0, 5, true], [178.0, 22.0, 1, true], [292.0, 41.0, 0, true], [438.0, 24.0, 2, true],
	[34.0, 15.0, 0, false], [112.0, 49.0, 4, false], [151.0, 9.0, 3, false], [222.0, 18.0, 2, false], [262.0, 7.0, 5, false], [321.0, 12.0, 1, false], [374.0, 46.0, 3, false], [409.0, 6.0, 0, false], [463.0, 31.0, 5, false]]
func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/ovi_panel.png"))
	var kor: Texture2D = load("res://art/fejezet1/szocreal_ovi_bent.png")
	Rajz.uj(self, -9, func(r: Rajz):
		r.draw_texture_rect_region(kor, Rect2(390, 101, 34, 32), Rect2(390, 36, 34, 32))      # papírzászlók a polc tetején
		r.draw_texture_rect_region(kor, Rect2(4, 113, 22, 32), Rect2(4, 66, 22, 32)))
	Leng.fenyek(self, load("res://art/fejezet1/ovi_panel.png"), Rect2i(52, 70, 224, 85))
	Ablak.uj(self, [Rect2(52, 121, 66, 42), Rect2(126, 121, 76, 42), Rect2(210, 121, 64, 42)], [{"mi": "sarkany", "ido": 13.0, "y": 140.0}, {"mi": "macska", "ido": 12.0, "y": 163.0}], -9, 9.0)
	hatter(load("res://art/fejezet1/ovi_eloter.png"), 1, 8)
	var dt := load("res://art/fejezet1/ovi_diszek.png")      # a plafonról lógó őszi papírdíszek; a huzat mozgatja őket
	Rajz.uj(self, 7, func(r: Rajz):
		for q in DISZEK:
			var ki: float = sin(r.t * (0.5 + q[0] * 0.0007) + q[0]) * (1.0 + 0.6 * sin(r.t * 0.17 + q[0] * 0.01)) * q[1] / 34.0
			var fak := Color(0.5, 0.5, 0.66) if q[3] else Color(0.86, 0.84, 0.94)
			for y in range(0, int(q[1]), 1):
				r.p(q[0] + ki * y / q[1], y, 1, 1, Color("5c5870") * fak)
			r.draw_texture_rect_region(dt, Rect2(roundf(q[0] + ki) - 8, q[1], 17, 26), Rect2(q[2] * 17, 0, 17, 26), fak))
	add_child(Hatas.uj("zapor", [Rect2(52, 121, 64, 43), Rect2(126, 121, 74, 43), Rect2(210, 121, 64, 43)], 26, [Color(0.85, 0.9, 0.97, 0.22)]))
	_cso = Villodzas.uj([Rect2(220, 90, 61, 8)], Rect2(0, 64, 480, 206))
	add_child(_cso)
	alak_feny = Color(0.86, 0.9, 0.95)   # hideg csőfény
	ovono = figura("ovono", 128, 214)
	a = figura("ovis_a", 192, 218, true)
	b = figura("ovis_b", 240, 212, true)
	bluem = figura("bluem", 446, 217, true)
	c = figura("ovis_c", 350, 213, true)
	Cselekves.ad(self, ovono, "ovono_int")
	Cselekves.ad(self, a, "ovis_a_epit")
	Cselekves.ad(self, b, "ovis_b_auto")
	Cselekves.ad(self, c, "ovis_c_ringat")
	fenyforras([[Vector2(160, 145), 230.0, Color(0.72, 0.84, 1.0, 0.6)], [Vector2(250, 95), 210.0, Color(0.9, 0.96, 1.0, 0.6)], [Vector2(455, 155), 90.0, Color(1.0, 0.86, 0.62, 0.8)]])      # hideg ablak, fénycső, világos ajtó
	legkor({"feny": Vector2(245, 165), "sugar": Vector2(260, 150), "sotet": 0.5, "por": 0.4, "por_szin": Color(0.8, 0.9, 1.0)})
	_arny = falarnyek({"szin": Color(0.05, 0.06, 0.12), "ero": 0.7, "suru": 0.8, "demon": 0.0, "fogy": Vector2(130, 206)})
	for g in [b, c]:
		_gyerek_arny.append([falarnyek({"szin": Color(0.05, 0.06, 0.12), "ero": 0.7, "suru": 0.0, "fogy": Vector2(110, 206), "demon": 0.0}), g])
	Beall.hatterhang("eso", -28.0)
	kamerat(1.0, 135.0, bluem)
	_fut()

# az óvónő árnyéka a falon: a harmadik mondatnál nő meg, amikor mindenki egyszerre beszél
var _arny: Sprite2D
var _arny_nagy := 1.25
func _process(dt: float) -> void:
	super._process(dt)
	if _arny:
		arnyek_kovet(_arny, ovono, Vector2(ovono.position.x - 34.0, 214), _arny_nagy)

	for g in _gyerek_arny:
		g[0].material.set_shader_parameter("suru", 0.85 * _gyerek_a)
		arnyek_kovet(g[0], g[1], Vector2(g[1].position.x + 22.0, 216), 1.2 + 1.1 * _gyerek_a)

# amikor a gyerekek egyszerre vádolnak, az ő árnyékuk is felnő a falra
var _gyerek_arny := []
var _gyerek_a := 0.0
func _vadolnak(be: bool) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_gyerek_a", 1.0 if be else 0.0, 5.0 if be else 2.5)
	for i in 2:
		demon(_gyerek_arny[i][0], 5.0 + i * 3.0 if be else 0.1, -1.0 if be else 0.0, 2.0)

# Az ajtó, amin a játékos maga viszi ki: ahogy odaér, kinyílik, és mögötte már az eső van és a rakétás mászóka (seta.gd).
const AJTO := Rect2(441, 135, 31, 71)
func _ajto() -> void:
	var kint: Texture2D = load("res://art/fejezet1/ovi_kint.png")
	Rajz.uj(self, -8, func(r: Rajz):
		if not r.d.nyit and is_instance_valid(bluem) and bluem.position.x > 418.0:
			r.d.nyit = true
			Beall.hang("kattan", -10.0, 0.7)
			Beall.hatterhang("eso", -17.0, true)
		if not r.d.nyit:
			return
		r.d.u = minf(1.0, r.d.u + r.dt / 0.3)
		var w := roundf(AJTO.size.x * smoothstep(0.0, 1.0, r.d.u))
		if w < 2.0:
			return
		r.draw_texture_rect_region(kint, Rect2(AJTO.position, Vector2(w, AJTO.size.y)), Rect2(137, 138, w, AJTO.size.y))
		for i in 5:
			r.p(AJTO.position.x + (i * 7 + int(r.t * 3.0) * 5) % maxi(1, int(w)), AJTO.position.y + fposmod(r.t * 150.0 + i * 17.0, 66.0), 1, 4, Color(0.75, 0.82, 0.95, 0.35))
		r.p(AJTO.position.x + w - 4, AJTO.position.y, 4, AJTO.size.y, Color("8f8c78"))
		r.p(AJTO.position.x + w - 1, AJTO.position.y, 1, AJTO.size.y, Color("6d6b60"))
		for i in 8:      # a nappali szürkesége a padlón
			r.p(AJTO.position.x - i * 2, 206 + i, (w - 4) + i, 1, Color(0.6, 0.7, 0.9, 0.14 * r.d.u)), {"nyit": false, "u": 0.0})

signal _bent
func _mondja(m: Array) -> void:
	await mond_szoveg(bluem, Mondat.szoveg(m))

# A gurulós kacsa mutatja az utat (Virág, 2026-12-30: „az ovisnál valami vezesse Bluemet”): lepottyan a polcról, a szőnyegig gurul, és ott várja; a kör után az ajtóig.
# Mindig megvárja: ha Bluem elmarad, visszanéz rá, és sípol egyet. Lökdösni nem kell, és kikerülni is lehet.
var _kx := 388.0
var _kcel := 388.0
var _ky := 153.0
var _kv := 0.0
var _kbal := true
var _kvar := 0.0
var _kbic := 0.0
func _kacsa() -> void:
	var kr := (load("res://art/fejezet1/ovi_panel.png") as Texture2D).get_image().get_region(Rect2i(388, 153, 17, 17))
	kr.convert(Image.FORMAT_RGBA8)
	for y in 17:
		for x in 17:
			if kr.get_pixel(x, y).v < 0.35:
				kr.set_pixel(x, y, Color(0, 0, 0, 0))
	var kt := ImageTexture.create_from_image(kr)
	Rajz.uj(self, 2, func(r: Rajz):
		if _ky > 153.0:
			r.p(387, 152, 17, 17, Color("161328"))      # üres helye a polcon
		if _kcel != 388.0 and _ky < 207.0:      # leugrik
			_kv += 420.0 * r.dt
			_ky = minf(207.0, _ky + _kv * r.dt)
			_kx -= 26.0 * r.dt
			if _ky >= 207.0:
				Beall.hang("csippan", -14.0, 0.5)
				_kbic = 0.4
		elif _ky >= 207.0 and is_instance_valid(bluem):
			var elore := signf(_kcel - _kx)
			var tav := absf(bluem.position.x - (_kx + 8.0))
			if absf(_kcel - _kx) > 1.0 and tav < 62.0:      # megy, amíg Bluem a közelében van
				_kx = move_toward(_kx, _kcel, 46.0 * r.dt)
				_kbal = elore < 0.0
				_kvar = 0.0
			elif tav > 40.0:      # különben várja, és néha szól neki
				_kvar += r.dt
				if _kvar > 3.2:
					_kvar = 0.0
					_kbal = bluem.position.x < _kx
					_kbic = 0.5
					Beall.hang("csippan", -15.0, 0.45)
		_kbic = maxf(0.0, _kbic - r.dt)
		if _ky >= 207.0:
			r.p(_kx + 2, 223, 13, 1, Color(0.05, 0.03, 0.08, 0.45))
		var y := _ky - (2.0 if _kbic > 0.0 and fposmod(_kbic, 0.25) > 0.12 else 0.0)
		r.draw_set_transform(Vector2(roundf(_kx) + (17.0 if not _kbal else 0.0), roundf(y)), 0.0, Vector2(-1 if not _kbal else 1, 1))      # a rajzon balra néz
		r.draw_texture(kt, Vector2.ZERO)
		r.draw_set_transform(Vector2.ZERO))

func _fut() -> void:
	_kacsa()
	valasz_x = 300.0      # Bluem fölött, a sötét födémen: egy tekintettel látszik, mit mondana, és ki mit mond rá
	await var_(0.6)
	_kcel = 316.0
	Mutatvany.ovi_bent(self)      # az egész terem bejárható a kör előtt és után is (Virág, 2026-12-31)
	Mutatvany.ovi(self)      # amíg be nem ül a körbe, a polcnál és a játékoknál nézelődhet
	# tízórai a padon: banános vagy epres tej, egy jut
	var tej := {"van": true}
	Rajz.uj(self, -8, func(r: Rajz):
		if r.d.van:
			r.draw_texture_rect_region(Etel.LAP, Rect2(352, 182, 24, 15), Rect2(204, 84, 24, 15)), tej)
	diszlet(373, 383, func():
		elenged()
		tej.van = false
		await Etel.nyit(self, "tej")
		if not MAGYARAZAT.any(func(k): return k in szavak):      # két egyforma üveg, az egyik nyitva: eszébe jut a boltból az, amit ott nem vett észre
			szavak = szavak + ["w_nyitva", "w_egyforma"]
		iranyit(bluem, 30, 452, 40), Rect2(350, 178, 28, 20), Vector2(364, 178), true)
	hely(288, 318, func(): _bent.emit(), false, true, Vector2(303, 172))      # leülni ő ül le: el is mehet mellettük
	helyek[-1].fo = true
	iranyit(bluem, 30, 452, 40)
	sugo("sug_jar")
	await _bent
	elenged()
	sugo("")
	await setal(bluem, 303.5, 30)
	bluem.flip_h = true
	await mond(ovono, "o_1")
	await mond(a, "o_2")
	await mond(ovono, "o_3")
	# 1. mondat: mi volt a hétvégén. Az óvónő nem faggatja (Virág, 2026-12-29): az őr csak akkor kerül szóba, ha Bluem oda viszi.
	var latvany: Array = ["w_kosar", "w_eper", "w_virag", "w_csillog"].filter(func(k): return k in szavak).slice(0, 2).map(func(k): return VEG[k])
	var or_ := "v_kerdeztem" if Beall.ugyes else "v_or"
	var v1: Array = latvany + ["v_eso", or_]
	var m1 := await Mondat.fut(self, bluem, [["s_ausztria", v1], ["s_bolt", v1]], 38.0, [[15.0, ovono, "o_na", -1]])
	await _mondja(m1)
	if not or_ in m1:
		await mond(ovono, "o_e1")
		c.flip_h = true
		await mond(c, "o_e2")
		await mond(ovono, "o_rossz")
		await _szet("nem")
		return
	if Beall.ugyes:
		b.flip_h = false
		await mond(b, "o_u1")
		await mond(bluem, "o_u2")
		await mond(a, "o_u3")
		bluem.play("nyul")
		await mond(bluem, "o_u4")
		allj(bluem)
		await mond(b, "o_u5", {"auto": 1.0})
		await mond(a, "o_u6", {"auto": 1.0})
		await mond(ovono, "o_rossz")
		await _szet("jo")
		return
	b.flip_h = false
	await mond(b, "o_6")
	c.flip_h = true
	await mond(a, "o_8b")
	b.flip_h = false
	a.flip_h = false
	# 2. mondat: a pillanat. Amit a boltban nem vett észre, az itt sincs meg.
	var sajat: Array = MAGYARAZAT.filter(func(k): return k in szavak).map(func(k): return VEG[k])
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_arny_nagy", 2.1, 9.0)
	_vadolnak(true)
	_cso.indul()   # a többiek szavai kiszorítják az övét
	var m3 := await Mondat.fut(self, bluem, [
		["s_nem", (["v_semmit"] if sajat.size() < 3 else []) + sajat, ["x_elvittuk", "x_nemszabad", "x_tolvaj"]],
		["s_anya", ["v_probal"] + (["v_kiprobalo"] if sajat.size() > 0 else []), ["x_elvitte", "x_nemtudta", "x_rosszat"]],
		["s_or", ["v_kiabalt", "v_elment"], ["x_elvitt", "x_mondta", "x_keresett"]],
	], 25.0, [
		[1.0, b, "o_z1", -1],
		[4.6, a, "o_z2", 0],
		[8.0, c, "o_z3", 1],
		[10.4, b, "o_z4", -1],
		[12.4, ovono, "o_z5", -1],
		[14.2, c, "o_z6", 2],
	])
	_cso.megall()
	_vadolnak(false)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_arny_nagy", 1.25, 2.5)
	var siker: bool = m3.size() == 2 and m3[1] in JO
	if m3.is_empty():
		await mond(bluem, "o_nem", {"auto": 1.2})
	else:
		await _mondja(m3)
	if siker:
		a.flip_h = true
		b.flip_h = true
		await mond(ovono, "o_jo3")
		await mond(b, "o_jo4")
	else:
		demon(_arny)
		await mond(ovono, "o_rossz")
	await _szet("jo" if siker else "rossz")

func _megvarja() -> void:
	await setal(c, 402, 30)
	while eredmeny != "" and is_inside_tree() and is_instance_valid(c):
		c.flip_h = bluem.position.x < c.position.x
		await get_tree().process_frame

# Akit az imént tolvajoztak, attól odébb húzódnak: ahogy Bluem közeledik, arrébb mennek egy lépéssel, a fal felé.
func _kerulik() -> void:
	await var_(0.3)
	while is_inside_tree():
		await get_tree().process_frame
		if not is_inside_tree():
			return
		for g in [a, b, c]:
			if g.animation == "walk" or _foglalt:
				continue
			var tav: float = bluem.position.x - g.position.x
			if absf(tav) < 34.0:
				var hova: float = g.position.x - signf(tav) * 46.0
				setal(g, hova if hova > 24.0 else g.position.x + 74.0, 40)
			else:
				g.flip_h = tav < 0.0 if g == c else tav > 0.0      # ketten hátat fordítanak, a harmadik lopva odanéz

# szétszélednek: Bluem addig marad és piszkál bármit, ameddig akar; az ajtónál ér véget
func _szet(e: String) -> void:
	eredmeny = e
	await var_(0.6)
	if e == "jo":      # az egyik gyerek az ajtó felé indul, ott megvárja, és utánanéz; a másik kettő játszik tovább
		setal(a, 150, 30)
		setal(b, 176, 28)
		_megvarja()
	elif e == "rossz":      # összebújnak a terem túlsó végében, és odébb mennek, ha utánuk megy
		setal(a, 132, 34)
		setal(b, 152, 36)
		setal(c, 172, 44)
		_kerulik()
	else:
		setal(a, 150, 30)
		setal(b, 176, 28)
		setal(c, 214, 34)
	setal(ovono, 84, 22)
	hely(450, 460, func(): _bent.emit(), true, true, Vector2(456, 150))
	helyek[-1].fo = true
	_ajto()
	_kcel = 428.0
	iranyit(bluem, 30, 460, 42)
	sugo("sug_jar")
	await _bent
	sugo("")
	Beall.atlep = true      # nem áll meg: a következő kockában már kint van az ajtó előtt
	vege.emit(e)
