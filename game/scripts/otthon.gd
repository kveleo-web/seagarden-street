extends Jelenet
# Otthon, este, a konyhában. Anyu mosogat. Bluem odamegy, és elmondja, mit mesélt az oviban.
# Ugyanúgy két félből rakja össze a mondatait, mint az oviban; a harmadiknál anyu közbe-közbeszól,
# és az ő szavai is odaállnak a sajátjai helyére. Ha helyre teszi: 2. feloldás. Ha nem: anyu magyarázza el neki (3.).

var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D
var radio: Radio
var arnyek: Sprite2D      # anyu árnyéka a falon: akkora, amekkorának Bluem érzi
var arnyek_nagy := 1.45

var _kiirt := ""
var szenya := false     # nagyi szendvicse kimaradt
var csendes := false     # az oviban már sikerült elmondania, vagy szóba se került: itt nincs mit helyre tenni
var neninel := ""        # a néninél (seta.gd): "mondta" Bluem mondta ki, "neni" a néni hozta szóba
var szavak: Array = []   # amit Bluem a FLIDA-ban észrevett

const JO := ["v_melyik", "v_nyitva", "v_egyforma", "v_sokbetu", "v_nemtudod"]

func _ready() -> void:
	super._ready()
	anyuzaj("anyu_konyha", -19.0)
	hatter(load("res://art/fejezet1/konyha_lampa.png"))
	Ablak.uj(self, [Rect2(105, 66, 7, 62)], [{"mi": "szem", "ido": 9.0, "x": 107.0, "y": 113.0, "szunet": 11.0}, {"mi": "zseblampa", "ido": 8.0, "y": 104.0, "szunet": 12.0}], -9, 8.0)      # a függöny résében
	var kony: Texture2D = load("res://art/fejezet1/szocreal_konyha.png")
	Leng.uj(self, kony, [Rect2(342, 50, 60, 30)], "ring", 0.0)
	Leng.uj(self, kony, [Rect2(416, 111, 26, 37)], "log", 2.2, 0.9)      # a necc szatyor
	add_child(Hatas.uj("eso", [Rect2(107, 64, 9, 44)], 5, [Color(0.6, 0.68, 0.85, 0.35)]))
	add_child(Hatas.uj("goz", [Rect2(172, 112, 16, 14)], 9, [Color(0.95, 0.88, 0.8, 0.25)]))
	_falarnyek()
	valasz_x = 296.0       # jobbra, hogy anyu árnyéka szabadon maradjon
	anyu = figura("anyu_nagy", 124, 203, true)
	anyu.set_meta("buborek_x", 84.0)
	bluem = figura("bluem_nagy", 430, 230, true)
	_mosogat()
	hatter(load("res://art/fejezet1/konyha_elol.png"), 1, 8)
	fenyforras([[Vector2(282, 104), 260.0, Color(1.0, 0.8, 0.5, 0.95)]])      # a konyhai lámpa
	var lk := legkor({"feny": Vector2(282, 150), "sugar": Vector2(250, 150), "sotet": 0.45, "por": 0.7}, 480.0, 7)
	kamerat(1.0, 135.0, bluem)
	Beall.hatterhang("csepp", -8.0)
	Beall.hatterhang("eso", -22.0, true)
	hely(362, 412, _huto, false, false, Vector2(388, 126))
	helyek[-1].fo = false
	rejtett(298, 342, _konyv, Rect2(294, 172, 40, 20), true)
	hely(238, 290, _salata, false, false, Vector2(264, 152))
	helyek[-1].fo = false
	if "w_piros" in szavak:
		rejtett(196, 211, func(): await mond(bluem, "h_labas"), Rect2(160, 126, 40, 22))
	radio = Radio.new()
	radio.skala = Rect2(223, 139, 9, 4)
	radio.hol = Vector2(240, 124)
	radio.z_index = 9
	add_child(radio)
	rejtett(212, 236, func(): radio.kapcsol(), Rect2(206, 134, 30, 18))
	if szenya:           # amit nagyi az ülésre tett, este itt van az asztalon
		var sz := hatter(load("res://art/fejezet1/szendvics_asztalon.png"), 1, -9)
		sz.position = Vector2(227, 179)
		sz.modulate = Color(0.95, 0.88, 0.8)
	hely(180, 195, _beszelget, true, true, Vector2(124, 114))
	helyek[-1].fo = true
	Mutatvany.otthon(self, lk)
	_indul()

# a lámpa alatt világosabbak, a sarkokban sötétebbek
func _process(delta: float) -> void:
	super._process(delta)
	if bluem == null:
		return
	for f in [anyu, bluem, apu] if apu else [anyu, bluem]:
		f.modulate = Color(0.76, 0.78, 0.88).lerp(Color(1.0, 0.94, 0.84), 1.0 - smoothstep(30.0, 190.0, absf(f.position.x - 282.0)))
	_arnyek_kovet()
	if jatekos == null or _foglalt:
		return
	var k := "sug_jar" if bluem.position.x > 416 else ""
	for h in helyek:
		if not h.ter.has_area() and not h.erint and not (h.egyszer and h.volt) and bluem.position.x >= h.x0 and bluem.position.x <= h.x1:
			k = "sug_megnez"
	if k != _kiirt:
		_kiirt = k
		sugo(k)

# A lámpa anyu mögött van: az árnyéka a függönyre és az oldalfalra esik.
func _falarnyek() -> void:
	arnyek = falarnyek({"demon": 0.0})

func _arnyek_kovet() -> void:
	arnyek_kovet(arnyek, anyu, Vector2(80, 218), arnyek_nagy)

func _arnyek_no(mekkora: float, ido := 2.5) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "arnyek_nagy", mekkora, ido)

func _mosogat() -> void:
	anyu.flip_h = true
	anyu.play("mos")

func _odafordul() -> void:
	anyu.flip_h = false
	allj(anyu)

func _indul() -> void:
	# az ajtón lép be, megállás nélkül, onnan, ahol az oviban bement
	bluem.position.x = 452
	await setal(bluem, 429, 42)
	iranyit(bluem, 184, 432, 50)

# A hűtőn a Pusztafahrt prospektusa: Bluem szívesen menne a német ismerősökkel. Anyu visszakérdez, és ennyi.
# (Virág, 2026-12-25: az „érdekelne ez téged egyáltalán?” a Pusztafahrtra vonatkozik.) Másodszorra a saját rajza.
var _volt_puszta := false
var _volt_salata := false
func _huto() -> void:
	sugo("")
	_kiirt = ""
	if _volt_puszta:
		if not _volt_salata:      # a hűtőben az ünnepi tál
			_volt_salata = true
			elenged()
			await Etel.nyit(self, "salata")
			iranyit(bluem, 184, 432, 50)
			return
		await mond(bluem, "h_rajz")
		return
	_volt_puszta = true
	await _kozelrol("res://art/fejezet1/prospektus.png")
	bluem.flip_h = true
	await mond(bluem, "h_puszta1")
	elenged()
	bluem.set_meta("buborek_x", 34.0)
	_odafordul()
	demon(arnyek)
	await mond(anyu, "h_puszta2")
	# Bluem felelhet, de mindegyikre van egy mondat; a „majd meglátjuk” után már csak a csap folyik
	var m := await Mondat.fut(self, bluem, [
		["hp_e1", ["hp_lovak", "hp_lanyok"]],
		["hp_e2", ["hp_milyen", "hp_sose"]],
		["hp_e3", ["hp_nemtetszik", "hp_messze"]],
	], 18.0, [[9.0, anyu, "hp_na", -1]])
	if m.size() == 2:
		await _mondja(m)
		await var_(0.3)
		await mond(anyu, str(m[1]).replace("hp_", "hp_v_"))
	else:
		await mond(anyu, "hp_v_semmi")
	await var_(0.5)
	# nem kiabál, mosolyog. Minden mondata ésszerű, és minden körrel kevesebb a mondható (Virág, 2026-12-27: „keményebb”)
	await mond(anyu, "hr_honnan")
	demon(arnyek, 1.8, 14.0, 2.6)
	m = await Mondat.fut(self, bluem, [
		["hr_e1", ["hr_johetek", "hr_kerdezzem"]],
		["hr_e2", ["hr_szeretnem", "hr_semmit"]],
	], 14.0, [[7.0, anyu, "hp_na", -1]])
	if m.size() == 2:
		await _mondja(m)
		await var_(0.4)
		await mond(anyu, str(m[1]).replace("hr_", "hr_v_"))
	else:
		await mond(anyu, "hr_v_semmi")
	await var_(0.6)
	_jarhat(true)
	await mond(anyu, "hr_tilt", {"auto": 1.0})
	await mond(anyu, "hr_masanya", {"auto": 1.0})
	_jarhat(false)
	m = await Mondat.fut(self, bluem, [["hr_e3", ["hr_nemmegyek", "hr_mehetek"]]], 11.0)
	if m.size() == 2:
		await _mondja(m)
	await var_(0.6)
	_jarhat(true)
	if m.size() == 2 and m[1] == "hr_nemmegyek":
		Beall.otthon = "nem"
		await mond(anyu, "hr_v_nemmegyek", {"auto": 1.0})
		_mosogat()
		await var_(1.6)
	else:
		if m.size() < 2:
			Beall.otthon = "csend"
		await mond(anyu, "hp_majd", {"auto": 1.0})
		_mosogat()
		await var_(0.9)
		await mond(bluem, "hp_mikor", {"auto": 1.0})
		await var_(1.8)      # csak a csap folyik
	_jarhat(false)
	iranyit(bluem, 184, 432, 50)

# A német karácsonyi szakácskönyv: csak nézi.
func _konyv() -> void:
	await _kozelrol("res://art/fejezet1/szakacskonyv.png", _karacsony)

# Ahogy kinyílik: csilingelő Stille Nacht, és valaki melegen felolvassa a csillagok receptjét (Virág, 2026-12-27).
# A gyertyák égnek, a cukor csillan. A konyha addig elhallgat.
const LANGOK := [Vector2(134, 116), Vector2(152, 105), Vector2(170, 116)]
const CUKOR := [Vector2(282, 101), Vector2(297, 96), Vector2(312, 101), Vector2(289, 110), Vector2(304, 110), Vector2(269, 81), Vector2(277, 87), Vector2(325, 83), Vector2(319, 93), Vector2(195, 75), Vector2(205, 83), Vector2(189, 97), Vector2(201, 103), Vector2(211, 115), Vector2(187, 121), Vector2(197, 131), Vector2(201, 62)]
# amíg a receptet olvassák, meleg fény veszi körbe, és fahéjas csillagok keringenek benne; becsukás után még egy darabig Bluemmel marad
func _aura(s: Sprite2D) -> void:
	var kep: WeakRef = weakref(s)      # a fény túléli a képet: erősen befogva minden kockában hibát írna
	var n := Node2D.new()
	ui.add_child(n)
	Rajz.uj(n, 0, func(r: Rajz):
		var lap: Sprite2D = kep.get_ref()
		var nyitva := lap != null and lap.modulate.a > 0.5
		r.d.e = move_toward(r.d.e, 1.0 if nyitva else 0.55, r.dt * 0.3)
		if not nyitva:
			r.d.v += r.dt
		var e: float = r.d.e * clampf((30.0 - r.d.v) / 6.0, 0.0, 1.0)
		if r.d.v > 30.0:
			n.queue_free()
			return
		var u := smoothstep(0.0, 2.2, r.d.v)      # a kép közepéről Bluemre húzódik
		var k: Vector2 = Vector2(240, 135).lerp(kepernyo(bluem.position - Vector2(0, 30)), u)
		var sug := Vector2(208, 112).lerp(Vector2(34, 40), u) * (1.0 + 0.03 * sin(r.t * 1.3))
		for i in 14:
			var f := r.t * 0.16 + i * TAU / 14.0
			Ragyogas.fenyfolt(r, k + Vector2(cos(f), sin(f)) * sug, int(lerpf(190, 60, u)), int(lerpf(150, 60, u)), Color(1.0, 0.7, 0.32, (0.2 + 0.05 * sin(r.t * 1.6 + i)) * e))
		for i in 11:
			var f := -r.t * 0.22 + i * TAU / 11.0
			var p := (k + Vector2(cos(f), sin(f)) * sug * (0.92 + 0.08 * sin(r.t + i * 2.0))).round()
			var m := 2.0 if i % 3 == 0 and u < 0.5 else 1.0
			for q in [[0, -4, 1, 9], [-1, -2, 3, 5], [-4, -1, 9, 2], [-3, 2, 2, 2], [2, 2, 2, 2]]:
				r.p(p.x + q[0] * m, p.y + q[1] * m, q[2] * m, q[3] * m, Color(Color("d8924a"), 0.9 * e))
			r.p(p.x - m, p.y - m, 2 * m, 2 * m, Color(Color("fff6e0"), e)), {"e": 0.0, "v": 0.0})

func _karacsony(s: Sprite2D) -> void:
	var z := Beall.zene(s, "stille", -11.0, true)
	if ResourceLoader.exists("res://hang/zimtsterne.ogg"):
		var kep: WeakRef = weakref(s)
		z.create_tween().tween_property(z, "volume_db", -17.0, 1.0).set_delay(3.4)
		s.get_tree().create_timer(3.2, false).timeout.connect(func():
			var lap: Sprite2D = kep.get_ref()
			if lap:
				var p := AudioStreamPlayer.new()
				p.stream = load("res://hang/zimtsterne.ogg")
				p.volume_db = -4.0
				lap.add_child(p)
				p.play())
	_aura(s)
	var cs: Array = []
	Rajz.uj(s, 0, func(r: Rajz):
		for i in 3:
			var l: Vector2 = LANGOK[i] - Vector2(240, 135)
			var n := sin(r.t * (5.0 + i) + i * 2.0) + sin(r.t * 8.3 + i)
			Ragyogas.fenyfolt(r, l, 44, 44, Color(1.0, 0.72, 0.36, 0.16 + 0.02 * n))
			r.p(l.x - 1 + (1 if n > 0.9 else 0), l.y - 6 - (1 if n > 0.0 else 0), 2, 3, Color("f8b85a"))
		if randf() < r.dt * 3.5:
			cs.append([CUKOR[randi() % CUKOR.size()] - Vector2(240, 135), 0.0, randi_range(2, 4)])
		for c in cs:
			c[1] += r.dt * 0.9
			Ragyogas.csillan(r, c[0], minf(1.0, c[1]), Color("fff8dc"), c[2])
		while cs.size() > 0 and cs[0][1] >= 1.0:
			cs.pop_front())

# Az uborkasaláta: a szeleteket el lehet tologatni a tányéron, vagy meg lehet enni.
func _salata() -> void:
	sugo("")
	_kiirt = ""
	await Uborka.nyit(self)

func _kozelrol(kep: String, eleven := Callable()) -> void:
	sugo("")
	_kiirt = ""
	var s := Sprite2D.new()
	s.texture = load(kep)
	s.position = Vector2(240, 135)
	s.modulate = Color(1, 1, 1, 0)
	s.z_index = -1
	ui.add_child(s)
	if eleven.is_valid():
		eleven.call(s)
	var tw := create_tween()
	tw.tween_property(s, "modulate:a", 1.0, 0.6)
	_jz.visible = false
	await tw.finished
	sugo("sug_tovabb")
	await var_nyomas()
	_jz.visible = true
	sugo("")
	var tw2 := create_tween()
	tw2.tween_property(s, "modulate:a", 0.0, 0.5)
	for p in s.get_children():
		if p is AudioStreamPlayer:
			create_tween().tween_property(p, "volume_db", -50.0, 0.5)
	await tw2.finished
	s.queue_free()

func _mondja(m: Array) -> void:
	await mond_szoveg(bluem, Mondat.szoveg(m))

# Járkálhat, miközben anyu beszél; hozzányúlni addig nem lehet semmihez.
var _felre: Array = []
func _jarhat(be: bool) -> void:
	if be:
		_felre = helyek.duplicate()
		helyek.clear()
		bluem.remove_meta("buborek_x")
		iranyit(bluem, 184, 432, 50)
	else:
		helyek = _felre
		elenged()
		bluem.set_meta("buborek_x", 34.0)
	_foglalt = not be

# Amíg anyu a maga változatát mondja, Bluem már mehet: a mondatok a hátának szólnak, és az ajtón a játékos viszi ki (Virág, 2026-12-29).
# Közben apu is hazaér (4. kör, 2027-01-01): bejön, a tálhoz megy, és kilop belőle egy tojást. Ha anyu éppen magyaráz, az ajtóban megáll, és megvárja.
# Jó vége után anyu is otthagyja a mosogatót, és odaáll mellé a lámpa alá; rossz után visszafordul a csaphoz. Bluem az ajtóból még látja őket.
func _kimehet(sorok: Array, jo := true) -> void:
	var ki := {"b": false}
	_apu_haza(jo)
	helyek.clear()
	bluem.remove_meta("buborek_x")
	hely(424, 440, func(): ki.b = true, true, true, Vector2(436, 150))
	helyek[-1].fo = true
	iranyit(bluem, 184, 440, 44)
	_foglalt = false      # az anyunál lévő hely még tart, de a lába már az övé
	_odafordul()
	for k in sorok:
		await mond(anyu, k, {"auto": 1.0})
		await var_(0.3)
	if "h_r2" in sorok:
		await var_(0.8)
		await mond(bluem, "h_r3", {"auto": 1.0})
	_kimondta = true
	if jo:
		create_tween().tween_method(func(v): arnyek.material.set_shader_parameter("ero", v), 0.8, 0.0, 1.0)      # eljön a faltól, az árnyéka is
		await setal(anyu, 218, 40)
	else:
		_mosogat()
	while not ki.b:
		await get_tree().process_frame
	elenged()
	bluem.flip_h = true      # az ajtóból visszanéz, amíg apu az asztalhoz ér
	while not _apu_ott:
		await get_tree().process_frame
	await var_(0.5)
	await setal(bluem, 456, 44)

var apu: AnimatedSprite2D
var _kimondta := false
var _apu_ott := false
func _apu_haza(jo: bool) -> void:
	Beall.hang("kattan", -9.0, 0.7)
	apu = figura("apu_nagy", 500, 222, true)
	apu.z_index = -1      # Bluem előtte megy el
	await setal(apu, 448, 40)
	while not jo and not _kimondta:
		await get_tree().process_frame
	await setal(apu, 322, 44)
	apu.play("nyul")
	await var_(0.5)
	Beall.hang("harsanas", -20.0, 0.62)
	_apu_ott = true
	await var_(0.9)
	allj(apu)

func _beszelget() -> void:
	elenged()
	if radio.be:
		_odafordul()
		await var_(0.4)
		radio.kapcsol()          # anyu kikapcsolja, ha beszélni akar
		_mosogat()
	sugo("")
	bluem.flip_h = true
	bluem.set_meta("buborek_x", 34.0)
	await mond(anyu, "h_1a")
	var a_nenirol := neninel == "mondta"
	if csendes and not a_nenirol:
		await mond(bluem, "h_semmi")
		if Beall.ugyes:
			await _kimehet(["h_u1"])
		elif neninel == "neni":
			await mond(anyu, "h_n2", {"auto": 1.4})
			await mond(bluem, "h_jo_", {"auto": 1.0})
			await _kimehet([])
		else:
			await _kimehet([])
		vege.emit("jo")
		return
	# az ovi mondatrakása után itt elég egy: ezt Bluem magától kimondja, és közben járkálhat (Virág, 2026-12-29)
	_jarhat(true)
	if a_nenirol:
		await mond(bluem, "h_semmi", {"auto": 1.2, "vele": bluem})
	else:
		await mond_szoveg(bluem, Mondat.szoveg(["s_aztmondtak", "v_loptunk"]), {"auto": 1.4, "vele": bluem})
	await var_(1.2)
	_odafordul()          # elzárja a csapot, és odafordul
	_arnyek_no(1.75)
	await mond(anyu, "h_n1" if a_nenirol else "h_5")
	_jarhat(false)
	bluem.flip_h = bluem.position.x > anyu.position.x
	demon(arnyek, 3.5, 11.0, 4.0)
	var latta: Array = Ovi.MAGYARAZAT.filter(func(k): return k in szavak).slice(0, 2).map(func(k): return Ovi.VEG[k])
	var m3 := await Mondat.fut(self, bluem, [
		["s_rosszul", ["v_melyik"] if a_nenirol else ["v_melyik", "v_beszeltek"], ["x_nemmondunk", "x_hallottan" if a_nenirol else "x_hallotta"]],
		["s_nem", ["v_melyik"] + latta, ["x_mondtam", "x_tudjan" if a_nenirol else "x_tudja"]],
		["s_teis", ["v_nemtudod", "v_entsch"], ["x_hogynem", "x_istenem"]],
	], 15.0, [
		[1.6, anyu, "h_z1", -1],
		[5.0, anyu, "h_z2", 0],
		[8.6, anyu, "h_z3n" if a_nenirol else "h_z3", 1],
		[12.0, anyu, "h_z4", -1],
	])
	var siker: bool = m3.size() == 2 and m3[1] in JO
	if m3.is_empty():
		await mond(bluem, "h_nem", {"auto": 1.2})
	else:
		await _mondja(m3)
	if siker:
		_arnyek_no(1.2)
		await var_(0.6)
		await _kimehet(["h_jo3"])
	else:
		await _kimehet(["h_r1", "h_r2"], false)
	vege.emit("jo" if siker else "rossz")
