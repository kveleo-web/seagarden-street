class_name Puszta
extends Jelenet
# Pusztafahrt: póni vagy fogat (Virág, 2026-12-25). Nincs cél, pontszám, óra: naplemente, por, szél.
# A német lányok kedvesek, de elöl lovagolnak, egymással: Bluem akárhogy vágtat, nem éri utol őket. A tüske rajta marad.

const KEP := preload("res://art/fejezet2/puszta.png")
const PONI := preload("res://art/fejezet2/poni.png")
const VEG := 5600.0
var fogat := false
var _ut := 0.0
var _seb2 := 40.0
var _emel := 0.0
var _vy := 0.0
var _faz := 0.0
var _t := 0.0
var _r: Rajz
var _sav := 0.0          # fogat: melyik nyomon megy (-1, 0, 1)
var _savcel := 0
var _dolgok: Array = []  # [{x, f, sav, volt, t}]
var _por: Array = []
var _lanyok: Array = []  # a két lány pónija, átszínezve
var _csikos := -1.0
var _kiser := -1.0        # rejtett: ha Bluem hiba nélkül ért végig, a csikós visszajön, és mellette lovagol egy darabon
var _hibas := false
var patkos := false      # próbához: rögtön a hibátlan vég
var _megy_ := false
var _elore := 0.0
var _tuske: Node2D
var _allt := false        # négy lábon áll

func _ready() -> void:
	super._ready()
	_lanyok = [_atfest({"c23446": "fffbe6", "9c2438": "b2b2bc", "dc5660": "fffbe6"}), _atfest({"c23446": "fffbe6", "9c2438": "b2b2bc", "dc5660": "fffbe6", "b8a172": "802c1e", "ecdeb8": "a44228", "8c7a52": "5c2018", "8a5632": "7c8094", "6a4026": "4a4e62", "a46c3e": "b2b2bc", "4a2e1e": "363f60"})]
	fenyforras([[Vector2(330, 130), 420.0, Color(1.0, 0.86, 0.56, 1.0)]])      # az alacsony nap
	levego.kezi = 0.75      # velük van
	_r = Rajz.uj(self, 0, _tavol)
	Rajz.uj(self, 0, _kozel).material = elfeny_anyag
	Rajz.uj(self, 0, _elol)
	_tuske = Node2D.new()
	add_child(_tuske)
	if Tuske.van:
		Tuske.ide(_tuske, Vector2.ZERO)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var x := 700.0
	while x < VEG - 500.0:
		var f: String = ["sov", "tocsa", "liba", "ker", "liba", "sov", "tocsa"][_dolgok.size() % 7]
		if fogat and f in ["sov", "ker"]:
			f = "tocsa"
		_dolgok.append({"x": x, "f": f, "sav": rng.randi_range(-1, 1) if fogat else 0, "volt": false, "t": 0.0})
		x += rng.randf_range(300, 460)
	_fut()

func _atfest(sz: Dictionary) -> ImageTexture:
	var k := PONI.get_image()
	if k.is_compressed():
		k.decompress()
	k = k.get_region(Rect2i(0, 0, 880, 400))
	for y in 400:
		for px in 880:
			var c := k.get_pixel(px, y)
			if c.a > 0.5 and sz.has(c.to_html(false)):
				k.set_pixel(px, y, Color(sz[c.to_html(false)]))
	return ImageTexture.create_from_image(k)

func _fut() -> void:
	Beall.hatterhang("eso", -34.0)
	await var_(0.7)
	_megy_ = true
	sugo("sug_fogat" if fogat else "sug_poni")
	_beszel()
	if patkos:
		_ut = VEG - 900.0
		for d in _dolgok:
			d.volt = true
	while _ut < VEG:
		await get_tree().process_frame
	_megy_ = false
	sugo("")
	await var_(2.6)
	vege.emit(null)

# egymásnak beszélnek, nem Bluemnek
func _beszel() -> void:
	for sor in [[2.6, "p_1", 0], [5.2, "p_2", 1], [9.0, "p_3", 0], [15.0, "p_4", 1], [18.0, "p_5", 0], [24.0, "p_6", 0]]:
		while _t < float(sor[0]):
			await get_tree().process_frame
		if _ut > VEG - 200.0:
			return
		var h := Vector2(150 - int(sor[2]) * 26, 136) if fogat else Vector2(352 + int(sor[2]) * 60, 130)
		Beall.szol(self, "sz_" + sor[1], -9.0)
		mond_szoveg(null, Akado.foszlany(Beall.t(sor[1]), 0.34), {"hol": h, "idegen": true, "auto": 1.3, "neman": true})

func _unhandled_input(e: InputEvent) -> void:
	if not _megy_:
		return
	var ugrik := e.is_action_pressed("ok") or e.is_action_pressed("fel")
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		ugrik = true
		if fogat:
			_savcel = clampi(roundi((e.position.y - 214.0) / 14.0), -1, 1)
			return
	if fogat:
		if e.is_action_pressed("fel"):
			_savcel = maxi(-1, _savcel - 1)
		elif e.is_action_pressed("le"):
			_savcel = mini(1, _savcel + 1)
		elif e.is_action_pressed("ok"):
			_seb2 += 50.0
			Beall.hang("kattan", -2.0, 1.7)
	elif ugrik and _emel <= 0.0:
		_ugrat()

func _ugrat() -> void:
	_vy = 165.0
	_emel = 0.01
	Beall.hang("lepes", -4.0, 0.7)

func _process(dt: float) -> void:
	super._process(dt)
	if _r == null:
		return
	dt = minf(dt, 0.05)
	_t += dt
	var cel := 60.0 if _ut < VEG - 100.0 else 0.0      # már lépésben jönnek a képbe
	if _megy_:
		var ir := Input.get_axis("balra", "jobbra")
		cel = 142.0 + (58.0 if ir > 0.0 else 142.0) * ir      # balra tartva megáll
		if Beall.eger and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			cel = 200.0
		if _emel > 0.0:
			cel = maxf(cel, 150.0)
	# lendületből gyorsul és lassul, sosem ránt
	_seb2 += (cel - _seb2) * (1.0 - exp(-dt * (4.5 if _emel > 0.0 else 1.7)))
	var regi := _faz
	_ut += _seb2 * dt
	_faz += _seb2 * dt / 104.0 * (0.3 if _emel > 0.0 else 1.0)      # a levegőben nyújtott, lassú láb
	_allt = false
	if _seb2 < 14.0 and _emel <= 0.0:      # befejezi a lépést, és csak utána áll négy lábra
		var veg := ceilf(_faz - 0.001)
		_faz = move_toward(_faz, veg, dt * 0.9)
		_allt = absf(_faz - veg) < 0.002
	if floorf(_faz * 3.0) > floorf(regi * 3.0) and _seb2 > 12.0:
		Beall.hang("lepes", -15.0, [0.62, 0.7, 0.56][int(floorf(_faz * 3.0)) % 3])
		_porol(Vector2(190 if not fogat else 260, 224 + _sav * 12.0), 3)
	if _vy != 0.0 or _emel > 0.0:
		_emel += _vy * dt
		_vy -= 300.0 * dt
		if _emel <= 0.0:
			_emel = 0.0
			_vy = 0.0
			Beall.hang("lepes", -2.0, 0.5)
			_porol(Vector2(190, 224), 14)
	_sav = lerpf(_sav, float(_savcel), 1.0 - exp(-dt * 5.0))
	_elore = lerpf(_elore, (_seb2 - 128.0) * 0.25, dt * 0.8)
	if _csikos < 0.0 and _ut > VEG * 0.42:
		_csikos = 0.0
	elif _csikos >= 0.0 and _csikos < 1.4:
		var r := _csikos
		_csikos += dt * 0.17
		if r < 0.55 and _csikos >= 0.55:
			Beall.hang("kattan", 2.0, 1.9)
	for d in _dolgok:
		_dolog(d, dt)
	if _kiser < 0.0 and not _dolgok.is_empty() and _ut > _dolgok[-1].x + 30.0:
		_kiser = 9.0
		if not _hibas and _dolgok.all(func(d): return d.volt or d.f not in (["tocsa"] if fogat else ["sov", "ker"])):
			_kiser = 0.0
			Beall.patko = true
			Beall.ment()
			Beall.hang("kattan", 0.0, 1.9)
	elif _kiser >= 0.0:
		_kiser += dt
	for p in _por:
		p.el += dt
		p.p += p.v * dt - Vector2(_seb2 * dt * 0.8, 0)
		if p.viz:
			p.v.y += 260.0 * dt
	_por = _por.filter(func(p): return p.el < p.h)
	if fogat:
		_tuske.position = Vector2(142, 150 + _sav * 12.0 + sin(_faz * 13.0))
	else:
		_tuske.position = Vector2(162, 163 - _emel + (0.0 if _allt else sin(TAU * (_faz + 0.08)) * 3.0))
	_tuske.visible = _t > 0.2

func _dolog(d: Dictionary, dt: float) -> void:
	var x: float = d.x - _ut + 120.0
	if d.t > 0.0:
		d.t += dt
	if x > 330.0 or x < -90.0:
		return
	var orr := 300.0 if fogat else 214.0
	var egy_nyom := absf(_sav - float(d.sav)) < 0.6
	match d.f:
		"liba":
			if d.t == 0.0 and x < orr + 40.0:
				d.t = 0.01
				Beall.hang("harsanas", -9.0, 1.7)
		"tocsa":
			if not d.volt and x < orr - 40.0 and egy_nyom and _emel < 5.0:
				d.volt = true
				Beall.hang("csepp", 0.0, 0.7)
				for i in 46:
					_por.append({"p": Vector2(x + 30 + randf_range(-26, 26), 222 + float(d.sav) * 12.0), "v": Vector2(randf_range(-70, 90), randf_range(-150, -50)), "el": 0.0, "h": randf_range(0.5, 1.0), "viz": true, "c": Color(["6cbcb8", "c8dad2", "fffbe6"].pick_random())})
				if fogat and not _uwe:
					_uwe = true
					mond(null, "p_uwe", {"hol": Vector2(70, 136), "idegen": true, "auto": 1.0})
		_:
			if not d.volt and x < orr - 6.0:
				if _emel > 13.0:
					d.volt = true
				elif x > orr - 34.0 and _emel <= 0.0 and _vy == 0.0:      # ha Bluem nem ugrat, a póni magától megy át rajta, és közben fúj egyet
					_hibas = true
					Beall.hang("eso", -12.0, 2.2)
					_ugrat()

var _uwe := false

func _porol(p: Vector2, db: int) -> void:
	for i in db:
		_por.append({"p": p + Vector2(randf_range(-36, 14), randf_range(-3, 3)), "v": Vector2(randf_range(-14, 14), randf_range(-20, -4)), "el": 0.0, "h": randf_range(0.5, 1.2), "viz": false, "c": Color(["d8c596", "ecdeb8", "b8a172"].pick_random())})

func _savkep(r: Rajz, y0: float, h: float, hova: float, seb: float) -> void:
	var e := fposmod(_ut * seb, 480.0)
	r.draw_texture_rect_region(KEP, Rect2(-e, hova, 480, h), Rect2(0, y0, 480, h))
	r.draw_texture_rect_region(KEP, Rect2(480 - e, hova, 480, h), Rect2(0, y0, 480, h))

static func kerek(n: CanvasItem, k: Vector2, r: float, f: float) -> void:
	var tort := k - k.round()      # a kerék a kocsival együtt mozog, nem ugrik képpontonként
	k = k.round()
	n.draw_set_transform(tort)
	for i in 6:
		var a := f + i * PI / 3.0
		Kocka.vonal(n, k, k + Vector2(cos(a), sin(a)) * (r - 1.0), Color("6a4026"), 1.0)
	for i in 40:
		var a := i * TAU / 40.0
		n.draw_rect(Rect2((k + Vector2(cos(a), sin(a)) * r).round(), Vector2(2, 2)), Color("a46c3e") if sin(a) < -0.2 else Color("4a2e1e"))
	n.draw_rect(Rect2(k - Vector2(1, 1), Vector2(3, 3)), Color("a46c3e"))
	n.draw_set_transform(Vector2.ZERO)

# 32 lépéskép egy ugrásnyi vágtában, 8 oszlopban; a szerszámos ló alul. A cella 110×100, a régi 90-es fölött tíz sorral, hogy a fej beleférjen.
static func lo_kep(faz: float, szerszam := false) -> Rect2:
	var n := int(fposmod(faz, 1.0) * 32.0)
	return Rect2(n % 8 * 110, (n / 8 + (4 if szerszam else 0)) * 100, 110, 100)

func _lo(r: Rajz, tex: Texture2D, szerszam: bool, faz: float, hol: Vector2, szin := Color.WHITE) -> void:
	r.draw_texture_rect_region(tex, Rect2(hol - Vector2(0, 10), Vector2(110, 100)), lo_kep(faz, szerszam), szin)

# Megálláskor négy lábon áll: a test és a közeli hátsó láb a vágta első képkockája, a másik három láb itt készül.
# Egy láb: [[y, bal, jobb], …] csukló- és térdpontok, köztük egyenletesen vékonyodik.
const LABAK := [
	[[52, 25, 33], [64, 27, 32], [70, 28, 33], [79, 29, 32], [80, 28, 34], [84, 27, 36]],
	[[50, 72, 82], [64, 74, 80], [68, 74, 80], [79, 76, 79], [80, 75, 81], [84, 74, 83]],
	[[54, 65, 78], [64, 67, 75], [68, 67, 75], [77, 68, 73], [80, 67, 74], [85, 66, 77]]]
func _poni_all(r: Rajz, hol: Vector2) -> void:
	for i in 3:
		if i == 2:
			for f in [Rect2(0, 0, 54, 90), Rect2(54, 0, 23, 63), Rect2(77, 0, 33, 53)]:
				r.draw_texture_rect_region(PONI, Rect2(hol + f.position, f.size), Rect2(f.position + Vector2(0, 10), f.size))
		var l: Array = LABAK[i]
		for k in l.size() - 1:
			for y in range(l[k][0], l[k + 1][0]):
				var u: float = float(y - l[k][0]) / (l[k + 1][0] - l[k][0])
				var b := roundf(lerpf(l[k][1], l[k + 1][1], u))
				var j := roundf(lerpf(l[k][2], l[k + 1][2], u))
				var c := Color("4a2e1e") if i < 2 else Color("8a5632")
				if y >= 80:
					c = Color("1e1520")
				elif y >= 76 and i == 2:
					c = Color("fffbe6")
				r.p(hol.x + b, hol.y + y, j - b, 1, c)
				if y < 76 and i == 2:      # a hátsó éle árnyékban
					r.p(hol.x + b, hol.y + y, 3, 1, Color("6a4026"))

# égbolt, föld, távoli dolgok
func _tavol(r: Rajz) -> void:
	r.draw_texture_rect_region(KEP, Rect2(0, 0, 480, 180), Rect2(0, 0, 480, 180))
	# madarak
	for i in 5:
		var x := fposmod(420.0 - _t * 7.0 + i * 13.0, 560.0) - 40.0
		var y := 38.0 + absf(i - 2) * 5.0 + sin(_t + i) * 2.0
		var fel := 1.0 if fposmod(_t * 2.2 + i * 0.3, 1.0) < 0.5 else 0.0
		r.p(x - 3, y - fel, 3, 1, Color("362b4a"))
		r.p(x, y, 1, 1, Color("362b4a"))
		r.p(x + 1, y - fel, 3, 1, Color("362b4a"))
	_savkep(r, 180.0, 74.0, 114.0, 0.16)
	_savkep(r, 270.0, 90.0, 180.0, 1.0)
	# szürkemarhák a távolban
	for i in 4:
		var x := fposmod(i * 330.0 - _ut * 0.55, 1320.0) - 80.0
		r.draw_texture_rect_region(KEP, Rect2(x, 143, 62, 54), Rect2(0 if i % 2 else 64, 486, 62, 54), Color(0.93, 0.8, 0.82))

func _csikos_rajz(r: Rajz, cx: float, ostor: float) -> void:
	var f := _t * 1.5
	_lo(r, PONI, true, f + 0.1, Vector2(cx + 8, 116), Color(0.5, 0.42, 0.52))
	_lo(r, PONI, true, f, Vector2(cx, 121), Color(0.62, 0.5, 0.56))
	var cy := 108.0 + sin(TAU * f) * 2.0
	r.draw_texture_rect_region(KEP, Rect2(cx + 28, cy, 42, 49), Rect2(414, 449, 42, 49))
	var u := ostor * TAU      # ostor
	var v0 := Vector2(cx + 67, cy + 23)
	for i in 16:
		var q := i / 15.0
		v0 += Vector2(cos(-1.2 + u + q * 2.4), sin(-1.2 + u + q * 2.4)) * 3.0
		r.p(v0.x, v0.y, 2, 1, Color("1e1520"))

# lovak, fogat, bokor, karám: ezek kapnak élfényt a naptól
func _kozel(r: Rajz) -> void:
	# csikós: két lovon állva elvágtat mellettük
	if _csikos >= 0.0 and _csikos < 1.4:
		_csikos_rajz(r, lerpf(-130.0, 520.0, _csikos / 1.4), clampf((_csikos - 0.4) / 0.15, 0.0, 1.0))
	if _kiser >= 0.0 and _kiser < 6.0:
		var be := smoothstep(0.0, 1.1, _kiser) * 175.0 + smoothstep(3.0, 5.2, _kiser) * 480.0
		_csikos_rajz(r, -130.0 + be + sin(_t * 1.3) * 3.0, clampf((_kiser - 1.6) / 0.5, 0.0, 1.0))
	if not fogat:      # Ingrid és Heidi: mindig egy kicsivel előrébb
		for i in 2:
			var ki := smoothstep(VEG - 700.0, VEG, _ut) * 260.0
			_lo(r, _lanyok[i], false, _faz * 1.0 + 0.3 + i * 0.2 + _t * 0.25, Vector2(276.0 + i * 62.0 + _elore + sin(_t * 0.6 + i) * 6.0 + ki, 122.0 - i * 5.0))
	for d in _dolgok:
		if d.sav <= 0:
			_dolog_rajz(r, d)
	if fogat:
		_fogat_rajz(r)
	else:
		var a := 1.0 - _emel / 60.0
		for y in 5:
			var w := (38.0 - absf(y - 2) * 9.0) * a
			r.p(162 - w, 222 + y, w * 2, 1, Color(0.2, 0.12, 0.16, 0.35))
		if _allt:
			_poni_all(r, Vector2(108, 140))
		else:
			_lo(r, PONI, false, _faz, Vector2(108, 140 - _emel))
	_puli(r)
	for d in _dolgok:
		if d.sav > 0:
			_dolog_rajz(r, d)

# Egy puli szegődik Bluem mellé; ő az egyetlen, aki hozzá igazodik: ha a póni megáll, ő is leül mellé és felnéz.
const PULI := [
	["....aa......aaaaa...", "..aaba.....aababaa..", ".aabaa....aabaabaaa.", ".aba.aaaaaaabaaaeaad", ".aa.aabaabaabaabaaac", "...aabaabaabaabaaff.", "..aabaabaabaabaa.f..", "..abaabaabaabaab....", ".aabaabaabaabaaba...", ".abaabaabaabaabaa...", ".ab.ab..ab..aab.ab..", "aa...a...a...ab..aa."],
	["....aa......aaaaa...", "..aaba.....aababaa..", ".aabaa....aabaabaaa.", ".aba.aaaaaaabaaaeaad", ".aa.aabaabaabaabaaac", "...aabaabaabaabaaff.", "..aabaabaabaabaa....", "..abaabaabaabaab....", "..abaabaabaabaaba...", "...baabaabaabaab....", "...ab.ab.ab.aab.....", "....aab...aab......."],
	["............aaaaa...", "...........aabeaad..", "..........aabaabaac.", "..........abaabaff..", ".........aabaabaaf..", "........aabaabaab...", ".......aabaabaaba...", "......aabaabaabaa...", ".aa..aabaabaabaab...", "aabaaabaabaabaaba...", ".abaabaabaabaabab...", "..aabaabaabaab.aab.."]]
func _puli(r: Rajz) -> void:
	if fogat or _ut < 90.0:
		return
	var be := smoothstep(90.0, 420.0, _ut)
	var ul := _allt
	var kep: Array = PULI[2] if ul else PULI[int(_faz * 4.0) % 2]
	var ugras := 0.0 if ul else absf(sin(_faz * TAU)) * 3.0
	r.p(lerpf(-26.0, 66.0, be) + 1.0, 226, 18, 1, Color(0.2, 0.12, 0.16, 0.35))
	r.minta(kep, Vector2(lerpf(-26.0, 66.0, be), 214.0 - ugras), {"a": Color("2a1c2a"), "b": Color("5c4152"), "c": Color("120c14"), "d": Color("2a1c2a"), "e": Color("f0c890"), "f": Color("e06a72")})

# por, víz, előtéri fű, esteledés
func _elol(r: Rajz) -> void:
	for p in _por:
		var a2 := 1.0 - float(p.el) / float(p.h)
		r.p(p.p.x, p.p.y, 2 if a2 > 0.5 else 1, 2 if p.viz and a2 > 0.6 else 1, Color(p.c, a2 * (0.95 if p.viz else 0.7)))
	_savkep(r, 360.0, 90.0, 190.0, 1.7)
	var est := smoothstep(VEG * 0.6, VEG, _ut)
	r.draw_rect(Rect2(0, 0, 480, 270), Color(0.25, 0.1, 0.3, 0.34 * est))

func _fogat_rajz(r: Rajz) -> void:
	var y := _sav * 12.0
	var b := sin(_faz * 13.0)
	for q in 5:
		r.p(44 + absf(q - 2) * 6.0, 223 + y + q, 250 - absf(q - 2) * 12.0, 1, Color(0.2, 0.12, 0.16, 0.35))
	r.p(140, 196 + y, 60, 2, Color("4a2e1e"))
	_lo(r, PONI, true, _faz + 0.16, Vector2(204, 132 + y), Color(0.72, 0.62, 0.7))
	r.draw_texture_rect_region(KEP, Rect2(40, 130 + y + b, 120, 64), Rect2(288, 451, 120, 64))
	for k in [66.0, 134.0]:
		kerek(r, Vector2(k, 207 + y), 17.0, _ut / 17.0)
	_lo(r, PONI, true, _faz, Vector2(192, 140 + y))
	Kocka.vonal(r, Vector2(155, 165 + y + b), Vector2(193, 170 + y), Color("2e1f2c"), 1.0)      # gyeplő Bluem kezéből

func _dolog_rajz(r: Rajz, d: Dictionary) -> void:
	var x := float(d.x) - _ut + 120.0
	if x < -80.0 or x > 500.0:
		return
	var y := 226.0 + float(d.sav) * 12.0
	match d.f:
		"sov": r.draw_texture_rect_region(KEP, Rect2(x, y - 36, 62, 38), Rect2(130, 497, 62, 38))
		"ker": r.draw_texture_rect_region(KEP, Rect2(x, y - 31, 65, 34), Rect2(194, 500, 65, 34))
		"tocsa": r.draw_texture_rect_region(KEP, Rect2(x, y - 7, 62, 14), Rect2(145, 483, 62, 14))
		"liba":
			for i in 4:
				var lx := x + i * 19.0
				var ly := y - 22.0 - (i % 2) * 7.0
				if d.t == 0.0:
					ly += 1.0 if fposmod(_t * 1.3 + i * 0.4, 1.0) < 0.3 else 0.0
					r.draw_texture_rect_region(KEP, Rect2(lx, ly, 32, 26), Rect2(217, 471, 32, 26))
				else:
					var t := maxf(0.0, float(d.t) - i * 0.12)
					var csap := fposmod(_t * 5.0 + i * 0.3, 1.0) < 0.5
					r.draw_texture_rect_region(KEP, Rect2(lx - t * (30 + i * 9), ly - t * (62 + i * 8), 32, 32), Rect2(253, 464, 32, 32) if csap else Rect2(217, 465, 32, 32))
