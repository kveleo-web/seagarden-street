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
const KESIK := [9.0, 4.5, 1.8, 0.0]      # hányadik doboz ma este, annyi ideig van máshol; a negyediknél már csak a tárgy marad

var otthoni := true      # este van: a telefon órája ebből tudja
var demo := false            # a demó utolsó estéje: a végén, sötétben, felvillan Terrence telefonja
var este := false            # próbához: a doboz már lekerült az ágyról
var bluem: AnimatedSprite2D
var _szint := 0
var _t := 0.0
var _kint: Array = []        # ami már a helyén van
var _bontva := 0             # hányszor menekült el ma este
var _mashol := 0.0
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
	_estifeny()
	Beall.hatterhang("eso", -26.0)
	_teri = _ulo("terrence", 178, 235, false)
	Rajz.uj(self, 3, _tel_rajz)
	_elrakva = Beall.elrakta
	_gepn = 0 if demo else 1 if Beall.felallt else 0      # a demóban egy kör elég a gépnél: Terrence rögtön fölállítja
	Rajz.uj(self, 5, _viszi_rajz)
	_nyomoz.set_meta("szorny", 0.0)
	add_child(_nyomoz)
	szorny(_nyomoz)
	if demo:
		_film = true      # a filmes este: ezért szeretnek együtt lakni
	if _este():
		_pakol()
	if este:
		_dob[0].x = 380.0
		_dob[0].y = 128.0
		_kint.append(_dob[0].i)
	if demo and Beall.gondolat < 2:      # a füzér akkor ég, ha gyerekként legalább két gondolatát senki nem zavarta meg (szobam.gd)
		_fuzer = false
	_latott = Beall.vett.size()
	Telefon.setalva(self, 41, func(): return {"u": 0.0, "le": false, "ido": "tf_itthon", "jel": 4})
	_futas()

# Egy meleg fény a kanapé fölött, egy kicsi az íróasztalnál, egy a konyhában; a többi hátrébb húzódik (önkritika, 2026-12-29).
var _estif: ShaderMaterial
func _estifeny() -> void:
	var r := ColorRect.new()
	r.position = Vector2(-40, -40)
	r.size = Vector2(560, 350)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.z_index = -6
	_estif = ShaderMaterial.new()
	_estif.shader = load("res://shaders/szobafeny.gdshader")
	_estif.set_shader_parameter("lampa", [Vector4(206, 176, 118, 128), Vector4(44, 186, 58, 52), Vector4(350, 166, 58, 66), Vector4(248, 80, 62, 58), Vector4(0, 0, 1, 1)])
	_estif.set_shader_parameter("ero", [1.0, 0.8, 0.62, 0.7, 0.0])
	_estif.set_shader_parameter("sotet", 0.58)
	r.material = _estif
	add_child(r)

# ugyanaz a fény azokra, akik a sötétítés előtt vannak (a csukott dobozok)
func _fenyben(p: Vector2) -> Color:
	if _estif == null:
		return Color.WHITE
	var f := 0.0
	var l: Array = _estif.get_shader_parameter("lampa")
	var e: Array = _estif.get_shader_parameter("ero")
	for i in l.size():
		var d := Vector2((p.x - l[i].x) / l[i].z, (p.y - l[i].y) / l[i].w).length()
		f = maxf(f, e[i] * (1.0 - smoothstep(0.25, 1.0, d)))
	return Color.WHITE.lerp(Color(0.46, 0.45, 0.58), 1.0 - f)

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
	Beall.zsolti = true

# --- a gangon, az ajtajuk előtt (Virág, 2026-12-30: „azt sem tudom, hol vagyok”). A két névtábla és az égő ablak mondja meg.
# Amikor benyit, a fal képpontonként lepereg, és ott a lakás: az ajtó és az ablakok ugyanott vannak.
var _gangon := false
var _ablaknal := 0.0      # Terrence az ablakban, ha bekopog hozzá
var _megerkezett := false
func _gang() -> void:
	_gangon = true
	_sotet = 0.0
	var fal := Sprite2D.new()
	fal.texture = load("res://art/lakas/gang.png")
	fal.centered = false
	fal.z_index = 13
	fal.material = ShaderMaterial.new()
	fal.material.shader = preload("res://shaders/atvalt.gdshader")
	add_child(fal)
	var rajz := Rajz.uj(self, 13, _gang_rajz)
	bluem = figura("felnott", 470, 240)
	bluem.z_index = 14
	iranyit(bluem, 16, 466, 50)
	helyek.clear()
	var benyit := {"b": false}
	targy(300, 324, func(): benyit.b = true, Rect2(292, 142, 38, 97), Vector2(311, 138))
	helyek[-1].fo = true
	helyek[-1]["mit"] = "bemegy"
	targy(172, 210, func():
		bluem.play("nyul")
		await var_(0.35)
		for i in 3:
			Beall.hang("koppan", -14.0, 1.9)
			await var_(0.16)
		_ablaknal = 3.2
		allj(bluem)
		await var_(1.2), Rect2(166, 44, 52, 140), Vector2(191, 112))
	helyek[-1]["mit"] = "kopog"
	targy(328, 344, func():
		bluem.play("nyul")
		await var_(0.35)
		Beall.hang("ding", -10.0, 0.8)
		allj(bluem)
		await var_(0.5)
		await mond(null, "lk_ny", {"auto": 0.8, "hol": Vector2(196, 150)}), Rect2(333, 197, 12, 11), Vector2(339, 198))
	helyek[-1]["mit"] = "csenget"
	targy(346, 372, func():
		Beall.hang("nesz_papir", -18.0, 1.1)
		await Snitt.fut(self, "nevtabla", 12.0), Rect2(333, 175, 28, 22), Vector2(347, 172))
	helyek[-1]["mit"] = "egyeb"
	sugo("sug_seta")
	while not benyit.b:
		await get_tree().process_frame
	sugo("")
	jatekos = null
	helyek.clear()
	_ablaknal = 0.0
	await setal(bluem, 311, 50)
	Beall.hang("kattan", -10.0, 0.8)
	await var_(0.45)
	_ajto = 1.0
	Beall.hang("dobban", -18.0, 1.3)
	rajz.queue_free()
	var tw := create_tween().set_parallel()
	tw.tween_method(func(v: float): fal.material.set_shader_parameter("u", v), 0.0, 1.0, 1.5)
	await tw.finished
	fal.queue_free()
	bluem.z_index = 2
	_ajto = 0.0
	Beall.hang("kattan", -12.0, 1.2)
	_gangon = false
	_megerkezett = true
	bluem.flip_h = true
	_teri.frame = 1
	await mond(bluem, "mi_1", {"auto": 0.4})      # így köszönnek
	await mond(_teri, "mi_2", {"auto": 0.5})
	await mond(_teri, "lk_t0", {"auto": 1.0})
	_teri.frame = 0
	_szintre(0)

func _gang_rajz(r: Rajz) -> void:
	# Terrence árnyéka a függönyök közt: néha elmegy az ablak előtt, a kopogásra megáll és integet. Innen tudni, hogy itthon van.
	_ablaknal = maxf(0.0, _ablaknal - r.dt)
	var jar := fposmod(r.t, 9.0) - 2.0
	var u := minf(smoothstep(3.2, 2.8, _ablaknal), smoothstep(0.0, 0.4, _ablaknal))
	var arny: Sprite2D = r.d.get("arny")
	if arny == null:
		arny = Sprite2D.new()
		arny.centered = false
		arny.region_enabled = true
		arny.show_behind_parent = true
		arny.modulate = Color(0.42, 0.24, 0.2)
		r.add_child(arny)
		r.d["arny"] = arny
	arny.visible = u > 0.0 or (jar > 0.0 and jar < 2.6)
	if arny.visible:
		var tex: Texture2D = preload("res://art/lakas/gang_terrence.png")
		var hol := Rect2(26.0 * (int(_ablaknal * 4.0) % 2), 0, 26, 44)
		var x := 191.0
		var y := roundf(180.0 - 42.0 * u)
		if u <= 0.0:
			var kep: AtlasTexture = (load(ALAK["terrence"][0]) as SpriteFrames).get_frame_texture("walk", int(jar * 7.0) % 8)
			tex = kep.atlas
			hol = kep.region
			x = roundf(lerpf(146.0, 236.0, jar / 2.6))
			y = 138.0
		var w := hol.size.x
		var x0 := maxf(178.0, x - w / 2.0)
		var x1 := minf(204.0, x + w / 2.0)
		arny.visible = x1 > x0
		arny.texture = tex
		arny.modulate = Color(0.42, 0.24, 0.2) if u <= 0.0 else Color.WHITE
		arny.position = Vector2(x0, y)
		arny.region_rect = Rect2(hol.position + Vector2(x0 - (x - w / 2.0), 0), Vector2(maxf(0.0, x1 - x0), minf(hol.size.y, 180.0 - y)))
	r.p(190, 136, 3, 44, Color("8c8084"))
	if jatekos != null and not _foglalt:      # az ajtó a dolga: a nyíl az első pillanattól ott van
		Jelzo.nyil(r, Vector2(311, 140), r.t)

# Fentről, a korlátról lenyávog (Virág, 2026-12-30: „macskahangon is szoktunk kommunikálni”). Terrence válaszol; harmadszorra már emberül.
var _nyavok := 0
func _nyavog() -> void:
	var k: Array = [["mi_6", "mi_7", 0.3], ["mi_10", "mi_11", 0.3], ["mi_8", "mi_9", 1.1]][_nyavok % 3]
	_nyavok += 1
	await mond(bluem, k[0], {"auto": 0.4})
	if _teri.visible or _jar:
		await var_(k[2])
		await mond(_jar if _jar else _teri, k[1], {"auto": 0.9})

# --- a halandzsanémet (Virág, 2026-12-30: „hülyéskedve beszéljenek”) ---
# Amihez Bluem hozzányúl, arra Terrence rákezd, és Bluem pléhpofával befejezi. Mindegyik egyszer; a saját rímeik, nem egy létező mém.
var _rimelt := []
func _rimel(n: int) -> void:
	if not demo or n in _rimelt or _agyban or (_fules and n != 1):
		return
	_rimelt.append(n)
	var t: Node2D = _jar if _jar else _teri
	var b: Node2D = _bl_ul if _bl_ul else bluem
	await mond(t, "kb%d_t" % n, {"auto": 0.5})
	await mond(b, "kb%d_b" % n, {"auto": 0.9})
	if _rimelt.size() == 3:
		await var_(0.5)
		await mond(_jar if _jar else _teri, "kb_v1", {"auto": 0.7})
		await mond(_bl_ul if _bl_ul else bluem, "kb_v2", {"auto": 1.2})

func _futas() -> void:
	if Beall.kiallt:
		_zsolti()
	if demo and not este:
		await _gang()
		return
	_ajto = 1.0
	bluem = figura("felnott", 311, 238)
	bluem.z_index = 2
	bluem.modulate.a = 0.0
	await var_(0.6)
	Beall.hang("kattan", -12.0, 0.8)
	var tw := create_tween().set_parallel()
	tw.tween_property(bluem, "modulate:a", 1.0, 0.5)
	tw.tween_property(bluem, "position:y", 240.0, 0.5)
	await tw.finished
	Beall.hang("dobban", -16.0, 1.1)
	_ajto = 0.0
	Beall.hang("kattan", -12.0, 1.2)
	create_tween().tween_property(self, "_sotet", 0.0, 0.4)
	await var_(0.5)
	_szintre(0)
	sugo("sug_letra")

func _szintre(n: int) -> void:
	_szint = n
	iranyit(bluem, HATAR[n][0], HATAR[n][1], 50)
	_helyek()

# --- mit lehet csinálni ezen a szinten ---
func _helyek() -> void:
	if _agyban:
		return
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
			helyek[-1].fo = not demo
			hely(230, 243, _maszik.bind(2), false, false, Vector2(240, 196))
			helyek[-1].fo = not demo
			if demo and _tanyer:      # megvacsoráztak: innen az ágy a dolga
				helyek[-1].fo = true
				helyek[-1]["mit"] = "felmegy"
			if not _gep_ki:
				targy(18, 44, _gep, Rect2(19, 177, 24, 17), Vector2(31, 172))
			if Beall.patko:
				targy(228, 246, _patko_szol, Rect2(227, 98, 20, 22), Vector2(237, 100))
			if Beall.rajza == 2:
				targy(258, 274, _rajzat, Rect2(KEPHELY, KM), KEPHELY + KM / 2.0)
			targy(104, 129, _fotok, Rect2(108, 144, 34, 22), Vector2(125, 142))
			helyek[-1].fo = demo and _tanyer and not _fotozott      # Terrence épp az előbb kérdezte (va_t4)
			targy(66, 82, _szekreny, Rect2(64, 152, 18, 88), Vector2(73, 160))
			targy(148, 156, _kopog, Rect2(146, 100, 8, 60), Vector2(150, 140))
			targy(176, 214, _kanape, Rect2(158, 196, 60, 40), Vector2(200, 186))
			helyek[-1].fo = demo and not _tanyer      # ma Terrence főzött (kantin, első perc): előbb együtt esznek
			if demo and not _tanyer:
				helyek[-1]["mit"] = "eszik"
			elif _gepez:
				helyek[-1]["mit"] = "autos"
			targy(86, 101, _hifi, Rect2(86, 212, 16, 28), Vector2(94, 208))
			helyek[-1]["mit"] = "hifi"
			targy(160, 174, _ablak, Rect2(168, 46, 46, 134), Vector2(190, 110))
			targy(280, 296, _fuleset, Rect2(280, 186, 14, 18), Vector2(287, 184))      # a fogason, az ajtó mellett
			helyek[-1]["mit"] = func(): return "fules_le" if _fules else "fules"
			helyek[-1].fo = _zaj != null and not _fules      # átszűrődnek a szomszédok: van miért fölvenni
			targy(302, 322, _bejarat, Rect2(296, 146, 30, 94), Vector2(311, 150))
			targy(352, 370, _tea, Rect2(350, 184, 16, 16), Vector2(358, 180))
			targy(384, 402, _huto_nyit, Rect2(386, 158, 17, 82), Vector2(394, 172))
			targy(411, 432, _tukor, Rect2(413, 150, 20, 26), Vector2(422, 158))
			targy(450, 466, _zuhanyoz, Rect2(446, 142, 24, 90), Vector2(456, 150))
		1:
			hely(82, 92, _maszik.bind(0), false, false, Vector2(88, 84))
			if demo:
				targy(44, 78, _nyavog, Rect2(44, 84, 34, 44), Vector2(62, 84))
				helyek[-1]["mit"] = "nyavog"
			diszlet(16, 40, _fuzer_, Rect2(10, 38, 78, 14), Vector2(28, 54))
		2:
			hely(290, 298, _maszik.bind(0), false, false, Vector2(292, 84))
			if _tanyer or not demo:      # ha doboz áll rajta, előbb azt bontja ki
				if not _dob.is_empty() and not _dob[0].nyit:
					helyek.pop_front()
				targy(308, 344, _agyhoz, Rect2(294, 104, 58, 24), Vector2(326, 98))
				helyek[-1].fo = true
				helyek[-1]["mit"] = "fekszik"
			if Beall.levele == 1:
				targy(290, 306, _parnaalatt, Rect2(294, 106, 14, 20), Vector2(303, 104))
			elif Beall.levele == 3:
				targy(288, 304, _orgona, Rect2(288, 80, 14, 16), Vector2(295, 78))
			if Beall.levele == 2:
				targy(386, 398, _gombos, Rect2(385, 80, 16, 13), Vector2(393, 82))
			targy(364, 384 if Beall.levele == 2 else 398, _konyv, Rect2(362, 60, 22 if Beall.levele == 2 else 40, 66), Vector2(374 if Beall.levele == 2 else 382, 66))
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
	if jatekos != null and not _foglalt and not _gangon:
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
	await _rimel(4)
	if demo and _bontva == 1:
		await mond(_jar if _jar else _teri, "db_t1", {"auto": 0.6})
		await mond(bluem, "db_b1", {"auto": 0.8})
	bluem.play("nyul")
	await var_(0.45)
	Beall.hang("lepes", -8.0, 1.8)
	Beall.hang("kattan", -16.0, 0.6)
	d.nyit = true
	allj(bluem)
	var cel: Vector2 = HOLMI[d.i][1]
	_repul = {"i": d.i, "a": Vector2(d.x, d.y - 14.0), "b": cel, "t": 0.0}
	await var_(0.8)
	_kapcs(d.i)
	_bontva += 1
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
	var mp: float = KESIK[mini(_bontva, 3)]
	if mp <= 0.0:      # belenéz a dobozba, és ennyi
		return
	Menekules.indul(self, Telefon.KINALAT[i][2], mp + 1.6, bluem)
	Beall.hatterhang("eso", -44.0)      # odakint nem esik
	_mashol = mp + 0.8

func _hasznal(i: int) -> void:
	var h: Vector2 = HOLMI[i][1]
	bluem.flip_h = h.x < bluem.position.x
	bluem.play("nyul")
	await var_(0.4)
	Beall.hang("koppan", -18.0, 1.5)
	if i in [9, 12]:
		for k in 3:
			Beall.hang("ding", -18.0, [0.8, 1.0, 1.2][k])
			await var_(0.22)
	_kapcs(i)
	_bontva += 1
	await var_(0.6)
	allj(bluem)

func _bejarat() -> void:
	if _csenget != 0.0:      # kinéz: a folyosón csak a lépcsőházi lámpa
		Beall.hang("kattan", -14.0, 0.9)
		_ajto = 1.0
		await var_(1.6)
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
	await var_(0.5)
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
	if not _este():
		await _blogot()
		return
	while _jar:
		await get_tree().process_frame
	_gepn = 1 if demo and _gepn == 0 else 3 if demo else _gepn + 1      # a demóban két kör: a régi blog, aztán a kereső
	_mit = 2 if demo else mini(_gepn, 3)
	bluem.visible = false
	_bl_ul = _ulo(("bluem_f%d" % Beall.fules) if _fules else "bluem_felnott", 30, 238, false)
	create_tween().tween_method(func(v: float): _nyomoz.set_meta("szorny", v), _nyomoz.get_meta("szorny", 0.0), [0.35, 0.6, 0.95][mini(_gepn, 3) - 1], 5.0)
	match _gepn:
		1:
			_teat_hoz()
			await _blogot()
		2:
			_kereses = 0.0
			_vallara()
			await _keres()
		_:
			_kereses = 0.0
			_leallit()
			await _keres()
	while _jar or (_gepn >= 3 and _kisero == null):      # ha gyorsan becsukja a keresőt, Terrence akkor is odaér érte
		await get_tree().process_frame
	if _bl_ul:
		_bl_ul.queue_free()
		_bl_ul = null
	bluem.visible = true
	if _gepn >= 3:
		await _vacsorahoz()
		return
	bluem.flip_h = false      # a szoba túlsó végében ott ül, akiről szól
	await var_(0.8)
	create_tween().tween_method(func(v: float): _nyomoz.set_meta("szorny", v), _nyomoz.get_meta("szorny", 0.0), 0.0, 9.0)
	if _gepn == 1:
		_teltel = 0.0

func _blogot() -> void:
	if not _probalt:
		_probalt = true
		await HangProba.fut(self, _hangra)
	await LevelOlvas.fut(self, [{"kep": load("res://art/fejezet3/blog_lap.png"), "p": Vector2(80, 24), "rajz": _blog}], true)

func _keres() -> void:
	await LevelOlvas.fut(self, [{"kep": load("res://art/fejezet3/kereso.png"), "p": Vector2(90, 40), "rajz": _keresorajz}], true)

# amit beír, és amit a gép felel rá
var _kereses := 0.0
var _mit := 2
func _keresorajz(n: Node2D, p: Vector2) -> void:
	var m := str(_mit)
	var regi := _kereses
	_kereses += get_process_delta_time()
	var q := Beall.t("ke_q" + m)
	var db := clampi(int((_kereses - 0.7) * 9.0), 0, q.length())
	if db != clampi(int((regi - 0.7) * 9.0), 0, q.length()):
		Beall.hang("betu", -20.0, randf_range(0.9, 1.1))
	Iras.rajzol(n, "Wuggle", p + Vector2(20, 26), Color("3a6a94"))
	Iras.rajzol(n, q.left(db), p + Vector2(24, 51), Color("2a2430"))
	if fposmod(_kereses, 1.0) < 0.6:
		n.draw_rect(Rect2(p + Vector2(26 + Iras.szeles(q.left(db)), 51), Vector2(1, 11)), Color("2a2430"))
	for i in 3:
		if _kereses > 0.9 + q.length() / 9.0 + i * 0.35:
			var y := p.y + 80 + i * 26
			if m == "3":      # a kereső fejezi be helyette
				Iras.rajzol(n, Beall.t("ke_3" + "abc"[i]), Vector2(p.x + 24, y), Color("4a4656"))
			else:
				Iras.rajzol(n, Beall.t("ke_2" + "abc"[i]), Vector2(p.x + 24, y), Color("2f5a9a") if i else Color("8a3a34"))

# --- Terrence rakodik (Virág, 2026-12-28) ---
# Amíg Bluem másfelé jár, estéről estére eltesz pár dolgot a lakásból. Hogy miért, senki nem mondja, és amit elvisz, azt a játékos nem keresheti meg.
# Bluem ebből is titkot olvas ki. A gép mellől is ő állítja föl: először teát visz, aztán a vállára teszi a kezét, harmadszor lekapcsolja a monitort.
const PAKOL := [[372.0, Vector2(374, 178)], [394.0, Vector2(394, 158)], [417.0, Vector2(417, 234)], [58.0, Vector2(59, 190)]]
var _elrakva := 0
var _jar: AnimatedSprite2D
var _kezben := ""            # "ruha": konyharuhába tekerve viszi; "bogre"
var _gepn := 0
var _gep_ki := false
var _bogre := false
var _nyomoz := Node2D.new()
var _uresnel := 0.0

func _este() -> bool:
	return true

func _teri_fel() -> AnimatedSprite2D:
	while _jar:
		await get_tree().process_frame
	_jar = figura("terrence", 180, TALP[0])
	_jar.z_index = 1
	_teri.visible = false
	Beall.hang("dobban", -28.0, 1.2)
	return _jar

func _teri_le() -> void:
	await setal(_jar, 180, 56)
	_figurak.erase(_jar)
	_jar.queue_free()
	_jar = null
	_kezben = ""
	_teri.visible = true
	Beall.hang("dobban", -28.0, 1.1)

func _pakol() -> void:
	var var_ido := 9.0
	while _elrakva < PAKOL.size():
		await get_tree().process_frame
		if _agyban:
			return
		var x: float = PAKOL[_elrakva][0]
		if jatekos == null or _foglalt or _gangon or _jar or _gep_ki or (_szint == 0 and absf(bluem.position.x - x) < 100.0):
			continue
		var_ido -= get_process_delta_time()
		if var_ido > 0.0:
			continue
		var_ido = 16.0
		await _teri_fel()
		await setal(_jar, x - 6.0, 56)
		_jar.flip_h = false
		await var_(0.3)
		if _szint == 0 and _lepcso < 0 and absf(bluem.position.x - x) < 70.0:      # rajtakapta: becsuk egy fiókot, és másról beszél
			Beall.hang("kattan", -12.0, 0.7)
			_jar.flip_h = bluem.position.x < _jar.position.x
			await mond(_jar, "pk_t", {"auto": 1.0})
		else:
			_jar.play("nyul")
			await var_(0.5)
			_elrakva += 1
			Beall.elrakta = _elrakva
			_kezben = "ruha"
			Beall.hang("nesz_dzseki2", -20.0, 1.1)
			await var_(0.4)
		await _teri_le()

func _teat_hoz() -> void:
	await _teri_fel()
	_kezben = "bogre"
	await setal(_jar, 66, 56)
	_jar.play("nyul")
	await var_(0.4)
	_kezben = ""
	_bogre = true
	Beall.hang("koppan", -18.0, 1.4)
	await var_(0.5)
	await _teri_le()

func _vallara() -> void:
	await get_tree().create_timer(3.0, false).timeout
	await _teri_fel()
	await setal(_jar, 48, 48)
	_jar.play("nyul")
	while LevelOlvas.most:
		await get_tree().process_frame
	_jar.play("nyul")      # a keze a vállán marad egy kicsit
	_jar.frame = 6
	_jar.pause()
	await get_tree().create_timer(2.2, false).timeout
	allj(_jar)
	await _teri_le()

func _leallit() -> void:
	await get_tree().create_timer(3.4, false).timeout
	await _teri_fel()
	await setal(_jar, 50, 56)
	while LevelOlvas.most and _kereses < 1.6 + Beall.t("ke_q%d" % _mit).length() / 9.0 + 2.0:
		await get_tree().process_frame
	_jar.play("nyul")
	await var_(0.4)
	if LevelOlvas.most:
		await LevelOlvas.most.kikapcsol()
	else:
		Beall.hang("kattan", -8.0, 0.7)
	_gep_ki = true
	create_tween().tween_method(func(v: float): _nyomoz.set_meta("szorny", v), _nyomoz.get_meta("szorny", 0.0), 0.0, 6.0)
	await var_(0.8)
	await mond(_jar, "pk_t" if demo and _tanyer else "ge_t", {"auto": 1.2})
	_figurak.erase(_jar)
	var t := _jar
	_jar = null
	_kisero = t
var _kisero: AnimatedSprite2D

func _vacsorahoz() -> void:      # együtt mennek át a kanapéhoz; aznap este nincs több nyomozás
	Beall.felallt = true
	_figurak.append(_kisero)
	setal(bluem, 212, 46)
	await get_tree().create_timer(0.7, false).timeout
	await setal(_kisero, 180, 46)
	_figurak.erase(_kisero)
	_kisero.queue_free()
	_kisero = null
	_teri.visible = true
	while absf(bluem.position.x - 212.0) > 1.0:
		await get_tree().process_frame
	_film = not (demo and _tanyer)      # amit ma este már megnéztek, azt nem kezdik elölről
	await _melle()
	_helyek()

# Terrence anyukájának családi fotói (Virág, 2026-12-28). Bluem iszonyat csúnyának látja magát rajtuk, Terrence nem. Ugyanazok a képek.
var _fotozott := false
func _fotok() -> void:
	bluem.flip_h = false
	await _nyul(0.4)
	await Csaladi.fut(self, false, [0, 1, 2])
	if not _este() or _fotozott:
		return
	_fotozott = true
	await _teri_fel()
	await setal(_jar, 138, 56)
	await Csaladi.fut(self, true, [0, 1, 2])
	await mond(_jar, "cs_t1", {"auto": 1.1})
	await mond(bluem, "cs_b1", {"auto": 0.7})
	await mond(_jar, "cs_t2", {"auto": 1.2})
	_teri_le()
	await var_(1.4)
	await Csaladi.fut(self, false, [2])      # még egyszer megnézi, ugyanazt

# Terrence filmből idéz. Bluem soha egyetlen rendezőre és sorra sem emlékszik, és Terrence pont ezt szereti benne (Virág, 2026-12-28).
# Nem mondja ki, nem javítja ki: közelebb dől, és körülöttük melegebb lesz a fény. A film és az idézet kitalált.
var _film := false
var _meleg := 0.0
var _melegcel := 0.0
# az összerakott mondata, a saját hangján (a kulcs: a választott vége + „h”)
func _kimondja(m: Array, mp: float) -> void:
	var k: String = "sz_%sh" % m[1]
	if Beall.nyelv == "en" and ResourceLoader.exists("res://hang/%s_en.ogg" % k):
		k += "_en"
	var o := {"auto": mp}
	if ResourceLoader.exists("res://hang/%s.ogg" % k):
		Beall.szol(self, k, -5.0)
		o = {"neman": true, "auto": maxf(mp, Beall.hossz(k) - Mondat.szoveg(m).length() / Beall.betutempo())}
	await mond_szoveg(_bl_ul, Mondat.szoveg(m), o)

# Vacsora közben elmondják, mi volt ma (Virág, 2026-12-30: „lehet tartalmasabb”). Terrence kérdez, és a végén szóba kerülnek a képek a lépcső alatt.
func _mesel() -> void:
	await mond(_teri, "va_t1", {"auto": 1.0})
	# Amit egész nap lenyelt, az este is ott van a torkában (Virág, 2026-12-31): ha sok volt, egyik mondat sem jön ki, csak a „…”.
	var vegek: Array = ["va_a1", "va_a2"]
	if Beall.nyelt >= 2:
		vegek.pop_back()
	var m: Array = await Mondat.fut(self, _bl_ul, [["va_a", vegek]] if Beall.nyelt < 4 else [], 9.0)
	if m.size() < 2:
		await mond_szoveg(_bl_ul, "…", {"auto": 1.0})
		await var_(1.4)
	if m.size() == 2:
		await _kimondja(m, 1.0)
		var n := "1" if m[1] == "va_a1" else "2"
		for k in ["t1", "b1", "t2", "b2", "t3"]:
			if n + k == "2t3":
				continue
			_teri.frame = 1 if k == "t2" else 0
			await mond(_teri if k[0] == "t" else _bl_ul, "va_" + n + k, {"auto": 1.0})
		_melegcel = 0.3
		await var_(1.0)
	await mond(_teri, "va_t2", {"auto": 1.1})
	await mond(_bl_ul, "va_b2", {"auto": 0.7})
	await mond(_teri, "va_t3", {"auto": 1.3})
	_teri.frame = 1
	await var_(0.9)
	await mond(_teri, "va_t4", {"auto": 0.8})
	_teri.frame = 0
	await mond(_bl_ul, "va_b4", {"auto": 1.6})
	await var_(0.8)

# Vacsora után átszűrődik a gangról a két szomszéd, és telik tőlük a levegő. A fülhallgató erre való: attól elhallgatnak.
var _zaj: AudioStreamPlayer
var _zajvar := 9.0
var _zajfelho := Node2D.new()
func _zajong(dt: float) -> void:
	if _zaj == null:
		if not demo or not _tanyer or _agyban or _fules or jatekos == null or _foglalt or _mashol > 0.0:
			return
		_zajvar -= dt
		if _zajvar > 0.0 or _teltel < TELFENY:
			return
		_zaj = AudioStreamPlayer.new()
		_zaj.stream = load("res://hang/lepcso_fal_%s.ogg" % Beall.nyelv)
		_zaj.volume_db = -50.0
		add_child(_zaj)
		_zaj.play()
		_zajfelho.set_meta("szorny", 0.0)
		add_child(_zajfelho)
		szorny(_zajfelho)
		if _szint == 0:
			_helyek()
	var csend := _fules or _agyban or _mashol > 0.0 or not _zaj.playing
	var tav := absf(bluem.position.x - 311.0) * 0.03 + (4.0 if _szint else 0.0)      # az ajtónál a leghangosabb
	_zaj.volume_db = move_toward(_zaj.volume_db, -60.0 if csend else -5.0 - tav - (9.0 if _foglalt else 0.0), dt * (40.0 if csend else 14.0))
	_zajfelho.set_meta("szorny", move_toward(_zajfelho.get_meta("szorny"), 0.0 if csend else 0.45, dt * (0.6 if csend else 0.05)))

func _filmes() -> void:
	await mond(_teri, "fi_t1", {"auto": 1.8})
	var m: Array = await Mondat.fut(self, _bl_ul, [["fi_a", ["fi_a1", "fi_a2"]]], 7.0)      # alap türelemmel 14 mp
	if m.size() == 2:
		await _kimondja(m, 1.2)
		await get_tree().create_timer(0.7, false).timeout
		_melegcel = 0.55
		if m[1] == "fi_a1":
			await mond(_teri, "fi_r1", {"auto": 1.5})      # emlékszik rá, ki mit csinált közben
			await mond(_bl_ul, "fi_b1", {"auto": 1.4})
			_teri.frame = 1
			await get_tree().create_timer(0.8, false).timeout
			await mond(_teri, "fi_t3", {"auto": 1.3})
			_teri.frame = 0
		else:
			await mond(_teri, "fi_r2", {"auto": 1.5})      # erre Bluem nem mond semmit
		_melegcel = 1.0
		await get_tree().create_timer(0.9, false).timeout
		await mond(_teri, "fi_t4", {"auto": 1.2})
		await mond(_bl_ul, "fi_b2", {"auto": 1.6})
	# ha Bluem hallgatott, senki nem kérdez és senki nem egyezik bele: a film elindul
	_melegcel = 1.0
	_teri.position.x = 180.0
	_vetit = true
	await get_tree().create_timer(2.0, false).timeout
var _vetit := false

func _viszi_rajz(r: Rajz) -> void:
	_gomb_rajz(r)
	var f := _jar if _jar else _kisero
	if f and _kezben != "":
		var h := f.position + Vector2(-9 if f.flip_h else 9, -25)
		if _kezben == "ruha":
			r.p(h.x - 4, h.y, 9, 5, Color("d8cfc0"))
			r.p(h.x - 4, h.y, 9, 1, Color("f0e8d8"))
			r.p(h.x - 1, h.y, 1, 5, Color("b85a50"))
			r.p(h.x + 2, h.y, 1, 5, Color("b85a50"))
			r.p(h.x - 4, h.y + 4, 9, 1, Color("aca090"))
		else:
			_bogret(r, h)
	_meleg = move_toward(_meleg, _melegcel, r.dt * 0.25)
	if _meleg > 0.0:
		Ragyogas.fenyfolt(r, Vector2(192, 206), 110, 84, Color(1.0, 0.8, 0.5, 0.15 * _meleg))
	if _vetit:      # a film fénye a lapos gépről, az ölükben
		var v := 0.16 + 0.05 * sin(r.t * 2.3) + 0.04 * sin(r.t * 5.1 + 1.0)
		r.p(187, 214, 12, 1, Color("8a8a98"))
		r.p(188, 208, 10, 6, Color("2a2c3c"))
		r.p(189, 209, 8, 4, Color(0.6, 0.76, 0.92).lerp(Color(0.92, 0.8, 0.6), 0.5 + 0.5 * sin(r.t * 0.7)))
		Ragyogas.fenyfolt(r, Vector2(193, 204), 60, 46, Color(0.7, 0.84, 1.0, v * 0.6))

func _bogret(r: Rajz, h: Vector2) -> void:
	r.p(h.x - 2, h.y, 5, 5, Color("c8742a"))
	r.p(h.x - 2, h.y, 5, 1, Color("f0c890"))
	r.p(h.x - 2, h.y + 4, 5, 1, Color("8a4a1c"))
	r.p(h.x + 3, h.y + 1, 1, 3, Color("c8742a"))

# ami még a helyén van; ami nincs, annak csak a helye látszik
func _holmik(r: Rajz) -> void:
	r.p(365, 167, 16, 3, Color("5a4636"))
	r.p(365, 167, 16, 1, Color("8a6a4a"))
	if _elrakva < 1:
		for q in [[367, 7], [371, 9], [376, 6]]:
			r.p(q[0], 166, 2, 5, Color("2a2430"))
			r.p(q[0], 171, 2, q[1], Color("c8ccd0"))
			r.p(q[0] + 1, 171, 1, q[1] - 1, Color("8c9098"))
	if _elrakva < 2:      # bádogdoboz a hűtő tetején
		r.p(388, 149, 13, 9, Color("d8d4c4"))
		r.p(388, 149, 13, 2, Color("f0ece0"))
		r.p(388, 151, 13, 1, Color("a8a498"))
		r.p(399, 149, 2, 9, Color("b0ac9c"))
		r.p(393, 153, 3, 1, Color("4a8a6a"))
		r.p(394, 152, 1, 3, Color("4a8a6a"))
	else:
		r.p(388, 157, 13, 1, Color("c4bcae"))
	if _elrakva < 3:      # flakonok a mosdó alatt
		for q in [[412, 9, "4a82c4", "8ab4dc"], [416, 7, "e0b84a", "f6e08a"], [430, 8, "c05a78", "e494a8"]]:
			r.p(q[0], 234 - q[1], 4, q[1], Color(q[2]))
			r.p(q[0], 234 - q[1], 1, q[1], Color(q[3]))
			r.p(q[0] + 1, 232 - q[1], 2, 2, Color("ece6da"))
	r.p(57, 190, 5, 6, Color("4a7a78"))      # pohár a gép mellett
	r.p(57, 190, 2, 6, Color("74a8a0"))
	r.p(60, 185, 1, 5, Color("e0a83c"))
	if _elrakva < 4:
		r.p(57, 186, 2, 2, Color("d8603a"))
		r.p(58, 188, 1, 2, Color("a83c24"))
	r.p(111, 148, 30, 17, Color(0.03, 0.08, 0.07, 0.45))      # három családi fotó egy keretben
	r.p(110, 146, 30, 17, Color("6e4a30"))
	r.p(110, 146, 30, 1, Color("a8744a"))
	for i in 3:
		var x := 112 + i * 9
		r.p(x, 148, 8, 13, Color(["8a6248", "8ab4b8", "b49a78"][i]))
		r.p(x, 157, 8, 4, Color(["e8dcc8", "e8dcc8", "7a4a52"][i]))
		for q in [[[1, 150, 0], [3, 152, 1], [5, 151, 2]], [[1, 152, 2], [3, 153, 1], [5, 150, 0]], [[1, 152, 1], [3, 152, 2], [5, 150, 0]]][i]:
			r.p(x + q[0], q[1], 2, 2, Color(["33251c", "d8ac5c", "a8431f"][q[2]]))
			r.p(x + q[0], q[1] + 2, 2, 1, Color("e4ac86"))
			r.p(x + q[0], q[1] + 3, 2, 157 - q[1] - 2, Color(["2a2934", "923848", "65704e"][q[2]]))
	_leveles(r)
	if _gep_ki:
		r.p(21, 179, 20, 12, Color("0e0e16"))
		r.p(21, 179, 20, 1, Color("1e2030"))
	if _bogre:
		_bogret(r, Vector2(44, 191))

# Käthe leveléből ami hozzá került (Beall.levele): a párnája alatt a levél; a polcon nagyi doboza; vagy bekeretezve az orgonaág.
func _leveles(r: Rajz) -> void:
	if Beall.noveny:      # amit Terrence anyukájától kapott
		r.p(440, 171, 5, 5, Color("4c7490"))
		r.p(439, 170, 7, 1, Color("94b8cc"))
		r.p(443, 171, 2, 5, Color("34566e"))
		for q in [[442, 166, 1, 4], [440, 167, 2, 1], [438, 168, 2, 1], [437, 169, 1, 3], [443, 166, 3, 1], [446, 167, 1, 3], [447, 169, 1, 2]]:
			r.p(q[0], q[1], q[2], q[3], Color("8a6a34"))
	match Beall.levele:
		1:
			r.p(303, 108, 6, 4, Color("b09a72"))
			r.p(303, 107, 5, 4, Color("ecdfc0"))
			r.p(306, 107, 1, 4, Color("c23446"))
		2:
			r.p(386, 81, 14, 12, Color("33201a"))
			r.p(387, 87, 12, 6, Color("26406a"))
			r.p(387, 87, 12, 1, Color("3e6cae"))
			r.p(388, 86, 10, 1, Color("94bcd8"))
			r.p(389, 89, 3, 2, Color("d8c596"))
			r.p(387, 92, 12, 1, Color("16244a"))
		3:
			r.p(290, 83, 12, 14, Color(0.16, 0.13, 0.08, 0.4))
			r.p(289, 82, 12, 14, Color("6e4a30"))
			r.p(289, 82, 12, 1, Color("9a6a42"))
			r.p(291, 84, 8, 10, Color("ecdfc0"))
			r.p(294, 89, 1, 4, Color("6e5a3a"))
			r.p(293, 85, 3, 4, Color("8a72a0"))
			r.p(294, 84, 1, 1, Color("b49cc0"))
			r.p(296, 90, 2, 2, Color("5c6240"))

var _lvszolt := false
func _lentrol(kulcs: String, mp := 1.3) -> void:
	await mond(_jar if _jar else _teri, kulcs, {"auto": mp})

func _parnaalatt() -> void:
	bluem.flip_h = false
	await _nyul(0.5)
	var sorok := []
	for i in 7:
		sorok.append("kl_%d" % i)
	await LevelOlvas.fut(self, [{"kep": load("res://art/haz/kathe_level.png"), "p": Vector2(90, 12), "sorok": sorok, "sav": [[2, 22], [22, 22], [42, 42], [82, 22], [102, 42], [142, 42], [184, 26]]}])
	if _lvszolt or not _este():
		return
	_lvszolt = true
	await _lentrol("kt_p1", 1.0)
	Beall.hang("nesz_papir", -12.0, 1.2)
	await _nyul(0.4)      # vissza a párna alá
	await mond(bluem, "kt_p2", {"auto": 0.9})
	await var_(0.8)
	await _lentrol("kt_p3")

func _orgona() -> void:
	bluem.flip_h = false
	await _nyul(0.4)
	await LevelOlvas.fut(self, [{"kep": load("res://art/haz/kathe_orgona.png"), "p": Vector2(165, 83)}])
	if _lvszolt or not _este():
		return
	_lvszolt = true
	await _lentrol("kt_o1")
	await mond(bluem, "kt_o2", {"auto": 1.4})

var _gomb := -1.0      # a ledobott gomb útja, 0–1
var _gombcel := Vector2.ZERO
func _gombos() -> void:
	bluem.flip_h = false
	await _nyul(0.4)
	Beall.hang("koppan", -14.0, 1.7)
	await LevelOlvas.fut(self, [{"kep": load("res://art/haz/kathe_doboz_masni.png"), "p": Vector2(135, 32)}])
	if _lvszolt or not _este():
		return
	_lvszolt = true
	await _lentrol("kt_d1", 1.5)
	await setal(bluem, 300, 50)
	bluem.flip_h = true
	await mond(bluem, "kt_d2", {"auto": 0.4})
	bluem.play("nyul")
	var ki: Node2D = _jar if _jar else _teri
	_gombcel = ki.position + Vector2(8, -22)
	_gomb = 0.0
	var tw := create_tween()
	tw.tween_property(self, "_gomb", 1.0, 0.6)
	await tw.finished
	_gomb = -1.0
	allj(bluem)
	Beall.hang("koppan", -18.0, 2.2)
	await var_(0.5)
	await _lentrol("kt_d3")
	await mond(bluem, "kt_d4", {"auto": 1.0})

func _gomb_rajz(r: Rajz) -> void:
	if _gomb < 0.0:
		return
	var p := Vector2(292, 102).lerp(_gombcel, _gomb) + Vector2(0, -34.0 * _gomb * (1.0 - _gomb))
	r.p(p.x, p.y, 3, 3, Color("16121a"))
	r.p(p.x, p.y, 1, 1, Color("6c6878"))

# ha megáll egy üres hely előtt, Terrence felé néz
func _uresre_nez(dt: float) -> void:
	if jatekos == null or _foglalt or _gangon or _szint != 0 or not _este():
		_uresnel = 0.0
		return
	var ott := false
	for i in _elrakva:
		ott = ott or absf(bluem.position.x - PAKOL[i][0]) < 14.0
	_uresnel = _uresnel + dt if ott and _v == 0.0 else 0.0
	if _uresnel > 1.3 and _uresnel - dt <= 1.3:
		bluem.flip_h = (_jar.position.x if _jar else _teri.position.x) < bluem.position.x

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
# Aki látta Käthe levelét vagy a greti.msg-ot, az a szoba másik végéből is odafordul.
var _teltel := 99.0
var TELFENY: float: get = _telfeny
func _telfeny() -> float: return 16.0 if demo else 9.0      # a demóban marad idő odaérni
var _telkov := 16.0
var _ki_irt := false
var _telnel := false         # megnézte-e, amíg világított
var _ejjel := -1.0
# Amíg világít, a játékos dönt: megkérdezi, odahajol, vagy csinálja tovább, amit addig (átnézés, 2026-12-29). Eredmény egyik úton sincs kimondva.
func _telhez(be: bool) -> void:
	helyek = helyek.filter(func(h): return not h.has("tel"))
	if not be or _szint != 0:
		return
	var t := _teri.position
	if demo:
		_teltel = minf(_teltel, 0.1)
	targy(205, 216, _telre_hajol, Rect2(t + Vector2(10, -27), Vector2(16, 14)), t + Vector2(17, -26))
	helyek[-1]["mit"] = func(): return "tel_szem"
	helyek[-1].fo = demo
	helyek[-1]["tel"] = true
	if not _ki_irt:
		targy(217, 229, _ki_irtad, Rect2(t + Vector2(-12, -60), Vector2(22, 32)), t + Vector2(-2, -62))
		helyek[-1]["mit"] = func(): return "tel_szol"
		helyek[-1]["tel"] = true
	var uj := helyek.filter(func(h): return h.has("tel"))      # a kanapé elé: egérrel is ezek jönnek előbb
	helyek = uj + helyek.filter(func(h): return not h.has("tel"))

func _ki_irtad() -> void:
	if not _teri.visible:
		return
	_ki_irt = true
	_teltel = 90.0
	bluem.flip_h = _teri.position.x < bluem.position.x
	await mond(bluem, "tn_1", {"auto": 1.2})
	await var_(0.7)
	await mond(_teri, "tn_2", {"auto": 1.4})
	await mond(bluem, "tn_3", {"auto": 1.0})
	_helyek()

func _telre_hajol() -> void:      # mire odaér, lefelé fordítja
	if not _teri.visible:
		return
	_telnel = true
	bluem.flip_h = true
	await _nyul(0.5)
	get_tree().create_timer(2.6, false).timeout.connect(Beall.hang.bind("koppan", -14.0, 1.2))
	await Snitt.fut(self, "telefon_t", 4.0)      # látni, kié, és hogy lefelé fordítja
	_teltel = 90.0
	await var_(1.6)
	_helyek()

func _tel_rajz(r: Rajz) -> void:
	if not _teri.visible or _agyban or _gangon:
		if _teltel < TELFENY:      # fölállt, viszi magával
			_teltel = 90.0
			_telhez(false)
		return
	_teltel += r.dt
	_telkov -= r.dt
	if _telkov < 0.0 and not _foglalt and jatekos != null:
		_telkov = randf_range(28.0, 55.0)
		_teltel = 0.0
	if _teltel < r.dt * 1.5:
		Beall.hang("ertesites", -17.0 if demo else -24.0, 0.8)
		Jelek.most(self)
		_telhez(true)
		_telre()
	if _teltel >= TELFENY and _teltel - r.dt < TELFENY:
		_telhez(false)
		if bluem and bluem.position.x > 320.0 and _szint == 0 and not _foglalt:      # a konyhából csak hallani, hogy visszaír
			for i in 7:
				get_tree().create_timer(0.8 + i * randf_range(0.16, 0.24), false).timeout.connect(Beall.hang.bind("betu", -27.0, 1.5))
	if _teltel < TELFENY:
		var e := minf(1.0, _teltel * 5.0) * clampf((TELFENY - _teltel) * 6.0, 0.0, 1.0)
		var p := _teri.position + Vector2(17, -21)
		r.p(p.x - 2, p.y - 1, 6, 4, Color("e08a3c"))
		r.p(p.x - 1, p.y, 4, 2, Color(Color("cfe6f4"), e))
		Ragyogas.fenyfolt(r, p + Vector2(-6, -8), 34, 38, Color(0.62, 0.82, 1.0, 0.3 * e))

func _telre() -> void:
	if jatekos == null or _foglalt or _szint != 0:
		return
	var kozel := absf(bluem.position.x - _teri.position.x) < 90.0
	if not (kozel or demo or (Beall.kathe and Beall.levele != 3) or Beall.greti) or _v != 0.0:
		return
	await var_(0.35)
	if jatekos == null or _foglalt or _v != 0.0:
		return
	bluem.flip_h = _teri.position.x < bluem.position.x

var _szekr := 0.0      # nyitva
var _szekrujj := false
func _szekreny() -> void:      # tele van a ruháival; Terrence négy fekete pólója is ott van közte. Becsukni már nehezebb
	await _nyul(0.3)
	Beall.hang("kattan", -14.0, 0.7)
	_szekr = 1.0
	await _rimel(3)
	await var_(1.6)
	bluem.play("nyul")
	await var_(0.35)
	Beall.hang("dobban", -14.0, 1.3)
	_szekr = 0.5
	await var_(0.5)
	Beall.hang("dobban", -10.0, 1.0)
	_szekr = 0.0
	_szekrujj = true
	allj(bluem)

func _szekreny_rajz(r: Rajz) -> void:
	if _szekrujj and _szekr <= 0.0:      # odacsípte
		r.p(72, 214, 3, 9, Color("d8603a"))
		r.p(72, 214, 1, 9, Color("f08a58"))
		r.p(72, 222, 4, 2, Color("a83c24"))
	if _szekr <= 0.0:
		return
	var ny := 16 if _szekr > 0.6 else 7
	var x0 := 72 - ny / 2
	r.p(x0, 154, ny, 84, Color("241a26"))
	r.p(x0, 156, ny, 1, Color("8c7a88"))
	var i := 0
	var x := x0
	while x < x0 + ny:      # vállfán, szorosan
		var c: Color = [Color("d8603a"), Color("3a8a7a"), Color("16141c"), Color("e0b84a"), Color("b04a78"), Color("16141c"), Color("4a6ab0"), Color("16141c")][i % 8]
		var h: int = [46, 38, 30, 52, 41, 30, 48, 30][i % 8]
		r.p(x, 157, 2, h, c)
		r.p(x, 157, 1, h, c.lightened(0.18))
		x += 2
		i += 1
	for k in 6:      # alul, halomban
		r.p(x0, 238 - (k + 1) * 4, ny, 4, [Color("7a5a9a"), Color("c8c0b0"), Color("a83c50"), Color("3a6a8a"), Color("d89a48"), Color("5a7a4a")][k])
		r.p(x0, 238 - (k + 1) * 4, ny - 2 - k % 3, 1, Color(1, 1, 1, 0.22))
	var w := 5 if _szekr > 0.6 else 3      # a két kitárt szárny, élben
	r.p(x0 - w, 153, w, 86, Color("7a5266"))
	r.p(x0 - w, 153, 1, 86, Color("9c6e80"))
	r.p(x0 + ny, 153, w, 86, Color("523a4a"))

func _kopog() -> void:         # a fal túloldaláról visszakopognak, eggyel többet
	bluem.flip_h = true
	_fal = mini(_fal + 1, 4)
	for i in _fal:
		Beall.hang("koppan", -12.0)
		await _nyul(0.22)
	await var_(1.1)
	for i in _fal + 1:
		Beall.hang("koppan", -22.0, 0.75)
		await var_(0.24)

func _ablak() -> void:
	bluem.flip_h = false
	if _macska < 0.0:
		_macska = 0.0
	await var_(1.6)
	_szomszed = not _szomszed
	Beall.hang("kattan", -30.0, 0.8)
	await var_(0.8)

func _tea() -> void:
	await _nyul(0.4)
	Beall.hang("kattan", -14.0, 1.1)
	_teak = 9.0
	if not demo or _teanal != 0 or _jar or not _teri.visible:
		return
	await _rimel(5)
	await var_(1.0)
	Beall.hang("csepp", -14.0, 0.8)
	_teanal = 1
	await setal(bluem, 214, 50)      # viszi a kanapéhoz
	bluem.flip_h = true
	bluem.play("nyul")
	await var_(0.4)
	_teanal = 2
	Beall.hang("koppan", -18.0, 1.4)
	allj(bluem)
	if _teri.visible:
		_teri.frame = 1
		await mond(_teri, "mi_3", {"auto": 0.8})      # dorombol
		_teri.frame = 0

var _teanal := 0      # 0: nincs; 1: Bluem kezében; 2: a kanapé karfáján és a pulton a sajátja
func _teas_rajz(r: Rajz) -> void:
	if _teanal == 0:
		return
	_bogret(r, Vector2(352, 195))
	if _teanal == 2:
		_bogret(r, Vector2(217, 203))
	for i in 3:
		var u := fposmod(_t * 0.6 + i / 3.0, 1.0)
		var h := Vector2(217, 201) if _teanal == 2 else bluem.position + Vector2(-11, -40)
		r.p(roundf(h.x + sin(_t * 2.0 + i * 2.0) * 1.5), roundf(h.y - u * 11.0), 1, 2, Color(1, 1, 1, 0.45 * (1.0 - u)))

func _huto_nyit() -> void:
	bluem.flip_h = false
	await setal(bluem, 378, 70)
	bluem.flip_h = false
	Beall.hang("kattan", -14.0, 0.7)
	_huto = true
	await _rimel(2)
	await var_(1.6)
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
	if _zuhany:
		await _rimel(6)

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
	await var_(0.9)

# leül Terrence mellé. Itt nem jön se tenger, se csillag: esik az eső, ég a lámpa.
func _kanape() -> void:
	while _jar:
		await get_tree().process_frame
	if _gepez and _teri.visible and not _film:
		await _jatszik()
		return
	await _melle()

var _lepcsosugo := false
func _melle() -> void:
	_gepez = false
	bluem.visible = false
	_bl_ul = _ulo(("bluem_f%d" % Beall.fules) if _fules else "bluem_felnott", 203, 235, true)
	Beall.hang("dobban", -24.0, 1.3)
	if not _tanyer:
		await get_tree().create_timer(0.8, false).timeout
		_teri.frame = 1
		_tanyer = true
		Beall.hang("koppan", -20.0, 1.1)
		if demo:
			await get_tree().create_timer(0.9, false).timeout
			await _rimel(1)
		else:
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
	if _film:
		_film = false
		if demo:
			await _mesel()
		await _filmes()
	elif beszel:
		await _melo()
	await var_nyomas()
	_melegcel = 0.0
	_vetit = false
	_gepez = _teri.visible      # vacsora után előveszi a laptopját, és a saját játékát csinálja
	ugrik(kamera, z.x, h, 0.7)
	await var_(0.5)
	kovet = k
	if demo:
		_helyek()      # most már le lehet feküdni
		if not _lepcsosugo:
			_lepcsosugo = true
			sugo("sug_letra")
	Beall.hatterhang("eso", -26.0)
	_bl_ul.queue_free()
	_bl_ul = null
	bluem.visible = true

# Mindketten a saját munkájukról beszélnek. Bármit mond az egyik, a másik a sajátját folytatja (Virág, 2026-12-27).
var _melo_volt := false
func _melo() -> void:
	var e := str(Beall.melo_este % 3)
	Beall.melo_este += 1
	await mond(_teri, "lm%s_t1" % e, {"auto": 1.4})
	var m: Array = await Mondat.fut(self, _bl_ul, [["lm%s_a" % e, ["lm%s_a1" % e, "lm%s_a2" % e]], ["lm%s_b" % e, ["lm%s_b1" % e, "lm%s_b2" % e]]], 20.0)
	if m.size() == 2:
		await _kimondja(m, 1.3)
	await get_tree().create_timer(0.7, false).timeout
	_teri.frame = 1
	await mond(_teri, "lm%s_t2" % e, {"auto": 1.4})
	_teri.frame = 0
	await mond(_bl_ul, "lm%s_v1" % e, {"auto": 1.3})
	await get_tree().create_timer(1.8, false).timeout
	await mond(_teri if e != "1" else _bl_ul, "lm%s_k1" % e, {"auto": 1.3})
	await mond(_bl_ul if e != "1" else _teri, "lm%s_k2" % e, {"auto": 1.3})
	await get_tree().create_timer(0.8, false).timeout

func _agyhoz() -> void:
	if not _dob.is_empty() and not _dob[0].nyit:
		await _kibont(_dob[0])
		return
	await _lefekszik()

func _lefekszik() -> void:
	jatekos = null
	helyek.clear()
	sugo("")
	if _fules:
		_fuleset_vesz()
	await setal(bluem, 324, 40)
	bluem.visible = false
	while _jar:
		await get_tree().process_frame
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
	await get_tree().create_timer(2.6, false).timeout
	_macska = 0.0
	await get_tree().create_timer(2.8, false).timeout
	if demo:
		await _sotetben()
		_ejjel = 0.0
		Beall.hang("ertesites", -20.0, 0.8)
		await _ketfeny()
	Beall.fulesben = false
	vege.emit(true)

# A sötétben: ha odahajolt a telefonhoz és nem kérdezett, Terrence magától mondja, hogy ki volt. Aztán leesik a korlátról a fülhallgató,
# és a határőr mondatából a saját, belső poénjuk lesz (Virág, 2026-12-29: főleg belső poénokon nevetnek).
var _eses := -1.0
var _nevet := 0.0
func _sotetben() -> void:
	var o := {"hol": Vector2(338, 98), "auto": 1.4}
	var b := {"hol": Vector2(314, 98), "auto": 1.6}
	if _telnel and not _ki_irt:
		await mond(null, "tn_4", o)
		await var_(0.6)
		await mond(null, "tn_5", b)
		await var_(2.4)
	var tw := create_tween()
	tw.tween_property(self, "_eses", 1.0, 0.55).from(0.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	Beall.hang("dobban", -12.0, 1.5)
	Beall.hang("koppan", -12.0, 0.8)
	await var_(1.7)
	await mond(null, "ej_1b" if Beall.ugyes else "ej_1", o)
	await var_(0.5)
	await mond(null, "ej_2", b)
	await var_(0.5)
	await mond(null, "mi_4", b)
	await mond(null, "mi_5", o)
	var n := create_tween()      # rázkódik a takaró
	n.tween_property(self, "_nevet", 1.0, 0.3)
	n.tween_interval(1.9)
	n.tween_property(self, "_nevet", 0.0, 1.4)
	await n.finished
	await var_(2.0)

func _raz() -> float:
	return roundf(_nevet * 1.2 * maxf(0.0, sin(_t * 23.0) * (0.6 + 0.4 * sin(_t * 5.0))))

func _fules_esik(r: Rajz) -> void:
	var p := Vector2(371, roundf(lerpf(104.0, 231.0, maxf(0.0, _eses))))
	r.p(p.x + 2, p.y, 6, 1, Color("6a5a70"))
	r.p(p.x + 1, p.y + 1, 1, 2, Color("6a5a70"))
	r.p(p.x + 8, p.y + 1, 1, 2, Color("4a3e52"))
	r.p(p.x, p.y + 3, 3, 5, Color("a8627c"))
	r.p(p.x, p.y + 3, 1, 5, Color("cc8a9c"))
	r.p(p.x + 7, p.y + 3, 3, 5, Color("74425a"))

# A demó vége: a sötétben két fény ég, a telefon és Bluem gépe, rajta egy félbehagyott rajz. A játékos dönti el, melyikhez nyúl; egyikhez sem kötelező.
const TEL := Vector2(296, 115)                      # a telefon bal felső sarka a párnán; ebből számol a rajz, a jelző és a találat is
const TEL_HELY := Rect2(TEL - Vector2(17, 19), Vector2(40, 36))
var _feny_sel := -1          # 0: a gép, 1: a telefon
var _feny_kesz := false
var _telki := 0.0            # elalszik a kijelző
var _nyulka := 0.0           # Bluem karja a takaró alól
var _fordit := false         # lefelé fordítva
func _ketfeny() -> void:
	await get_tree().create_timer(1.6, false).timeout
	bemenet = _fenyre
	# ha a két fény egyikéhez ér, újraindul a várakozás; a sötétben keresgélés nem tolja ki
	var var_ido := 0.0
	var volt := -1
	while not _feny_kesz and (var_ido < 18.0 or not Beall.magatol_be):
		await get_tree().process_frame
		var_ido += get_process_delta_time()
		if _feny_sel != volt:
			volt = _feny_sel
			if volt >= 0:
				var_ido = 0.0
	bemenet = Callable()
	if not _feny_kesz or _feny_sel < 0:      # egyikhez sem nyúl: a kijelző magától alszik el
		create_tween().tween_property(self, "_telki", 1.0, 0.25)
		await get_tree().create_timer(2.6, false).timeout
		return
	if _feny_sel == 1:
		await Snitt.fut(self, "telefon_t", 2.6, true)
	if _feny_sel == 1:      # odanyúl, és lefelé fordítja; kétszer látta már ezt a mozdulatot, a kantinban a sajátján, a kanapénál Terrence-én
		kovet = null
		ugrik(kamera, kamera.zoom.x * 2.0, Vector2(312, 104), 1.2)
		await get_tree().create_timer(1.4, false).timeout
		await create_tween().tween_property(self, "_nyulka", 1.0, 0.9).set_trans(Tween.TRANS_SINE).finished
		await get_tree().create_timer(0.9, false).timeout
		_fordit = true
		_telki = 0.0
		Beall.hang("koppan", -16.0, 1.5)
		await get_tree().create_timer(1.0, false).timeout
		await create_tween().tween_property(self, "_nyulka", 0.0, 1.1).set_trans(Tween.TRANS_SINE).finished
		await get_tree().create_timer(2.2, false).timeout
	else:
		Beall.hang("dobban", -22.0, 1.1)
		await _ejjelrajz()

func _fenyre(e: InputEvent) -> void:
	if e.is_action_pressed("balra") or e.is_action_pressed("le"):
		_feny_sel = 0
	elif e.is_action_pressed("jobbra") or e.is_action_pressed("fel"):
		_feny_sel = 1
	elif e is InputEventMouse:
		_feny_sel = 0 if Rect2(4, 160, 66, 60).has_point(e.position) else 1 if TEL_HELY.has_point(e.position) else -1
	var katt: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if _feny_sel >= 0 and (katt or e.is_action_pressed("ok")):
		_feny_kesz = true
	elif e.is_action_pressed("megse") or e.is_action_pressed("vissza") or (katt and Rect2(320, 98, 40, 30).has_point(e.position)):      # a paplanra: egyik sem, alszik tovább
		_feny_sel = -1
		_feny_kesz = true

# Ugyanaz a kép, amit gyerekkorában kezdett (gep.gd); addig rajzol, amíg akar, és ez kerül a képeslapra.
func _ejjelrajz() -> void:
	var lap := Rajz.uj(ui, 18, func(r: Rajz):
		r.p(0, 0, 480, 270, Color("0b0a14"))
		Ragyogas.fenyfolt(r, Vector2(240, 120), 460, 300, Color(0.5, 0.62, 0.9, 0.2))
		r.p(112, 26, 256, 168, Color("16121a"))
		r.p(112, 26, 256, 1, Color("52628a"))
		r.p(112, 194, 256, 4, Color("2a2c3c"))
		r.p(98, 198, 284, 5, Color("38333f"))
		r.p(98, 198, 284, 1, Color("675d86"))
		r.p(354, 185, 6, 5, Color("e0a83c")))
	var prog := RajzProg.new()
	prog.cim = ""
	prog.position = Vector2(120, 32)
	if Beall.rajz.size() == RajzProg.W * RajzProg.H:
		prog.kep = Beall.rajz.duplicate()
	lap.add_child(prog)
	lap.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(lap, "modulate:a", 1.0, 0.9)
	await tw.finished
	sugo("sug_ejrajz")
	var ki := {"b": false}
	bemenet = func(e: InputEvent):
		if e.is_action_pressed("megse") or e.is_action_pressed("vissza") or (e is InputEventMouseButton and e.pressed and Rect2(342, 178, 30, 24).has_point(e.position)):
			ki.b = true
	while not ki.b and not Beall.elakadt(180.0):      # rajzolás közben gondolkodni is szabad
		if Input.is_action_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			Beall.tetlen = 0.0      # hosszan húzott vonal közben se lépjen tovább
		await get_tree().process_frame
	bemenet = Callable()
	sugo("")
	if prog.huzott > 0:
		Beall.rajz = prog.kep.duplicate()
	await var_(1.4)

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
	_uresre_nez(dt)
	if not _repul.is_empty():
		_repul.t = minf(1.0, _repul.t + dt * 0.45)
	_sziget(dt)
	_zajong(dt)
	_szamol(dt)
	if _mashol > 0.0:
		_mashol -= dt
		if _mashol <= 0.0:      # megint a szoba
			Beall.hatterhang("eso", -26.0)
	if _csenget > 0.0 and not _gangon and not _fules and jatekos != null and not _foglalt and _lepcso < 0:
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
const KM := Vector2(60, 36)
const KEPHELY := Vector2(296, 39)      # a saját rajza az ágyuk fölött, az olvasólámpa fényében; a lámpa elé nem lóghat (8. kör)
func _rajzat() -> void:
	bluem.flip_h = false
	_rajzt = 0.0
	for i in 16:
		var n: int = [0, 4, 7, 4, 9, 7, 4, 2, 0, 4, 7, 12, 11, 7, 9, 12][i]
		Beall.hang("ding", -18.0, 0.6 * pow(2.0, n / 12.0))
		await get_tree().create_timer(0.24, false).timeout
	await var_(0.8)

func _emlekek(r: Rajz) -> void:
	# Terrence képernyőtervei a gép fölött: háromszor ugyanaz, a gomb kékje más, és egyre lejjebb csúszik (Virág, 2026-12-28)
	for i in 3:
		var x := 16.0 + i * 15.0
		var y: float = 148.0 + [0.0, 1.0, 0.0][i]
		r.p(x + 1, y + 1, 12, 19, Color(0.03, 0.08, 0.07, 0.45))
		r.p(x, y, 12, 19, Color("ece6da"))
		r.p(x + 1, y + 1, 10, 2, Color("b2b2bc"))
		r.p(x + 2, y + 5, 8, 4, Color("d0cabc"))
		r.p(x + 2, y + 10, 6, 1, Color("b8b0a0"))
		r.p(x + 3, y + 12 + i * 2, 6, 2, Color(["3e6cae", "4a82c4", "2f5a9a"][i]))
		r.p(x + 4, y - 1, 4, 2, Color("e8c96a"))
	r.p(38, 159, 5, 1, Color("c23446"))
	r.p(37, 158, 1, 1, Color("c23446"))
	if Beall.rajza == 2:
		_rajzt += r.dt
		var e := minf(1.0, _rajzt / 1.5) * clampf((14.0 - _rajzt) / 6.0, 0.0, 1.0)
		if e > 0.0:
			Ragyogas.fenyfolt(r, KEPHELY + KM / 2.0, 130, 96, Color(1.0, 0.84, 0.56, 0.42 * e))
			Ragyogas.fenyfolt(r, bluem.position + Vector2(0, -34), 90, 110, Color(1.0, 0.84, 0.56, 0.4 * e))
		RajzProg.falra(r, KEPHELY)
		if e > 0.0:
			for i in 5:
				var u := fposmod(_rajzt * 0.5 + i * 0.37, 1.0)
				Ragyogas.csillan(r, KEPHELY + Vector2(7 + (i * 23) % 52, 34 - u * 40.0), u, Color(1.0, 0.96, 0.8, 0.9 * e))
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
	_holmik(r)
	_szekreny_rajz(r)
	_hifi_rajz(r)
	_teas_rajz(r)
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
			r.draw_texture_rect_region(T, Rect2(296, 102 - _raz(), 60, 24), Rect2(280, 96, 60, 24))
		else:
			r.draw_texture_rect_region(T, Rect2(296, 108, 60, 18), Rect2(216, 102, 60, 18))

func _elol(r: Rajz) -> void:
	for d in _dob:
		if not d.nyit:
			r.draw_texture_rect_region(T, Rect2(d.x - 20, d.y - 40, 40, 40), Rect2(d.k * 40, 0, 40, 40), _fenyben(Vector2(d.x, d.y - 12)))
			var fe: float = [0.5, 0.26, 0.1, 0.0][mini(_bontva, 3)]      # ami a fedél alól kiszűrődik: dobozról dobozra kevesebb
			if fe > 0.0 and demo:
				Ragyogas.fenyfolt(r, Vector2(d.x, d.y - 20), 46, 34, Color(1.0, 0.86, 0.55, fe * (0.8 + 0.2 * sin(_t * 1.7))))
	_laptop_rajz(r)
	# a korlátok a galérián járó Bluem előtt
	for x in [14, 26, 38, 50, 62, 74]:
		r.draw_texture_rect_region(KEP, Rect2(x, 110, 1, 18), Rect2(x, 110, 1, 18))
	r.draw_texture_rect_region(KEP, Rect2(10, 109, 78, 2), Rect2(10, 109, 78, 2))
	for x in [294, 306, 318, 330, 342, 354, 366, 378, 390, 402]:
		r.draw_texture_rect_region(KEP, Rect2(x, 108, 1, 20), Rect2(x, 108, 1, 20))
	r.draw_texture_rect_region(KEP, Rect2(291, 107, 113, 2), Rect2(291, 107, 113, 2))
	if _teanal == 1:
		_bogret(r, (bluem.position + Vector2(-11, -38)).round())
	if demo and not _tanyer and _megerkezett:      # a vacsorája a helyén vár, és gőzölög
		r.draw_texture_rect_region(T, Rect2(192, 214, 26, 9), Rect2(440, 14, 28, 9))
		for i in 3:
			var u := fposmod(_t * 0.5 + i / 3.0, 1.0)
			r.p(202 + i * 3 + roundf(sin(_t * 1.7 + i * 2.0) * 1.5), roundf(212 - u * 14.0), 1, 3, Color(1, 1, 1, 0.5 * (1.0 - u)))
	if _tanyer and not _gepez:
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

# A gyerekszoba égősora: ha ott legalább két gondolata végigment, itt is ég, és amikor Bluem hazaér, sorban gyúl ki (szobam.gd, _fuzer_rajz).
var _fuzt := 0.0
func _fuzer_fenye(r: Rajz) -> void:
	if not demo or _gangon:
		return
	_fuzt = clampf(_fuzt + (r.dt * 0.45 if _fuzer else -r.dt * 3.0), 0.0, 1.0)
	if _fuzt <= 0.0:
		return
	for i in 9:
		var e := clampf(_fuzt * 9.0 - i, 0.0, 1.0)
		var p := Vector2(12 + i * 9, 42 + roundf(sin(i / 8.0 * 3.14) * 5))
		r.p(p.x, p.y, 2, 2, Color(1.0, 0.89, 0.63, e))
		if i > 0:      # a fal szélén nem szivárog át a téglára
			Ragyogas.fenyfolt(r, p + Vector2(1, 2), 24 if i == 1 else 34, 30, Color(1.0, 0.75, 0.4, 0.3 * e))

func _fent(r: Rajz) -> void:
	_fuzer_fenye(r)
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
				r.draw_texture_rect_region(T, Rect2(296, 102 - _raz(), 60, 24), Rect2(280, 96, 60, 24), Color(0.62, 0.6, 0.82, minf(_sotet, 0.8)))
				for x in [306, 318, 330, 342, 354]:
					r.p(x, 109, 1, 17, Color("241c26"))
				r.p(296, 107, 60, 2, Color("2a2028"))
			if demo and _ketten:
				_fules_esik(r)
			if 19 in _kint and not demo:      # a demó végén csak a két választható fény ég
				for k in 3:
					Kocka.kor(r, Vector2(226, 232), 34.0 - k * 9.0, Color(1.0, 0.95, 0.7, 0.07 * _sotet))
				_db(r, 19, HOLMI[19][1])
			if 8 in _kint:
				for i in 34:
					r.p(290 + (i * 37) % 112, 34 + (i * 23) % 70, 1, 1, Color(0.95, 0.92, 0.7, _sotet * (0.5 + 0.3 * sin(_t + i))))
		else:
			r.p(0, 0, 480, 270, s)
	if demo and _agyban and _sotet > 0.5:      # a gépe is ég, rajta a félkész kép
		r.p(21, 179, 20, 12, Color("2b2d41"))
		if Beall.rajz.size() == RajzProg.W * RajzProg.H:
			for y in 10:
				for x in 18:
					r.p(22 + x, 180 + y, 1, 1, RajzProg.SZINEK[Beall.rajz[(y * 3 + 1) * RajzProg.W + x * 3 + 1]])
		else:
			r.p(22, 180, 18, 10, Color("16122c"))
			if fposmod(_t, 1.0) < 0.6:
				r.p(30, 184, 2, 2, Color("eef2ee"))
		Ragyogas.fenyfolt(r, Vector2(31, 188), 100, 84, Color(0.66, 0.74, 1.0, 0.3))
		if bemenet.is_valid():
			Jelzo.pont(r, Vector2(31, 172), _feny_sel == 0, 1.0, _t, true)
			Jelzo.pont(r, TEL + Vector2(3, -8), _feny_sel == 1, 1.0, _t)
	if _ejjel >= 0.0:      # a párna mellett, a sötétben
		_ejjel += r.dt
		var e := minf(1.0, _ejjel * 4.0) * (1.0 - _telki)
		# a párna sarkán, Bluem feje előtt, a korlát mögött
		r.p(TEL.x, TEL.y, 7, 5, Color("9a5a30"))
		if _fordit:      # csak a széle alól szivárog
			e *= 0.22
			r.p(TEL.x, TEL.y, 7, 1, Color("2c2834"))
			r.p(TEL.x, TEL.y + 5, 7, 1, Color(Color("cfe6f4"), e * 2.0))
		else:
			r.p(TEL.x + 1, TEL.y + 1, 5, 3, Color(Color("cfe6f4"), e))
		if _nyulka > 0.0:      # a takaró alól
			var kx := roundf(lerpf(313.0, 301.0, _nyulka))
			r.p(kx + 4, 116, 317 - kx - 4, 4, Color("3a3a5a"))
			r.p(kx + 4, 116, 317 - kx - 4, 1, Color("5c6488"))
			r.p(kx, 116, 4, 4, Color("8d6c78"))
			r.p(kx, 116, 4, 1, Color("b8a0a8"))
			r.p(kx - 1, 117, 1, 2, Color("8d6c78"))
		for x in [294, 306, 318]:
			r.p(x, 109, 1, 13, Color("241c26"))
		Ragyogas.fenyfolt(r, Vector2(299, 111), 120, 84, Color(0.62, 0.82, 1.0, 0.34 * e))
		Ragyogas.fenyfolt(r, Vector2(299, 117), 30, 24, Color(0.8, 0.92, 1.0, 0.4 * e))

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
	_helyek()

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

# --- a lakás zenéje, Bluem hangjai, Terrence játéka (Virág, 2026-12-30) ---
# A szekrény mellett álló hangfalból triphop vagy progmetál szól. Hogy melyik kié, nem derül ki.
const SZAMOK := ["lakas_triphop", "lakas_progmetal"]
var _szam := 0               # 2: ki van kapcsolva
var _szolnak: Array = []
var _probalt := false
var _gepez := false
var _elnemul := 0.0
var _zugas: AudioStreamPlayer
func _szamol(dt: float) -> void:
	if _szolnak.is_empty():
		for n in SZAMOK:
			_szolnak.append(Beall.zene(self, n, -60.0, true))
	_elnemul = maxf(0.0, _elnemul - dt)
	var cel := -21.0
	if AutosJatek.most or _fules or _agyban or _mashol > 0.0 or _elnemul > 0.0:
		cel = -60.0
	elif _gangon:      # az ajtón át
		cel = -34.0
	elif _zaj and _zaj.playing:
		cel = -31.0
	elif _foglalt or _szint:
		cel = -26.0
	for i in 2:
		_szolnak[i].volume_db = move_toward(_szolnak[i].volume_db, cel if i == _szam else -60.0, dt * 26.0)
	_belekever()

# Amiket Bluem a gépén próbálgatott, azok a triphopba kerülnek: ütemenként egy, a dob közé. Hogy ki tette bele, nem derül ki.
const UTEM := [[10], [6, 14], [3], [7, 11, 14]]
var _tizenhatod := -1
func _belekever() -> void:
	if HangProba.probalta.is_empty() or HangProba.most or _szam != 0 or _szolnak[0].volume_db < -45.0:
		_tizenhatod = -1
		return
	var n := int(_szolnak[0].get_playback_position() / 0.1875)
	if n == _tizenhatod:
		return
	_tizenhatod = n
	var u := n / 16
	if u % 8 == 7 or not n % 16 in UTEM[u % 4]:
		return
	var h: Array = HangProba.probalta[u % HangProba.probalta.size()]
	var p := AudioStreamPlayer.new()
	p.stream = Beall.hangja(h[0])
	p.volume_db = _szolnak[0].volume_db + h[2] + 3.0
	p.pitch_scale = [1.0, 0.75, 1.0, 1.5][u % 4] if not str(h[0]).begins_with("sz_") else 1.0
	add_child(p)
	p.play()
	var t := p.create_tween()
	t.tween_interval(0.5 if not str(h[0]).begins_with("sz_") else 1.4)
	t.tween_property(p, "volume_db", -60.0, 0.3)
	t.tween_callback(p.queue_free)

func _hifi() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.3)
	Beall.hang("kattan", -14.0, 1.3)
	_szam = (_szam + 1) % 3
	if _szam < 2:
		_szolnak[_szam].play(0.0 if _szam == 0 else 17.5)      # a metálból a riff előtt száll be
	await var_(0.4)
	allj(bluem)

func _hifi_rajz(r: Rajz) -> void:
	r.p(87, 213, 14, 27, Color("4a2f2c"))
	r.p(87, 213, 14, 1, Color("7a5044"))
	r.p(87, 214, 1, 26, Color("64403a"))
	r.p(89, 216, 10, 22, Color("241c28"))
	var l := 1.0 if _szam < 2 and _szolnak.size() and fposmod(_szolnak[_szam].get_playback_position(), [0.75, 0.42][_szam]) < 0.12 else 0.0
	for q in [[94.0, 220.0, 3.0], [94.0, 231.0, 4.0]]:
		Kocka.kor(r, Vector2(q[0], q[1]), q[2], Color("463c50"))
		Kocka.kor(r, Vector2(q[0], q[1]), q[2] - 2.0 + l * 0.6, Color("8a7c92"))
	r.p(97, 236, 1, 1, Color("ffb45a") if _szam < 2 else Color("4a3a3c"))

# Amit Bluem a gépén megszólaltat, arra a lakás felel: Terrence a papagájára, az eső anyu hangjára elhallgat, a morajlás pedig nem áll le vele.
func _hangra(nev: String) -> void:
	match nev:
		"sz_mi_1":
			await var_(1.7)
			Beall.szol(self, "sz_mi_2" + ("_en" if Beall.nyelv == "en" else ""), -13.0)
		"sz_h_1":
			_elnemul = 5.0
			Beall.hatterhang("eso", -50.0)
			await var_(4.5)
			Beall.hatterhang("eso", -26.0)
		"morajlas":
			_elnemul = 9.0
			if _zugas == null:
				_zugas = Beall.hurok(self, "morajlas")
				var t := _zugas.create_tween()
				t.tween_property(_zugas, "volume_db", -22.0, 3.0)
				t.tween_interval(6.0)
				t.tween_property(_zugas, "volume_db", -60.0, 5.0)
				t.tween_callback(func():
					_zugas.queue_free()
					_zugas = null)

func _jatszik() -> void:
	bluem.visible = false
	_bl_ul = _ulo(("bluem_f%d" % Beall.fules) if _fules else "bluem_felnott", 203, 235, true)
	Beall.hang("dobban", -24.0, 1.3)
	await var_(0.9)
	_szam = await AutosJatek.fut(self, _szam % 2)      # amelyik adót hagyták, az szól tovább
	await var_(0.6)
	_bl_ul.queue_free()
	_bl_ul = null
	bluem.position.x = 214.0
	bluem.visible = true

func _laptop_rajz(r: Rajz) -> void:
	if not _gepez or not _teri.visible:
		return
	r.p(187, 213, 11, 1, Color("5a566e"))
	r.p(187, 214, 11, 1, Color("2b2938"))
	for i in 9:
		r.p(198 + i / 3, 213 - i, 1, 1, Color("2b2938"))
		if i > 0:
			r.p(197 + i / 3, 213 - i, 1, 1, Color("e8a06a") if i > 4 else Color("7a7296"))
	Ragyogas.fenyfolt(r, Vector2(190, 206), 34, 30, Color(1.0, 0.72, 0.5, 0.2 + 0.05 * sin(_t * 1.3)))

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if jatekos == null or _foglalt:
		return false
	if _cel >= 0.0:
		return true
	if _lepcso >= 0:
		_cel = LAB[_lepcso * 2 + (0 if _lepcso == 0 else 1)].x
		return true
	var h := _magacel()
	if h.is_empty():
		return false
	if bluem.position.x >= h.x0 and bluem.position.x <= h.x1:
		_hely(h)
	else:
		_celhely = h
		_cel = (h.x0 + h.x1) / 2.0
	return true

# este: föl a hálóba, az ágyon álló dobozt kibontja, lefekszik
func _magacel() -> Dictionary:
	if _gangon:
		return helyek[0] if not helyek.is_empty() else {}
	if _szint == 2:
		if demo and not _tanyer:
			return _keres_hely("_maszik")
		return _keres_hely("_agyhoz")
	if demo and not _tanyer and _szint == 0:
		return _keres_hely("_kanape")
	return _keres_hely("_maszik", _szint == 0)

func _keres_hely(nev: String, utolso := false) -> Dictionary:
	var jo := {}
	for h in helyek:
		if h.fn.get_method() == nev and (jo.is_empty() or utolso):
			jo = h
	return jo
