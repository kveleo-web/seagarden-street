extends Jelenet
# Bluem lakása hétfő este (a lakás Virág leírása, 2026-12-26): kisszoba, nagyszoba konyhafülkével,
# mindkét szobában galéria, ablaktalan zuhanyzós fürdő, majdnem kétszáz éves pesti ház.
# Itt gyűlik, amit a telefonján rendel. A dobozból előkerülő holmi egy kis időre elviszi valahová,
# minden használatnál rövidebb időre. A jelenet akkor ér véget, ha lefekszik; ahhoz az ágyról le kell kerülnie a doboznak.

const KEP := preload("res://art/lakas/lakas.png")
const T := preload("res://art/lakas/lakas_targy.png")
const TALP := [240.0, 128.0, 128.0]
const HATAR := [[16.0, 464.0], [16.0, 88.0], [292.0, 398.0]]
const LAB := [Vector2(140, 240), Vector2(92, 128), Vector2(236, 240), Vector2(286, 128)]      # a két lépcső alja, teteje
# a termékek (telefon.gd KINALAT): kivágás a lapon, hol a helye (alja közepe), melyik szinten
const HOLMI := [
	[Rect2(0, 44, 16, 16), Vector2(48, 196), 0], [Rect2(16, 44, 16, 16), Vector2(414, 188), 0], [Rect2(32, 44, 16, 16), Vector2(31, 178), 0],
	[Rect2(48, 44, 16, 16), Vector2(420, 188), 0], [Rect2(64, 44, 16, 16), Vector2(341, 200), 0], [Rect2(80, 44, 16, 16), Vector2(160, 210), 0],
	[Rect2(96, 44, 16, 16), Vector2(427, 188), 0], [Rect2(112, 44, 16, 16), Vector2(80, 117), 1], [Rect2(128, 44, 16, 16), Vector2(368, 128), 2],
	[Rect2(68, 104, 28, 16), Vector2(28, 128), 1], [Rect2(144, 44, 16, 16), Vector2(449, 228), 0], [Rect2(160, 44, 16, 16), Vector2(434, 188), 0],
	[Rect2(0, 90, 30, 30), Vector2(276, 240), 0], [Rect2(100, 102, 26, 18), Vector2(265, 96), 0], [Rect2(130, 84, 20, 36), Vector2(438, 184), 0],
	[Rect2(36, 84, 26, 36), Vector2(60, 128), 1], [Rect2(176, 44, 16, 16), Vector2(391, 158), 0], [Rect2(192, 44, 16, 16), Vector2(395, 212), 0],
	[Rect2(152, 98, 56, 22), Vector2(262, 116), 0], [Rect2(208, 44, 16, 16), Vector2(226, 240), 0]]
# hova kerülnek a dobozok, sorban: [x, talp, szint]
const HELY := [[326.0, 116.0, 2], [252.0, 240.0, 0], [462.0, 228.0, 0], [44.0, 128.0, 1], [106.0, 240.0, 0], [252.0, 222.0, 0], [336.0, 240.0, 0], [122.0, 240.0, 0]]
const KESIK := [7.0, 4.0, 2.2, 1.0]

var este := false            # próbához: a doboz már lekerült az ágyról
var bluem: AnimatedSprite2D
var _szint := 0
var _t := 0.0
var _kint: Array = []        # ami már a helyén van
var _hanyszor := {}          # hányszor nyúlt hozzá
var _dob: Array = []         # [{i, x, y, sz, nyit, kis}]
var _repul := {}
var _sotet := 1.0
var _ajto := 0.0
var _csenget := -1.0
var _var_csomag: Array = []
var _futar_n := 0
var _latott := 0
var _huto := false
var _goz := 0.0
var _zuhany := false
var _macska := -1.0
var _szomszed := false
var _fal := 0
var _polc := 0.0
var _fuzer := true
var _teak := 0.0
var _tanyer := false
var _agyban := false
var _ketten := false          # Terrence is mellette fekszik
var _teri: Sprite2D
var _bl_ul: Sprite2D

func _ready() -> void:
	super._ready()
	hatter(KEP, 1, -10)
	Rajz.uj(self, -8, _hatul)
	Rajz.uj(self, 4, _elol)
	Rajz.uj(self, 12, _fent)
	kamerat(1.0, 135.0, self)
	_keszlet()
	fenyforras([[Vector2(248, 90), 230.0, Color(1.0, 0.85, 0.6, 0.6)], [Vector2(345, 160), 120.0, Color(1.0, 0.8, 0.5, 0.5)], [Vector2(50, 185), 110.0, Color(1.0, 0.8, 0.5, 0.5)]])
	legkor({"feny": Vector2(248, 110), "sugar": Vector2(330, 190), "sotet": 0.35, "por": 0.15}, 480.0)
	Beall.hatterhang("eso", -26.0)
	_teri = _ulo("terrence", 178, 235, false)
	Rajz.uj(self, 3, _tel_rajz)
	if este:
		_dob[0].x = 380.0
		_dob[0].y = 128.0
		_kint.append(_dob[0].i)
	_latott = Beall.vett.size()
	Telefon.setalva(self, 41, func(): return {"u": 0.0, "le": false, "ido": "tf_itthon", "jel": 4})
	_futas()

# amit régebben rendelt, az már a helyén van; az idei még dobozban
func _keszlet() -> void:
	var doboz: Array = []
	for i in Beall.vett:
		if i >= 16 and doboz.size() < 5:
			doboz.append(i)
		elif not i in _kint:
			_kint.append(i)
	for i in [3, 4, 5, 7]:
		if not i in _kint:
			_kint.append(i)
	for i in [19, 18, 15, 8, 0]:
		if doboz.size() >= 3:
			break
		if not i in doboz and not i in _kint:
			doboz.append(i)
	for n in doboz.size():
		_letesz(doboz[n])
	for i in [13, 16, 12, 9, 14, 6, 2, 1, 10, 11, 17]:      # ami még úton van
		if not i in _kint and not i in doboz:
			_var_csomag.append(i)
			break

func _letesz(i: int) -> void:
	var h: Array = HELY[mini(_dob.size(), HELY.size() - 1)]
	_dob.append({"i": i, "x": h[0], "y": h[1], "sz": h[2], "nyit": este and _dob.is_empty(), "k": [1, 0, 3, 2, 3, 1, 1, 0][mini(_dob.size(), 7)]})

func _ulo(nev: String, x: float, talp: float, bal: bool) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://art/haz/%s_ul.png" % nev)
	s.hframes = 3
	s.offset = Vector2(0, -29)
	s.position = Vector2(x, talp)
	s.flip_h = bal
	s.z_index = -2
	s.material = elfeny_anyag
	s.set_meta("mag", 46)
	add_child(s)
	return s

# Zsolti este ír, ha Bluem délután kiállt érte (asztal.gd). Ha nem, este csend van.
func _zsolti() -> void:
	await get_tree().create_timer(14.0, false).timeout
	while jatekos == null or _foglalt:
		await get_tree().process_frame
	Beall.hang("ertesites", -10.0)
	await var_(0.7)
	for k in ["la_zs1", "la_zs2"]:
		await mond(null, k, {"tabla": true, "hol": Vector2(240, 44), "auto": 2.4, "vazlat": false})
	Beall.kiallt = false

func _futas() -> void:
	if Beall.kiallt:
		_zsolti()
	_ajto = 1.0
	bluem = figura("felnott", 311, 238)
	bluem.z_index = 2
	bluem.modulate.a = 0.0
	await get_tree().create_timer(0.6, false).timeout
	Beall.hang("kattan", -12.0, 0.8)
	var tw := create_tween().set_parallel()
	tw.tween_property(bluem, "modulate:a", 1.0, 0.5)
	tw.tween_property(bluem, "position:y", 240.0, 0.5)
	await tw.finished
	Beall.hang("dobban", -16.0, 1.1)
	_ajto = 0.0
	Beall.hang("kattan", -12.0, 1.2)
	create_tween().tween_property(self, "_sotet", 0.0, 0.4)
	await get_tree().create_timer(0.5, false).timeout
	_szintre(0)
	sugo("sug_letra")

func _szintre(n: int) -> void:
	_szint = n
	iranyit(bluem, HATAR[n][0], HATAR[n][1], 50)
	_helyek()

# --- mit lehet csinálni ezen a szinten ---
func _helyek() -> void:
	helyek.clear()
	for d in _dob:
		if d.sz == _szint and not d.nyit:
			var q: Dictionary = d
			targy(d.x - 12.0, d.x + 12.0, func(): await _kibont(q), Rect2(d.x - 17, d.y - 24, 34, 26), Vector2(d.x, d.y - 26))
	for i in _kint:
		if HOLMI[i][2] == _szint:
			var h: Vector2 = HOLMI[i][1]
			var r: Rect2 = HOLMI[i][0]
			var n: int = i
			targy(h.x - 7.0, h.x + 7.0, func(): await _hasznal(n), Rect2(h - Vector2(r.size.x / 2.0, r.size.y), r.size), h - Vector2(0, r.size.y - 2.0))
	match _szint:
		0:
			hely(130, 146, _maszik.bind(1), false, false, Vector2(136, 196))
			hely(230, 243, _maszik.bind(2), false, false, Vector2(240, 196))
			targy(18, 44, _gep, Rect2(19, 177, 24, 17), Vector2(31, 172))
			if Beall.patko:
				targy(228, 246, _patko_szol, Rect2(227, 98, 20, 22), Vector2(237, 100))
			if Beall.rajza == 2:
				targy(228, 246, _rajzat, Rect2(229, 64, 60, 36), Vector2(259, 78))
			diszlet(66, 82, _szekreny, Rect2(64, 152, 18, 88), Vector2(73, 160))
			diszlet(148, 156, _kopog, Rect2(146, 100, 8, 60), Vector2(150, 140))
			targy(176, 214, _kanape, Rect2(158, 196, 60, 40), Vector2(200, 186))
			diszlet(160, 174, _ablak, Rect2(168, 46, 46, 134), Vector2(190, 110))
			targy(280, 296, _fuleset, Rect2(280, 186, 14, 18), Vector2(287, 184))      # a fogason, az ajtó mellett
			helyek[-1]["mit"] = func(): return "fules_le" if _fules else "fules"
			targy(302, 322, _bejarat, Rect2(296, 146, 30, 94), Vector2(311, 150))
			targy(352, 370, _tea, Rect2(350, 184, 16, 16), Vector2(358, 180))
			diszlet(384, 402, _huto_nyit, Rect2(386, 158, 17, 82), Vector2(394, 172))
			diszlet(411, 432, _tukor, Rect2(413, 150, 20, 26), Vector2(422, 158))
			targy(450, 466, _zuhanyoz, Rect2(446, 142, 24, 90), Vector2(456, 150))
		1:
			hely(82, 92, _maszik.bind(0), false, false, Vector2(88, 84))
			diszlet(16, 40, _fuzer_, Rect2(10, 38, 78, 14), Vector2(28, 54))
		2:
			hely(290, 298, _maszik.bind(0), false, false, Vector2(292, 84))
			if _dob.is_empty() or _dob[0].nyit:
				targy(308, 344, _lefekszik, Rect2(294, 104, 58, 24), Vector2(326, 98))
				helyek[-1].fo = true
			targy(364, 398, _konyv, Rect2(362, 60, 40, 66), Vector2(382, 66))
			diszlet(350, 362, _allolampa, Rect2(348, 78, 16, 50), Vector2(356, 76))

# A lépcsőn is ő irányítja: fel, le vagy oldalt; megállhat és visszafordulhat.
var _lepcso := -1            # 0: a kisszobáé, 1: a nagyszobáé
var _elindult := false
var _utana := Vector2(-1, -1)      # hova kattintott a lépcsőn túl

func _maszik(cel: int) -> void:
	var l := 0 if cel == 1 or (cel == 0 and _szint == 1) else 1
	var a: Vector2 = LAB[l * 2 + (1 if cel == 0 else 0)]
	var b: Vector2 = LAB[l * 2 + (0 if cel == 0 else 1)]
	helyek.clear()
	jatekos = null
	await setal(bluem, a.x, 84)
	var p := PackedVector2Array()      # sűrű pontok: egyenes lépcső
	for i in 25:
		p.append(a.lerp(b, i / 24.0) if a.x < b.x else b.lerp(a, i / 24.0))
	utvonal(bluem, p)
	_lepcso = l
	_elindult = false
	iranyit(bluem, minf(a.x, b.x), maxf(a.x, b.x), 21)
	_cel = b.x
	if _sugo_kulcs == "sug_letra":
		sugo("")

func _lepcson() -> void:
	var le: Vector2 = LAB[_lepcso * 2]
	var fent: Vector2 = LAB[_lepcso * 2 + 1]
	var x := bluem.position.x
	if absf(x - le.x) > 5.0 and absf(x - fent.x) > 5.0:
		_elindult = true
	if Input.is_action_pressed("fel"):
		_cel = fent.x
	elif Input.is_action_pressed("le"):
		_cel = le.x
	if not _elindult:
		return
	for n in 2:
		var v := le if n == 0 else fent
		if absf(x - v.x) < 2.5:
			bluem.remove_meta("ut")
			bluem.position.y = v.y
			var cel := 0 if n == 0 else _lepcso + 1
			_lepcso = -1
			_szintre(cel)
			if _utana.x >= 0.0:
				var u := _utana
				_utana = Vector2(-1, -1)
				_kattint(u)
			return

func _melyik(v: Vector2) -> int:
	return 1 if v.y < 134.0 and v.x < 92.0 else 2 if v.y < 134.0 and v.x > 288.0 and v.x < 406.0 else 0

# kattintás bárhova a lakásban: ha másik szinten van, magától megy a lépcsőn
func _kattint(v: Vector2) -> void:
	var n := _melyik(v)
	if n != _szint:
		_utana = v
		_foglalt = true
		await _maszik(0 if _szint > 0 else n)
		_foglalt = false
		return
	_celhely = hely_itt(v)
	_cel = clampf(v.x, _xmin, _xmax)
	if not _celhely.is_empty():
		_cel = clampf(v.x, maxf(_xmin, _celhely.x0 + 1.0), minf(_xmax, _celhely.x1 - 1.0))

func _unhandled_input(e: InputEvent) -> void:
	if jatekos != null and not _foglalt:
		var katt: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
		if _lepcso >= 0:
			if katt:
				var v := vilag(e.position)
				_utana = v
				_cel = LAB[_lepcso * 2 + (1 if _melyik(v) == _lepcso + 1 else 0)].x
			return
		if (e.is_action_pressed("fel") and _szint == 0) or (e.is_action_pressed("le") and _szint > 0):
			_foglalt = true
			await _maszik(0 if _szint > 0 else 1 if bluem.position.x < 190.0 else 2)
			_foglalt = false
			return
		if katt and _melyik(vilag(e.position)) != _szint:
			_kattint(vilag(e.position))
			return
	super._unhandled_input(e)

# --- a csomagok ---
func _kibont(d: Dictionary) -> void:
	bluem.flip_h = d.x < bluem.position.x
	bluem.play("nyul")
	await get_tree().create_timer(0.45, false).timeout
	Beall.hang("lepes", -8.0, 1.8)
	Beall.hang("kattan", -16.0, 0.6)
	d.nyit = true
	allj(bluem)
	var cel: Vector2 = HOLMI[d.i][1]
	_repul = {"i": d.i, "a": Vector2(d.x, d.y - 14.0), "b": cel, "t": 0.0}
	await get_tree().create_timer(0.8, false).timeout
	_kapcs(d.i)
	_hanyszor[d.i] = 1
	while _repul.t < 1.0:
		await get_tree().process_frame
	_repul = {}
	_kint.append(d.i)
	Beall.hang("koppan", -20.0, 1.3)
	await get_tree().create_timer(3.0, false).timeout
	if is_same(d, _dob[0]):      # az ágyról a dobozt félreteszi
		d.x = 380.0
		d.y = 128.0
	if not _var_csomag.is_empty() and _csenget < 0.0:
		_csenget = 5.0
	_helyek()

func _kapcs(i: int) -> void:
	var n: int = _hanyszor.get(i, 0)
	Menekules.indul(self, Telefon.KINALAT[i][2], KESIK[mini(n, 3)] + 1.0)

func _hasznal(i: int) -> void:
	var h: Vector2 = HOLMI[i][1]
	bluem.flip_h = h.x < bluem.position.x
	bluem.play("nyul")
	await get_tree().create_timer(0.4, false).timeout
	Beall.hang("koppan", -18.0, 1.5)
	if i in [9, 12]:
		for k in 3:
			Beall.hang("ding", -18.0, [0.8, 1.0, 1.2][k])
			await get_tree().create_timer(0.22, false).timeout
	_kapcs(i)
	_hanyszor[i] = _hanyszor.get(i, 0) + 1
	await get_tree().create_timer(0.6, false).timeout
	allj(bluem)

func _bejarat() -> void:
	if _csenget != 0.0:      # kinéz: a folyosón csak a lépcsőházi lámpa
		Beall.hang("kattan", -14.0, 0.9)
		_ajto = 1.0
		await get_tree().create_timer(1.6, false).timeout
		_ajto = 0.0
		Beall.hang("dobban", -18.0, 1.1)
		return
	_csenget = -1.0
	await setal(bluem, 330, 70)
	bluem.flip_h = true
	Beall.hang("kattan", -12.0, 0.9)
	_ajto = 1.0
	var f := figura("vevo_b", 311, 238)
	f.z_index = -7
	f.modulate = Color(0.75, 0.72, 0.85)
	_futar_n += 1
	bluem.play("nyul")
	await mond(f, "lk_c1" if _futar_n == 1 else "lk_c2", {"auto": 1.0})
	allj(bluem)
	_letesz(_var_csomag.pop_front())
	Beall.hang("dobban", -14.0, 0.8)
	await get_tree().create_timer(0.5, false).timeout
	_ajto = 0.0
	_figurak.erase(f)
	f.queue_free()
	Beall.hang("kattan", -12.0, 1.1)
	if not _var_csomag.is_empty():
		_csenget = 6.0
	_helyek()

# --- a lakás apróságai ---
func _nyul(t := 0.5) -> void:
	bluem.play("nyul")
	await get_tree().create_timer(t, false).timeout
	allj(bluem)

func _gep() -> void:
	bluem.flip_h = false
	Beall.hang("betu", -14.0)
	await _nyul(0.9)
	await LevelOlvas.fut(self, [{"kep": load("res://art/fejezet3/blog_lap.png"), "p": Vector2(80, 24), "rajz": _blog}], true)
	bluem.flip_h = false      # a szoba túlsó végében ott ül, akiről szól
	await get_tree().create_timer(1.2, false).timeout
	_teltel = 0.0

# Terrence régi blogja, a mentett lapok közt. Akkor még csak olvasta (Virág, 2026-12-27: bloggerként ismerkedtek meg).
func _blog(n: Node2D, p: Vector2) -> void:
	var v := Color("e9e4d4")
	Iras.rajzol(n, Beall.t("bl_cim"), p + Vector2(22, 41), Color("f6d88a"))
	Iras.rajzol(n, Beall.t("bl_lap"), p + Vector2(8, 5), v)
	Iras.rajzol(n, Beall.t("bl_regi"), p + Vector2(238, 70), Color("94bcd8"))
	var y := 68
	for k in ["bl_ido", "bl_szov", "bl_k", "bl_k1", "bl_k2"]:
		var sor := ""
		for w in (Beall.t(k) + " ¤").split(" "):
			if w == "¤" or Iras.szeles(sor + " " + w) > 196:
				Iras.rajzol(n, sor, p + Vector2(23, y), Color("94bcd8") if k in ["bl_ido", "bl_k"] else v)
				y += 12
				sor = w
			else:
				sor = (sor + " " + w).strip_edges()
		y += 5

# Terrence telefonja néha felvillan, ő mosolyogva odanéz, aztán lefelé fordítja. Hogy ki ír, nem derül ki.
# Aki látta Käthe levelét vagy a greti.doc-ot, az a szoba másik végéből is odafordul.
var _teltel := 99.0
var _telkov := 16.0
var _ki_irt := false
func _tel_rajz(r: Rajz) -> void:
	if not _teri.visible or _agyban:
		return
	_teltel += r.dt
	_telkov -= r.dt
	if _telkov < 0.0 and not _foglalt:
		_telkov = randf_range(28.0, 55.0)
		_teltel = 0.0
	if _teltel < r.dt * 1.5:
		Beall.hang("ertesites", -24.0, 0.8)
		_telre()
	if _teltel < 3.2:
		var e := minf(1.0, _teltel * 5.0) * clampf((3.2 - _teltel) * 6.0, 0.0, 1.0)
		var p := _teri.position + Vector2(17, -21)
		r.p(p.x - 2, p.y - 1, 6, 4, Color("16121a"))
		r.p(p.x - 1, p.y, 4, 2, Color(Color("cfe6f4"), e))
		Ragyogas.fenyfolt(r, p + Vector2(-6, -8), 34, 38, Color(0.62, 0.82, 1.0, 0.3 * e))

func _telre() -> void:
	if jatekos == null or _foglalt or _szint != 0:
		return
	var kozel := absf(bluem.position.x - _teri.position.x) < 90.0
	if not (kozel or Beall.kathe or Beall.greti) or _v != 0.0:
		return
	await get_tree().create_timer(0.35, false).timeout
	if jatekos == null or _foglalt or _v != 0.0:
		return
	bluem.flip_h = _teri.position.x < bluem.position.x
	if kozel and not _ki_irt:
		_ki_irt = true
		_foglalt = true
		await get_tree().create_timer(2.6, false).timeout
		await mond(bluem, "tn_1", {"auto": 1.2})
		await get_tree().create_timer(0.7, false).timeout
		await mond(_teri, "tn_2", {"auto": 1.4})
		await mond(bluem, "tn_3", {"auto": 1.0})
		_foglalt = false

func _szekreny() -> void:      # nem nyílik rendesen, tele van
	await _nyul(0.3)
	Beall.hang("dobban", -14.0, 1.3)
	await get_tree().create_timer(0.5, false).timeout

func _kopog() -> void:         # a fal túloldaláról visszakopognak, eggyel többet
	bluem.flip_h = true
	_fal = mini(_fal + 1, 4)
	for i in _fal:
		Beall.hang("koppan", -12.0)
		await _nyul(0.22)
	await get_tree().create_timer(1.1, false).timeout
	for i in _fal + 1:
		Beall.hang("koppan", -22.0, 0.75)
		await get_tree().create_timer(0.24, false).timeout

func _ablak() -> void:
	bluem.flip_h = false
	if _macska < 0.0:
		_macska = 0.0
	await get_tree().create_timer(1.6, false).timeout
	_szomszed = not _szomszed
	Beall.hang("kattan", -30.0, 0.8)
	await get_tree().create_timer(0.8, false).timeout

func _tea() -> void:
	await _nyul(0.4)
	Beall.hang("kattan", -14.0, 1.1)
	_teak = 9.0

func _huto_nyit() -> void:
	bluem.flip_h = false
	await setal(bluem, 378, 70)
	bluem.flip_h = false
	Beall.hang("kattan", -14.0, 0.7)
	_huto = true
	await get_tree().create_timer(2.4, false).timeout
	_huto = false
	Beall.hang("dobban", -18.0, 1.3)

func _tukor() -> void:         # a párába rajzol
	await _nyul(0.7)
	if _goz > 0.3:
		_rajz = (_rajz + 1) % 4
var _rajz := 0

func _zuhanyoz() -> void:
	await _nyul(0.4)
	_zuhany = not _zuhany
	Beall.hang("csepp", -12.0, 1.1)

func _fuzer_() -> void:
	await _nyul(0.4)
	_fuzer = not _fuzer
	Beall.hang("kattan", -16.0, 1.4)

func _allolampa() -> void:
	await _nyul(0.4)
	_olvaso = not _olvaso
	Beall.hang("kattan", -16.0, 1.1)
var _olvaso := true

func _konyv() -> void:
	bluem.flip_h = false
	await _nyul(0.4)
	_polc = 0.01
	await get_tree().create_timer(0.9, false).timeout

# leül Terrence mellé. Itt nem jön se tenger, se csillag: esik az eső, ég a lámpa.
func _kanape() -> void:
	bluem.visible = false
	_bl_ul = _ulo(("bluem_f%d" % Beall.fules) if _fules else "bluem_felnott", 203, 235, true)
	Beall.hang("dobban", -24.0, 1.3)
	if not _tanyer:
		await get_tree().create_timer(0.8, false).timeout
		_teri.frame = 1
		_tanyer = true
		Beall.hang("koppan", -20.0, 1.1)
		await mond(_teri, "lk_t1", {"auto": 1.2})
		_teri.frame = 0
	var beszel := not _melo_volt
	_melo_volt = true
	var z: Vector2 = kamera.zoom
	var h: Vector2 = kamera.position
	var k := kovet
	kovet = null
	ugrik(kamera, z.x * 2.0, Vector2(190, 184), 2.4)
	Beall.hatterhang("eso", -20.0)
	await get_tree().create_timer(3.0, false).timeout
	if beszel:
		await _melo()
	await var_nyomas()
	ugrik(kamera, z.x, h, 0.7)
	await var_(0.5)
	kovet = k
	Beall.hatterhang("eso", -26.0)
	_bl_ul.queue_free()
	bluem.visible = true

# Mindketten a saját munkájukról beszélnek. Bármit mond az egyik, a másik a sajátját folytatja (Virág, 2026-12-27).
var _melo_volt := false
static var _melo_este := 0
func _melo() -> void:
	var e := str(_melo_este % 3)
	_melo_este += 1
	await mond(_teri, "lm%s_t1" % e, {"auto": 1.4})
	var m: Array = await Mondat.fut(self, _bl_ul, [["lm%s_a" % e, ["lm%s_a1" % e, "lm%s_a2" % e]], ["lm%s_b" % e, ["lm%s_b1" % e, "lm%s_b2" % e]]], 20.0)
	if m.size() == 2:
		await mond_szoveg(_bl_ul, Mondat.szoveg(m), {"auto": 1.3})
	await get_tree().create_timer(0.7, false).timeout
	_teri.frame = 1
	await mond(_teri, "lm%s_t2" % e, {"auto": 1.4})
	_teri.frame = 0
	await mond(_bl_ul, "lm%s_v1" % e, {"auto": 1.3})
	await get_tree().create_timer(1.8, false).timeout
	await mond(_teri if e != "1" else _bl_ul, "lm%s_k1" % e, {"auto": 1.3})
	await mond(_bl_ul if e != "1" else _teri, "lm%s_k2" % e, {"auto": 1.3})
	await get_tree().create_timer(0.8, false).timeout

func _lefekszik() -> void:
	jatekos = null
	helyek.clear()
	sugo("")
	if _fules:
		_fuleset_vesz()
	await setal(bluem, 324, 40)
	bluem.visible = false
	_agyban = true
	Beall.hang("dobban", -22.0, 1.2)
	await get_tree().create_timer(1.6, false).timeout
	await _terrence_jon()
	Beall.hang("kattan", -14.0, 0.9)
	_olvaso = false
	_zuhany = false
	_fuzer = false
	create_tween().tween_property(self, "_sotet", 0.76, 0.5)
	Beall.hatterhang("eso", -20.0)
	await get_tree().create_timer(4.0, false).timeout
	_macska = 0.0
	await get_tree().create_timer(4.5, false).timeout
	Beall.fulesben = false
	vege.emit(true)

# Terrence is fölmegy; ő oltja le a lámpát, aztán Bluem mellé fekszik (Virág, 2026-12-26)
func _terrence_jon() -> void:
	_teri.visible = false
	var t := figura("terrence", 180, TALP[0])
	t.z_index = 2
	Beall.hang("dobban", -26.0, 1.2)
	await get_tree().create_timer(0.4, false).timeout
	await setal(t, LAB[2].x, 56)
	var p := PackedVector2Array()
	for i in 25:
		p.append(LAB[2].lerp(LAB[3], i / 24.0))
	utvonal(t, p)
	await setal(t, LAB[3].x, 28)
	t.remove_meta("ut")
	t.position.y = TALP[2]
	await setal(t, 344, 46)
	t.play("nyul")
	await get_tree().create_timer(0.5, false).timeout
	_figurak.erase(t)
	t.queue_free()
	_ketten = true
	Beall.hang("dobban", -24.0, 1.0)

func _process(dt: float) -> void:
	if _lepcso >= 0:
		_nyomva = -1.0      # a lépcsőn a lenyomott egér nem húzza el oldalra
		_nyomott = 0.0
	super._process(dt)
	if _lepcso >= 0 and jatekos != null and not _foglalt:
		_lepcson()
	_t += dt
	if not _repul.is_empty():
		_repul.t = minf(1.0, _repul.t + dt * 0.45)
	_sziget(dt)
	if _csenget > 0.0 and not _fules and jatekos != null and not _foglalt and _lepcso < 0:
		_csenget = maxf(0.0, _csenget - dt)
		if _csenget == 0.0:
			Beall.hang("ding", -8.0, 0.7)
			Beall.hang("ding", -10.0, 0.9)
	if Beall.vett.size() > _latott:      # amit most rendelt meg, az is megjön
		for i in range(_latott, Beall.vett.size()):
			var a: int = Beall.vett[i]
			if not a in _kint and not a in _var_csomag and not _dob.any(func(d): return d.i == a):
				_var_csomag.push_front(a)
		_latott = Beall.vett.size()
		if _csenget < 0.0 and not _var_csomag.is_empty():
			_csenget = 4.0
	_goz = move_toward(_goz, 1.0 if _zuhany else 0.0, dt * (0.25 if _zuhany else 0.04))
	_teak = maxf(0.0, _teak - dt)
	if _polc > 0.0:
		_polc = minf(1.0, _polc + dt * 2.4)
		if _polc == 1.0 and not _polc_volt:
			_polc_volt = true
			Beall.hang("koppan", -12.0, 0.8)
	if _macska >= 0.0:
		_macska += dt * 0.16
		if _macska > 1.0:
			_macska = -1.0
var _polc_volt := false

# --- rajz ---
func _db(r: Rajz, i: int, p: Vector2) -> void:
	var c: Rect2 = HOLMI[i][0]
	r.draw_texture_rect_region(T, Rect2((p - Vector2(c.size.x / 2.0, c.size.y)).round(), c.size), c)

# ami az életéből megmaradt, itthon van a falon, az irodában soha (Virág, 2026-12-27)
var _patko_t := 9.0
var _allatkep: Texture2D = load("res://art/haz/haz_allatok.png")
func _patko_szol() -> void:
	_patko_t = 0.0
	Beall.hang("ding", -12.0, 1.7)
	for i in 9:      # vágta, messziről
		await get_tree().create_timer(0.24 if i % 3 == 2 else 0.12, false).timeout
		Beall.hang("lepes", -10.0 - i * 1.6, [0.62, 0.7, 0.56][i % 3])

# A rajz, amit gyerekként nem adott oda. Ha megáll előtte, megszólal a régi lemez dallama, és egy darabig jó ott lenni.
var _rajzt := 99.0
func _rajzat() -> void:
	bluem.flip_h = false
	_rajzt = 0.0
	for i in 16:
		var n: int = [0, 4, 7, 4, 9, 7, 4, 2, 0, 4, 7, 12, 11, 7, 9, 12][i]
		Beall.hang("ding", -18.0, 0.6 * pow(2.0, n / 12.0))
		await get_tree().create_timer(0.24, false).timeout
	await var_(0.8)

func _emlekek(r: Rajz) -> void:
	if Beall.rajza == 2:
		_rajzt += r.dt
		var e := minf(1.0, _rajzt / 1.5) * clampf((14.0 - _rajzt) / 6.0, 0.0, 1.0)
		if e > 0.0:
			Ragyogas.fenyfolt(r, Vector2(259, 82), 130, 96, Color(1.0, 0.84, 0.56, 0.42 * e))
			Ragyogas.fenyfolt(r, bluem.position + Vector2(0, -34), 90, 110, Color(1.0, 0.84, 0.56, 0.4 * e))
		RajzProg.falra(r, Vector2(229, 64))
		if e > 0.0:
			for i in 5:
				var u := fposmod(_rajzt * 0.5 + i * 0.37, 1.0)
				Ragyogas.csillan(r, Vector2(236 + (i * 23) % 52, 98 - u * 40.0), u, Color(1.0, 0.96, 0.8, 0.9 * e))
	if Beall.patko:
		_patko_t += r.dt
		var b := roundf(sin(_patko_t * 14.0) * 2.0 * maxf(0.0, 1.0 - _patko_t))
		r.draw_texture_rect_region(Etel.LAP, Rect2(228 + b, 100, 18, 20), Rect2(0, 52, 18, 20))
	if Beall.allat:      # Argosz
		r.p(51, 65, 22, 19, Color(0.03, 0.06, 0.08, 0.45))
		r.p(50, 64, 22, 19, Color("8a5a38"))
		r.p(50, 64, 22, 1, Color("a8744a"))
		r.p(52, 66, 18, 15, Color("7fa06a"))
		r.p(52, 66, 18, 6, Color("a9c4cc"))
		r.draw_texture_rect_region(_allatkep, Rect2(53, 68, 17, 13), Rect2(13 * 32 + 14, 5, 17, 13))

func _hatul(r: Rajz) -> void:
	_emlekek(r)
	_sziget_rajz(r)
	if _szomszed:      # szemben eloltják a villanyt, máshol fölgyullad
		r.p(198, 111, 8, 13, Color("22283e"))
		r.p(177, 109, 8, 13, Color("f6d38a"))
		r.p(180, 113, 4, 9, Color("4a3a4e"))
	if _macska >= 0.0:      # a szemközti korlát mögött macska megy végig
		var x := roundf(lerpf(156.0, 214.0, _macska))
		var l := maxf(x, 170.0)
		var j := minf(x + 14.0, 212.0)
		if j > l:
			r.draw_texture_rect_region(T, Rect2(l, 131, j - l, 9), Rect2(361 + 16 * (int(_t * 7.0) % 3) + l - x, 0, j - l, 9))
			r.p(190, 131, 3, 9, Color("bcb3a8"))
	if _ajto > 0.0:      # nyitva: kint a sárga lépcsőházi fény
		r.p(298, 162, 26, 74, Color("4a4632"))
		r.p(298, 162, 26, 20, Color("6e6440"))
		r.p(298, 210, 26, 26, Color("38342a"))
		r.p(298, 160, 3, 77, Color("7a4a2a"))
		r.p(321, 160, 3, 77, Color("5a3420"))
	if not _olvaso:
		for i in 11:      # csak az ernyő sötétedik el, a formája szerint
			var ki := roundf(i * 0.4)
			r.p(353 - ki, 80 + i, 7 + ki * 2.0, 1, Color(0.12, 0.07, 0.12, 0.6))
	if not _fuzer:
		for i in 9:
			r.p(12 + i * 9, 42 + roundf(sin(i / 8.0 * 3.14) * 5), 2, 2, Color("3a4e48"))
	if _huto:
		r.p(386, 158, 17, 82, Color("bcb3a8"))
		r.draw_texture_rect_region(T, Rect2(386, 158, 17, 82), Rect2(320, 0, 17, 82))
	if _goz > 0.3:
		r.draw_texture_rect_region(T, Rect2(414, 151, 18, 24), Rect2(416, 0, 18, 24), Color(1, 1, 1, _goz))
		var c := Color("358a98")
		match _rajz:
			1:      # ház
				for p in [[419, 163, 1, 7], [427, 163, 1, 7], [419, 170, 9, 1], [420, 162, 1, 1], [421, 161, 1, 1], [422, 160, 1, 1], [423, 159, 1, 1], [424, 160, 1, 1], [425, 161, 1, 1], [426, 162, 1, 1]]:
					r.p(p[0], p[1], p[2], p[3], c)
			2:      # hal
				for p in [[419, 163, 5, 1], [418, 164, 1, 3], [419, 167, 5, 1], [424, 164, 1, 3], [425, 163, 1, 1], [426, 162, 1, 7], [420, 165, 1, 1]]:
					r.p(p[0], p[1], p[2], p[3], c)
			3:      # letörölte a tenyerével
				r.p(418, 158, 10, 8, Color("4a7296"))
				r.p(420, 166, 7, 3, Color("4a7296"))
	for d in _dob:
		if d.nyit:
			r.draw_texture_rect_region(T, Rect2(d.x - 20, d.y - 40, 40, 40), Rect2(160 + d.k * 40, 0, 40, 40))
	for i in _kint:
		_db(r, i, HOLMI[i][1])
	if _teak > 0.0 and _teak < 7.0:
		for i in 3:
			var u := fposmod(_t * 0.7 + i / 3.0, 1.0)
			r.p(364 + roundf(sin(_t * 2.0 + i * 2.0) * 2), 188 - u * 16.0, 2, 2, Color(1, 1, 1, 0.4 * (1.0 - u)))
	if _polc > 0.0:      # egy könyv leesett
		var y := roundf(lerpf(84.0, 126.0, _polc * _polc))
		if _polc < 1.0:
			r.p(359, y - 8, 3, 8, Color("c23446"))
		else:
			r.p(355, 126, 9, 2, Color("c23446"))
			r.p(355, 127, 8, 1, Color("ece6d8"))
	if _agyban:
		if _ketten:
			r.draw_texture_rect_region(T, Rect2(296, 102, 60, 24), Rect2(280, 96, 60, 24))
		else:
			r.draw_texture_rect_region(T, Rect2(296, 108, 60, 18), Rect2(216, 102, 60, 18))

func _elol(r: Rajz) -> void:
	for d in _dob:
		if not d.nyit:
			r.draw_texture_rect_region(T, Rect2(d.x - 20, d.y - 40, 40, 40), Rect2(d.k * 40, 0, 40, 40))
	# a korlátok a galérián járó Bluem előtt
	for x in [14, 26, 38, 50, 62, 74]:
		r.draw_texture_rect_region(KEP, Rect2(x, 110, 1, 18), Rect2(x, 110, 1, 18))
	r.draw_texture_rect_region(KEP, Rect2(10, 109, 78, 2), Rect2(10, 109, 78, 2))
	for x in [294, 306, 318, 330, 342, 354, 366, 378, 390, 402]:
		r.draw_texture_rect_region(KEP, Rect2(x, 108, 1, 20), Rect2(x, 108, 1, 20))
	r.draw_texture_rect_region(KEP, Rect2(291, 107, 113, 2), Rect2(291, 107, 113, 2))
	if _tanyer:
		r.draw_texture_rect_region(T, Rect2(183, 215, 26, 9), Rect2(440, 14, 28, 9))
	if _huto:
		r.draw_texture_rect_region(T, Rect2(403, 158, 18, 82), Rect2(337, 0, 18, 82))
		r.p(374, 162, 12, 76, Color(1.0, 0.95, 0.8, 0.1))
	if _zuhany:
		for i in 22:
			var u := fposmod(_t * 1.6 + i * 0.37, 1.0)
			r.p(450 + (i * 7) % 14, 153 + u * 72.0, 1, 4, Color(0.85, 0.95, 1.0, 0.55))
	if _goz > 0.0:
		for i in 9:
			var u := fposmod(_t * 0.12 + i * 0.21, 1.0)
			var w := 14 + (i * 5) % 12
			r.p(412 + (i * 17) % (56 - w), 226 - u * 90.0, w, 5, Color(1, 1, 1, 0.13 * _goz * sin(u * PI)))
	if not _repul.is_empty():
		var u: float = _repul.t
		var e := u * u * (3.0 - 2.0 * u)
		_db(r, _repul.i, (_repul.a as Vector2).lerp(_repul.b, e) - Vector2(0, sin(minf(u * 1.0, 1.0) * PI) * 34.0))

func _fent(r: Rajz) -> void:
	if _csenget == 0.0 and int(_t * 2.0) % 2 == 0:      # aki csönget, annak a feje a felülvilágító mögött
		r.p(306, 154, 9, 6, Color("2a2230"))
	if _sotet > 0.0:
		var s := Color(0.04, 0.05, 0.13, _sotet)
		if _agyban:      # sötétben az világít, amit világítani vett
			r.p(0, 0, 480, 48, s)
			r.p(0, 48, 170, 132, s)
			r.p(170, 48, 42, 132, Color(0.04, 0.05, 0.13, _sotet * 0.45))
			r.p(212, 48, 268, 132, s)
			r.p(0, 180, 480, 90, s)
			if _ketten:      # ők ketten a sötétben is kivehetők, a korlát mögött
				r.draw_texture_rect_region(T, Rect2(296, 102, 60, 24), Rect2(280, 96, 60, 24), Color(0.62, 0.6, 0.82, minf(_sotet, 0.8)))
				for x in [306, 318, 330, 342, 354]:
					r.p(x, 109, 1, 17, Color("241c26"))
				r.p(296, 107, 60, 2, Color("2a2028"))
			if 19 in _kint:
				for k in 3:
					r.draw_circle(Vector2(226, 232), 34.0 - k * 9.0, Color(1.0, 0.95, 0.7, 0.07 * _sotet))
				_db(r, 19, HOLMI[19][1])
			if 8 in _kint:
				for i in 34:
					r.p(290 + (i * 37) % 112, 34 + (i * 23) % 70, 1, 1, Color(0.95, 0.92, 0.7, _sotet * (0.5 + 0.3 * sin(_t + i))))
		else:
			r.p(0, 0, 480, 270, s)

# --- nyugalomszigete (Virág, 2026-12-27) ---
# Fülessel a fülén a saját dala szól, az eső alig, nem csönget senki, és addig marad így, ameddig jólesik. A lakás vele lélegzik.
var _fules := false
var _sz := 0.0
var _dal: AudioStreamPlayer
var _ablakok := 0.0
func _fuleset() -> void:
	bluem.flip_h = true
	bluem.play("nyul")
	await get_tree().create_timer(0.4, false).timeout
	_fuleset_vesz()
	allj(bluem)

func _fuleset_vesz() -> void:
	_fules = not _fules
	Beall.hang("nesz_dzseki1", -14.0, 1.3)
	var a := bluem.animation
	bluem.sprite_frames = load(ALAK[("bluem_f%d" % Beall.fules) if _fules else "felnott"][0])
	bluem.play(a)
	if _dal == null:
		_dal = Beall.zene(self, "parkplacc", -50.0, true)
	if _fules and not _dal.playing:
		_dal.play()

func _sziget(dt: float) -> void:
	_sz = move_toward(_sz, 1.0 if _fules else 0.0, dt * (0.5 if _fules else 1.2))
	if _dal:
		_dal.volume_db = lerpf(-60.0, -8.0, sqrt(_sz)) - (4.0 if _agyban else 0.0)
	if _sz > 0.0:
		_ablakok += dt * _sz
		if _macska < 0.0 and fmod(_ablakok, 23.0) < dt:
			_macska = 0.0

const SZEMKOZT := [Vector2(177, 61), Vector2(198, 61), Vector2(177, 79), Vector2(198, 96), Vector2(177, 96)]
func _sziget_rajz(r: Rajz) -> void:
	if not _fules:      # a fogason lóg
		var c := Color(preload("res://scripts/utca.gd").SZIN[Beall.fules])
		r.p(286, 186, 3, 2, Color("6e4a30"))
		r.p(284, 188, 7, 1, c.darkened(0.25))
		r.p(283, 189, 1, 4, c.darkened(0.25))
		r.p(291, 189, 1, 4, c.darkened(0.25))
		r.p(281, 192, 4, 6, c)
		r.p(290, 192, 4, 6, c)
		r.p(284, 193, 1, 4, c.darkened(0.45))
		r.p(290, 193, 1, 4, c.darkened(0.45))
	if _sz <= 0.0:
		return
	if _fuzer:      # a fényfüzér sorban, lassan fölfénylik
		for i in 9:
			var u := pow(maxf(0.0, sin(_t * 1.5 - i * 0.55)), 3.0) * _sz
			var p := Vector2(12 + i * 9, 42 + roundf(sin(i / 8.0 * 3.14) * 5))
			r.p(p.x, p.y, 2, 2, Color(1.0, 0.86, 0.5, 0.9 * u))
			r.p(p.x - 1, p.y, 4, 2, Color(1.0, 0.75, 0.4, 0.28 * u))
			r.p(p.x, p.y - 1, 2, 4, Color(1.0, 0.75, 0.4, 0.28 * u))
