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
const KINT := Color(0.5, 0.52, 0.72)     # esős este az utcán
const BENT := Color(1.0, 0.95, 0.88)     # a bolt meleg fénye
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
	orseg = figura("or", 240, TALP)
	orseg.set_meta("hang", -24.0)
	var va := figura("vevo_a", 330, TALP - 2)
	var vb := figura("vevo_b", 470, TALP + 1, true)
	anyu = figura("anyu", 92, TALP)
	bluem = figura("bluem", 66, TALP)
	bluem.z_index = 2
	_alakok = [orseg, va, vb, anyu, bluem]
	tukor(720.0, 213.0, 168.0)
	_neon = Neon.uj(Rect2(146, 49, 17, 79), Color("ff3d92"), 0.34)
	add_child(_neon)
	# a vitrin fölötti csövek: csak akkor hibásodnak meg, amikor az őr elindul
	_cso = Villodzas.uj([Rect2(530, 106, 60, 3), Rect2(616, 106, 60, 3)], Rect2(168, 88, 552, 182), 0.26)
	add_child(_cso)
	fenyforras([[Vector2(300, 108), 260.0, Color(1.0, 0.86, 0.66, 0.8)], [Vector2(620, 140), 240.0, Color(1.0, 0.72, 0.76, 0.8)], [Vector2(154, 90), 110.0, Color(1.0, 0.45, 0.7, 0.7)]])      # bolti csövek, rózsaszín vitrin, neoncégér
	legkor({"feny": Vector2(440, 160), "sugar": Vector2(420, 190), "sotet": 0.4, "por": 0.5}, 720.0)
	legkor({"sotet": 0.0, "kod": Vector2(168, 212), "kod_ero": 0.8, "kod_szin": Color(0.46, 0.4, 0.66)}, 168.0, -8)
	cetli = Szocetli.new()
	ui.add_child(cetli)
	kamerat(1.0, 135.0, bluem, 720)
	Beall.hatterhang("", 0)      # nincs zúgás: csak a vásárlók és a rádió
	_radio = Beall.hurok(self, "flida_radio", 12.0)
	_bolt = Beall.hurok(self, "flida_bolt")
	_eso = Beall.hurok(self, "eso")
	hely(100, 160, func(): await mond(bluem, "f_ablak"), false, true, Vector2(130, 112))
	hely(222, 254, func(): await mond(bluem, "f_kosar"); _szo("w_kosar"), false, true, Vector2(238, 158))
	hely(262, 332, func(): await _polc(296, "f_c1", "f_polc1", "w_eper"), false, true, Vector2(296, 112))
	hely(358, 428, func(): await _polc(392, "f_c2", "f_polc2", "w_virag"), false, true, Vector2(392, 112))
	hely(454, 524, func(): await _polc(488, "f_c3", "f_polc3", "w_csillog"), false, true, Vector2(488, 112))
	hely(545, 695, _vitrin, false, false, Vector2(632, 132))
	Mutatvany.flida(self)
	_vasarlo(va, 270, 380)
	_vasarlo(vb, 400, 530)
	_or_all()
	_indul()

# a vásárlók lassan járnak a polcok közt, meg-megállnak
func _vasarlo(f: AnimatedSprite2D, a: float, b: float) -> void:
	await var_(randf_range(0.5, 2.0))
	while _el and is_instance_valid(f):
		await setal(f, randf_range(a, b), 18.0, false)
		if not _el:
			return
		f.flip_h = randf() < 0.5
		await var_(randf_range(2.0, 4.5))

# az őr az ajtónál áll, néha körbenéz
func _or_all() -> void:
	while _el and is_instance_valid(orseg) and orseg.position.x < 245:
		await var_(randf_range(2.5, 5.0))
		if _el and orseg.position.x < 245:
			orseg.flip_h = not orseg.flip_h

func _szo(k: String) -> void:
	cetli.ad(k, fej(bluem) + Vector2(-20, -16))

func _process(delta: float) -> void:
	super._process(delta)
	if bluem and _radio:
		var bent := smoothstep(110.0, 230.0, bluem.position.x)
		_radio.volume_db = lerpf(_radio.volume_db, lerpf(-27.0, -7.0, bent), minf(1.0, delta * 3.0))
		_bolt.volume_db = lerpf(_bolt.volume_db, lerpf(-44.0, -11.0, bent), minf(1.0, delta * 3.0))
		_eso.volume_db = lerpf(_eso.volume_db, lerpf(-24.0, -52.0, bent), minf(1.0, delta * 3.0))
	if bluem == null:
		return
	# kint hideg, bent meleg a fény: az ajtóban vált át
	for f in _alakok:
		f.modulate = KINT.lerp(BENT, smoothstep(AJTO - 26.0, AJTO + 14.0, f.position.x))
		if f.position.x < AJTO:
			f.modulate = f.modulate.lerp(Color(1.0, 0.56, 0.8), _neon.hat(f.position.x) * 0.6)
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
	if not _el:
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
	bluem.flip_h = false
	await mond(null, cimke, {"tabla": true, "hol": kepernyo(Vector2(x, 128)), "auto": 1.6, "vazlat": false})
	await mond(bluem, mondat)
	_szo(szo)

func _indul() -> void:
	await var_(0.6)
	iranyit(bluem, 16, 690, 44)
	await setal(anyu, 600, 48)
	anyu.flip_h = false
	if not _el:
		return
	await mond(anyu, "f_a1", {"auto": 1.8})
	if _el:
		await mond(anyu, "f_a1b", {"auto": 2.4})
	await var_(16.0)
	if _el and jatekos and bluem.position.x < 480:
		mond(anyu, "f_hivas", {"auto": 1.8})

func _vitrin() -> void:
	elenged()
	sugo("")
	_kiirt = ""
	await setal(bluem, 580, 40)
	bluem.flip_h = false
	var i: int = await Vitrin.nyit(self, cetli, _allas)
	if i == -1:
		iranyit(bluem, 16, 690, 44)
		return
	await _krem(i)

func _krem(i: int) -> void:
	helyek.clear()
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
	await var_(0.8)
	Beall.hang("krem", -12.0)
	kovet = orseg
	orseg.set_meta("hang", -10.0)
	await setal(orseg, 540, 44)
	orseg.flip_h = false
	bluem.flip_h = true
	await mond(orseg, "f_o1", {"idegen": true})
	kovet = bluem
	anyu.play("idle")
	anyu.flip_h = true
	await mond(anyu, "f_a4", {"idegen": true})
	await mond(orseg, "f_o2", {"idegen": true})
	bluem.flip_h = false
	await mond(anyu, "f_a5", {"idegen": true})
	bluem.flip_h = true
	await mond(orseg, "f_o3", {"idegen": true})
	await var_(1.6)
	vege.emit(cetli.szavak)
