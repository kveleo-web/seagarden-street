extends Jelenet
# Terrence szüleinek terasza egy lakótelepi panel ötödikén (Virág, 2026-12-28). Az anyukája növényeket nevel, és mindig növényt kérne;
# Bluem parfümöt visz neki, ő meg növényt ad Bluemnek. Mindketten azt adják, amit maguk szeretnének. A növény két hét múlva: noveny.gd.
# Virágé: a hely, a kilátás, a növények, a parfümök, hogy a növény mindig meghal. Kitalált: a mondatok, Pista, a kis barna kutya.

const TALP := 258.0
var bluem: AnimatedSprite2D
var terri: AnimatedSprite2D
var anyuka: AnimatedSprite2D
var _beszel := false
var _ontoz := false          # épp lép vagy önt
var _csepp := 0.0
var _kanna := true
var _nalam := ""             # mi van Bluem kezében: uveg, noveny
var _uveg := false           # a parfümös üveg a korláton, benne a hajtás
var _nala: Dictionary

func _ready() -> void:
	super._ready()
	hatter(load("res://art/panel/hatter.png"), 1, -10)
	Rajz.uj(self, -9, _domb)
	hatter(load("res://art/panel/hatul.png"), 1, -8)
	hatter(load("res://art/panel/loggia.png"), 1, -7)
	hatter(load("res://art/panel/padlo.png"), 1, -6)
	hatter(load("res://art/panel/elol.png"), 1, 6)
	Rajz.uj(self, -5, _apro)
	Rajz.uj(self, 3, _kezben_rajz)
	terri = figura("terrence", 96, TALP - 4)
	anyuka = figura("terianyu", 292, TALP - 2, true)
	bluem = figura("felnott", 66, TALP)
	bluem.z_index = 1
	fenyforras([[Vector2(120, 60), 420.0, Color(1.0, 0.88, 0.66, 0.4)]])
	legkor({"feny": Vector2(110, 40), "sugar": Vector2(330, 250), "sotet": 0.1, "por": 0.3}, 480.0)
	Beall.hatterhang("pinty", -24.0)
	_fut()

func _fut() -> void:
	_kerteszkedik()
	setal(terri, 172, 30)
	await setal(bluem, 118, 34)
	_beszel = true
	while _ontoz:
		await get_tree().process_frame
	anyuka.flip_h = true
	await mond(anyuka, "pn_1", {"auto": 1.4})
	_beszel = false
	_nalam = "uveg"
	iranyit(bluem, 50.0, 430.0, 50)
	_helyek()
	sugo("sug_haz")

func _process(dt: float) -> void:
	super._process(dt)
	if not _nala.is_empty() and anyuka:      # a fogási pont vele megy, amíg locsol
		_nala.x0 = anyuka.position.x - 26.0
		_nala.x1 = anyuka.position.x + 22.0
		_nala.jel = Vector2(anyuka.position.x, 192)

func _helyek() -> void:
	helyek.clear()
	if _nalam == "uveg":
		hely(268, 316, _anyuval, false, false, Vector2(292, 196))
		_nala = helyek[-1]
	elif _nalam == "noveny":
		hely(44, 66, _haza, false, false, Vector2(18, 168))
		helyek[-1].klikk = Rect2(0, 168, 40, 84)
	targy(84, 116, _muskatli, Rect2(82, 192, 36, 22), Vector2(98, 192))
	targy(222, 262, _kilat, Rect2(206, 164, 116, 44), Vector2(242, 186))
	targy(64, 82, _kaktusz, Rect2(66, 196, 16, 24), Vector2(74, 196))
	targy(396, 428, _paradicsom, Rect2(390, 184, 24, 50), Vector2(402, 186))
	targy(318, 344, _locsol, Rect2(322, 236, 20, 20), Vector2(332, 238))

# az anyukája közben megy növénytől növényig
func _kerteszkedik() -> void:
	var i := 0
	while is_inside_tree():
		if not _beszel and _kanna:
			_ontoz = true
			var x: float = [292.0, 384.0, 420.0, 366.0][i % 4]
			i += 1
			await setal(anyuka, x, 22, false)
			anyuka.flip_h = i % 2 == 0
			anyuka.play("nyul")
			await var_(0.4)
			_csepp = 1.6
			await var_(1.8)
			allj(anyuka)
			_ontoz = false
		await var_(2.6)

func _ram_figyel() -> void:
	_beszel = true
	while _ontoz:
		await get_tree().process_frame
	anyuka.flip_h = bluem.position.x < anyuka.position.x

func _anyuval() -> void:
	await _ram_figyel()
	await setal(bluem, anyuka.position.x - 26.0, 44)
	bluem.flip_h = false
	anyuka.flip_h = true
	await mond(bluem, "pn_h1", {"auto": 1.0})
	bluem.play("nyul")
	await var_(0.6)
	_nalam = ""
	_kanna = false
	allj(bluem)
	await mond(anyuka, "pn_h2", {"auto": 1.6})
	anyuka.flip_h = true
	anyuka.play("nyul")
	await var_(0.5)
	_uveg = true
	Beall.hang("koppan", -16.0, 1.9)
	allj(anyuka)
	await mond(anyuka, "pn_h3", {"auto": 1.4})
	await var_(0.8)
	await mond(anyuka, "pn_h4", {"auto": 1.2})
	terri.flip_h = anyuka.position.x < terri.position.x
	await mond(terri, "pn_h5", {"auto": 0.8})
	await mond(anyuka, "pn_h6", {"auto": 1.4})
	bluem.play("nyul")
	await var_(0.6)
	_nalam = "noveny"
	allj(bluem)
	await mond(anyuka, "pn_h7", {"auto": 1.5})
	await mond(bluem, "pn_h8", {"auto": 1.0})
	_kanna = true
	_beszel = false
	_helyek()

func _muskatli() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.6)
	allj(bluem)
	await mond(bluem, "pn_m1", {"auto": 1.3})
	await _ram_figyel()
	await mond(anyuka, "pn_m2", {"auto": 1.3})
	_beszel = false

func _kilat() -> void:      # a kutya fölugat rájuk, a gyerekek legurulnak a dombon
	bluem.flip_h = false
	_gurul = 0.01
	Beall.hang("kutya_orul", -20.0, 1.15)
	await var_(2.4)
	if not _latta:
		_latta = true
		await _ram_figyel()
		await mond(anyuka, "pn_d1", {"auto": 1.6})
		_beszel = false

func _kaktusz() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.35)
	bluem.position.x -= 3.0
	allj(bluem)
	Beall.hang("nesz_sohaj", -14.0, 1.4)
	await var_(0.6)

var _szedett := 0
func _paradicsom() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.5)
	if _szedett < 5:
		_szedett += 1
		Beall.hang("csippan", -24.0, 0.8)
	await var_(0.4)
	allj(bluem)

# lefolyik az alattuk lakóhoz
var _pista := false
func _locsol() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.3)
	_bcsepp = 1.8
	Beall.hang("csepp", -10.0, 1.2)
	await var_(1.8)
	allj(bluem)
	if _pista:
		return
	_pista = true
	var lent := Node2D.new()
	lent.position = Vector2(300, 268)
	lent.set_meta("mag", 8)
	add_child(lent)
	await mond(lent, "pn_l1", {"auto": 1.0})
	await _ram_figyel()
	await mond(anyuka, "pn_l2", {"auto": 1.2})
	_beszel = false
	lent.queue_free()

func _haza() -> void:
	elenged()
	sugo("")
	_beszel = true
	setal(terri, 40, 36)
	await setal(bluem, 34, 36)
	Beall.noveny = true
	await Noveny.fut(self)
	vege.emit(true)

# --- a dombon ---
# [út két vége, sebesség, eltolás, szín, kutya-e]
const JAR := [[Vector2(96, 209), Vector2(212, 187), 7.0, 0.0, "c23446", false], [Vector2(108, 210), Vector2(212, 188), 7.0, 0.0, "8a5636", true], [Vector2(214, 186), Vector2(350, 162), 5.0, 9.0, "4c7490", false],
	[Vector2(340, 208), Vector2(262, 205), 9.0, 4.0, "e0a848", false], [Vector2(150, 196), Vector2(244, 178), 26.0, 2.0, "3a2c2c", true], [Vector2(170, 204), Vector2(196, 190), 13.0, 6.0, "6a4a8a", false], [Vector2(290, 160), Vector2(330, 160), 4.0, 12.0, "5c7a48", false]]
var _gurul := 0.0
var _latta := false
func _ember(r: Rajz, p: Vector2, szin: Color, lep: bool, kicsi := false) -> void:
	var m := 0 if kicsi else 1
	r.p(p.x - 1, p.y, 5, 1, Color(0.2, 0.28, 0.16, 0.5))
	r.p(p.x, p.y - 2 - m, 1 if lep else 2, 2 + m, Color("3a3850"))
	r.p(p.x + (1 if lep else 0), p.y - 2 - m, 1, 1 + m, Color("3a3850"))
	r.p(p.x, p.y - 5 - m, 2, 3, szin)
	r.p(p.x, p.y - 7 - m, 2, 2, Color("e4ac86"))
	r.p(p.x, p.y - 7 - m, 2, 1, Color("4c382a"))

func _domb(r: Rajz) -> void:
	for q in JAR:
		var h: float = q[0].distance_to(q[1]) / q[2]
		var u := fposmod(r.t + q[3] * 3.0, h * 2.0 + 6.0)
		var oda := u < h
		var a := clampf(u / h, 0.0, 1.0) if u < h + 3.0 else 1.0 - clampf((u - h - 3.0) / h, 0.0, 1.0)
		var all_ := a == 1.0 or a == 0.0
		var p: Vector2 = q[0].lerp(q[1], a).round()
		if q[5]:
			var bal: bool = (q[1].x < q[0].x) == oda
			r.p(p.x - 1, p.y, 6, 1, Color(0.2, 0.28, 0.16, 0.5))
			r.p(p.x, p.y - 3, 5, 2, Color(q[4]))
			r.p(p.x + (-1 if bal else 4), p.y - 4, 2, 2, Color(q[4]))
			r.p(p.x + (5 if bal else -1), p.y - 4 + int(r.t * 6.0) % 2, 1, 1, Color(q[4]))
			var l := 0 if all_ else int(r.t * 8.0) % 2
			r.p(p.x + l, p.y - 1, 1, 1, Color(q[4]))
			r.p(p.x + 4 - l, p.y - 1, 1, 1, Color(q[4]))
		else:
			_ember(r, p, Color(q[4]), not all_ and fposmod(r.t * 3.0, 1.0) < 0.5)
	# hinta
	var s := sin(r.t * 2.2)
	for i in 2:
		var k := s if i == 0 else sin(r.t * 1.7 + 1.0) * 0.4
		var f := Vector2(286 + i * 10, 182)
		var v := f + Vector2(roundf(k * 5.0), 12 - roundf(absf(k) * 2.0))
		r.draw_line(f, v, Color("5a4a40"))
		r.p(v.x - 1, v.y, 3, 1, Color("c23446"))
		if i == 0:
			r.p(v.x, v.y - 4, 2, 4, Color("e0a848"))
			r.p(v.x, v.y - 6, 2, 2, Color("e4ac86"))
	# csúszda
	var c := fposmod(r.t, 7.0)
	if c < 1.2:
		_ember(r, Vector2(118, 175), Color("dc6a9c"), false, true)
	elif c < 2.2:
		var u2 := c - 1.2
		var h2 := Vector2(126 + u2 * 24.0, 177 + sin(u2 * PI * 0.5) * 14.0).round()
		r.p(h2.x, h2.y - 4, 2, 3, Color("dc6a9c"))
		r.p(h2.x, h2.y - 6, 2, 2, Color("e4ac86"))
	else:
		_ember(r, Vector2(151 - minf(1.0, (c - 2.2) / 3.0) * 38.0, 193), Color("dc6a9c"), fposmod(r.t * 4.0, 1.0) < 0.5, true)
	# valaki legurul
	if _gurul > 0.0 or fposmod(r.t, 17.0) > 14.5:
		var g := _gurul if _gurul > 0.0 else fposmod(r.t, 17.0) - 14.5
		if _gurul > 0.0:
			_gurul += r.dt
			if _gurul > 2.4:
				_gurul = 0.0
		var o := Vector2(222 - g * 26.0, 184 + g * 7.0).round()
		if int(g * 9.0) % 2:
			r.p(o.x, o.y - 2, 5, 2, Color("4aa4aa"))
			r.p(o.x - 1, o.y - 2, 2, 2, Color("e4ac86"))
		else:
			r.p(o.x + 1, o.y - 4, 2, 4, Color("4aa4aa"))
			r.p(o.x + 1, o.y - 5, 2, 2, Color("e4ac86"))
	# füst az erőmű fölött, galambok a tetőn
	for i in 7:
		var u3 := fposmod(r.t * 0.05 + i / 7.0, 1.0)
		r.p(248 + u3 * 40.0, 76 - u3 * 16.0 + sin(i * 2.0) * 2.0, 3 + u3 * 8.0, 2 + u3 * 3.0, Color(0.92, 0.88, 0.82, 0.5 * (1.0 - u3)))
	for i in 5:
		var u4 := fposmod(r.t * 0.045 + i * 0.03, 1.0)
		var g2 := Vector2(130 + u4 * 260.0 + (i % 2) * 6, 44 + sin(u4 * 9.0 + i) * 8.0 + i * 3).round()
		var cs := int(r.t * 6.0 + i) % 2
		r.p(g2.x - 2, g2.y - cs, 2, 1, Color("5a5a68"))
		r.p(g2.x, g2.y, 1, 1, Color("5a5a68"))
		r.p(g2.x + 1, g2.y - cs, 2, 1, Color("5a5a68"))

# --- a teraszon ---
var _bcsepp := 0.0
func _apro(r: Rajz) -> void:
	if _uveg:      # Bluem parfümös üvege a korláton, muskátlihajtással
		r.p(268, 201, 6, 8, Color("e08ca4"))
		r.p(272, 201, 2, 8, Color("b0607c"))
		r.p(269, 203, 1, 4, Color("fad0d8"))
		r.p(270, 198, 2, 3, Color("c8a04c"))
		r.p(270, 192, 1, 6, Color("4c7850"))
		r.p(267, 191, 3, 2, Color("76a060"))
		r.p(271, 189, 3, 3, Color("76a060"))
		r.p(270, 187, 2, 2, Color("d03c44"))
	for i in _szedett:      # a leszedett paradicsomok helye
		r.p(397 + [0, 9, 2, 10, 5][i], 236 - 52 * [0.3, 0.42, 0.62, 0.7, 0.25][i], 4, 4, Color("4c7850"))
	r.p(323, 246, 12, 9, Color("6c8a94"))      # a kis kanna
	r.p(323, 246, 3, 9, Color("9cb8c0"))
	r.p(331, 246, 4, 9, Color("4a6470"))
	r.p(335, 248, 5, 2, Color("4a6470"))
	r.p(339, 245, 2, 3, Color("6c8a94"))
	r.p(325, 242, 7, 1, Color("4a6470"))
	r.p(325, 243, 1, 3, Color("4a6470"))
	r.p(331, 243, 1, 3, Color("4a6470"))
	if _bcsepp > 0.0:
		_bcsepp -= r.dt
		for i in 9:
			r.p(340 + i % 4, 246 + fposmod(r.t * 40.0 + i * 5.0, 22.0), 1, 2, Color("b4dce4"))
	# két lepke a virágok fölött
	for i in 2:
		var p := Vector2(110 + i * 270 + sin(r.t * 0.7 + i * 2.0) * 26.0, 190 + sin(r.t * 1.9 + i) * 9.0).round()
		if int(r.t * 7.0 + i) % 2:
			r.p(p.x - 1, p.y - 1, 1, 2, Color("fffbe6"))
			r.p(p.x + 1, p.y - 1, 1, 2, Color("fffbe6"))
		else:
			r.p(p.x, p.y - 1, 1, 2, Color("e8dcc4"))

func _kezben_rajz(r: Rajz) -> void:
	if _kanna:
		var f := anyuka.flip_h
		var e := -1.0 if f else 1.0
		var emel := 8.0 if anyuka.animation == "nyul" else 0.0
		var k := anyuka.position + Vector2(e * (14.0 if emel > 0.0 else 9.0), -20.0 - emel)
		r.p(k.x - 4, k.y, 8, 7, Color("5c8a4c"))
		r.p(k.x - 4, k.y, 2, 7, Color("8cb060"))
		r.p(k.x + (3 if not f else -4), k.y + 1, 1, 6, Color("3f6a42"))
		r.p(k.x + (4 if not f else -8), k.y + 1, 4, 1, Color("3f6a42"))
		r.p(k.x + (7 if not f else -9), k.y - 1, 2, 3, Color("5c8a4c"))
		r.p(k.x - 3, k.y - 3, 6, 1, Color("3f6a42"))
		if _csepp > 0.0:
			_csepp -= r.dt
			for i in 8:
				r.p(k.x + e * (9.0 + i % 3), k.y + 2 + fposmod(r.t * 34.0 + i * 4.0, 18.0), 1, 2, Color("b4dce4"))
	var b := bluem.position + Vector2((-1.0 if bluem.flip_h else 1.0) * 8.0, -20.0)
	if _nalam == "uveg":
		r.p(b.x - 2, b.y - 1, 5, 6, Color("e08ca4"))
		r.p(b.x + 1, b.y - 1, 2, 6, Color("b0607c"))
		r.p(b.x - 1, b.y - 4, 3, 3, Color("c8a04c"))
	elif _nalam == "noveny":
		r.p(b.x - 4, b.y, 9, 7, Color("4c7490"))
		r.p(b.x + 2, b.y, 3, 7, Color("34566e"))
		r.p(b.x - 5, b.y - 1, 11, 2, Color("94b8cc"))
		for q in [[-4, 9], [-2, 13], [0, 11], [2, 14], [4, 10]]:
			r.p(b.x + q[0], b.y - 1 - q[1], 2, q[1], Color("3f6a42"))
			r.p(b.x + q[0], b.y - 1 - q[1], 1, q[1], Color("c8cc74"))
