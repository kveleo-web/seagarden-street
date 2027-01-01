extends Jelenet
# Hétfő: az átszervezős hívás (Virág, 2026-12-26). Kitalált jelenet, a múlt hétfő (asztal.gd) folytatása.
# Bluem egy telefonfülkéből csatlakozik. A fülke lámpája mozgásra ég: ha nem mozog, elalszik, integetni kell neki.
# A hívásban ezt jelentkezésnek veszik. Közben meg kell találnia magát az ábrán, ami folyton átrendeződik.
# Az átszervezés neve Tavasz ébredése projekt, a tavalyi a Pirkadat 2.0 volt (Virág, 2026-12-29): teljes céges arculat, zene, virágzó ábra, műjókedv.
# Hogy mi miért történik, az látszik: a mozgásérzékelő fénye fogy, a program kiírja, ha Bluemet jelentkezőnek nézi, az ábra lépései meg vannak nevezve.
# A végén a baba a csapatvezetője. Ezt senki nem magyarázza: ő töltötte ki a felmérést.

const KEP := preload("res://art/hivas/hivas.png")
const ARC := preload("res://art/hivas/arcok.png")
const BABA := preload("res://art/haz/haz_babak.png")
const APRO := preload("res://art/fejezet3/iroda_apro.png")
const TALP := 228.0
const DIA := Rect2(140, 24, 264, 160)
# a csempék: hely, alapkép
const CSEMPE := [[408, 24, 0], [408, 64, 3], [408, 104, 5], [408, 144, 7], [140, 188, 8], [206, 188, 2], [272, 188, -1], [338, 188, 10], [404, 188, 11]]
const BLUEM := 8
const VENDEG := 6
const PORSZIVO := 4
# az ábra dobozai: melyik oszlop és sor az egyes változatokban; (-1, -1): még nincs ott
const DOBOZ := [
	[Vector2(2, 0), Vector2(2, 0), Vector2(2, 0)], [Vector2(0, 1), Vector2(1, 1), Vector2(4, 1)], [Vector2(2, 1), Vector2(0, 1), Vector2(1, 2)],
	[Vector2(3, 1), Vector2(0, 2), Vector2(2, 1)], [Vector2(3, 2), Vector2(0, 3), Vector2(0, 1)], [Vector2(4, 1), Vector2(3, 1), Vector2(3, 3)],
	[Vector2(4, 2), Vector2(4, 1), Vector2(4, 3)], [Vector2(1, 2), Vector2(2, 2), Vector2(1, 3)], [Vector2(1, 1), Vector2(4, 2), Vector2(2, 2)],
	[Vector2(0, 2), Vector2(3, 2), Vector2(0, 2)], [Vector2(2, 3), Vector2(1, 3), Vector2(4, 2)], [Vector2(0, 3), Vector2(4, 3), Vector2(0, 3)],
	[Vector2(3, 3), Vector2(2, 1), Vector2(1, 1)], [Vector2(1, 3), Vector2(3, 3), Vector2(3, 2)], [Vector2(-1, -1), Vector2(-1, -1), Vector2(3, 1)]]
const OV := 13
const TENTA := Color("18264a")
const SARGA := Color("e8a03c")
# osztályonként egy szín: sötét él, világos lap
const OSZT := [[Color("c46a2c"), Color("ffd9a0")], [Color("3f8f78"), Color("bfe6d2")], [Color("c04c78"), Color("fbc8d6")], [Color("c04c78"), Color("fbc8d6")], [Color("c04c78"), Color("fbc8d6")],
	[Color("4068b0"), Color("c2d8f6")], [Color("4068b0"), Color("dfe6f0")], [Color("7a5cae"), Color("dccff2")], [Color("80848c"), Color("e2e2dc")], [Color("80848c"), Color("e2e2dc")], [Color("b0b2b0"), Color("f0eee6")],
	[Color("80848c"), Color("e2e2dc")], [Color("80848c"), Color("e2e2dc")], [Color("80848c"), Color("fff4c4")], [Color("c46a2c"), Color("ffd9a0")]]
var _zene: AudioStreamPlayer
var _dt := 0.0             # mióta látszik ez a dia
var _nap := 0              # hányadik napirendi pont
var _szirom: Array = []
var _szo := {}              # a diák nagy feliratai

var _mo: AudioStreamPlayer      # munkaduma a többi asztaltól
var bent := false          # próbához: a hívástól
var targyalo := false      # próbához: a tárgyalótól
var bluem: AnimatedSprite2D
var _hatter_: Sprite2D
var _ul: Sprite2D
var _ulo: Texture2D = load("res://art/haz/bluem_f%d_ul.png" % Beall.fules)      # a saját fejhallgatójában hívja őket, nem a céges mikrofonosban
var _int_kep: Texture2D = load("res://art/haz/bluem_int_ul.png")
var _fazis := ""
var _t := 0.0
var _kolle: AnimatedSprite2D
var _b_feny := 0.0
var _viz := 0.0
# a hívás
var _dia := ""             # asztal, nyaralas, abra
var _beszel := -1          # aki éppen beszél
var _nema := true
var _kam := true
var _porszi := false
var _nemitva := {}
var _van := {}             # ki van még bent
var _bev := {}             # akik bekapcsolták a kamerát
var _baba := false
var _pislog := 0.0
var _valt := 0             # az ábra változata
var _hely_: Array = []
var _keres := false
var _megvan := false
var _val := Vector2(-1, -1)
var _kez := 0.0
var _sotet := false
var _all := 0.0            # mióta nem mozdult
var _var_lampa := 13.0
var _int := 0.0
var _jel := false
var _hany := 0
var _nyitott := ""
var _mondat := false
var _kilephet := false
var _kepernyo := 1.0
var _kartya := 0           # 1: meghívó, 2: „minden időpontban ráér”
var _baba_kez := false
var _ketto := false
signal _talalt
signal _kilepett
signal _elfogadta

func _ready() -> void:
	super._ready()
	_hatter_ = hatter(KEP, 1, -10)
	Villodzas.iroda(self, [Rect2(64, 23, 52, 2), Rect2(412, 23, 52, 2)], -9)
	_hatter_.region_enabled = true
	Rajz.uj(self, -8, _hatul)
	Rajz.uj(self, 3, _elol)
	kamerat(1.0, 135.0, self)
	Beall.hatterhang("zsongas", -22.0)
	_mo = Beall.hurok(self, "iroda_moraj", 9.0)
	create_tween().tween_property(_mo, "volume_db", -26.0, 2.0)
	if targyalo:
		_targyal()
	elif bent:
		_hivas()
	else:
		_folyoso()

func _kepre(i: int, nev: String) -> void:
	_hatter_.region_rect = Rect2(i * 480, 0, 480, 270)
	_fazis = nev
	helyek.clear()

func _valtas(fn: Callable) -> void:
	await Beall.kimerevit()
	fn.call()
	await Beall.elvag()

# --- a folyosó ---
func _folyoso() -> void:
	_kepre(0, "folyoso")
	fenyforras([[Vector2(90, 40), 220.0, Color(1.0, 0.9, 0.7, 0.6)], [Vector2(210, 40), 220.0, Color(1.0, 0.9, 0.7, 0.6)], [Vector2(330, 60), 240.0, Color(1.0, 0.8, 0.6, 0.7)]])
	tukor(480.0, 206.0, 0.0, 0.2)
	legkor({"feny": Vector2(300, 120), "sugar": Vector2(330, 180), "sotet": 0.4, "por": 0.2}, 480.0)
	_kolle = figura("kollega", 208, 196, true)
	Cselekves.ad(self, _kolle, "kollega_telefon")
	_kolle.z_index = -7
	_kolle.modulate = Color(0.16, 0.16, 0.27)
	bluem = figura("felnott", -14, TALP)
	bluem.z_index = 2
	await setal(bluem, 40, 40)
	Beall.hang("ding", -12.0, 1.4)
	_hallgat()
	await mond(null, "hv_on", {"hol": Vector2(240, 56), "auto": 2.4})
	diszlet(10, 40, _kave, Rect2(4, 120, 36, 78), Vector2(21, 134))
	diszlet(64, 118, func(): await mond(null, "hv_a", {"hol": Vector2(92, 82), "auto": 2.0}), Rect2(52, 76, 76, 126), Vector2(90, 118))
	targy(184, 236, _foglalt_fulke, Rect2(172, 76, 76, 126), Vector2(210, 118))
	targy(304, 358, _be, Rect2(292, 76, 76, 126), Vector2(330, 118))
	helyek[-1].fo = true
	diszlet(372, 400, _noveny, Rect2(372, 160, 28, 46), Vector2(386, 170))
	diszlet(248, 290, _valaki_telefonja, Rect2(256, 150, 26, 52), Vector2(268, 172))
	diszlet(404, 428, func(): _csepeg(Vector2(417, 166)), Rect2(410, 151, 14, 16), Vector2(417, 156))
	diszlet(436, 466, func(): _csepeg(Vector2(448, 197)), Rect2(440, 150, 16, 52), Vector2(448, 170))
	diszlet(118, 142, _gombot, Rect2(118, 196, 200, 14), Vector2(130, 198))
	iranyit(bluem, 16, 466, 50)
	sugo("sug_szobam")

# A sarok mögött ketten Zsoltiról beszélnek: egyedül tapsolt, és a kamerába integet, ha kérdése van. Az ajtón is áthallatszik;
# a hívás akkor kezdődik, amikor abbahagyták. Bluemnek ezután kell integetnie a lámpának, a kamera előtt.
var _hallatszik := false
func _hallgat() -> void:
	_hallatszik = true
	await hallja("taps", -4.0, 1.2)
	_hallatszik = false

# Valaki töltőn hagyta a telefonját a két fülke közt. Ha Bluem odanéz, felvillan. Nem az övé, és nem nyúl hozzá.
var _tel_feny := 0.0
func _valaki_telefonja() -> void:
	bluem.flip_h = bluem.position.x > 266.0
	await var_(0.5)
	for i in 2:
		_tel_feny = 1.0
		Beall.hang("ertesites", -22.0, 0.8)
		await get_tree().create_timer(1.1, false).timeout
	bluem.flip_h = not bluem.flip_h

var _cseppek: Array = []
func _csepeg(p: Vector2) -> void:
	Beall.hang("csepp", -16.0, 1.3)
	_cseppek.append([p.x, p.y, 0.0])

# a karácsonyfáról legurult gömb; odébb lökhető, és gurulva áll meg
var _gomb := 130.0
var _gomb_v := 0.0
func _gombot() -> void:
	_gomb_v = -70.0 if _gomb > bluem.position.x + 4.0 and _gomb > 236.0 else (70.0 if _gomb > bluem.position.x - 8.0 else -70.0)
	Beall.hang("koppan", -20.0, 1.7)

func _folyoso_elol(r: Rajz) -> void:
	_tel_feny = maxf(0.0, _tel_feny - r.dt * 1.1)
	if _tel_feny > 0.0:
		r.p(260, 173, 8, 1, Color(0.75, 0.88, 1.0, _tel_feny))
		Ragyogas.fenyfolt(r, Vector2(264, 170), 40, 26, Color(0.7, 0.85, 1.0, 0.4 * _tel_feny))
	for c in _cseppek:
		c[2] += r.dt * 260.0
		c[1] += c[2] * r.dt
		if c[1] < 201.0:
			r.p(c[0], c[1], 1, 2, Color("b4d4dc"))
	_cseppek = _cseppek.filter(func(c): return c[1] < 201.0)
	_gomb_v = move_toward(_gomb_v, 0.0, r.dt * 42.0)
	_gomb = clampf(_gomb + _gomb_v * r.dt, 118.0, 320.0)
	var y := 199.0
	r.p(_gomb - 2, y, 5, 5, Color("a02c3a"))
	r.p(_gomb - 1, y - 1, 3, 7, Color("a02c3a"))
	r.p(_gomb - 1, y, 2, 2, Color("e06a6a"))
	r.p(_gomb - 2 + int(fposmod(_gomb / 4.0, 4.0)), y + 3, 2, 1, Color("e8c04c"))

func _kave() -> void:      # csak forró víz jön
	bluem.flip_h = true
	bluem.play("nyul")
	await var_(0.5)
	Beall.hang("csippan", -20.0, 0.8)
	_viz = 0.01
	Beall.hang("csepp", -12.0, 1.0)
	await get_tree().create_timer(1.4, false).timeout
	allj(bluem)

func _noveny() -> void:
	bluem.flip_h = bluem.position.x > 386.0
	bluem.play("nyul")
	await var_(0.8)
	allj(bluem)

func _foglalt_fulke() -> void:
	bluem.flip_h = bluem.position.x > 210.0
	await var_(0.5)
	Beall.hang("kattan", -14.0, 0.8)
	_b_feny = 5.0
	_kolle.play("nyul")
	_kolle.modulate = Color.WHITE
	await mond(_kolle, "hv_b", {"auto": 1.4})
	allj(_kolle)

func _be() -> void:
	elenged()
	helyek.clear()
	sugo("")
	await setal(bluem, 330, 40)
	bluem.play("walk")
	var tw := create_tween().set_parallel()
	tw.tween_property(bluem, "position:y", 204.0, 0.8)
	tw.tween_property(bluem, "modulate:a", 0.0, 0.8)
	await tw.finished
	Beall.hang("dobban", -16.0, 1.2)
	for p in get_children():      # az ajtó tompít rajtuk
		if p is AudioStreamPlayer and p.is_in_group("foszlany"):
			create_tween().tween_property(p, "volume_db", -10.0, 0.6)
	await _valtas(_hivas)

# --- a hívás ---
func _hivas() -> void:
	for f in _figurak.duplicate():
		f.queue_free()
	_figurak.clear()
	for n in get_children():      # a folyosó tükre és légköre ide nem kell
		if n is ColorRect:
			n.queue_free()
	_kepre(1, "hivas")
	Beall.hatterhang("zsongas", -32.0)
	create_tween().tween_property(_mo, "volume_db", -40.0, 0.8)      # az ajtó mögül
	_ul = Sprite2D.new()
	_ul.texture = _ulo
	_ul.hframes = 3
	_ul.position = Vector2(62, 242)
	_ul.offset = Vector2(0, -29)
	_ul.z_index = 1
	_ul.material = elfeny_anyag
	fenyforras([[Vector2(67, 82), 190.0, Color(1.0, 0.8, 0.6, 0.6)], [Vector2(96, 204), 50.0, Color(0.7, 0.85, 1.0, 0.8)]])
	add_child(_ul)
	valasz_x = 172.0
	valasz_y = 56.0      # az elsötétült dia közepén, nem az ablak fejlécén
	for i in 9:
		_van[i] = true
	for n in ["tav1", "tav2", "lapos"]:
		_szo[n] = load("res://art/snitt/rekl_%s_%s.png" % ["en" if Beall.nyelv == "en" else "hu", n])
	_zene = Beall.hurok(self, "tavasz")
	_zenere(-15.0)
	_menet()

func _zenere(db: float) -> void:
	create_tween().tween_property(_zene, "volume_db", db, 0.8)

func _diara(d: String) -> void:
	_dia = d
	_dt = 0.0

func _elo() -> bool:      # mennek a diák
	return _dia in ["cim", "szintek", "abra"]

func _r(kulcs: String, ki := 0, auto := 1.0) -> void:      # valaki beszél: a szöveg a dia alján
	_beszel = ki
	if ki == 0 and _elo():
		_orom(5)
	await mond(null, kulcs, {"hol": Vector2(272, 264 if _dia in ["abra", "szintek"] else 187), "auto": auto})      # az ábrát ne takarja
	_beszel = -1

# a kollégák képéből virágszirom száll: a program örömmel jelez Roland minden mondatára
func _orom(n: int) -> void:
	for i in n:
		var k: int = [1, 2, 3, 5, 7].pick_random()
		_szirom.append([Vector2(CSEMPE[k][0] + randf_range(6, 54), CSEMPE[k][1] + 28), -i * 0.13, randi() % 3])

func _menet() -> void:
	_dia = "var"
	var var_ta := 0.0
	while _hallatszik and var_ta < 2.5:      # aki rögtön bejött, ne a várakozó képernyőt nézze
		await get_tree().process_frame
		var_ta += get_process_delta_time()
	for p in get_children():
		if p is AudioStreamPlayer and p.is_in_group("foszlany"):
			create_tween().tween_property(p, "volume_db", -50.0, 1.0)
	await get_tree().create_timer(0.8, false).timeout
	_zenere(-60.0)      # beengedték: a várakozó zene elhallgat
	_diara("asztal")
	_nap = 1
	await get_tree().create_timer(1.4, false).timeout
	await _r("hv_1")
	await _r("hv_1a", 1, 0.6)
	await _r("hv_1b", 5, 0.6)
	_diara("nyaralas")
	await var_(1.0)
	await _r("hv_1c", 2, 1.0)
	_atrendez(0, true)
	_diara("cim")
	_zenere(-13.0)
	Beall.hang("taps", -24.0, 1.1)
	await _r("hv_2")
	await var_(0.6)
	_zenere(-24.0)
	await _r("hv_2b")
	_porszi = true
	Beall.hatterhang("motor", -20.0, true)
	await _r("hv_3")
	await _csend()
	if _porszi:
		await _r("hv_por")
	await _szun()
	await _r("hv_4")
	await _szun()
	_nap = 2
	_diara("szintek")
	Beall.hang("ding", -18.0, 1.6)
	await _r("hv_5")
	if Beall.nyelt > 0:      # amit lenyelt, az itt beleegyezés
		await _r("hv_egy")
		if not await Nyel.fut(self, _ul, "hv_egy_b", 6.0, Vector2(272, 187), 1):
			await _r("hv_ra")
		await var_(0.6)
	else:      # ha semmit nem nyelt le, akkor megkérdezik, és a választ nem várják meg
		await _r("hv_egy2", 0, 0.4)
		await _r("hv_egy3")
	await _szun()
	_nap = 3
	_diara("abra")
	Beall.hang("ding", -18.0, 1.6)
	await _r("hv_6")
	await _kereses()
	await _r("hv_7")
	await _szun()
	await var_(0.6)
	await _r("hv_8")
	await _atrendez(1)
	await var_(0.7)
	await _r("hv_10")
	_baba = true
	_uzen("hv_tb")
	await _atrendez(2)
	_orom(14)
	await var_(0.7)
	await _r("hv_11")
	_beszel = VENDEG
	await get_tree().create_timer(2.2, false).timeout
	_pislog = 0.2
	await get_tree().create_timer(1.6, false).timeout
	_beszel = -1
	await _r("hv_12")
	_nap = 4
	_zenere(-14.0)
	await _taps()
	_zenere(-24.0)
	_kez = 0.0
	await _szun()
	await _r("hv_13")
	await get_tree().create_timer(1.6, false).timeout
	await _szun()
	await _r("hv_14", 0, 1.4)
	Beall.hatterhang("", 0, true)
	_zenere(-60.0)
	for i in [0, 3, 1, 7, 2, 5, 4]:
		_van[i] = false
		Beall.hang("csippan", -24.0, 0.7)
		await get_tree().create_timer(0.2 if i != 5 else 1.0, false).timeout
	_dia = ""
	_kilephet = true
	_val = _ki_gomb().get_center()
	sugo("sug_kilep")
	Beall.kesobb(9.0, func(): if _kilephet: _kilepett.emit())
	await _kilepett
	_kilephet = false
	sugo("")
	Beall.hang("kattan", -10.0, 0.7)
	_van.clear()
	var tw := create_tween()
	tw.tween_property(self, "_kepernyo", 0.0, 0.4)
	await get_tree().create_timer(0.9, false).timeout
	Beall.hang("ding", -12.0, 1.7)
	_kartya = 1
	_val = _igen().get_center()
	Beall.kesobb(9.0, func(): if _kartya > 0: _elfogadta.emit())
	await _elfogadta
	_kartya = 0
	Beall.hang("csippan", -14.0, 1.2)
	await get_tree().create_timer(0.3, false).timeout
	await _valtas(_targyal)

# „Senkinek nem kell aggódnia”: a fekete kockák egyenként bekapcsolódnak
func _csend() -> void:
	await get_tree().create_timer(0.4, false).timeout
	_bev["mind"] = true
	Beall.hang("csippan", -24.0, 1.5)
	await get_tree().create_timer(0.8, false).timeout

func _kereses() -> void:
	await _szun()
	_megvan = false
	_keres = true
	if not _van.has("volt"):
		_val = _doboz(8).get_center()
		_van["volt"] = true
	sugo("sug_integet" if _sotet else "sug_abra")
	var ido := 0.0
	while not _megvan:
		await get_tree().process_frame
		ido += get_process_delta_time()
		if ido > 16.0 and not _jel and Beall.magatol_be:      # aki nem találja, annak is megy tovább a hívás
			_ez(OV)
		if _jel:
			_keres = false
			await _szun()
			_keres = true
			sugo("sug_integet" if _sotet else "sug_abra")
	_keres = false
	sugo("sug_integet" if _sotet else "")
	Beall.hang("koppan", -14.0, 1.2)
	await var_(0.5)

func _atrendez(v: int, rogton := false) -> void:
	_valt = v
	var uj: Array = []
	for d in DOBOZ:
		uj.append(d[v] if d[v].x >= 0.0 else Vector2(3, -1))
	if rogton:
		_hely_ = uj
		return
	_megvan = false
	var regi := _hely_.duplicate()
	Beall.hang("meghajto", -20.0, 1.3)
	var tw := create_tween()
	tw.tween_method(func(k: float):
		for i in uj.size():
			var u := clampf(k * 1.8 - (i * 5 % 14) / 14.0 * 0.8, 0.0, 1.0)
			_hely_[i] = regi[i].lerp(uj[i], u * u * (3.0 - 2.0 * u)), 0.0, 1.0, 2.0)
	await tw.finished

# ha közben jelentkezőnek látszott, most szólítják
func _szun() -> void:
	if not _kam and not _van.has("kam"):
		_van["kam"] = true
		await _r("hv_kam")
	if _szivet and not _van.has("sziv"):
		_van["sziv"] = true
		await _r("hv_sz")
	if not _jel:
		return
	_jel = false
	if _hany >= 3:      # három után már senki nem figyel föl rá, a hívás megy tovább
		return
	_magaban = 1.4      # mindenki elhallgat, és Bluemet nézi
	_kez = 5.0
	await get_tree().create_timer(1.3, false).timeout
	_hany += 1
	await _r("hv_j%d" % _hany)
	if _hany == 3:
		return
	_mondat = true
	sugo("")
	var mit: Array = [["hq_a", ["hq_a1", "hq_a2", "hq_a3"]], ["hq_b", ["hq_b1", "hq_b2"]], ["hq_c", ["hq_c1", "hq_c2"]]]
	for i in mini(Beall.nyelt, 2):      # ahányat lenyelt, annyival kevesebb kérdése maradt
		mit[0][1].pop_front()
	var ki: Array = await Mondat.fut(self, _ul, mit, 22.0)
	_ul.frame = 1
	await mond_szoveg(null, Mondat.szoveg(ki), {"hol": Vector2(272, 187), "auto": 1.0})
	_mondat = false
	_all = 0.0
	if _nema:
		await _r("hv_nema")
		return
	if ki.size() < 2:
		await _r("hv_rn")
		return
	await _r("hv_r" + ki[0].right(1))
	if ki[0] == "hq_b":
		_nyitott = "v"
	elif ki[0] == "hq_a" and _nyitott == "":
		_nyitott = "k"

# Mindenki szívecskét küld és tapsol. Bluem keze elindul, aztán megáll. Mire mégis tapsol egyet, már csend van.
var _tapsol := false
var _tapsok := 0
var _magaban := 0.0
var _szivek: Array = []
func _taps() -> void:
	if _sotet:
		_sotet = false
		Beall.hang("kattan", -12.0, 0.9)
	await _r("hv_t", 0, 0.8)
	_tapsol = true
	sugo("sug_taps")
	var ido := 0.0
	while ido < (4.0 if _tapsok == 0 else 3.4):
		await get_tree().process_frame
		var dt := get_process_delta_time()
		ido += dt
		if randf() < dt * 9.0:
			var i: int = [0, 1, 2, 3, 4, 5, 7].pick_random()
			if _van.get(i, false):
				_szivek.append([Vector2(CSEMPE[i][0] + randf_range(8, 48), CSEMPE[i][1] + 26), 0.0])
				Beall.hang("taps", -20.0, randf_range(0.85, 1.2))
	_tapsol = false
	sugo("")
	_ul.frame = 0
	await get_tree().create_timer(1.4, false).timeout      # mindenki abbahagyta
	_ul.frame = 2
	await get_tree().create_timer(0.3, false).timeout
	_ul.frame = 1
	Beall.hang("taps", -2.0, 0.92)
	_magaban = 2.6
	_szivek.append([Vector2(CSEMPE[BLUEM][0] + 30, CSEMPE[BLUEM][1] + 26), 0.0])
	await get_tree().create_timer(0.5, false).timeout
	_ul.frame = 0
	await get_tree().create_timer(1.9, false).timeout
	await _r("hv_rn")

func _tapsna() -> void:      # félúton meggondolja magát
	if _ul.frame != 0:
		return
	_tapsok += 1
	_ul.frame = 1
	await get_tree().create_timer(0.22, false).timeout
	if _tapsol:
		_ul.frame = 2 if _tapsok % 2 else 1
		Beall.hang("lepes", -28.0, 1.8)
		await get_tree().create_timer(0.45, false).timeout
	if _tapsol:
		_ul.frame = 0

# --- mozdulatok ---
# A lámpának először csak kicsit int, hogy a kamerán ne látsszon. Arra nem gyullad ki.
var _felenk := 2
var _apro := 0.0
func _integet() -> void:
	if _kez > 0.0 and not _sotet and _elo():
		_reagal()
		return
	if _int > 0.0 or _apro > 0.0:
		return
	if _sotet and _felenk > 0:
		_felenk -= 1
		_apro = 0.8
		_ul.frame = 1 if _felenk > 0 else 2
		Beall.hang("lepes", -28.0, 1.9)
		return
	_int = 1.3
	_all = 0.0
	Beall.hang("lepes", -22.0, 1.6)
	if _sotet:
		await get_tree().create_timer(0.35, false).timeout
		_sotet = false
		Beall.hang("kattan", -12.0, 0.9)
		sugo("sug_abra" if _keres else "")
	if _kam and _elo():
		if not _jel:
			_uzen("hv_tk")      # a program jelentkezésnek veszi
			Beall.hang("ding", -18.0, 1.3)
		_jel = true
		_kez = 5.0

# A felület direkt szívatja (Virág, 2026-12-27): mire a némításhoz ér, a kéz gombja csúszik alá; a fölemelt kezet
# nem lehet letenni, a gomb szívecskét küld helyette. Szemmel látható, hogy a gomb mozdul, nem a játékos ront.
var _gx := [226.0, 254.0, 282.0]      # némítás, kamera, kéz
var _csel := 0
var _csere := false
var _tost := ""
var _tost_t := 0.0
var _szivet := false
func _gombok() -> Array:
	return _gx.map(func(x): return Rect2(roundf(x), 232, 22, 13))

func _figyel() -> void:      # a kijelölés vagy az egér a némításra ért
	if _csere or _csel >= 3 or not _elo() or _kartya > 0 or _kilephet or not _gombok()[0].has_point(_val):
		return
	_csel += 1
	_csere = true
	await get_tree().create_timer(0.16, false).timeout
	var a: float = _gx[0]
	var b: float = _gx[2]
	Beall.hang("csippan", -20.0, 1.6)
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(x: float): _gx[0] = x, a, b, 0.2)
	tw.tween_method(func(x: float): _gx[2] = x, b, a, 0.2)
	_uzen(["hv_uj", "hv_uj2", "hv_uj3"][_csel - 1])
	await tw.finished
	_csere = false

func _uzen(kulcs: String) -> void:
	_tost = Beall.t(kulcs)
	_tost_t = 3.4

func _reagal() -> void:      # a kéz fent marad, a gomb mást csinál
	_kez = 5.0
	_szivet = true
	_all = 0.0
	Beall.hang("ding", -16.0, 1.9)
	_uzen("hv_re")
	for i in 5:
		_szivek.append([Vector2(CSEMPE[BLUEM][0] + 10 + i * 10, CSEMPE[BLUEM][1] + 24), -0.12 * i])

func _ki_gomb() -> Rect2:
	return Rect2(316, 232, 30, 13)

func _igen() -> Rect2:
	return Rect2(196, 146, 72, 15)

func _nem() -> Rect2:
	return Rect2(276, 146, 72, 15)

func _doboz(i: int) -> Rect2:
	var h: Vector2 = _hely_[i]
	return Rect2((Vector2(144, 60) + Vector2(h.x * 52.0, h.y * 32.0)).round(), Vector2(48, 17))

# [terület, művelet, doboz sorszáma vagy -1]
func _celok() -> Array:
	if _kartya > 0:
		var l := [[_igen(), func(): _elfogadta.emit(), -1]]
		if _kartya == 1:
			l.append([_nem(), func(): _kartya = 2; _val = _igen().get_center(); Beall.hang("csippan", -16.0, 0.7), -1])
		return l
	var g := _gombok()
	var l := [[g[0], func(): _nema = not _nema; Beall.hang("kattan", -14.0, 1.3), -1], [g[1], func(): _kam = not _kam; Beall.hang("kattan", -14.0, 1.1), -1], [g[2], _integet, -1]]
	if _kilephet:
		l.append([_ki_gomb(), func(): _kilepett.emit(), -1])
	for i in 9:
		if i != BLUEM and i != 0 and _van.get(i, false):
			var n := i
			l.append([Rect2(CSEMPE[i][0], CSEMPE[i][1], 60, 36), func(): _nemit(n), -1])
	if _keres:
		for i in _hely_.size():
			if DOBOZ[i][_valt].x >= 0.0:
				var n := i
				l.append([_doboz(i), func(): _ez(n), i])
	return l

func _nemit(i: int) -> void:
	_nemitva[i] = not _nemitva.get(i, false)
	Beall.hang("kattan", -16.0, 1.0)
	if i == PORSZIVO and _porszi:
		_porszi = false
		Beall.hatterhang("", 0, true)

func _ez(i: int) -> void:
	if i == OV:
		_megvan = true
	else:
		Beall.hang("betu", -14.0, 0.7)

func _lep(d: Vector2) -> void:
	var jo := Vector2(-1, -1)
	var ertek := 9999.0
	for c in _celok():
		var q: Vector2 = c[0].get_center() - _val
		var e := q.dot(d)
		if e < 4.0:
			continue
		var k := e + absf(q.dot(Vector2(d.y, d.x))) * 2.2
		if k < ertek:
			ertek = k
			jo = c[0].get_center()
	if jo.x >= 0.0:
		_val = jo
		Beall.hang("betu", -20.0, 1.3)
		_figyel()

func _unhandled_input(e: InputEvent) -> void:
	if _fazis == "targyalo":
		if _ketto:
			return
		if e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			if _int <= 0.0:      # itt nem neki nyílik
				_int = 1.3
				Beall.hang("lepes", -22.0, 1.6)
		return
	if _fazis != "hivas":
		super._unhandled_input(e)
		return
	if _tapsol:
		if e.is_action_pressed("ok") and not e.is_echo() or e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_tapsna()
		return
	if _mondat:
		return
	var katt: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if _sotet and _kartya == 0 and not _kilephet and (e.is_action_pressed("ok") or katt):
		_integet()
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("balra"):
		_lep(Vector2.LEFT)
	elif e.is_action_pressed("jobbra"):
		_lep(Vector2.RIGHT)
	elif e.is_action_pressed("fel"):
		_lep(Vector2.UP)
	elif e.is_action_pressed("le"):
		_lep(Vector2.DOWN)
	elif e is InputEventMouse:
		_val = Vector2(-1, -1)
		if katt and e.position.x < 128.0 and _kartya == 0:
			_integet()
			return
		for c in _celok():
			if c[0].has_point(e.position):
				_val = c[0].get_center()
				if katt:
					c[1].call()
				else:
					_figyel()
				return
	elif e.is_action_pressed("ok"):
		if _val.x < 0.0 and (_kilephet or _kartya > 0):      # az egér elvitte a kijelölést: visszaáll arra, ami most kell
			_val = _ki_gomb().get_center() if _kilephet else _igen().get_center()
			return
		for c in _celok():
			if c[0].has_point(_val):
				c[1].call()
				return

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_dt += dt
	for s in _szirom:
		s[1] += dt
	_szirom = _szirom.filter(func(s): return s[1] < 2.6)
	_pislog = maxf(0.0, _pislog - dt)
	_kez = maxf(0.0, _kez - dt)
	_tost_t = maxf(0.0, _tost_t - dt)
	_magaban = maxf(0.0, _magaban - dt)
	for s in _szivek:
		s[1] += dt
	_szivek = _szivek.filter(func(s): return s[1] < 1.6)
	if _apro > 0.0:
		_apro -= dt
		if _apro <= 0.0 and is_instance_valid(_ul):
			_ul.frame = 0
	if _viz > 0.0:
		_viz = minf(_viz + dt, 1.0)
	if _b_feny > 0.0:
		_b_feny = maxf(0.0, _b_feny - dt)
		if _b_feny == 0.0 and is_instance_valid(_kolle):
			_kolle.modulate = Color(0.16, 0.16, 0.27)
			Beall.hang("kattan", -20.0, 0.6)
	var volt := _int
	_int = maxf(0.0, _int - dt)
	if is_instance_valid(_ul) and _ul:
		if _int > 0.0:
			_ul.texture = _int_kep
			_ul.frame = int(_int * 6.0) % 3
		elif volt > 0.0:
			_ul.texture = _ulo
			_ul.frame = 0
	if _fazis == "hivas" and _elo() and not _sotet and not _mondat and not _tapsol and _magaban <= 0.0 and _hany < 3:
		var elott := _var_lampa - _all
		_all += dt
		if elott < 3.5 and int(elott * 2.0) != int((elott - dt) * 2.0):      # mielőtt elalszik a lámpa
			Beall.rezeg(0.16, 0.0, 0.08)
		if _all > _var_lampa:
			_sotet = true
			_felenk = 2 if _var_lampa < 19.0 else 1
			_var_lampa = 19.0
			Beall.hang("kattan", -10.0, 0.6)
			sugo("sug_integet")

# --- a tárgyaló ---
func _targyal() -> void:
	_kepre(2, "targyalo")
	_sotet = false
	_int = 0.0
	if _ul == null:
		_ul = Sprite2D.new()
		_ul.hframes = 3
		_ul.offset = Vector2(0, -29)
		_ul.material = elfeny_anyag
		add_child(_ul)
	_ul.texture = _ulo
	_ul.frame = 0
	_ul.z_index = 1
	_ul.position = Vector2(158, 236)
	fenyforras([[Vector2(146, 40), 240.0, Color(1.0, 0.9, 0.7, 0.6)], [Vector2(85, 90), 200.0, Color(0.7, 0.8, 0.95, 0.5)]])
	legkor({"feny": Vector2(240, 130), "sugar": Vector2(300, 180), "sotet": 0.45, "por": 0.2}, 480.0)
	Beall.hatterhang("eso", -24.0)
	if _mo:
		_mo.stop()
	await get_tree().create_timer(0.9, false).timeout
	_pislog = 0.18
	await get_tree().create_timer(0.7, false).timeout
	Beall.hang("dobban", -18.0, 1.4)
	var v := figura("vezeto", 460, 200, true)
	v.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(v, "modulate:a", 1.0, 0.3)
	await setal(v, 436, 30)
	await mond(v, "hv_v", {"auto": 1.3})
	tw = create_tween()
	tw.tween_property(v, "modulate:a", 0.0, 0.5)
	await setal(v, 460, 34)
	_figurak.erase(v)
	v.queue_free()
	await get_tree().create_timer(0.9, false).timeout
	await _kettesben()
	_sotet = true
	Beall.hang("kattan", -10.0, 0.6)
	await get_tree().create_timer(1.7, false).timeout
	_baba_kez = true
	_sotet = false
	Beall.hang("kattan", -10.0, 0.9)
	await get_tree().create_timer(0.9, false).timeout
	await _baba_mond("bb_8")
	_osszeg = "bb_om" if _kosz > 0 and _eln > 0 else "bb_ok" if _kosz > 0 else "bb_oe"      # a falon ott az összefoglaló: megint nem derül ki, mit gondolnak
	Beall.hang("ding", -14.0, 1.5)
	await get_tree().create_timer(3.4, false).timeout
	vege.emit(true)

# Amit a baba mond, az dicséretnek és lebaszásnak is hallatszik; Bluem mindig ugyanabból a kettőből választ, és soha nem tudja meg, melyik volt a jó.
# Az elnézést kérő széke minden alkalommal lejjebb szusszan. Ezt senki nem teszi szóvá.
var _kosz := 0
var _eln := 0
var _sul := 0.0
var _osszeg := ""
func _baba_mond(k: String) -> void:
	await mond(null, k, {"hol": Vector2(352, 188), "auto": 1.6})

func _kettesben() -> void:
	var sorok := ["bb_2", "bb_3", "bb_4", "bb_5", "bb_6"]
	sorok.shuffle()
	for k in ["bb_1", sorok[0], sorok[1], "bb_7"]:
		await _baba_mond(k)
		_pislog = 0.16
		await get_tree().create_timer(0.3, false).timeout
		_ketto = true
		var mit: int = await Ketto.valaszt(self, ["bb_ko", "bb_el"])
		_ketto = false
		if mit == 0:
			_kosz += 1
			_ul.frame = 1
			await get_tree().create_timer(0.5, false).timeout
			_ul.frame = 0
		else:
			_eln += 1
			_ul.frame = 2
			Beall.hang("ero_shh", -20.0, 1.3)
			create_tween().tween_property(self, "_sul", _eln * 2.0, 0.5).set_trans(Tween.TRANS_SINE)
			await get_tree().create_timer(0.8, false).timeout
			_ul.frame = 0
		await get_tree().create_timer(0.5, false).timeout
	await get_tree().create_timer(0.6, false).timeout

# --- rajz ---
func _hatul(r: Rajz) -> void:
	if _fazis == "folyoso":
		_folyoso_elol(r)
	if _fazis == "targyalo":
		var le := roundf(_sul)
		r.draw_texture_rect_region(APRO, Rect2(134, 236 - 14, 40, 14), Rect2(0, 34, 40, 14))
		r.draw_texture_rect_region(APRO, Rect2(134, 236 - 48 + le, 40, 36), Rect2(0, 0, 40, 36))
		if is_instance_valid(_ul):
			_ul.position.y = 236.0 + le
		if _osszeg != "":      # a fali képernyőn
			r.p(199, 55, 94, 53, Color("e9e4d4"))
			r.p(199, 55, 94, 3, Color("d8567e"))
			Iras.rajzol(r, Beall.t("bb_cim"), Vector2(205, 63), Color("7c8094"))
			var y := 76.0
			var sor := ""
			for sz in Beall.t(_osszeg).split(" "):
				if Iras.szeles(sor + sz) > 82:
					Iras.rajzol(r, sor.strip_edges(), Vector2(205, y), Color("26222e"))
					y += 11.0
					sor = ""
				sor += sz + " "
			Iras.rajzol(r, sor.strip_edges(), Vector2(205, y), Color("26222e"))
	if _fazis != "folyoso":
		return
	if _b_feny > 0.0:      # a B fülkében is ég a lámpa
		r.draw_texture_rect_region(KEP, Rect2(177, 81, 66, 118), Rect2(297, 81, 66, 118))
	if _viz > 0.0:
		r.p(19, 146, 6, 6, Color("ece6d8"))
		r.p(25, 147, 1, 3, Color("bcb3a8"))
		if _viz < 1.0:
			r.p(21, 141, 1, 5, Color("c4e8dc"))
		else:
			r.p(20, 146, 4, 1, Color("c4e8dc"))
			for i in 2:
				r.p(20 + i * 3 + roundf(sin(_t * 2.0 + i)), 143 - fposmod(_t * 5.0 + i * 3.0, 6.0), 1, 2, Color(1, 1, 1, 0.3))

func _elol(r: Rajz) -> void:
	if _fazis == "hivas":
		_hivas_rajz(r)
	elif _fazis == "targyalo":
		r.draw_set_transform(Vector2(359, 234), 0.0, Vector2(-1, 1))      # a baba széke az asztal felé fordul
		r.draw_texture_rect_region(APRO, Rect2(-20, -48, 40, 48), Rect2(0, 0, 40, 48))
		r.draw_set_transform(Vector2.ZERO)
		var cs := 14 if _pislog > 0.0 else 0
		r.draw_texture_rect_region(BABA, Rect2(352, 196, 14, 20), Rect2(56 + cs, 0, 14, 20))
		if _baba_kez:
			r.p(350, 200, 2, 9, Color("ece6d8"))
			r.p(350, 200, 1, 9, Color("ffffff"))
			r.p(350, 197, 2, 3, Color("e8b896"))
			r.p(352, 208, 1, 2, Color("ece6d8"))
		if _sotet:
			r.p(0, 0, 480, 270, Color(0.03, 0.04, 0.1, 0.8))

func _keret(r: Rajz, h: Rect2, c: Color) -> void:
	r.p(h.position.x - 1, h.position.y - 1, h.size.x + 2, 1, c)
	r.p(h.position.x - 1, h.end.y, h.size.x + 2, 1, c)
	r.p(h.position.x - 1, h.position.y - 1, 1, h.size.y + 2, c)
	r.p(h.end.x, h.position.y - 1, 1, h.size.y + 2, c)

func _hivas_rajz(r: Rajz) -> void:
	if _sotet:      # a fülkében csak a gép világít
		r.p(0, 0, 132, 270, Color(0.03, 0.03, 0.09, 0.74))
		r.p(95, 197, 1, 13, Color(0.7, 0.85, 1.0, 0.7))
		for i in 4:
			r.p(66 + i * 7, 196 - i * 2, 7, 16 + i * 2, Color(0.55, 0.7, 0.95, 0.05 + i * 0.02))
	if _kepernyo <= 0.0:
		r.p(136, 8, 340, 240, Color("0a0c15"))
		if _kartya > 0:
			_kartya_rajz(r)
		return
	_erzekelo(r)
	Snitt.logo(r, 141, 9, SARGA, TENTA)
	Iras.rajzol(r, Beall.t("hv_cim"), Vector2(156, 10), Color("ece6d8"))
	if _nap > 0 and _nyitott == "":
		var na := Beall.t("hv_n%d" % _nap)
		Iras.rajzol(r, na, Vector2(470 - Iras.szeles(na), 10), Color("f8c468"))
	if _nyitott != "":
		var s := Beall.t("hv_ny_" + _nyitott)
		Iras.rajzol(r, s, Vector2(470 - Iras.szeles(s), 10), Color("f6b85a"))
	_dia_rajz(r)
	for i in 9:
		_csempe_rajz(r, i)
	for s in _szirom:
		if s[1] < 0.0:
			continue
		var u: float = s[1] / 2.6
		_virag(r, (s[0] + Vector2(roundf(sin(s[1] * 3.0 + s[0].x) * 5.0), -roundf(u * 46.0))).round(), minf(1.0, (1.0 - u) * 2.5), s[2])
	for s in _szivek:
		if s[1] < 0.0:
			continue
		var u: float = s[1] / 1.6
		var q: Vector2 = s[0] + Vector2(roundf(sin(s[1] * 5.0 + s[0].x) * 2.0), -roundf(u * 24.0))
		r.minta([".aa.aa.", "abaaaaa", "aaaaaaa", ".aaaaa.", "..aaa..", "...a..."], q - Vector2(3, 3), {"a": Color(0.86, 0.34, 0.38, minf(1.0, (1.0 - u) * 2.5)), "b": Color(1, 0.8, 0.78, minf(1.0, (1.0 - u) * 2.5))})
	if _magaban > 0.0:
		_keret(r, Rect2(CSEMPE[BLUEM][0], CSEMPE[BLUEM][1], 60, 36), Color("f6b85a"))
	_gomb_rajz(r)
	if _tost_t > 0.0:
		var sz := Iras.szeles(_tost)      # a dia jobb szélén, hogy ne a címére essen
		var tx := DIA.end.x - sz - 14.0
		var ty := 43.0 if _dia == "abra" else 54.0
		r.p(tx, ty, sz + 12, 14, Color("e08a2a"))
		r.p(tx + 1, ty + 1, sz + 10, 12, Color("ece6da"))
		Iras.rajzol(r, _tost, Vector2(tx + 6, ty + 1), Color("22283e"))
	if _val.x >= 0.0 and not _mondat:
		for c in _celok():
			if c[0].has_point(_val):
				_keret(r, c[0].grow(1), Color("f6b85a"))
				if c[2] >= 0 and _nev(c[2]) != Beall.t("hr_%d" % c[2]):
					_cimke(r, c[0], _nev(c[2]))
				break
	if _kepernyo < 1.0:
		r.p(136, 8, 340, 240, Color(0.04, 0.05, 0.08, 1.0 - _kepernyo))

func _nev(i: int) -> String:
	if i == OV and _valt > 0:
		return Beall.t("ho_13b" if _valt == 1 else "ho_13" + _nyitott)
	return Beall.t("ho_%d" % i)

func _cimke(r: Rajz, h: Rect2, s: String) -> void:      # a doboz szövege közelről
	var w := Iras.szeles(s) + 10
	var x := roundf(clampf(h.get_center().x - w / 2.0, 141.0, 403.0 - w))
	var y := h.end.y + 3
	r.p(x, y, w, 14, Color("f6b85a"))
	r.p(x + 1, y + 1, w - 2, 12, Color("fff4c4"))
	Iras.rajzol(r, s, Vector2(x + 5, y + 2), Color("26222e"))

func _dia_rajz(r: Rajz) -> void:
	var d := DIA
	match _dia:
		"var":      # céges várószoba, zenével
			_tavasz(r, _dt, false)
			var s := Beall.t("hv_var2" if fmod(Time.get_ticks_msec() * 0.001, 6.0) > 3.2 else "hv_var")
			Snitt.logo(r, d.get_center().x - 5, d.position.y + 44, TENTA, Color("ffe0a0"))
			Iras.rajzol(r, s, Vector2(roundf(d.get_center().x - Iras.szeles(s) / 2.0), d.position.y + 66), TENTA)
			for i in 3:
				r.p(d.get_center().x - 8 + i * 7, d.position.y + 84, 3, 3, TENTA if int(_t * 2.0) % 3 == i else Color("f8d8a8"))
		"cim":
			_tavasz(r, _dt, true)
		"szintek":
			_szintek(r)
		"asztal":      # Roland asztala: tele mappákkal
			r.p(d.position.x, d.position.y, d.size.x, d.size.y, Color("286e82"))
			for i in 8:
				r.p(d.position.x, d.position.y + 90 + i * 9, d.size.x, 9, Color("1f566c").lerp(Color("173f52"), i / 7.0))
			for i in 31:
				if (i * 7) % 11 == 3:
					continue
				var q := d.position + Vector2(8 + (i / 6) * 30 + (i * 5) % 4, 8 + (i % 6) * 24 + (i * 3) % 5)
				r.p(q.x, q.y, 7, 2, Color("d8c596"))
				r.p(q.x, q.y + 2, 15, 9, Color("ecdeb8") if i % 5 else Color("ece6d8"))
				r.p(q.x, q.y + 10, 15, 1, Color("b8a172"))
				r.p(q.x + 1, q.y + 13, 12, 1, Color("c4e8dc"))
		"nyaralas":
			for i in 10:
				r.p(d.position.x, d.position.y + i * 8, d.size.x, 8, Color("7d8fa6").lerp(Color("f6d3a8"), i / 9.0))
			r.p(d.position.x, d.position.y + 80, d.size.x, 46, Color("358a98"))
			for i in 16:
				r.p(d.position.x + 6 + (i * 61) % 236, d.position.y + 84 + (i * 17) % 38, 10 + (i * 5) % 12, 1, Color("6cbcb8"))
			r.p(d.position.x, d.position.y + 126, d.size.x, 34, Color("d8c596"))
			r.p(d.position.x, d.position.y + 125, d.size.x, 2, Color("ece6d8"))
			var n := d.position + Vector2(150, 92)      # napernyő, alatta Roland lába
			r.p(n.x + 6, n.y - 8, 2, 54, Color("5e4a36"))
			for i in 78:      # ívelt ernyő, cikkekre osztva
				var u := (i - 39) / 39.0
				var te := roundf(26.0 * (1.0 - sqrt(maxf(0.0, 1.0 - u * u))))
				var al := 28.0 + absf(sin((u + 1.0) * PI * 3.0)) * 3.0
				var ck := int((asin(clampf(u, -1.0, 1.0)) / PI + 0.5) * 6.0) % 2
				r.p(n.x - 32 + i, n.y - 38 + te, 1, al - te, (Color("c23446") if ck else Color("ece6d8")).darkened(0.18 if u > 0.55 else 0.0))
			r.p(n.x - 40, n.y + 40, 76, 5, Color("4aa4aa"))
			r.p(n.x - 34, n.y + 35, 40, 5, Color("c08666"))
			r.p(n.x - 38, n.y + 31, 4, 9, Color("daa07c"))
			r.p(n.x + 2, n.y + 33, 22, 7, Color("22283e"))
		"abra":
			_abra(r)
	if _mondat:      # hogy a választék olvasható legyen fölötte
		r.p(d.position.x, d.position.y, d.size.x, d.size.y, Color(0.08, 0.08, 0.14, 0.72))

# --- a Tavasz ébredése projekt diái ---
const VIRAG := [[Color("e87a9c"), Color("f8c468")], [Color("fff4e4"), Color("e8a03c")], [Color("8c7cd0"), Color("f8c468")]]
func _virag(r: Rajz, p: Vector2, a := 1.0, sz := 0) -> void:
	var c: Color = Color(VIRAG[sz][0], a)
	r.p(p.x, p.y - 2, 2, 1, c)
	r.p(p.x - 1, p.y - 1, 4, 1, c)
	r.p(p.x - 2, p.y, 6, 2, c)
	r.p(p.x - 1, p.y + 2, 4, 1, c)
	r.p(p.x, p.y + 3, 2, 1, c)
	r.p(p.x, p.y, 2, 2, Color(VIRAG[sz][1], a))

# egy nagy virág kinyílik: u 0: bimbó, 1: nyitva
func _nyilo(r: Rajz, tal: Vector2, mag: float, u: float, sz: int) -> void:
	var fo := tal - Vector2(0, roundf(mag * clampf(u * 2.0, 0.15, 1.0)))
	r.p(tal.x, fo.y, 2, tal.y - fo.y, Color("4a8a50"))
	var lev := roundf((tal.y - fo.y) * 0.45)
	if u > 0.3:
		r.p(tal.x + 2, tal.y - lev, 5, 2, Color("6aa85c"))
		r.p(tal.x + 4, tal.y - lev - 1, 4, 1, Color("6aa85c"))
		r.p(tal.x - 5, tal.y - lev - 5, 5, 2, Color("6aa85c"))
		r.p(tal.x - 6, tal.y - lev - 6, 4, 1, Color("6aa85c"))
	var ny := clampf(u * 1.6 - 0.6, 0.0, 1.0)
	var q := roundf(2.0 + ny * 4.0)
	var ki := roundf(ny * 6.0)
	var c: Color = VIRAG[sz][0]
	for e in [Vector2(0, -1), Vector2(0.95, -0.31), Vector2(0.59, 0.81), Vector2(-0.59, 0.81), Vector2(-0.95, -0.31)]:
		Kocka.kor(r, (fo + Vector2(1, 0) + e * ki).round(), q, c)
	for e in [Vector2(0.59, 0.81), Vector2(-0.59, 0.81)]:
		Kocka.kor(r, (fo + Vector2(1, 0) + e * ki).round(), maxf(1.0, q - 2.0), c.darkened(0.1))
	if ny > 0.2:
		Kocka.kor(r, fo + Vector2(1, 0), 3.0, VIRAG[sz][1])

# napfelkelte lapos sávokban, lent nyíló virágok; a címlapon a projekt neve
func _tavasz(r: Rajz, t: float, cim: bool) -> void:
	var d := DIA
	r.p(d.position.x, d.position.y, d.size.x, d.size.y, Color("ffe9c0"))
	var kel := 1.0 - pow(1.0 - clampf(t / 1.8, 0.0, 1.0), 3.0)
	var k := Vector2(d.get_center().x, d.position.y + 150 - roundf(kel * 26.0))
	for i in 12:      # lassan forduló sugarak
		var f := i * TAU / 12.0 + t * 0.05
		for q in range(44, 190, 3):
			var o := k + Vector2(cos(f), sin(f)) * q
			var w := roundf(q * 0.13)
			if o.y > d.position.y and o.y < d.position.y + 128 and o.x - w > d.position.x and o.x + w < d.end.x:
				r.p(roundf(o.x - w), roundf(o.y), w * 2.0, 3, Color("ffdc9c"))
	for i in 38:      # a nap korongja a domb mögött
		var y := k.y - 38 + i
		var w := roundf(sqrt(maxf(0.0, 38.0 * 38.0 - (38.0 - i) * (38.0 - i))))
		if y < d.position.y + 132:
			r.p(k.x - w, y, w * 2.0, 1, Color("f4a850"))
	for x in range(int(d.position.x), int(d.end.x)):      # két domb
		var a := roundf(126.0 + sin(x * 0.021) * 7.0)
		r.p(x, d.position.y + a, 1, d.size.y - a, Color("8cc07c"))
		var b := roundf(138.0 + sin(x * 0.034 + 2.0) * 5.0)
		r.p(x, d.position.y + b, 1, d.size.y - b, Color("6aa85c"))
	for i in 9:
		_nyilo(r, Vector2(d.position.x + 16 + i * 29, d.end.y - 2 - (i * 5) % 7), 16.0 + (i * 7) % 11, clampf((t - 0.5 - i * 0.16) / 1.5, 0.0, 1.0), i % 3)
	if not cim:
		return
	for i in 2:
		var kep: Texture2D = _szo["tav%d" % (i + 1)]
		var u := 1.0 - pow(1.0 - clampf((t - 0.3 - i * 0.25) / 0.6, 0.0, 1.0), 3.0)
		var hely := Vector2(d.position.x + 18 + i * 16, d.position.y + 14 + i * 30)
		var latsz := roundf(kep.get_width() * u)
		if latsz > 0.0:
			r.draw_texture_rect_region(kep, Rect2(hely, Vector2(latsz, 28)), Rect2(0, 0, latsz, 28))
	if t > 1.3:
		Snitt.logo(r, d.end.x - 74, d.position.y + 9, TENTA, Color("ffe0a0"))
		Iras.rajzol(r, "bleibe", Vector2(d.end.x - 60, d.position.y + 11), TENTA)
		Iras.rajzol(r, Beall.t("hv_d1"), Vector2(d.position.x + 36, d.position.y + 78), Color("a84a2c"))

func _fejlec(r: Rajz) -> void:
	var d := DIA
	r.p(d.position.x, d.position.y, d.size.x, d.size.y, Color("fff8e8"))
	r.p(d.position.x, d.position.y, d.size.x, 15, SARGA)
	r.p(d.position.x, d.position.y + 15, d.size.x, 1, Color("c47a2c"))
	Snitt.logo(r, d.position.x + 4, d.position.y + 2, TENTA, Color("ffe0a0"))

# laposabb lesz: négy szintből hat, csak szélesebb rajzon
func _szintek(r: Rajz) -> void:
	var d := DIA
	_fejlec(r)
	var kep: Texture2D = _szo["lapos"]
	r.draw_texture(kep, Vector2(d.position.x + 12, d.position.y + 20))
	for o in 2:
		var n := 4 + o * 2
		var kx := d.position.x + 62 + o * 134
		for i in n:
			var u := clampf((_dt - 0.4 - o * 1.3 - i * 0.16) / 0.3, 0.0, 1.0)
			if u <= 0.0:
				continue
			var w := roundf(((14.0 + i * 22.0) if o == 0 else (24.0 + i * 18.0)) * u)
			var y := d.position.y + 130 - (n - i) * 13
			var uj: bool = o == 1 and i in [1, 2]      # a két új szint
			var sz: Array = [Color("c04c78"), Color("fbc8d6")] if uj else [Color("3f8f78"), Color("bfe6d2")]
			r.p(kx - w / 2, y, w, 11, sz[0])
			r.p(kx - w / 2 + 1, y + 1, maxf(0.0, w - 2), 9, sz[1])
			if uj and u >= 1.0:
				_virag(r, Vector2(kx - 1, y + 4), 1.0, 0)
		var s := Beall.t("hv_d%d" % (2 + o))
		if _dt > 0.4 + o * 1.3:
			Iras.rajzol(r, s, Vector2(roundf(kx - Iras.szeles(s) / 2.0), d.position.y + 136), TENTA)
	if _dt > 1.4:
		for i in 9:      # nyíl
			r.p(d.position.x + 122 + i, d.position.y + 100 - mini(i, 8 - i) * 0, 1, 2, SARGA)
		for i in 5:
			r.p(d.position.x + 131 + i, d.position.y + 96 + i, 1, 10 - i * 2, SARGA)

func _abra(r: Rajz) -> void:
	var d := DIA
	_fejlec(r)
	var x := d.position.x + 24      # melyik változatot látjuk
	for i in 3:
		var s := Beall.t("hv_l%d" % i)
		var w := Iras.szeles(s) + 12
		if i == _valt:
			r.p(x, d.position.y + 2, w, 12, TENTA)
		Iras.rajzol(r, s, Vector2(x + 6, d.position.y + 3), Color("ffe9c0") if i == _valt else Color("8a5220"))
		x += w
		if i < 2:
			for q in 3:
				r.p(x + 3 + q, d.position.y + 6 + q, 1, 5 - q * 2, Color("8a5220"))
			x += 9
	var szar := Color("6aa85c")
	var kesz := clampf(_dt / 1.2, 0.0, 1.0) if _valt == 0 else 1.0
	for i in range(1, _hely_.size()):      # indák: a vonalak a fölöttük lévőhöz futnak
		var h: Vector2 = _hely_[i]
		if h.y < 0.6 or (i == OV + 1 and not _baba) or kesz < 0.3 + i * 0.05:
			continue
		var b := _doboz(i)
		var kx := b.get_center().x
		if h.y < 1.5:
			var f := _doboz(0)
			var ky := roundf(lerpf(f.end.y, b.position.y, 0.5))
			r.p(kx, ky, 2, b.position.y - ky, szar)
			r.p(minf(kx, f.get_center().x), ky, absf(kx - f.get_center().x) + 2, 2, szar)
			r.p(f.get_center().x, f.end.y, 2, ky - f.end.y, szar)
			r.p(kx + 2, ky + 3, 3, 1, Color("8cc07c"))
		elif i == OV and _valt == 1:      # az övé csak szaggatott
			for q in 4:
				r.p(kx, b.position.y - 15 + q * 4, 2, 2, Color("b0b2b0"))
		else:
			var fol := 15.0      # a legközelebbi doboz ugyanabban az oszlopban
			for q in range(1, 4):
				if _hely_.any(func(v): return absf(v.x - h.x) < 0.5 and absf(v.y - h.y + q) < 0.5):
					fol = 32.0 * q - 17.0
					break
			var fonok: bool = i == OV and _baba and _valt == 2
			r.p(kx - (1 if fonok else 0), b.position.y - fol, 4 if fonok else 2, fol, SARGA if fonok else szar)
			r.p(kx + 2, b.position.y - fol + 5, 3, 1, Color("8cc07c"))
	for i in _hely_.size():
		if (i == OV + 1 and not _baba) or _hely_[i].y < -0.2 or kesz < i * 0.05:
			continue
		var b := _doboz(i)
		var ove := i == OV and _megvan
		var c: Array = OSZT[i]
		r.p(b.position.x + 1, b.position.y + 2, b.size.x, b.size.y, Color(0.4, 0.3, 0.2, 0.16))
		r.p(b.position.x, b.position.y, b.size.x, b.size.y, SARGA if ove else c[0])
		r.p(b.position.x + 1, b.position.y + 3, b.size.x - 2, b.size.y - 4, Color("fff4c4") if ove else c[1])
		var s := Beall.t("hr_%d" % i)
		var bx := roundf(b.get_center().x - Iras.szeles(s) / 2.0)
		if i == OV + 1:      # a fényképe is fent van már
			r.draw_texture_rect_region(BABA, Rect2(b.position.x + 3, b.position.y + 3, 14, 13), Rect2(56, 0, 14, 13))
			bx = b.position.x + 22
		Iras.rajzol(r, s, Vector2(bx, b.position.y + 5), Color("9a9a94") if i in [6, 10] else TENTA)
		if i % 3 == 0 or ove:
			_virag(r, Vector2(b.end.x - 2, b.position.y), 1.0, 0 if i % 2 else 2)
		if ove:
			_keret(r, b.grow(1 + int(_t * 2.0) % 2), SARGA)

# A fülke mozgásérzékelője: zöld, amíg mozgást lát; ha Bluem nem mozdul, a fénysora elfogy, és elalszik a lámpa. A táblája a falon mondja, mit kell tenni.
func _erzekelo(r: Rajz) -> void:
	var u := 0.0 if _sotet else clampf(1.0 - _all / _var_lampa, 0.0, 1.0)
	r.p(115, 62, 15, 27, Color("10131f"))
	r.p(116, 63, 13, 25, Color("ece6d8"))
	r.p(120, 66, 5, 3, Color("e8a03c") if not _sotet else Color("8594af"))      # lámpa
	r.p(121, 69, 3, 1, Color("7c8094"))
	r.p(121, 74, 3, 3, TENTA)      # integető ember
	r.p(120, 78, 5, 7, TENTA)
	var fel := int(_t * 2.0) % 2
	r.p(125, 77 - fel, 1, 3, TENTA)
	r.p(126, 74 - fel, 1, 3, TENTA)
	for i in 5:      # a lámpa fénysora
		var eg := u > i / 5.0
		r.p(57 + i * 4, 84, 3, 1, (Color("6ad07c") if u > 0.4 else Color("f6b85a") if u > 0.2 else Color("ff6a62")) if eg else Color("3a2c34"))
	if u < 0.2 and not _sotet and _elo():
		r.p(32, 77, 68, 170, Color(0.03, 0.03, 0.09, 0.22))

func _csempe_rajz(r: Rajz, i: int) -> void:
	var h := Rect2(CSEMPE[i][0], CSEMPE[i][1], 60, 36)
	if not _van.get(i, false):
		return
	var k: int = CSEMPE[i][2]
	var nev := "hn_%d" % i
	match i:
		0: k = 1 if _dia == "nyaralas" else 0
		1: k = 3 + int(_t * 3.0) % 2
		2: k = 5 + int(_t * 0.9) % 2
		4: k = 8 + int(_t * 2.0) % 2
		3, 5: k = k if _bev.has("mind") else -1
		VENDEG:
			if _baba and _valt == 2:
				k = 15 if _pislog > 0.0 or fposmod(_t, 7.0) < 0.12 else 14
				nev = "hn_6b"
		BLUEM: k = -1 if not _kam else 13 if _sotet else 12 if _int > 0.0 else 11
	if k >= 0:
		var rezeg := 1.0 if i == 1 and int(_t * 7.0) % 3 == 0 else 0.0
		r.draw_texture_rect_region(ARC, Rect2(h.position + Vector2(0, 0), h.size), Rect2(k * 60, rezeg, 60, 36 - rezeg))
	else:
		r.p(h.position.x, h.position.y, 60, 36, Color("30354c"))
		var c := h.position + Vector2(30, 13)
		Kocka.kor(r, c, 9.0, [Color("7a2652"), Color("286e82"), Color("a85a1e")][i % 3])
		var b := Beall.t(nev).left(1)
		Iras.rajzol(r, b, (c - Vector2(Iras.szeles(b) / 2.0, 4)).round(), Color("ece6d8"))
	var s := Beall.t(nev)
	var w := Iras.szeles(s) + 4
	var nem_: bool = _nemitva.get(i, false) or (i == BLUEM and _nema)
	r.p(h.position.x, h.end.y - 10, w + (8 if nem_ else 0), 10, Color(0.05, 0.05, 0.1, 0.72))
	Iras.rajzol(r, s, Vector2(h.position.x + 2, h.end.y - 10), Color("ece6d8"))
	if nem_:
		_mik(r, Vector2(h.position.x + w + 1, h.end.y - 9), Color("ff6a62"), true)
	if i == BLUEM and _kez > 0.0:
		_tenyer(r, h.position + Vector2(3, 3), Color("f6b85a"))
	if _beszel == i or (i == PORSZIVO and _porszi and _beszel < 0):
		_keret(r, h, Color("f6b85a"))

func _mik(r: Rajz, p: Vector2, c: Color, at := false) -> void:
	r.p(p.x + 2, p.y, 2, 5, c)
	r.p(p.x + 1, p.y + 5, 4, 1, c)
	r.p(p.x + 2, p.y + 6, 2, 2, c)
	if at:
		for i in 6:
			r.p(p.x + i, p.y + 1 + i, 1, 1, c)

func _tenyer(r: Rajz, p: Vector2, c: Color) -> void:
	for i in 4:
		r.p(p.x + 1 + i * 2, p.y + (1 if i in [0, 3] else 0), 1, 4, c)
	r.p(p.x + 1, p.y + 4, 7, 4, c)
	r.p(p.x, p.y + 4, 1, 2, c)

func _gomb_rajz(r: Rajz) -> void:
	var g := _gombok()
	for i in 3:
		var be: bool = [not _nema, _kam, _kez > 0.0][i]
		r.p(g[i].position.x, g[i].position.y, 22, 13, Color("3e4c6a") if be or i == 2 else Color("9c2438"))
		r.p(g[i].position.x, g[i].position.y, 22, 1, Color("52628a") if be or i == 2 else Color("c23446"))
	_mik(r, g[0].position + Vector2(8, 3), Color("ece6d8"), _nema)
	var k: Vector2 = g[1].position + Vector2(5, 4)
	r.p(k.x, k.y, 8, 6, Color("ece6d8"))
	r.p(k.x + 9, k.y + 1, 2, 4, Color("ece6d8"))
	if not _kam:
		for i in 10:
			r.p(k.x + i, k.y - 2 + i, 1, 1, Color("ece6d8"))
	_tenyer(r, g[2].position + Vector2(7, 3), Color("f6b85a") if _kez > 0.0 else Color("ece6d8"))
	var q := _ki_gomb()
	r.p(q.position.x, q.position.y, 30, 13, Color("c23446") if _kilephet else Color("6e1a2c"))
	r.p(q.position.x + 9, q.position.y + 5, 12, 2, Color("ece6d8"))
	r.p(q.position.x + 9, q.position.y + 7, 3, 2, Color("ece6d8"))
	r.p(q.position.x + 18, q.position.y + 7, 3, 2, Color("ece6d8"))

func _kartya_rajz(r: Rajz) -> void:
	r.p(180, 82, 256, 92, Color("ece6da"))
	r.p(180, 82, 256, 4, SARGA)
	Snitt.logo(r, 420, 89, SARGA, TENTA)
	r.draw_texture_rect_region(BABA, Rect2(190, 94, 28, 40), Rect2(56, 0, 14, 20))
	Iras.rajzol(r, Beall.t("hv_m1"), Vector2(230, 96), Color("7c8094"))
	Iras.rajzol(r, Beall.t("hv_m2" if _kartya == 1 else "hv_m3"), Vector2(230, 114), Color("26222e"))
	var i := _igen()
	if _val.x >= 0.0:
		var n: Rect2 = i if i.has_point(_val) or _kartya == 2 else _nem()
		_keret(r, n.grow(1), Color("e08a2a"))
	r.p(i.position.x, i.position.y, i.size.x, i.size.y, Color("286e82"))
	var s := Beall.t("hv_mi")
	Iras.rajzol(r, s, (i.get_center() - Vector2(Iras.szeles(s) / 2.0, 5)).round(), Color("ece6d8"))
	if _kartya == 1:
		var n := _nem()
		r.p(n.position.x, n.position.y, n.size.x, n.size.y, Color("bcb3a8"))
		s = Beall.t("hv_mn")
		Iras.rajzol(r, s, (n.get_center() - Vector2(Iras.szeles(s) / 2.0, 5)).round(), Color("26222e"))

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if _fazis != "hivas" or _mondat or _tapsol:
		return super.magatol()
	if _kartya > 0:
		_elfogadta.emit()
	elif _kilephet:
		_kilepett.emit()
	elif _sotet:
		_integet()
	elif _keres:
		_ez(OV)
	return true
