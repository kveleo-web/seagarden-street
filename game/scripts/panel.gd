extends Jelenet
# Terrence szüleinek terasza egy lakótelepi panel ötödikén (Virág, 2026-12-28). Három látogatás: Bluem 37, 39 és 42.
# Az anyukája eleinte lelkesen magyaráz a növényekről és a főzésről, pár év alatt föladják; ezt senki nem mondja ki, csak egyre rövidebb a magyarázat,
# és egyre kevesebb a hely. Bluem mindig parfümöt visz; növényt kap, aztán kaktuszt, végül dobozban lecsót. A növény sorsa: noveny.gd.
# A magyarázat alatt Bluem szabadon mászkál, és bármikor félbeszakíthatja. Virágé: a hely, a kilátás, a növények, a főzés, a föladás. Kitalált: a mondatok, Pista, a kutya.
# A jelenet mindig kétszeres nagyítású (art/dupla/): a világ 240×135, a Rajz-rétegek fél léptékűek, így ott egy egység egy képpont.

const TALP := 130.0
const KOR := [["bluem_37", 37], ["bluem_39", 39], ["felnott", 42]]
var _ev := 0
var bluem: AnimatedSprite2D
var terri: AnimatedSprite2D
var anyuka: AnimatedSprite2D
var _kep: Sprite2D
var _kinti: Rajz
var _elso: Array = []        # a figurák előtti növények, látogatásonként eggyel több
var _hatso: Array = []
var _mond := false           # épp beszél valaki
var _vegez := false          # a magyarázatnak vége vagy félbeszakadt
var _elvag := false
var _csepp := 0.0
var _kanna := true
var _nalam := ""             # mi van Bluem kezében: uveg, noveny, kaktusz, doboz
var _uvegek := 0             # hány parfümös üveg áll a korláton
var _nala: Dictionary
var _pista := false
var _latta := false
signal _tovabb

func _reteg(nev: String, z: int) -> Sprite2D:
	var s := hatter(load("res://art/panel/%s.png" % nev), 1, z)
	s.scale = Vector2(0.5, 0.5)
	return s

func _rajz(z: int, f: Callable) -> Rajz:
	var r := Rajz.uj(self, z, f)
	r.scale = Vector2(0.5, 0.5)
	return r

func _ready() -> void:
	super._ready()
	_kep = _reteg("hatter", -10)
	_kinti = _rajz(-9, _domb)
	_reteg("loggia", -8)
	for n in ["hatul", "hatul2", "hatul3"]:
		_hatso.append(_reteg(n, -6))
	_rajz(-5, _apro)
	_rajz(3, _kezben_rajz)
	for n in ["elol", "elol2", "elol3"]:
		_elso.append(_reteg(n, 6))
	terri = figura("terrence", 66, TALP)
	anyuka = figura("terianyu", 152, TALP, true)
	_uj_bluem()
	kamerat(2.0, 67.0, bluem, 240)
	kamera.limit_bottom = 135
	fenyforras([[Vector2(120, 40), 200.0, Color(1.0, 0.9, 0.7, 0.4)]])
	Beall.hatterhang("pinty", -24.0)
	Dupla.rendez(self, true)
	_fut()

func _exit_tree() -> void:
	Dupla.be = false

func _uj_bluem() -> void:
	var regi := bluem
	bluem = figura(KOR[_ev][0], 46, TALP + 1)
	bluem.z_index = 1
	if regi:
		kovet = bluem
		regi.queue_free()
	for i in 3:
		_hatso[i].visible = i <= _ev
		_elso[i].visible = i <= _ev
	Dupla.rendez(self, true)

func _process(dt: float) -> void:
	super._process(dt)
	Dupla.rendez(self, true)
	# amerre lép, úgy tolódik a kilátás: a házak a korlát szélén bújnak elő
	var cel := (120.0 - bluem.position.x) * 0.3
	_kep.position = Vector2(roundf(lerpf(_kep.position.x, cel, 1.0 - exp(-dt * 5.0)) * 2.0) / 2.0 if absf(_kep.position.x - cel) > 0.6 else _kep.position.x, 3)
	_kinti.position = _kep.position
	if not _nala.is_empty() and anyuka:      # a fogási pont vele megy
		_nala.x0 = anyuka.position.x - 26.0
		_nala.x1 = anyuka.position.x + 16.0
		_nala.jel = Vector2(anyuka.position.x, 88)

func _fut() -> void:
	for e in 3:
		_ev = e
		if e > 0:
			_uj_bluem()
			terri.position.x = 66
			anyuka.position.x = 152
			terri.flip_h = false
		_kanna = true
		_vegez = false
		_elvag = false
		_nalam = "uveg"
		anyuka.flip_h = true
		if e > 0:
			await create_tween().tween_property(self, "modulate:a", 1.0, 0.6).finished
		setal(terri, 88, 16)
		await setal(bluem, 64, 18)
		iranyit(bluem, 50.0, 188.0, 25)
		_helyek()
		sugo("sug_haz")
		await _szol(anyuka, ["pn_1", "pn_b1", "pn_c1"][e], 1.2)
		match e:
			0: _magyaraz([["pn_a1", 164.0], ["pn_a2", 146.0], ["pn_a3", 118.0], ["pn_a4", 168.0], ["pn_a5", 150.0]])
			1: _magyaraz([["pn_b2", 164.0], ["pn_b3", 142.0]])
			2: _magyaraz([["pn_c2", 146.0]])
		await _tovabb
		elenged()
		sugo("")
		helyek.clear()
		_nala = {}
		setal(terri, 30, 20)
		await setal(bluem, 24, 20)
		Beall.noveny = true
		if e < 2:
			await create_tween().tween_property(self, "modulate:a", 0.0, 0.5).finished
			await Noveny.fut(self, e == 1)
			await HajIdo.fut(ui, KOR[e][1], KOR[e + 1][1])
			_nalam = ""
	vege.emit(true)

func _szol(ki: Node2D, kulcs: String, ido := 1.2) -> void:
	while _mond:
		await get_tree().process_frame
	_mond = true
	await mond(ki, kulcs, {"auto": ido})
	_mond = false

# növénytől növényig megy, és közben mondja; Bluem ezalatt azt csinál, amit akar
func _magyaraz(sor: Array) -> void:
	for q in sor:
		if _elvag:
			break
		await setal(anyuka, q[1], 13, false)
		if _elvag:
			break
		anyuka.flip_h = q[1] < 150.0
		anyuka.play("nyul")
		_csepp = 1.4 if q[0] != "pn_c2" else 0.0
		await _szol(anyuka, q[0], 1.6)
		allj(anyuka)
	if _ev == 0 and not _elvag:
		anyuka.flip_h = bluem.position.x < anyuka.position.x
		await _szol(bluem, "pn_a6", 0.8)
		await _szol(anyuka, "pn_a7", 1.0)
	_vegez = true

func _helyek() -> void:
	helyek.clear()
	_nala = {}
	if _nalam == "uveg":
		hely(126, 168, _anyuval, false, false, Vector2(152, 88))
		_nala = helyek[-1]
	elif _nalam != "":
		hely(44, 62, _haza, false, false, Vector2(26, 84))
		helyek[-1].klikk = Rect2(0, 48, 28, 80)
	targy(58, 80, _muskatli, Rect2(54, 88, 26, 14), Vector2(68, 90))
	targy(110, 126, _kilat, Rect2(100, 70, 44, 26), Vector2(118, 78))
	targy(94, 108, _kaktusz, Rect2(98, 102, 12, 18), Vector2(103, 100))
	targy(170, 188, _paradicsom, Rect2(164, 82, 18, 38), Vector2(172, 90))
	targy(80, 94, _locsol, Rect2(84, 118, 14, 14), Vector2(90, 116))

func _anyuval() -> void:
	_elvag = true
	while not _vegez or _mond:
		await get_tree().process_frame
	_kanna = false
	if anyuka.position.x < 96.0:
		await setal(anyuka, 110, 16)
	await setal(bluem, anyuka.position.x - 24.0, 24)
	bluem.flip_h = false
	anyuka.flip_h = true
	if _ev == 0:
		await _szol(bluem, "pn_h1", 1.0)
	bluem.play("nyul")
	await var_(0.6)
	_nalam = ""
	allj(bluem)
	await _szol(anyuka, ["pn_h2", "pn_b4", "pn_c3"][_ev], 1.4)
	anyuka.play("nyul")
	await var_(0.5)
	_uvegek += 1
	Beall.hang("koppan", -16.0, 1.9)
	allj(anyuka)
	if _ev == 0:
		await _szol(anyuka, "pn_h3", 1.4)
	await var_(0.5)
	anyuka.play("nyul")
	await _szol(anyuka, ["pn_h4", "pn_b5", "pn_c4"][_ev], 1.4)
	bluem.play("nyul")
	await var_(0.6)
	_nalam = ["noveny", "kaktusz", "doboz"][_ev]
	allj(bluem)
	allj(anyuka)
	if _ev == 0:
		await _szol(bluem, "pn_h8", 1.0)
	else:
		await var_(0.4)
	_helyek()

func _muskatli() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.6)
	allj(bluem)
	if _ev > 0 or _nalam != "uveg":
		return
	_elvag = true      # erre nincs mit mondani
	await _szol(bluem, "pn_m1", 1.3)
	anyuka.flip_h = true
	await var_(0.7)
	await _szol(anyuka, "pn_m2", 1.4)

func _kilat() -> void:      # a kutya fölugat rájuk, a gyerekek legurulnak a dombon
	bluem.flip_h = false
	_gurul = 0.01
	Beall.hang("kutya_orul", -20.0, 1.15)
	await var_(2.0)
	if not _latta:
		_latta = true
		await _szol(anyuka, "pn_d1", 1.6)

func _kaktusz() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.35)
	bluem.position.x -= 2.0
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
	lent.position = Vector2(96, 134)
	lent.set_meta("mag", 8)
	add_child(lent)
	await _szol(lent, "pn_l1", 1.0)
	await _szol(anyuka, "pn_l2", 1.2)
	lent.queue_free()

func _haza() -> void:
	_tovabb.emit()

# --- a dombon ---
# [út két vége, sebesség, eltolás, szín, kutya-e]
const JAR := [[Vector2(96, 209), Vector2(212, 187), 7.0, 0.0, "c23446", false], [Vector2(108, 210), Vector2(212, 188), 7.0, 0.0, "8a5636", true], [Vector2(214, 186), Vector2(350, 162), 5.0, 9.0, "4c7490", false],
	[Vector2(340, 208), Vector2(262, 205), 9.0, 4.0, "e0a848", false], [Vector2(150, 196), Vector2(244, 178), 26.0, 2.0, "3a2c2c", true], [Vector2(170, 204), Vector2(196, 190), 13.0, 6.0, "6a4a8a", false], [Vector2(290, 160), Vector2(330, 160), 4.0, 12.0, "5c7a48", false]]
var _gurul := 0.0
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
	# csuklós busz az úton; a megállóban vár egy kicsit
	var b := fposmod(r.t * 9.0, 330.0)
	var bx := roundf(420.0 - (b if b < 90.0 else 90.0 if b < 130.0 else b - 40.0))
	if bx > 225.0:
		for q in [[0, 13], [14, 11]]:
			r.p(bx + q[0], 140, q[1], 5, Color("2c4a8a"))
			r.p(bx + q[0] + 1, 141, q[1] - 2, 2, Color("c4dce4"))
			r.p(bx + q[0], 139, q[1], 1, Color("e8e4dc"))
			r.p(bx + q[0] + 2, 145, 2, 1, Color("1e1c26"))
			r.p(bx + q[0] + q[1] - 4, 145, 2, 1, Color("1e1c26"))
		r.p(bx + 13, 140, 1, 5, Color("1e1c26"))
	# hinta
	var s := sin(r.t * 2.2)
	for i in 2:
		var k := s if i == 0 else sin(r.t * 1.7 + 1.0) * 0.4
		var f := Vector2(286 + i * 10, 182)
		var v := f + Vector2(roundf(k * 5.0), 12 - roundf(absf(k) * 2.0))
		Kocka.vonal(r, f, v, Color("5a4a40"))
		r.p(v.x - 1, v.y, 3, 1, Color("c23446"))
		if i == 0:
			r.p(v.x, v.y - 4, 2, 4, Color("e0a848"))
			r.p(v.x, v.y - 6, 2, 2, Color("e4ac86"))
	# csúszda
	var c := fposmod(r.t, 7.0)
	if c < 1.2:
		_ember(r, Vector2(174, 175), Color("dc6a9c"), false, true)
	elif c < 2.2:
		var u2 := c - 1.2
		var h2 := Vector2(182 + u2 * 24.0, 177 + sin(u2 * PI * 0.5) * 14.0).round()
		r.p(h2.x, h2.y - 4, 2, 3, Color("dc6a9c"))
		r.p(h2.x, h2.y - 6, 2, 2, Color("e4ac86"))
	else:
		_ember(r, Vector2(207 - minf(1.0, (c - 2.2) / 3.0) * 38.0, 193), Color("dc6a9c"), fposmod(r.t * 4.0, 1.0) < 0.5, true)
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
		r.p(292 + u3 * 40.0, 76 - u3 * 16.0 + sin(i * 2.0) * 2.0, 3 + u3 * 8.0, 2 + u3 * 3.0, Color(0.92, 0.88, 0.82, 0.5 * (1.0 - u3)))
	for i in 5:
		var u4 := fposmod(r.t * 0.045 + i * 0.03, 1.0)
		var g2 := Vector2(130 + u4 * 260.0 + (i % 2) * 6, 44 + sin(u4 * 9.0 + i) * 8.0 + i * 3).round()
		var cs := int(r.t * 6.0 + i) % 2
		r.p(g2.x - 2, g2.y - cs, 2, 1, Color("5a5a68"))
		r.p(g2.x, g2.y, 1, 1, Color("5a5a68"))
		r.p(g2.x + 1, g2.y - cs, 2, 1, Color("5a5a68"))

# --- a teraszon ---
var _bcsepp := 0.0
func _uveg_rajz(r: Rajz, x: float, y: float, m: int, c: Array) -> void:      # m: mennyit nőtt benne a hajtás
	r.p(x, y - 14, 10, 14, Color(c[1]))
	r.p(x + 7, y - 14, 3, 14, Color(c[0]))
	r.p(x + 2, y - 12, 1, 8, Color(c[2]))
	r.p(x + 3, y - 18, 4, 4, Color("c8a04c"))
	r.p(x + 3, y - 18, 1, 4, Color("f6dc94"))
	var g := 9 + m * 7
	r.p(x + 4, y - 18 - g, 1, g, Color("4c7850"))
	for i in 2 + m * 2:
		var o := -1 if i % 2 else 1
		var q := Vector2(x + 4 + o * 3, y - 21 - i * 4)
		r.p(q.x - 2, q.y, 5, 4, Color("4c7850"))
		r.p(q.x - 1, q.y, 3, 2, Color("76a060"))
	if m > 0:
		for o in [Vector2(-2, 0), Vector2(1, -2), Vector2(2, 1)]:
			r.p(x + 3 + o.x, y - 20 - g + o.y, 3, 3, Color("d03c44"))
			r.p(x + 3 + o.x, y - 20 - g + o.y, 2, 1, Color("f08078"))

func _apro(r: Rajz) -> void:
	var c := [["b0607c", "e08ca4", "fad0d8"], ["46285a", "7a4a94", "b890cc"], ["3a5a78", "6c9cc0", "c0e0ec"]]
	for i in _uvegek:
		_uveg_rajz(r, 200 + i * 18, 196, _ev - i, c[i])
	for i in _szedett:      # a leszedett paradicsomok helye
		var q: Vector2 = [Vector2(-5, 0.3), Vector2(4, 0.42), Vector2(-3, 0.62), Vector2(5, 0.7), Vector2(0, 0.25)][i]
		r.p(344 + q.x, roundf(238 - 74 * q.y), 4, 4, Color("4c7850"))
	r.p(172, 242, 18, 17, Color("6c8a94"))      # a kanna
	r.p(172, 242, 4, 17, Color("9cb8c0"))
	r.p(184, 242, 6, 17, Color("4a6470"))
	r.p(190, 245, 7, 3, Color("4a6470"))
	r.p(195, 240, 4, 6, Color("6c8a94"))
	r.p(174, 235, 12, 2, Color("4a6470"))
	r.p(174, 236, 2, 6, Color("4a6470"))
	r.p(184, 236, 2, 6, Color("4a6470"))
	if _bcsepp > 0.0:
		_bcsepp -= r.dt
		for i in 9:
			r.p(196 + i % 4 * 2, 244 + fposmod(r.t * 60.0 + i * 5.0, 22.0), 1, 3, Color("b4dce4"))
	for i in 2:      # két lepke
		var p := Vector2(160 + i * 130 + sin(r.t * 0.7 + i * 2.0) * 34.0, 172 + sin(r.t * 1.9 + i) * 14.0).round()
		var w := 3 if int(r.t * 7.0 + i) % 2 else 1
		r.p(p.x - w, p.y - 3, w, 4, Color("fffbe6"))
		r.p(p.x + 1, p.y - 3, w, 4, Color("e8dcc4"))
		r.p(p.x, p.y - 2, 1, 4, Color("4a4038"))

func _kezben_rajz(r: Rajz) -> void:
	if _kanna and _ev < 2:
		var f := anyuka.flip_h
		var e := -1.0 if f else 1.0
		var emel := 16.0 if anyuka.animation == "nyul" else 0.0
		var k := anyuka.position * 2.0 + Vector2(e * (28.0 if emel > 0.0 else 18.0), -40.0 - emel)
		r.p(k.x - 7, k.y, 14, 13, Color("5c8a4c"))
		r.p(k.x - 7, k.y, 3, 13, Color("8cb060"))
		r.p(k.x + 3, k.y, 4, 13, Color("3f6a42"))
		r.p(k.x + (7 if not f else -14), k.y + 2, 7, 2, Color("3f6a42"))
		r.p(k.x + (13 if not f else -16), k.y - 2, 3, 6, Color("5c8a4c"))
		r.p(k.x - 5, k.y - 5, 10, 2, Color("3f6a42"))
		r.p(k.x - 5, k.y - 4, 2, 4, Color("3f6a42"))
		r.p(k.x + 3, k.y - 4, 2, 4, Color("3f6a42"))
		if _csepp > 0.0:
			_csepp -= r.dt
			for i in 9:
				r.p(k.x + e * (16.0 + i % 3 * 2), k.y + 4 + fposmod(r.t * 60.0 + i * 5.0, 30.0), 1, 3, Color("b4dce4"))
	var b := bluem.position * 2.0 + Vector2((-1.0 if bluem.flip_h else 1.0) * 10.0, -40.0)
	match _nalam:
		"uveg":
			var c: Array = [["b0607c", "e08ca4", "fad0d8"], ["46285a", "7a4a94", "b890cc"], ["3a5a78", "6c9cc0", "c0e0ec"]][_ev]
			r.p(b.x - 4, b.y - 4, 9, 12, Color(c[1]))
			r.p(b.x + 2, b.y - 4, 3, 12, Color(c[0]))
			r.p(b.x - 3, b.y - 2, 1, 7, Color(c[2]))
			r.p(b.x - 2, b.y - 9, 5, 5, Color("c8a04c"))
			r.p(b.x - 2, b.y - 9, 2, 5, Color("f6dc94"))
		"noveny":
			for i in 7:
				var g: float = [18, 24, 28, 32, 27, 23, 17][i]
				var o := (i - 3) * 1.6
				for q in 3:
					r.p(b.x - 2 + o * (1.0 + q * 0.5), b.y - 1 - g * (q + 1) / 3.0, 3, ceilf(g / 3.0) + 1, Color("3f6a42"))
					r.p(b.x - 2 + o * (1.0 + q * 0.5), b.y - 1 - g * (q + 1) / 3.0, 1, ceilf(g / 3.0) + 1, Color("c8cc74"))
			_cserep(r, b, "34566e", "4c7490", "94b8cc")
		"kaktusz":
			r.p(b.x - 5, b.y - 15, 11, 16, Color("5a7a5c"))
			r.p(b.x - 4, b.y - 17, 9, 2, Color("5a7a5c"))
			for o in [-3, 0, 3]:
				r.p(b.x + o, b.y - 16, 1, 16, Color("86a07c"))
			r.p(b.x - 1, b.y - 20, 4, 3, Color("dc6a9c"))
			_cserep(r, b, "b8b0a0", "e4dccc", "fffbe6")
		"doboz":      # fagylaltosdoboz
			r.p(b.x - 10, b.y - 2, 21, 12, Color("e8e4dc"))
			r.p(b.x + 6, b.y - 2, 5, 12, Color("bcb6ac"))
			r.p(b.x - 8, b.y + 1, 13, 6, Color("d8705a"))
			r.p(b.x - 11, b.y - 4, 23, 3, Color("4c7490"))
			r.p(b.x - 11, b.y - 4, 23, 1, Color("94b8cc"))

func _cserep(r: Rajz, b: Vector2, a: String, k: String, v: String) -> void:
	r.p(b.x - 7, b.y, 15, 12, Color(k))
	r.p(b.x + 3, b.y, 5, 12, Color(a))
	r.p(b.x - 8, b.y - 1, 17, 4, Color(k))
	r.p(b.x - 8, b.y - 1, 17, 1, Color(v))
