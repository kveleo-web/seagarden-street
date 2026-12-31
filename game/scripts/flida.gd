extends Jelenet
# FLIDA, Oberpullendorf, 1988 ősze, esős este. Az utcáról indulnak, és onnan lépnek be a kivilágított boltba.
# Amit Bluem megnéz, abból lesz egy szava (Szocetli); ezekből tudja másnap elmondani, mi történt.
# Vásárlók járnak a sorok közt, az ajtónál áll az őr. Anyu a krémes vitrinhez megy, és keresi a tesztert.
# A vitrinnél Bluem kézbe veheti a tégelyeket; egyiken sincs jelölve, melyik a kipróbálós.
# Amelyiket odaadja, azt csavarja le anyu, és jön az őr. A német mondatok halványak: Bluem nem érti őket.

var anyu: AnimatedSprite2D
var bluem: AnimatedSprite2D
var orseg: AnimatedSprite2D
const TALP := 212.0
const AJTO := 172.0
var _tabla: Tabla88
const KINT := Color(0.5, 0.52, 0.72)     # esős este az utcán
const BENT := Color(1.1, 1.06, 1.0)      # a bolt meleg fénye
# Odabent világos és nyugodt minden (Virág, 2026-12-27): a vevők egy-egy jó krémért jönnek, fizetnek, mennek; a csapot elzárják,
# az AKTION-kosárhoz nem nyúlnak. Senki nem magyarázza. Amikor az őr elindul, a fény visszahúzódik.
const PENZTAR := 232.0
const CSAP := 538.0
const TASKA := ["zzz", "z.z", "zzzzz", "zfffz", "zzzzz", "zzzzz", "zzzzz"]
var _vilagos: Sprite2D                    # flida_fenyes.png
var _fenyero := 0.0
var _nyugalom := 1.0
var _homaly: ShaderMaterial
var _csap := -1.0                         # mióta folyik a víz (-1: el van zárva)
var _viz: AudioStreamPlayer
var _pultos: AnimatedSprite2D
var _el := true
var cetli: Szocetli
var _allas := {"ido": 0.0}
var _alakok: Array = []
var _kiirt := ""
var _neon: Neon
var _cso: Villodzas
var _radio: AudioStreamPlayer      # a mennyezeti hangszóró: az utcára csak tompán szűrődik ki
var _bolt: AudioStreamPlayer
var _eso: AudioStreamPlayer        # csak odakint hallatszik

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/flida_este.png"))
	add_child(Hatas.uj("zapor", [Rect2(0, 0, 168, 206), Rect2(168, 0, 276, 88), Rect2(444, 0, 276, 88)], 150, [Color(0.62, 0.66, 0.9, 0.22), Color(0.75, 0.78, 0.95, 0.14)]))
	_vilagos = hatter(load("res://art/fejezet1/flida_fenyes.png"), 1, -9)
	_pultos = figura("flida_penz", 197, 207)
	_pultos.z_index = -4
	var pult := Sprite2D.new()      # a pult a pénztárosnő előtt
	pult.texture = load("res://art/fejezet1/flida_pult.png")
	pult.centered = false
	pult.position = Vector2(183, 162)
	pult.z_index = -3
	add_child(pult)
	orseg = figura("or", 258, TALP)
	orseg.set_meta("hang", -24.0)
	var va := figura("flida_nola", 401, TALP - 2)
	var vb := figura("flida_ur", 470, TALP + 1, true)
	var vc := figura("flida_voros", 429, TALP - 2, true)
	Cselekves.ad(self, _pultos, "flida_penz_huz")
	Cselekves.ad(self, va, "flida_nola_valogat")
	Cselekves.ad(self, vb, "flida_ur_olvas")
	Cselekves.ad(self, vc, "flida_voros_szagol")
	anyu = figura("anyu", 92, TALP)
	bluem = figura("bluem", 66, TALP)
	bluem.z_index = 2
	_alakok = [orseg, va, vb, vc, _pultos, anyu, bluem]
	tukor(720.0, 213.0, 168.0)
	_neon = Neon.uj(Rect2(146, 49, 17, 79), Color("ff3d92"), 0.34)
	add_child(_neon)
	# a vitrin fölötti csövek: csak akkor hibásodnak meg, amikor az őr elindul
	_cso = Villodzas.uj([Rect2(530, 106, 60, 3), Rect2(616, 106, 60, 3)], Rect2(168, 88, 552, 182), 0.26)
	add_child(_cso)
	fenyforras([[Vector2(300, 108), 260.0, Color(1.0, 0.86, 0.66, 0.8)], [Vector2(620, 140), 240.0, Color(1.0, 0.72, 0.76, 0.8)], [Vector2(154, 90), 110.0, Color(1.0, 0.45, 0.7, 0.7)]])      # bolti csövek, rózsaszín vitrin, neoncégér
	_homaly = legkor({"feny": Vector2(440, 160), "sugar": Vector2(420, 190), "sotet": 0.4, "por": 0.5}, 720.0)
	legkor({"sotet": 0.0, "kod": Vector2(168, 212), "kod_ero": 0.8, "kod_szin": Color(0.46, 0.4, 0.66)}, 168.0, -8)
	cetli = Szocetli.new()
	ui.add_child(cetli)
	kamerat(1.0, 135.0, bluem, 720)
	Beall.hatterhang("", 0)      # nincs zúgás: csak a vásárlók és a rádió
	_radio = Beall.hurok(self, "flida_radio", 12.0)
	_bolt = Beall.hurok(self, "flida_bolt")
	_eso = Beall.hurok(self, "eso")
	hely(100, 160, func(): await _mondja("f_ablak"), false, true, Vector2(130, 112))
	hely(222, 254, func(): await _mondja("f_kosar"); _szo("w_kosar"), false, true, Vector2(238, 158))
	hely(262, 332, func(): await _polc(296, "f_c1", "f_polc1", "w_eper"), false, true, Vector2(296, 112))
	hely(358, 428, _duftnal, false, true, Vector2(393, 104))      # a mátrixtábla
	hely(454, 524, func(): await _polc(488, "f_c3", "f_polc3", "w_csillog"), false, true, Vector2(488, 112))
	for h in helyek:
		if h.fn != _duftnal:
			h["menet"] = true
	hely(545, 672, _vitrin, false, false, Vector2(632, 132))
	Rajz.uj(self, -3, _allvany)
	Mutatvany.flida(self)
	_tabla = Tabla88.new()
	_tabla.z_index = -5
	add_child(_tabla)
	diszlet(334, 356, _kosarban, Rect2(334, 166, 22, 42), Vector2(344, 166))
	diszlet(526, 546, _csapot, Rect2(530, 124, 18, 82), Vector2(539, 152))
	_viz = Beall.hurok(self, "eso")
	_viz.pitch_scale = 2.1
	Rajz.uj(self, -2, _vizsugar)
	_duft()
	_vasarlo(va, 1, [604.0], 16.0)
	_vasarlo(vc, 1, [470.0], 27.0)
	_vasarlo(vb, 2, [500.0, 566.0], 5.0)
	_or_all()
	_indul()

# A mátrixtábla (tabla88.gd): krémreklám, amelyből lassan két nő beszélgetése lesz: szelektív, magyar szomszédok, drága autó. Bluem úgysem érti.
# Akkor indul, amikor beér; ha később nézi meg, elölről kezdi.
var _nok: AudioStreamPlayer
func _duft() -> void:
	await var_(1.0)
	while _el and bluem.position.x < 214.0:
		await get_tree().process_frame
	if _el and not _tabla.fut:
		_reklam()

func _reklam() -> void:
	_tabla.indul()
	_nok = Beall.szol(self, "flida_duft", -30.0)
	while _el and _tabla.fut:
		var kozel := 1.0 if _nezi else 1.0 - clampf((absf(bluem.position.x - 393.0) - 30.0) / 260.0, 0.0, 1.0)
		_nokozel = kozel
		if is_instance_valid(_nok):
			_nok.volume_db = lerpf(_nok.volume_db, lerpf(-23.0, -3.0, kozel), 0.1)
		await get_tree().process_frame
	_nokozel = 0.0
	if is_instance_valid(_nok) and _tabla.fut:      # megjött az őr: a tábla visszaáll a névre
		_tabla.fut = false
		create_tween().tween_property(_nok, "volume_db", -60.0, 0.5)

var _nezi := false
func _duftnal() -> void:
	_nezi = true
	if not _tabla.fut:
		_reklam()
	await _tabla.kozel(self)
	_nezi = false
	if _el:
		await _mondja("f_polc2")
		_szo("w_virag")

var _nokozel := 0.0

# Egy vevő: odamegy, levesz egy tégelyt, fizet, és a kis papírzacskóval, esernyő alatt hazamegy. Később jön a következő.
func _vasarlo(f: AnimatedSprite2D, hang: int, polcok: Array, kesik: float) -> void:
	var d := {"f": f, "kez": "", "szin": [Color("d8456a"), Color("e0a83c"), Color("4aa4aa")][int(kesik) % 3]}
	Rajz.uj(self, 1, _keznel, d)
	while _el and is_instance_valid(f):
		await var_(kesik)
		if not _el:
			return
		await _setal_be(f, polcok.pick_random())
		if not _el:
			return
		f.flip_h = false
		await var_(1.6)
		if not _el:
			return
		f.play("nyul")
		await var_(0.9)
		d.kez = "tegely"
		allj(f)
		await var_(1.4)
		await _setal_be(f, PENZTAR)
		if not _el:
			return
		f.flip_h = true
		_pultos.flip_h = false
		d.kez = ""
		Beall.szol(self, "flida_penz%d" % hang, lerpf(-34.0, -7.0, _fenyero))
		await var_(1.6)
		_pultos.play("nyul")
		await var_(1.2)
		d.kez = "taska"
		allj(_pultos)
		await var_(maxf(0.0, Beall.hossz("flida_penz%d" % hang) - 2.8))
		if not _el:
			return
		await setal(f, -40.0, 24.0, false)
		d.kez = ""
		kesik = randf_range(7.0, 14.0)

# menet közben, ha folyik a csap, valamelyikük elzárja; szó nélkül
func _setal_be(f: AnimatedSprite2D, x: float) -> void:
	if _csap > 1.0 and _el:
		_csap = 0.01      # más már nem indul érte
		await setal(f, CSAP - 7.0, 30.0, false)
		if not _el:
			return
		f.flip_h = false
		f.play("nyul")
		await var_(0.6)
		if _csap >= 0.0:
			Beall.hang("kattan", -14.0, 1.5)
		_csap = -1.0
		await var_(0.6)
		allj(f)
	if _el:
		await setal(f, x, 24.0, false)

func _csapot() -> void:
	bluem.play("nyul")
	await var_(0.4)
	Beall.hang("kattan", -10.0, 1.3)
	_csap = -1.0 if _csap >= 0.0 else 1.1
	await var_(0.4)
	allj(bluem)

func _vizsugar(n: Rajz) -> void:
	if _csap < 0.0:
		return
	n.p(534, 161, 1, 6, Color("d8f0f4"))
	n.p(533 + int(n.t * 14.0) % 3, 166, 2, 1, Color("f4ffff"))

func _kosarban() -> void:
	bluem.play("nyul")
	await var_(0.4)
	for i in 3:
		Beall.hang("kattan", -16.0, randf_range(1.6, 2.4))
		Mutatvany.szor(self, 3, 5, Rect2(338, 180, 13, 4), Vector2(-22, 22), Vector2(-52, -26), 190.0, 0.6, [Color("dc5660"), Color("e0c040"), Color("4aa4aa"), Color("7ab050")], 206.0)
		await var_(0.22)
	allj(bluem)

# ami a kezükben van, és odakint az esernyő
func _keznel(n: Rajz) -> void:
	var f: AnimatedSprite2D = n.d.f
	if not is_instance_valid(f):
		return
	var ir := -1.0 if f.flip_h else 1.0
	var x := roundf(f.position.x)
	var y := roundf(f.position.y)
	if n.d.kez == "tegely":
		n.p(x + ir * 7.0 - 2.0, y - 27.0, 5, 4, Color("f6f0e0"))
		n.p(x + ir * 7.0 - 2.0, y - 29.0, 5, 2, Color("c23446"))
	elif n.d.kez == "taska":
		n.minta(TASKA, Vector2(x + ir * 5.0 - 2.0, y - 21.0), {"z": Color("f4e4c4"), "f": Color("a8386e")})
	if f.position.x < AJTO - 4.0:      # kinyitja az ernyőt
		var e: Color = n.d.szin
		n.p(x + ir * 4.0, y - 57.0, 1, 30, Color("3a3040"))
		for k in 7:
			var fel := [4, 8, 11, 13, 14, 15, 15][k] as int
			n.p(x + ir * 4.0 - fel, y - 64.0 + k, fel * 2 + 1, 1, e.lightened(0.18) if k < 2 else e)
		for k in 3:
			n.p(x + ir * 4.0 - 10 + k * 10, y - 57.0, 1, 1, e.darkened(0.3))

# az őr az ajtónál áll, néha körbenéz
func _or_all() -> void:
	while _el and not _kiser and is_instance_valid(orseg) and orseg.position.x < 262:
		await var_(randf_range(2.5, 5.0))
		if _el and not _kiser and orseg.position.x < 262:
			orseg.flip_h = not orseg.flip_h

# --- megkérdezi (Virág, 2026-12-29: hadd tapasztalja meg, milyen ügyesnek lenni) ---
# Az őr nem mord és nem kedves: megmutatja. Dicséret nincs, a krém a dolog vége.
var _orhely := {}
var _kiser := false
const TESZTER := 700.0
var _nala := 0      # 1: Bluemnél van a teszter
func _orhoz() -> void:
	_kiser = true
	helyek.erase(_orhely)
	elenged()
	sugo("")
	_kiirt = ""
	allj(orseg)
	var bal := bluem.position.x < orseg.position.x
	await setal(bluem, orseg.position.x + (-26.0 if bal else 26.0), 44)
	bluem.flip_h = not bal
	orseg.flip_h = bal
	bluem.play("nyul")      # a kézfején mutatja
	await mond(bluem, "f_k1", {"auto": 1.6})
	allj(bluem)
	orseg.flip_h = false
	orseg.play("nyul")
	await mond(orseg, "f_o3", {"idegen": true})
	allj(orseg)
	helyek.clear()
	hely(684, 712, func(): _elveszi(), false, false, Vector2(TESZTER, 158))
	iranyit(bluem, 16, 706, 44)
	kovet = bluem
	while orseg.position.x < TESZTER - 34.0:      # megvárja, ha lemarad
		if bluem.position.x > orseg.position.x - 62.0:
			await setal(orseg, minf(TESZTER - 34.0, orseg.position.x + 40.0), 34)
		else:
			allj(orseg)
			orseg.flip_h = true
			await get_tree().process_frame
	allj(orseg)
	orseg.flip_h = false

func _magatol_talal() -> void:      # magától is megtalálhatja
	_kiser = true
	await _elveszi(true)

func _elveszi(maga := false) -> void:
	helyek.clear()
	elenged()
	sugo("")
	await setal(bluem, TESZTER - 11.0, 40)
	bluem.flip_h = false
	bluem.play("nyul")
	await Snitt.fut(self, "teszter", 2.4)
	Beall.hang("tegely_ra", -12.0, 1.1)
	allj(bluem)
	_nala = 1
	if maga:
		await _mondja("f_k5")
	Rajz.uj(self, 3, func(r: Rajz):
		if _nala == 1:
			var ir := -1.0 if bluem.flip_h else 1.0
			r.p(bluem.position.x + ir * 7.0 - 2.0, bluem.position.y - 20.0, 5, 4, Color("35687e"))
			r.p(bluem.position.x + ir * 7.0 - 2.0, bluem.position.y - 21.0, 5, 1, Color("fbf4e2")))
	hely(570, 640, func(): _odaer.emit(), true, true, Vector2(604, 132))
	helyek[-1].fo = true
	anyu.flip_h = false
	iranyit(bluem, 560, 706, 44)
	await _odaer
	elenged()
	helyek.clear()
	_el = false
	await setal(bluem, anyu.position.x + 22.0, 40)
	bluem.flip_h = true
	anyu.flip_h = false
	await mond(anyu, "f_k2")
	await mond(bluem, "f_k6" if maga else "f_k3")
	_nala = 0
	anyu.play("nyul")
	Beall.hang("krem", -10.0)
	await var_(1.4)
	await mond(anyu, "f_k4")
	bluem.play("nyul")
	Beall.hang("krem", -14.0, 1.15)
	await var_(1.8)
	allj(bluem)
	allj(anyu)
	if not maga:      # az őr visszasétál a helyére; elmenőben Bluemre néz
		await setal(orseg, 560.0, 34)
		orseg.flip_h = false
		await var_(0.9)
		setal(orseg, 420.0, 34)
	await var_(1.4)
	Beall.ugyes = true
	vege.emit(cetli.szavak)
signal _odaer

# a teszterek kis asztala a vitrin végén; a tábláját Bluem még nem tudja elolvasni
func _allvany(r: Rajz) -> void:
	r.p(700, 184, 3, 27, Color("7a4a34"))
	r.p(694, 210, 15, 2, Color("5a3426"))
	r.p(688, 182, 27, 3, Color("a5683a"))
	r.p(688, 182, 27, 1, Color("d89a62"))
	for i in 3:
		if i == 1 and _nala > 0:
			continue
		r.p(690 + i * 8, 178, 6, 4, Color(["ece8dc", "35687e", "c23446"][i]))
		r.p(690 + i * 8, 177, 6, 1, Color(["f4c8c8", "fbf4e2", "f6e8c4"][i]))
	r.p(694, 167, 15, 7, Color("f4ecd8"))
	r.p(696, 169, 11, 1, Color("a83468"))
	r.p(696, 171, 8, 1, Color("c8b490"))
	r.p(701, 174, 1, 3, Color("c8b490"))

func _szo(k: String) -> void:
	cetli.ad(k, fej(bluem) + Vector2(-20, -16))

func _process(delta: float) -> void:
	super._process(delta)
	if bluem and _radio:
		var bent := smoothstep(110.0, 230.0, bluem.position.x)
		_radio.volume_db = lerpf(_radio.volume_db, lerpf(-27.0, -7.0 - 6.0 * _nokozel, bent), minf(1.0, delta * 3.0))
		_bolt.volume_db = lerpf(_bolt.volume_db, lerpf(-44.0, -11.0, bent), minf(1.0, delta * 3.0))
		_fenyero = lerpf(_fenyero, lerpf(0.3, 1.0, bent) * _nyugalom, minf(1.0, delta * 2.0))
		_vilagos.modulate.a = _fenyero
		_homaly.set_shader_parameter("sotet", lerpf(0.4, 0.04, _fenyero))
		_viz.volume_db = lerpf(_viz.volume_db, -19.0 if _csap >= 0.0 else -60.0, minf(1.0, delta * 12.0))
		if _csap > 1.0:
			_csap += delta
		_eso.volume_db = lerpf(_eso.volume_db, lerpf(-24.0, -52.0, bent), minf(1.0, delta * 3.0))
	if bluem == null:
		return
	_figy = move_toward(_figy, 1.0 if _figyel else 0.0, delta * 1.6)
	if _figy > 0.0:
		_radio.volume_db -= 14.0 * _figy * minf(1.0, delta * 6.0)
		_bolt.volume_db -= 12.0 * _figy * minf(1.0, delta * 6.0)
		if is_instance_valid(_nok):
			_nok.volume_db -= 16.0 * _figy * minf(1.0, delta * 6.0)
	# kint hideg, bent meleg a fény: az ajtóban vált át
	for f in _alakok:
		f.modulate = KINT.lerp(BENT, smoothstep(AJTO - 26.0, AJTO + 14.0, f.position.x))
		if f.position.x < AJTO:
			f.modulate = f.modulate.lerp(Color(1.0, 0.56, 0.8), _neon.hat(f.position.x) * 0.6)
	if _figy > 0.0:
		for f in _alakok:
			if f != anyu and f != bluem and f != orseg:
				f.modulate = f.modulate.lerp(Color(0.42, 0.36, 0.52), _figy * 0.75)
	_megnez()
	_kovet_or(delta)

# csak ott jelenik meg a súgó, ahol tényleg van mit megnézni
func _megnez() -> void:
	if jatekos == null or _foglalt:
		return
	var k := "sug_seta" if bluem.position.x < 90 else ""
	for h in helyek:
		if not (h.egyszer and h.volt) and not (h.apro and h.x0 < 0.0) and bluem.position.x >= h.x0 and bluem.position.x <= h.x1:
			k = "sug_megnez"
	if k != _kiirt:
		_kiirt = k
		sugo(k)

# az őr a boltban is elindul Bluemék után, de tartja a távolságot; ha Bluem felé fordul, megáll
func _kovet_or(delta: float) -> void:
	if _orhely:
		var ox := orseg.position.x
		_orhely.x0 = ox - 15.0
		_orhely.x1 = ox + 15.0
		_orhely.jel = Vector2(ox, 142)
	if not _el or _kiser:
		return
	var megy := bluem.position.x > 330.0 and orseg.position.x < minf(bluem.position.x - 110.0, 480.0) and not bluem.flip_h
	if megy:
		orseg.position.x += 30.0 * delta
		orseg.flip_h = false
		if orseg.animation != "walk":
			orseg.play("walk")
	elif orseg.animation == "walk":
		allj(orseg)

func _polc(x: float, cimke: String, mondat: String, szo: String) -> void:
	await mond(null, cimke, {"tabla": true, "hol": kepernyo(Vector2(x, 128)), "auto": 1.6, "vazlat": false})
	if not _el:
		return
	await _mondja(mondat)
	_szo(szo)

func _mondja(k: String) -> void:      # menet közben, magában
	await mond(bluem, k, {"auto": 1.4, "vele": bluem})

var _figyel := false
var _figy := 0.0
func _indul() -> void:
	await var_(0.6)
	iranyit(bluem, 16, 706, 44)
	await setal(anyu, 600, 48)
	anyu.flip_h = false
	# Anyu csak akkor kér, amikor Bluem már látja (Virág, 2026-12-30: mennyire tiszta, hogy anyu akar valamit). Addig szólongatja.
	var var_ := 0.0
	while _el and (bluem.position.x < 430.0 or _foglalt):
		await get_tree().process_frame
		var_ += get_process_delta_time()
		if var_ > 11.0 and not _foglalt:
			var_ = 0.0
			mond(anyu, "f_hivas", {"auto": 1.8})
	if not _el:
		return
	elenged()
	allj(bluem)
	bluem.flip_h = false
	_figyel = true      # a bolt elcsendesedik, a többiek félhomályba kerülnek; anyu, Bluem és az őr nem
	anyu.flip_h = true
	await mond(anyu, "f_a1", {"auto": 1.8})
	anyu.flip_h = false
	anyu.play("nyul")      # sorra megfogdossa a tégelyeket
	Beall.hang("tegely_ra", -16.0, 1.0)
	await mond(anyu, "f_a1b", {"auto": 2.4})
	allj(anyu)
	anyu.flip_h = true
	iranyit(bluem, 16, 706, 44)
	if _el and not Beall.orarc:      # nem látta az arcát: az őr eszébe sem jut. Megkérdezni így is lehet, csak semmi nem szól róla (Virág, 2026-12-31: nehéz, de megtalálható)
		_figyel = false
		anyu.flip_h = false
	var kerdezne := false
	if _el and jatekos and Beall.orarc:      # a kocsiablakon át látta, hogy ember; most két gondolata van
		elenged()
		var mit: int = await Ketto.valaszt(self, ["v_keres", "v_megkerdez"])
		_figyel = false
		anyu.flip_h = false
		if mit == 1:
			kerdezne = true      # de odamenni neki kell: az őr mögötte jár, és megáll, ha Bluem felé fordul
		iranyit(bluem, 16, 706, 44)
	if _el:      # innentől meg lehet kérdezni az őrt; vele együtt mozog (_kovet_or). A teszterek asztalát senki nem említi.
		hely(250, 270, func(): _orhoz(), false, false, Vector2(258, 140))
		_orhely = helyek[-1]
		_orhely.fo = kerdezne
		rejtett(684, 712, func(): _magatol_talal(), Rect2(688, 166, 30, 46))
	await var_(16.0)
	if _el and not _kiser and jatekos and bluem.position.x < 480:
		mond(anyu, "f_hivas", {"auto": 1.8})

func _vitrin() -> void:
	elenged()
	sugo("")
	_kiirt = ""
	await setal(bluem, 580, 40)
	bluem.flip_h = false
	var i: int = await Vitrin.nyit(self, cetli, _allas)
	orseg.position.x = maxf(orseg.position.x, lerpf(258.0, 536.0, Vitrin.messze(_allas.ido)))      # ameddig az üvegben eljutott, ott van a boltban is
	if i == -1:
		iranyit(bluem, 16, 706, 44)
		return
	if i == -3:
		_orhoz()      # nem várjuk meg: közben Bluem szabadon jár
		return
	await _krem(i)

func _krem(i: int) -> void:
	helyek.clear()
	_orhely = {}
	_el = false
	orseg.play("idle")
	if i == -2:
		i = 0        # anyu maga vesz le egyet: azt, amelyiknek lötyög a teteje
	await var_(0.3)
	anyu.flip_h = true
	await mond(anyu, "f_a3" if i == 0 else ("f_a3c" if i == 4 else "f_a3b"))
	anyu.flip_h = false
	anyu.play("nyul")
	await var_(0.9)
	Beall.hang("tegely_le", -5.0)
	_cso.indul()
	create_tween().tween_property(self, "_nyugalom", 0.2, 2.2)
	await var_(0.8)
	Beall.hang("krem", -12.0)
	kovet = orseg
	orseg.set_meta("hang", -10.0)
	await setal(orseg, 540, 44)
	orseg.flip_h = false
	bluem.flip_h = true
	iranyit(bluem, 560, 690, 44)      # nem hozzá beszélnek: elbújhat anyu mögé, odaállhat közéjük, vagy a vitrint nézheti
	await mond(orseg, "f_o1", {"idegen": true})
	kovet = bluem
	anyu.play("idle")
	anyu.flip_h = true
	await mond(anyu, "f_a4", {"idegen": true})
	await mond(orseg, "f_o2", {"idegen": true})
	await mond(anyu, "f_a5", {"idegen": true})
	await mond(orseg, "f_o3", {"idegen": true})
	await var_(1.6)
	vege.emit(cetli.szavak)
