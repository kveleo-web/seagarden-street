extends Jelenet
# 2. fejezet, a jelen: a saját folyosója, hétfő. Az eleje: egy nem közvetlen kolléga telefonál, anyanyelvi szinten németül;
# az ablakokban lassan megjelenik a Balaton. A vége (vissza = true): Bluemnek át kell vennie egy német hívást. Akadozva megy,
# és a német szavak aznap már nem jönnek vissza: a faliújságon is lyukasak. Ezt semmi nem mondja ki.

const NYAR := preload("res://art/fejezet2/nyaralo.png")
var vissza := false
var bluem: AnimatedSprite2D
var kol: AnimatedSprite2D
var _m: CanvasModulate
var _to := 0.0                # a tó az ablakokban
var _esett: Array = []        # az automatából kiguruló doboz
var _bolya := 0.0
var _lap := 0.0
var _csus := false
var _cso: Villodzas
var _vereb := 0.0            # a veréb a párkányon: 0 ül, utána repül
var _szamol := 0
var _lk: ShaderMaterial

func _ready() -> void:
	super._ready()
	hatter(load("res://art/intermezzo/folyoso.png"))
	Leng.fenyek(self, load("res://art/intermezzo/folyoso.png"), Rect2i(140, 95, 136, 66))
	Ablak.uj(self, [Rect2(217, 96, 29, 64), Rect2(253, 96, 24, 64)], [{"mi": "pok", "ido": 9.0, "x": 232.0, "h": 40.0, "c": "1e2224"}, {"mi": "lufi", "ido": 12.0, "x": 224.0}, {"mi": "golya", "ido": 9.0, "y": 118.0}], -9, 6.0)
	add_child(Hatas.uj("zapor", [Rect2(140, 95, 60, 66), Rect2(216, 95, 60, 66)], 16, [Color(0.75, 0.83, 0.92, 0.32), Color(0.85, 0.9, 0.97, 0.22)]))
	Rajz.uj(self, -8, _rajz)
	kol = figura("kollega_de", 330, 205, true)
	_tel = Cselekves.ad(self, kol, "kollega_de_telefon")
	bluem = figura("felnott", 320 if vissza else 57, 209)
	tukor(720.0, 214.0, 0.0, 0.2)
	_fenyek()
	_lk = legkor({"feny": Vector2(330, 130), "sugar": Vector2(460, 180), "sotet": 0.45, "por": 0.4}, 720.0)
	kamerat(1.0, 135.0, bluem, 720)
	_m = CanvasModulate.new()
	add_child(_m)
	Beall.hatterhang("eso", -24.0)
	Beall.hatterhang("zsongas", -26.0, true)
	targy(380, 440, _automata, Rect2(408, 105, 48, 102), Vector2(431, 128))
	diszlet(316, 372, _bolya_lok, Rect2(328, 184, 22, 24), Vector2(339, 190))
	diszlet(290, 380, _tabla, Rect2(300, 95, 84, 56), Vector2(366, 104))
	targy(140, 200, _ablak, Rect2(138, 92, 64, 72), Vector2(170, 124))
	diszlet(462, 516, _noveny, Rect2(470, 150, 34, 56), Vector2(488, 158))
	_cso = Villodzas.uj([Rect2(286, 52, 60, 4)], Rect2(256, 50, 120, 158), 0.3)
	add_child(_cso)
	if Tuske.van:
		Tuske.ra(bluem)
	valasz_x = 14.0
	if vissza:
		_hivas()
	else:
		_eleje()

var _tel: Cselekves
# --- eleje ---
func _eleje() -> void:
	iranyit(bluem, 50, 560, 42)
	sugo("sug_seta")
	await var_(1.4)
	var sorok := ["d_1", "d_2", "d_3", "d_4", "d_5", "d_6"]
	var i := 0
	while true:      # amíg messze van, csak foszlányok
		await var_(1.6)
		if absf(bluem.position.x - kol.position.x) < 110.0 and not _foglalt:
			break
		if _foglalt or kol.position.x > bluem.position.x + 330.0:
			continue
		var kul: String = sorok[i % 6]      # messziről csak a dallama, közelről a szavak is
		Beall.szol(self, "sz_" + kul, lerpf(-7.0, -24.0, clampf(absf(bluem.position.x - kol.position.x) / 330.0, 0.0, 1.0)))
		await mond_szoveg(kol, Akado.foszlany(Beall.t(sorok[i % 6]), 0.45), {"idegen": true, "neman": true, "auto": 1.3})
		i += 1
	elenged()
	sugo("")
	bluem.flip_h = kol.position.x < bluem.position.x
	await mond(kol, "d_7", {"idegen": true, "auto": 1.3})
	Beall.hatterhang("", 0, true)
	create_tween().tween_property(self, "_to", 1.0, 3.2)
	create_tween().tween_property(_m, "color", Color(1.22, 0.9, 0.7), 3.6)
	await var_(1.6)
	await mond(kol, "d_8", {"idegen": true, "auto": 1.4})
	await var_(1.4)
	# ugyanaz a mondat, gyerekhangon
	await mond(null, "n_i0", {"hol": Vector2(240, 96), "idegen": true, "auto": 1.6})
	vege.emit(null)

# --- a hívás ---
func _hivas() -> void:
	_to = 1.0
	_m.color = Color(1.22, 0.9, 0.7)
	create_tween().tween_property(self, "_to", 0.0, 2.6)
	create_tween().tween_property(_m, "color", Color.WHITE, 2.6)
	kol.flip_h = true
	bluem.position.x = 292
	bluem.flip_h = false
	await var_(2.8)
	_tel.be = false
	await mond(kol, "d_9", {"auto": 1.4})
	kol.play("nyul")
	await var_(0.6)
	bluem.play("nyul")
	await var_(0.7)
	allj(kol)
	setal(kol, 660, 58)
	await var_(1.2)
	allj(bluem)
	_csus = true
	var hol := Vector2(kepernyo(bluem.position).x + 34, 128)
	# három kör. Nem a ragozása romlik el (Virág, 2026-12-29: „máshogy legyen szar”): ijedtében a nyelvkönyv mondatai jönnek ki belőle,
	# hibátlanul, csak semmi közük ahhoz, amit kérdeztek. Minél tovább vár, annál messzebbről.
	var korok := [
		["d_h1", ["de_e1", "de_e2", "de_e3"], ["de_v1", "de_v2", "de_v3"], 0, 0.13, 15.0, "d_h1b"],
		["d_h2", ["de_e2", "de_e4", "de_e1"], ["de_v4", "de_v5", "de_v2"], 1, 0.17, 12.0, "d_h2b"],
		["d_h3", ["de_e4", "de_e3", "de_e1"], ["de_v5", "de_v1", "de_v4"], 2, 0.22, 10.0, "d_h3b"],
	]
	for k in korok:
		if k == korok[1]:
			_cso.indul()      # a fénycső akadozni kezd, ahogy a szavak is
		await mond(null, k[0], {"hol": hol, "idegen": true, "auto": 1.4})
		var siet: String = k[6]
		var v: Array = await Akado.fut(self, bluem, k[1], k[2], {"hossz": k[5], "hiba": k[3], "rag": k[4],
			"kozbe": [[float(k[5]) * 0.55, func(): mond(null, siet, {"hol": hol, "idegen": true, "auto": 0.9})]]})
		await mond_szoveg(bluem, v[2], {"auto": 1.1})
		await var_(0.5)
	await var_(1.0)
	await mond(null, "d_h4", {"hol": hol, "idegen": true, "auto": 1.4})
	Beall.hang("csippan", -8.0, 0.6)
	_csus = false
	await var_(1.6)
	await setal(kol, bluem.position.x + 40, 58)
	await mond(kol, "d_10", {"auto": 1.0})
	bluem.play("nyul")
	await var_(0.8)
	allj(bluem)
	await var_(0.5)
	await mond(kol, "d_11", {"idegen": true, "auto": 1.2})      # viccel egyet németül, mint máskor
	await var_(1.3)
	await mond(bluem, "de_semmi", {"auto": 1.0})
	setal(kol, 720, 44)
	await var_(0.8)
	iranyit(bluem, 50, 600, 30)
	sugo("sug_seta")
	helyek.append_array([])
	hely(530, 600, func(): pass, true, true, Vector2(580, 140))
	while not helyek[-1].volt:
		await get_tree().process_frame
	elenged()
	sugo("")
	await setal(bluem, 560, 30)
	bluem.play("nyul")
	await var_(0.5)
	Beall.hang("csippan", -4.0)
	await var_(1.8)
	vege.emit(null)

# --- apróságok ---
func _automata() -> void:
	bluem.flip_h = bluem.position.x > 431
	bluem.play("nyul")
	await var_(0.5)
	Beall.hang("csippan", -10.0, 1.4)
	allj(bluem)
	_szamol += 1
	if _szamol % 3 == 2:      # beragad; meg kell lökni
		_esett.append({"t": -9.0, "p": Vector2(418, 140), "x": 0.0, "c": 1})
		await var_(0.9)
		bluem.play("nyul")
		await var_(0.3)
		Beall.hang("lepes", 0.0, 0.4)
		_esett[-1].t = 0.0
		allj(bluem)
	else:
		_esett.append({"t": 0.0, "p": Vector2(418 + (_szamol * 7) % 16, 126), "x": 0.0, "c": _szamol % 2})
	await var_(1.0)

func _bolya_lok() -> void:
	_bolya = 1.0
	Beall.hang("lepes", -8.0, 1.5)
	create_tween().tween_property(self, "_bolya", 0.0, 1.8)
	await var_(0.4)

func _ablak() -> void:      # az ujjával rajzol a párás üvegre
	bluem.play("nyul")
	_lap = 0.0
	create_tween().tween_property(self, "_lap", 1.0, 1.6)
	await var_(1.7)
	allj(bluem)

func _noveny() -> void:
	_szel = 1.0
	Beall.hang("eso", -16.0, 2.0)
	create_tween().tween_property(self, "_szel", 0.0, 1.6)
	await var_(0.4)
var _szel := 0.0

func _tabla() -> void:      # a faliújság német cetlije: a hívás után lyukas
	var hol := kepernyo(Vector2(342, 96))
	if vissza:
		await mond_szoveg(null, _lyukas(Beall.t("d_tabla")), {"hol": hol, "idegen": true, "auto": 1.8})
	else:
		await mond(null, "d_tabla", {"hol": hol, "idegen": true, "auto": 1.8})

func _lyukas(s: String) -> String:
	var r := ""
	for i in s.length():
		r += s[i] if s[i] in " .,!:" or (i * 7 + 3) % 10 < 3 else "·"
	return r

# ablakok, csövek, automata; amikor a tó megjelenik az ablakban, az ablak fénye melegszik
func _fenyek() -> void:
	fenyforras([[Vector2(208, 126), 210.0, Color(0.78, 0.88, 1.0, 0.6).lerp(Color(1.0, 0.74, 0.42, 1.0), _to)], [Vector2(255, 54), 230.0, Color(1.0, 0.98, 0.9, 0.55)], [Vector2(435, 130), 90.0, Color(0.9, 0.6, 0.7, 0.4)]])

# Egy átázott veréb a párkányon. Ha Bluem lassan közelít, marad; ha megmozdul valami mellette, elrepül.
const VEREB := [["..aa..", ".aaab.", "aacc..", ".ccc..", "..d..."], ["..aa..", "aaaab.", ".acc..", ".ccc..", "..d..."], ["a....a", ".aaaab", "..cc..", "......", "......"]]
func _vereb_rajz(r: Rajz) -> void:
	if _to > 0.5:
		return
	if _vereb == 0.0 and _lap > 0.0:
		_vereb = 0.01
		Beall.hang("harsanas", -20.0, 2.6)
	if _vereb > 0.0:
		_vereb += r.dt
	if _vereb > 2.0:
		return
	var k := 2 if _vereb > 0.0 and fposmod(_vereb * 7.0, 1.0) < 0.5 else 1 if fposmod(r.t, 3.1) < 0.35 else 0
	r.minta(VEREB[k], Vector2(roundf(186.0 + _vereb * 46.0), roundf(156.0 - _vereb * 70.0)), {"a": Color("6a4026"), "b": Color("3a2a26"), "c": Color("b8a172"), "d": Color("3a2a26")})

func _rajz(r: Rajz) -> void:
	_fenyek()
	if _to > 0.0:      # a két ablakban a tó, belül a keretnek
		for i in 2:
			for q in 2:
				var x := [[141, 172], [217, 248]][i][q] as int
				var f := Rect2(x, 96, 28, 64)
				r.draw_texture_rect_region(NYAR, f, Rect2(206 + (i * 2 + q) * 9 + (8 if i else 0), 84, 28, 64), Color(1, 1, 1, _to))
	_vereb_rajz(r)
	if _lap > 0.0:      # ló, egy vonallal
		var v := [Vector2(147, 140), Vector2(150, 128), Vector2(158, 126), Vector2(163, 118), Vector2(166, 114), Vector2(168, 118), Vector2(166, 122), Vector2(163, 130), Vector2(164, 142), Vector2(161, 134), Vector2(152, 134), Vector2(151, 143)]
		var u := _lap * (v.size() - 1)
		for i in int(u * 8.0):
			var n := mini(i / 8, v.size() - 2)
			var p: Vector2 = (v[n] as Vector2).lerp(v[n + 1], (i % 8) / 8.0)
			r.p(p.x, p.y, 1, 1, Color("d8e6ea", 0.85))
	for e in _esett:
		e.t += r.dt
		var c: Color = [Color("c23446"), Color("4aa4aa")][e.c]
		if e.t < 0.0:
			r.p(e.p.x + (1 if fposmod(r.t * 9.0, 1.0) < 0.5 else 0), e.p.y, 5, 8, c)
			continue
		var y := minf(float(e.p.y) + 260.0 * e.t * e.t, 190.0)
		if y >= 190.0:
			if e.x == 0.0:
				Beall.hang("lepes", -3.0, 0.8)
			e.x = minf(float(e.x) + r.dt * 26.0, 24.0 + e.c * 9.0)
			r.p(414 - e.x, 203, 8, 5, c)
			r.p(414 - e.x + fposmod(e.x * 0.5, 6.0), 203, 2, 5, c.lightened(0.4))
			r.p(414 - e.x, 203, 1, 5, Color("b2b2bc"))
		else:
			r.p(e.p.x, y, 5, 8, c)
			r.p(e.p.x, y, 1, 8, c.lightened(0.4))
	if _bolya > 0.0:      # a bója megbillen
		var d := sin(r.t * 13.0) * 7.0 * _bolya
		r.p(326, 183, 26, 25, Color("2c3634"))
		for i in 22:
			var w := 3.0 + i * 0.55
			r.p(339 - w / 2.0 + d * (22 - i) / 22.0, 184 + i, w, 1, Color("ecdeb8") if i in [7, 8, 9] else Color("e08a2a"))
		r.p(331, 206, 17, 2, Color("a85a1e"))
	if _szel > 0.0:
		for i in 9:
			var h := fposmod(r.t * 0.7 + i * 0.23, 1.0)
			r.p(486 + sin(i * 3.1 + r.t * 3.0) * 10.0, 160 + h * 44.0, 2, 1, Color("8c7a52", _szel))
	if _csus:      # a telefon Bluem fülén
		r.z_index = 2
		var p := bluem.position + Vector2(4.0 if not bluem.flip_h else -5.0, -51)
		r.p(p.x, p.y, 2, 5, Color("161328"))
		r.p(p.x, p.y + 5, 2, 2, Color("daa07c"))

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if jatekos == null or _foglalt:
		return false
	_celhely = {}
	_cel = clampf(kol.position.x - 70.0 if not vissza else 570.0, _xmin, _xmax)
	return true
