extends "res://scripts/haz.gd"
# Ugyanaz a ház, évtizedekkel később (Virág, 2026-12-26). Bluem 30: kimondja, hogy Terrence-szel él. Előbb senki nem felel rá, aztán összezördülnek (Virág, 2026-12-27).
# Onnantól telik a ház: gyűlnek a babák és a piaci holmik, a házban, az udvaron és a nyitott fészerben; a két szülő öregszik.
# Látogatások: 30 (nagyi járókerettel; Krampusz; egész hétvége), 37 (nagyi már nincs; egy nap), 41 (Dorka; egy-két óra). Az okot szöveg nem mondja ki.

const KIK := ["bluem_30", "bluem_37", "bluem_samli"]
const FIGURA := ["bluem_30", "bluem_37", "felnott"]
# [melyik, x közép, talp]: ebben a sorrendben gyűlnek
const HOLMI := [[4, 468, 264], [13, 443, 264], [12, 443, 240],
	[2, 456, 264], [2, 104, 189], [1, 467, 240], [7, 218, 256], [6, 440, 268], [9, 346, 189], [3, 52, 268], [5, 236, 256], [5, 455, 240], [10, 208, 117], [7, 462, 269], [1, 364, 189],
	[0, 452, 212], [14, 382, 189], [9, 446, 269], [13, 128, 117], [10, 47, 261], [11, 122, 189], [11, 474, 269], [2, 252, 256], [15, 320, 117], [14, 434, 240], [9, 304, 256], [15, 60, 269], [6, 226, 256], [1, 43, 269], [12, 90, 189], [8, 429, 268], [3, 336, 189]]
const DB := [3, 15, 32]
# további babák a padláson túl: [x, talp]
const BABAK := [[262, 138], [274, 138], [310, 138], [320, 138], [172, 134], [184, 134], [198, 134], [356, 142], [371, 158], [386, 174], [324, 176], [270, 167], [330, 167], [396, 171],
	[92, 246], [106, 230], [122, 216], [136, 204], [272, 239], [282, 239], [312, 239], [322, 239], [390, 235], [400, 235], [338, 189], [214, 189], [286, 138], [298, 138], [144, 189], [156, 189], [370, 189], [80, 189],
	[340, 256], [292, 256], [196, 256], [182, 256], [168, 256], [146, 256], [134, 117], [152, 117], [214, 117], [228, 117]]
const BDB := [0, 14, 42]

var masodik := false         # próbához: a 37 éves látogatástól
var rovid := false            # a harmadik látogatás később, külön jön (jatek.gd, haz41)
var honnan := 0               # mentésből: hányadik látogatás; +3, ha az előzőn nem mondta ki, hogy Terrence-szel él
var harmadik := false        # próbához: az utolsó látogatástól
var _ev := 0
var _kimondta := true        # megmondta-e, hogy Terrence-szel él
var _gombert := false        # apu gombért küldte
var _lapok: Array = []
var _kacat: Texture2D = load("res://art/haz/haz_kacat.png")
var _esik: Array = []        # [{k, x, y, t}]
var _eg2: Sprite2D
var _nagyi: AnimatedSprite2D
var _kep := 0.0              # mennyire ferde a kép a falon
var _izzo := 0.0
var _volt := {}
var _viszi := -1
var _apu: AnimatedSprite2D
var _keret := false
var _nyit := 0.0
var _terr: AnimatedSprite2D      # 31 éves kora óta együtt jönnek (Virág, 2026-12-26)

func _forog() -> void:
	_resz = 3
	_ures = true
	_szabad = false
	_kalap = true
	_ev = 2 if harmadik else 1 if masodik else honnan % 3
	_kimondta = honnan < 3
	_haz.region_rect.position.x = 480.0
	_eg.region_rect.position.x = 480.0
	Telefon.ad(self, 30, func(): return _szabad and _bl != null, func(f): _szabad = not f, func(): return {"u": 1.0, "le": false, "ido": "tf_itthon", "jel": 2, "itthon": true})
	_eg2 = hatter(load("res://art/haz/haz_eg.png"), 1, -11)
	_eg2.region_enabled = true
	_eg2.region_rect = Rect2(0, 0, 480, 270)
	_eg2.modulate.a = 0.0
	for i in 3:
		var s := hatter(load("res://art/haz/haz_romlas.png"), 1, -9)
		s.region_enabled = true
		s.region_rect = Rect2(i * 480, 0, 480, 270)
		s.modulate.a = 1.0 if i <= _ev else 0.0
		_lapok.append(s)
	Rajz.uj(self, -8, _kacat_rajz)
	_babakat(2)
	for i in BDB[_ev]:
		_baba(i, 0.0)
	_tvzaj = [0.0, 0.0]
	_szog = 0.5
	_csalad.papa.visible = false
	_csalad.nagy.visible = false
	for i in DB[_ev]:
		_esik.append({"i": i, "le": 0.0, "v": 0.0})
	_szol(_hangs[1], "sorozat", 0.92)
	_szol(_hangs[0], "valcer")
	_fedo.color.a = 1.0
	_beallit()
	_sotet(false, 1.2)
	while true:
		await _latogatas()
		if _ev == 2 or (rovid and _ev == 1):
			break
		await _evek()
		Beall.pont(_ev + (0 if _kimondta else 3))
	await get_tree().create_timer(2.4, false).timeout
	for p in _hangs + _hos:
		p.stop()
	vege.emit(true)

func _beallit() -> void:
	_szint = [Vector3(0.9, 0.95, 0.5), Vector3(0.2, 0.74, 0.5), Vector3(0.2, 0.8, 0.46)][_ev]
	_tvbe = [1.0 if _ev == 0 else 0.0, 1.0]
	_kep = 0.0 if _ev == 0 else 1.0
	_hangs[0].volume_db = -60.0
	if _ev > 0:
		_csalad.anyu.texture = load("res://art/haz/anyu_oreg_ul.png")
		_csalad["apu_"].texture = load("res://art/haz/apu_oreg_ul.png")
		_hangs[0].stop()

func _dolga(kulcs: String, szint: int, x: float, r: Rect2, fn: Callable) -> void:
	_dolog(szint, x, r, func(): _volt[kulcs] = true; fn.call())
	_dolgok[-1]["mit"] = kulcs

func _mit(d: Dictionary) -> String:
	return "vissza" if _kezben and d.get("mit", "") == "doboz" else super._mit(d)

func _fodolog(d: Dictionary) -> bool:
	if _gombert:
		return d.get("mit", "") in ["doboz", "mutat"]
	return d.get("mit", "") == ("kapu" if _volt.get("kesz", false) else "ul")

# látogatásról látogatásra messzebb áll a kanapétól, annál inkább, mennyi mindent hagyott rá másokra; szóba nem hozza senki
func _samlix() -> float:
	return SAMLI - _ev * (2.0 + (2.5 if Beall.otthon != "" else 0.0) + (2.5 if Beall.itelet else 0.0))

# --- egy látogatás ---
func _latogatas() -> void:
	_tavol()
	_volt = {}
	_kezben = false
	_viszi = -1
	_dolgok = []
	if _bl:
		_figurak.erase(_bl)
		_bl.queue_free()
	_bl = figura(FIGURA[_ev], -14, 262)
	_bl.z_index = 2
	for n in ui.get_children():
		if n is Telefon:
			n.ev = [30, 37, 41][_ev]
	if _ev > 0:
		_terr = figura("terrence", -34, 262)
		_terr.z_index = 2
		_terr.set_meta("s", 0.0)
	if _ev == 0:
		_nagyi = figura("nagyi_keret", 306, 256)
		_nagyi.set_meta("kor", 14.4)
		_nagyi.set_meta("kor_alap", 14.4)
		_nagyi.z_index = 1
		_topog()
	if _terr:
		setal(_terr, 24, 34)
	await setal(_bl, 46, 34)
	await _at(Vector2(84, 256))
	_s = _itt(0, 84)
	if _terr:
		_terr_be()
	_dolga("kutya", 0, 84, Rect2(8, 200, 82, 68), _udvarra)
	_dolga("ul", 1, _samlix(), Rect2(_samlix() - 9, 174, 20, 16), _leulok)
	_dolga("kep", 1, 112, Rect2(96, 134, 26, 20), _igazit)
	_nyit = 0.0
	_dolga("szoba", 1, 226, Rect2(222, 142, 24, 30), _szobanal)
	_dolga("tel", 1, 394, Rect2(394, 160, 18, 16), _telefon)
	if _ev == 0:
		_dolga("nagyi", 0, 290, Rect2(286, 206, 74, 50), _nagyinal)
	else:
		_dolga("doboz", 0, 312, Rect2(306, 226, 18, 14), _doboz_nyit)
		_dolgok[-1]["kell"] = func(): return not _elvitt()
		_dolga("mutat", 1, 272, Rect2(278, 156, 20, 32), _mutatja)
		_dolgok[-1]["kell"] = func(): return _kezben
		_dolga("izzo", 1, 300, Rect2(288, 124, 26, 14), _izzot)
		_dolga("baba", 2, 262, Rect2(244, 84, 70, 32), func(): _bpislog = 0.2)
	_szabad = true
	sugo("sug_haz")
	if _ev == 0:
		_szolal("anyu", "ht_a1", 1.4)
	elif _ev == 1:
		_szolal("apu_", "ht_b1", 1.4)
	else:
		_szolal("anyu", "ht_c1", 1.6)
	while not _volt.get("kesz", false):
		await get_tree().process_frame
	if _ev == 1 and not Beall.kathe:      # Käthe levele a gombok közt van
		await _szolal("apu_", "ht_gomb", 1.8)
		_gombert = true
		while not Beall.kathe:
			await get_tree().process_frame
		_gombert = false
	_dolgok[0].s = _itt(0, 108)      # a kapunál már indulás van; a kutyához még ki lehet menni
	_dolgok[0].r = Rect2(8, 240, 34, 28)
	var ki := {"b": false}
	_dolog(0, 84, Rect2(64, 200, 26, 58), func(): ki.b = true)
	_dolgok[-1]["mit"] = "kapu"
	while not ki.b:
		await get_tree().process_frame
	_szabad = false
	_celpontja = -1.0
	sugo("")
	if _ev == 0 and _nagyi:
		await mond(_nagyi, "ht_a9", {"auto": 1.6})
	if _ev == 1 and Beall.kathe and Beall.levele != 3:      # nem mutatta meg a levelet: az orgona akkor is szóba kerül, a kapuból hallja
		await _szolal("anyu", "kt_2", 1.4)
		await _szolal("apu_", "kt_5", 1.3)
		await _szolal("anyu", "kt_6", 1.5)
	await _at(Vector2(46, 266 if _ev == 1 else 262))
	if _terr:
		_terr.position = Vector2(66, 262)
		_terr.flip_h = true
		setal(_terr, -46, 32)
	await setal(_bl, -30, 32)
	_bl.visible = false
	if _terr:
		await get_tree().create_timer(1.2, false).timeout
		_figurak.erase(_terr)
		_terr.queue_free()
		_terr = null

func _terr_be() -> void:
	await setal(_terr, 46, 34)
	if _terr:
		_terr.position = Vector2(84, 256)
		_terr.set_meta("s", _itt(0, 84))
		_terr.set_meta("bent", true)

# Bluem után megy, néhány lépéssel mögötte; ha Bluem leül, megáll a kanapé mellett
func _terr_jar(dt: float) -> void:
	if _terr == null or not _terr.has_meta("bent") or not (_szabad or _ul):
		return
	var s: float = _terr.get_meta("s")
	var cel := _s
	if _ul:
		cel = _itt(1, 200.0)
	elif absf(_s - s) < 26.0:
		cel = s
	if absf(cel - s) < 1.5:
		if _terr.animation == "walk":
			allj(_terr)
			if _ul:
				_terr.flip_h = false
		return
	var uj := move_toward(s, cel, 58.0 * dt)
	var h := _hol(uj)
	_terr.flip_h = signf(uj - s) * signf(UT[h[1] + 1].x - UT[h[1]].x) < 0.0
	_terr.set_meta("s", uj)
	_terr.position = h[0]
	if _terr.animation != "walk":
		_terr.play("walk")

func _at(hova: Vector2) -> void:      # az ajtón át
	var tw := create_tween()
	tw.tween_property(_bl, "modulate:a", 0.0, 0.3)
	await tw.finished
	Beall.hang("dobban", -16.0, 0.8)
	_bl.position = hova
	_bl.flip_h = hova.x < 60.0
	tw = create_tween()
	tw.tween_property(_bl, "modulate:a", 1.0, 0.3)
	await tw.finished
	allj(_bl)

# nagyi a fotel és a kályha között, aprókat lépve
func _topog() -> void:
	var n := _nagyi
	while is_instance_valid(n) and _ev == 0:
		for x in [334.0, 300.0]:
			await setal(n, x, 6.0, false)
			if not is_instance_valid(n):
				return
			await get_tree().create_timer(2.5, false).timeout
			if not is_instance_valid(n):
				return

func _nagyinal() -> void:
	_szabad = false
	_bl.flip_h = _nagyi.position.x < _bl.position.x
	await mond(_nagyi, "ht_n2" if _volt.get("mondta", false) else "ht_n1", {"auto": 1.6})
	_szabad = true

# leül közéjük
func _leulok() -> void:
	_ul = true
	_bl.visible = false
	_ulo = _leul(KIK[_ev], _samlix() + 4.0, PADLO[1])
	_ulo.z_index = 1
	sugo("")
	_kozelit(2.0, Vector2(252, 156))
	await var_(1.2)
	if _ev == 0 and not _volt.get("mondta", false):
		await _kimondja()
	elif _ev == 1:
		if not _kimondta:      # amit nem mondott el, az most ott áll a kanapé mellett; senki nem szól
			_kimondta = true
			Beall.hang("kattan", -14.0, 0.8)
			_fal = -40.0
			await get_tree().create_timer(4.0, false).timeout
			Beall.hang("kattan", -12.0, 1.0)
			_fal = 9.0
			await var_(1.2)
		await _szolal("anyu", "ht_t1", 1.6)
		await mond(_terr, "ht_t2", {"auto": 1.3})
		await _szolal("anyu", "ht_tz1", 1.6)      # Terrence nem felel rá, csak elneveti magát
		await var_(0.9)
		await _szolal("anyu", "ht_b2", 1.6)
		await _szolal("apu_", "ht_b3", 1.6)
		await var_(1.2)
		await _szolal("apu_", "ht_tz2", 1.4)
		await mond(_terr, "ht_tz3", {"auto": 1.3})
		await _szolal("anyu", "ht_tz4", 1.6)
		_volt["kesz"] = true
	elif _ev == 2:
		await _szolal("anyu", "ht_c0", 1.6)
		await _szolal("anyu", "ht_c2", 1.8)
		_viszi = 2
		if Beall.allat:
			await _lerajzolja()
		if Beall.itelet:      # ugyanaz a két mondat, mint gyerekkorában; most is a tévéhez beszélnek
			await var_(1.4)
			levego.kezi = -0.9
			await _szolal("anyu", "haz_k3", 1.8)
			await var_(1.2)
			await _szolal("apu_", "haz_k4", 1.8)
			await var_(1.0)
			levego.kezi = 0.0
		await _szolal("apu_", "ht_t3", 1.6)
		await var_(1.6)
		await _szolal("apu_", "ht_c3" if Beall.allat else "ht_c3b", 2.2)
		await var_(1.4)
		if not Beall.kathe:      # a levél a gombok közt van; lemenni érte nem kötelező
			await _szolal("apu_", "ht_gomb", 1.8)
			await var_(0.6)
		_volt["kesz"] = true
	await var_(0.8)
	if _ev == 0 and not _volt.get("ej", false):      # egyszer aludtak ott
		_volt["ej"] = true
		await _ejszaka()
	elif _ev == 1:
		await _estere()
	_nagyc = 2.0
	_ulo.queue_free()
	_ulo = null
	_bl.visible = true
	_s = _itt(1, _samlix() - 8.0)
	_bl.position = _hol(_s)[0]
	allj(_bl)
	_ul = false
	sugo("sug_haz")

# Virág, 2026-12-28: anyu kedvesen megkéri, hogy rajzolja le Krampuszt. Megrajzolja, vagy leteszi a krétát; hogy ez milyen, azt senki nem mondja ki.
func _lerajzolja() -> void:
	await var_(1.0)
	await _szolal("anyu", "ht_r1", 1.8)
	Beall.krampi = false
	await KrampiRajz.fut(self)
	_kozelit(2.0, Vector2(242, 156))      # a fal is látszik, ahová kerül
	await var_(1.0)
	if not Beall.krampi:
		await _szolal("anyu", "ht_r3", 1.8)
	else:
		Beall.hang("koppan", -12.0, 1.1)      # már a falon van
		await var_(0.8)
		await _szolal("anyu", "ht_r2", 1.8)
	await var_(1.2)
	_kozelit(2.0, Vector2(252, 156))

# harmincévesen még ott alszik: este lesz, sötét, aztán reggel, és az ajtajából lép ki
func _ejszaka() -> void:
	_kozelit(1.0, Vector2(240, 135))
	var nappal_ := _szint
	var tw := create_tween().set_parallel()
	tw.tween_property(_eg2, "modulate:a", 1.0, 6.0).set_trans(Tween.TRANS_SINE)      # lassan megy le a nap
	tw.tween_property(self, "_szint", nappal_ * 0.6, 6.0).set_trans(Tween.TRANS_SINE)
	await tw.finished
	await var_(1.0)
	await _szolal("anyu", "ht_a6", 1.4)
	_ulo.visible = false
	for i in 2:
		Beall.hang("kattan", -14.0, 0.7)
		tw = create_tween().set_parallel()
		tw.tween_property(self, "_szint:y" if i == 0 else "_szint:x", 0.05, 0.5)
		tw.tween_method(func(v): _tvbe[1 - i] = v, 1.0, 0.0, 0.25)
		await tw.finished
		await var_(0.7)
	_hangs[0].volume_db = -60.0
	await get_tree().create_timer(1.4, false).timeout
	tw = create_tween().set_parallel()
	tw.tween_property(_eg2, "modulate:a", 0.0, 3.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_szint", nappal_, 3.5).set_trans(Tween.TRANS_SINE)
	tw.tween_method(func(v): _tvbe = [v, v], 0.0, 1.0, 1.5)
	await tw.finished
	await _szolal("anyu", "ht_a7", 1.4)

# 37 évesen estig marad
func _estere() -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(_eg2, "modulate:a", 1.0, 11.0).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_szint", _szint * 0.8, 11.0).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(3.0, false).timeout
	await _szolal("anyu", "ht_tz5", 1.6)
	await mond(_terr, "ht_tz6", {"auto": 1.3})
	await _szolal("anyu", "ht_tz7", 1.6)      # Bluemnek mondja, mintha Terrence ott se lenne
	await var_(1.0)
	await _szolal("anyu", "ht_b4", 1.2)
	# kitérni lehet, nemet mondani nem
	var mit: Array = [["ht_f1", ["ht_f1a", "ht_f1b"]], ["ht_f2", ["ht_f2a", "ht_f2b"]], ["ht_f3", ["ht_f3a"]]]
	if Beall.itelet:      # aki elhitte, amit a tévé előtt mondtak róla, az nem ígér több alkalmat
		mit.pop_front()
	var m: Array = await Mondat.fut(self, _ulo, mit, 20.0)
	if m.size() == 2:
		await _mondta(m)
	else:
		await var_(0.6)
	await _szolal("anyu", {"ht_f1a": "ht_g1", "ht_f1b": "ht_g1", "ht_f2a": "ht_g2", "ht_f2b": "ht_g3", "ht_f3a": "ht_g4"}.get(m[1] if m.size() == 2 else "", "ht_g5"), 1.6)

func _kozelit(z: float, p: Vector2) -> void:
	ugrik(_kam, roundf(z), p, 0.7)

# Amíg mást mond, mindig van rá válasz. Erre az egyre előbb csak csend jön.
func _kimondja() -> void:
	if Beall.itelet:
		await _szolal("anyu", "ht_szep", 1.6)
	await _szolal("anyu", "ht_a2", 1.2)
	var n := 0
	var kimondta := false
	while true:
		var m: Array = await Mondat.fut(self, _ulo, [["ht_e1", ["ht_e1a", "ht_e1b"]], ["ht_e2", ["ht_e2a", "ht_e2b"]]], 26.0)
		if m.size() == 2 and m[1] == "ht_e2b":
			kimondta = true
			await _mondta(m)
			break
		if m.size() == 2:
			await _mondta(m)
			await _szolal("anyu", {"ht_e1a": "ht_v1", "ht_e1b": "ht_v2", "ht_e2a": "ht_v3"}[m[1]], 1.4)
			if m[1] == "ht_e2a":
				await _lakasba()
		else:
			await _szolal("apu_", "ht_v4", 1.2)
		n += 1
		if n >= 2:      # két kitérés után nem kérdezik többet; apu hangosítja vissza a tévét
			break
		await _szolal("anyu", "ht_a3" if n % 2 == 1 else "ht_a4", 1.2)
	_kimondta = kimondta
	if kimondta:      # ha nem jött ki belőle, nincs min összeveszni
		_volt["mondta"] = true
		_hangs[1].volume_db = -30.0
		await get_tree().create_timer(1.8, false).timeout
		await _veszekszenek()
	else:
		await _lakasba()
	Beall.hang("kattan", -14.0, 0.8)      # apu felhangosítja
	_fal = 9.0
	await get_tree().create_timer(1.4, false).timeout
	await _szolal("anyu", "ht_a5", 1.6)
	await get_tree().create_timer(0.7, false).timeout
	_kep = 1.0
	Beall.hang("koppan", -8.0, 0.8)
	await get_tree().create_timer(1.6, false).timeout
	_volt["kesz"] = true

# Aki hallgat, az is hallja egyszer, miért kockázat kimondani (külső átnézés, 2026-12-29).
func _lakasba() -> void:
	if not _volt.has("lakasba"):
		_volt["lakasba"] = true
		await _szolal("anyu", "ht_v3b", 1.5)

# Apu lehalkítja a tévét. Senki nem kiabál, mégis összevesznek; nagyi vet véget neki, lentről.
func _veszekszenek() -> void:
	Beall.hang("kattan", -12.0, 0.7)
	_fal = -40.0
	await var_(1.6)
	await _szolal("anyu", "ht_k1", 1.3)
	var m: Array = await Mondat.fut(self, _ulo, [["ht_h1", ["ht_h1a", "ht_h1b"]], ["ht_h2", ["ht_h2a", "ht_h2b"]]], 20.0)
	if m.size() == 2:
		await _mondta(m)
	await _szolal("anyu" if m.size() == 2 and m[0] == "ht_h2" else "apu_", "ht_k2" if m.size() == 2 and m[0] == "ht_h2" else "ht_k3", 1.5)
	await _szolal("anyu", "ht_k4", 1.6)
	await Nyel.fut(self, _ulo, "ht_k4b", 6.0, Vector2.ZERO, 2)
	await _szolal("apu_", "ht_k5", 1.3)
	m = await Mondat.fut(self, _ulo, [["ht_j1", ["ht_j1a", "ht_j1b"]], ["ht_j2", ["ht_j2a", "ht_j2b"]]], 20.0)
	if m.size() == 2:
		await _mondta(m)
	else:
		await _szolal("apu_", "ht_k6", 1.3)
	for i in 2:      # lent a járókeret koppan a padlón
		Beall.hang("koppan", -8.0, 0.55)
		await var_(0.35)
	if is_instance_valid(_nagyi):
		await mond(_nagyi, "ht_k7", {"auto": 1.6})
	await var_(1.2)

# --- ki az udvarra, a kutyához ---
var _kramp := 0.0            # simogatják
var _kinn := false
func _udvarra() -> void:
	_szabad = false
	sugo("")
	await setal_haz(84.0)
	await _at(Vector2(46, 266 if _ev == 1 else 262))
	_kinn = true
	var x := 43.0
	if _ev < 2 and Beall.allat:
		x = 45.0
	await setal(_bl, x, 30)
	_bl.flip_h = true
	if _ev < 2 and Beall.allat:
		await _simit()
		sugo("sug_kutya")
	_bem = ""
	while _bem != "be":
		_bem = ""
		await get_tree().process_frame
		if Input.get_axis("balra", "jobbra") > 0.4 or Input.is_action_just_pressed("fel") or Input.is_action_just_pressed("vissza"):
			break
		if _bem == "simit" and _ev < 2 and Beall.allat:
			await _simit()
	_kinn = false
	sugo("")
	_bl.flip_h = false
	await _at(Vector2(84, 256))
	_s = _itt(0, 84)
	_szabad = true
	sugo("sug_haz")

func setal_haz(x: float) -> void:
	if absf(_bl.position.x - x) > 2.0 and _emelet() == 0:
		await setal(_bl, x, 50)

func _simit() -> void:
	_guggol = true
	_fejet_le(_bl, 2)
	_bl.play("nyul")
	await var_(0.5)
	_kramp = 2.2
	Beall.hang("kutya_nyusz", -20.0 if _ev == 0 else -26.0, 1.0 if _ev == 0 else 0.72)
	await var_(2.0 if _ev == 0 else 3.0)
	allj(_bl)
	_guggol = false

var _bem := ""
func _unhandled_input(e: InputEvent) -> void:
	if _kinn:
		if e.is_action_pressed("ok"):
			_bem = "simit"
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_bem = "simit" if vilag(e.position).x < 52.0 else "be"
		return
	super._unhandled_input(e)

# 37 éves látogatás: fekszik, őszül, lassan szuszog; az oldalán kinyírt folt. Már csak a szemét és a farkát mozdítja.
var _krampkep: Texture2D = load("res://art/haz/haz_krampusz.png")
func _krampusz(r: Rajz) -> void:
	var jon := _bl != null and _bl.position.x < 60.0 and _bl.position.y > 250.0
	var x := 24.0
	var y := 268.0
	var k := 0
	if _ev == 0:
		k = 1 if _kramp > 0.4 or fposmod(_t, 3.7) < 0.12 else 0
		y -= 1.0 if fposmod(_t, 0.4 if _kramp > 0.0 else 2.6) < 0.2 else 0.0
	else:
		k = 2 if (jon and _kramp <= 0.0 and fposmod(_t, 5.0) > 0.5) else 3
	var bal: bool = _bl != null and _bl.position.x < x
	var cs := (sin(_t * 17.0) if _ev == 0 else sin(_t * 5.0)) if _kramp > 0.0 or (jon and _ev == 0) else 0.0
	r.p(x - 13, y - (6 if _ev == 0 else 3) + roundf(cs * (2.0 if _ev == 0 else 1.0)), 3, 2, Color("26222e"))
	r.draw_set_transform(Vector2(x, y), 0.0, Vector2(-1 if bal else 1, 1))
	Dupla.rajz(r, _krampkep, Rect2(-12, -24, 24, 24), Rect2(k * 24, 0, 24, 24))
	if _ev == 1 and fposmod(_t, 4.4) < 1.6:      # nehezen vesz levegőt
		r.p(-6, -9, 6, 1, Color("38333f"))
	r.draw_set_transform(Vector2.ZERO)

func _mondta(m: Array) -> void:
	await mond_szoveg(_ulo, Mondat.szoveg(m), {"auto": 1.2})

# amit megjavítana
func _igazit() -> void:
	if _kep == 0.0:
		return
	_kep = 0.0
	Beall.hang("kattan", -16.0, 0.9)
	await get_tree().create_timer(2.2, false).timeout
	_kep = 1.0
	Beall.hang("koppan", -12.0, 0.9)
	if not _volt.get("jo", false):
		_volt["jo"] = true
		await _szolal("apu_", "ht_jo", 1.4)

# Nagyi gombjai közt egy levél, amit nem ő kapott, alatta egy boríték papa írásával. Bélyeg van rajta, pecsét nincs.
# Utána a kezében marad: elviheti a zsebében, visszateheti, vagy fölviheti anyunak (Virág, 2026-12-28). Kiírva nincs; az számít, hová megy vele.
var _kezben := false
var _anyunal := false      # anyu olvassa
func _elvitt() -> bool:      # amit visszatett, azt anyu a legvégén a szatyorral együtt odaadja, dobozostul
	return Beall.levele == 2 and _viszi == 2

func _doboz_nyit() -> void:
	Beall.hang("koppan", -14.0, 1.7)
	if _kezben:
		_szabad = false
		_bl.flip_h = false
		_bl.play("nyul")
		await var_(0.4)
		_kezben = false
		Beall.levele = 2
		Beall.hang("nesz_papir", -14.0, 0.9)
		await var_(0.7)
		Beall.hang("koppan", -12.0, 1.3)
		allj(_bl)
		_szabad = true
		return
	if Beall.levele == 1 or Beall.levele == 3:
		await LevelOlvas.fut(self, [{"kep": load("res://art/haz/kathe_doboz_ures.png"), "p": Vector2(135, 32), "rajz": _nevcimke}])
		if not _volt.get("gomb", false):
			_volt["gomb"] = true
			await _szolal("anyu", "kt_u", 1.4)
		return
	Beall.kathe = true
	Jelek.most(self)
	var sorok := []
	for i in 7:
		sorok.append("kl_%d" % i)
	await LevelOlvas.fut(self, [
		{"kep": load("res://art/haz/kathe_doboz%s.png" % ("_masni" if Beall.levele == 2 and _ev == 2 else "")), "p": Vector2(135, 32), "rajz": _nevcimke},
		{"kep": load("res://art/haz/kathe_level.png"), "p": Vector2(90, 12), "sorok": sorok, "sav": [[2, 22], [22, 22], [42, 42], [82, 22], [102, 42], [142, 42], [184, 26]]},
		{"kep": load("res://art/haz/kathe_boritek.png"), "p": Vector2(142, 72)}])
	Beall.levele = 1
	_kezben = true
	await get_tree().create_timer(0.8, false).timeout

func _mutatja() -> void:
	_szabad = false
	sugo("")
	_bl.flip_h = false
	_kozelit(2.0, Vector2(284, 156))
	_bl.play("nyul")
	await var_(0.8)
	Beall.hang("nesz_papir", -12.0, 1.0)
	_kezben = false
	_anyunal = true
	Beall.levele = 3
	allj(_bl)
	_fal = -40.0
	await _szolal("anyu", "kt_1", 1.5)
	await var_(2.2)
	await _szolal("anyu", "kt_2", 1.6)
	await var_(1.0)
	await mond(_bl, "kt_3", {"auto": 1.0})
	await var_(1.8)
	Beall.hang("nesz_papir", -14.0, 0.8)      # összehajtja
	_anyunal = false
	await _szolal("anyu", "kt_4", 1.8)
	await _szolal("apu_", "kt_5", 1.3)
	await _szolal("anyu", "kt_6", 1.5)
	await var_(0.8)
	await _szolal("anyu", "kt_7", 1.4)
	_bl.play("nyul")
	await var_(0.7)
	allj(_bl)
	Beall.hang("kattan", -14.0, 0.8)
	_fal = 0.0
	_kozelit(1.0, Vector2(240, 135))
	_szabad = true
	sugo("sug_haz")

# ha Bluem annak idején nagyitól kérdezte meg, ki az a Karl: a kabátból kifejtett névcímke is itt van, a gombok közt
func _nevcimke(n: CanvasItem, p: Vector2) -> void:
	if Beall.szavak.get("karl", "nagy") != "nagy":      # aki a kabátnál nem vette észre, itt találja meg
		return
	var w := Iras.szeles("Karl") + 12
	var q := p + Vector2(84, 146)
	n.draw_rect(Rect2(q + Vector2(2, 2), Vector2(w, 13)), Color(0.08, 0.06, 0.12, 0.6))
	n.draw_rect(Rect2(q, Vector2(w, 13)), Color("2f2d3c"))
	n.draw_rect(Rect2(q, Vector2(w, 1)), Color("4c4a5e"))
	n.draw_rect(Rect2(q + Vector2(0, 12), Vector2(w, 1)), Color("1c1a26"))
	Iras.rajzol(n, "Karl", q + Vector2(6, 1), Color("d8cdb8"))
	for f in [[-2, 2, 3], [-3, 6, 4], [-1, 10, 2], [w, 3, 2], [w, 7, 4], [w, 11, 3]]:      # elszakadt cérnavégek
		n.draw_rect(Rect2(q + Vector2(f[0], f[1]), Vector2(f[2], 1)), Color("b8ae9c"))

func _izzot() -> void:
	if _izzo > 0.0:
		return
	_izzo = 3.6
	Beall.hang("kattan", -14.0, 1.2)
	await get_tree().create_timer(3.8, false).timeout
	if not _volt.get("jo2", false):
		_volt["jo2"] = true
		await _szolal("anyu", "ht_jo2", 1.4)

func _baba(i: int, le: float) -> void:
	var h := Vector2(BABAK[i][0], BABAK[i][1])
	_babak.append({"p": h - Vector2(0, le), "hova": h, "k": (i * 3 + 1) % 8, "agy": false, "l": 0.0})

# --- az évek: nappalok és éjszakák, közben jönnek a holmik és a babák ---
func _evek() -> void:
	_tavol()
	var uj := _ev + 1
	if _nagyi:
		_figurak.erase(_nagyi)
		_nagyi.queue_free()
		_nagyi = null
	_fal = 0.0
	_apu = figura("apu_nyar" if _ev == 0 else "apu_oreg", 492, 267, true)
	_apu.z_index = 2
	_hozza()
	var ind := _szint
	var bab: int = BDB[_ev]
	for i in range(DB[_ev], DB[uj]):
		var ej := i / 2 % 2 == 0
		var tw := create_tween().set_parallel()
		tw.tween_property(_eg2, "modulate:a", 1.0 if ej else 0.0, 0.8)
		tw.tween_property(self, "_szint", ind * (0.45 if ej else 0.9), 0.8)
		if i == DB[_ev] + 2 and uj == 1:      # lent nem gyújtanak többet lámpát
			ind.x = 0.2
			_keret = true
			_hangs[0].stop()
			create_tween().tween_method(func(v): _tvbe[0] = v, 1.0, 0.0, 0.4)
		if i == DB[_ev] + 3:
			create_tween().tween_property(_lapok[uj], "modulate:a", 1.0, 2.6)
		_esik.append({"i": i, "le": 26.0, "v": 0.0})
		while bab < BDB[_ev] + int(ceil(float(BDB[uj] - BDB[_ev]) * (i + 1 - DB[_ev]) / (DB[uj] - DB[_ev]))):
			_baba(bab, 30.0)
			bab += 1
		await get_tree().create_timer(0.72, false).timeout
	var tw2 := create_tween()
	tw2.tween_property(_eg2, "modulate:a", 0.0, 0.8)
	await tw2.finished
	while _apu:
		await get_tree().process_frame
	await _sotet(true, 0.9)
	_ev = uj
	_beallit()
	await _sotet(false, 1.0)

func _hozza() -> void:
	_viszi = 7
	await setal(_apu, 458, 20)
	_viszi = -1
	Beall.hang("dobban", -12.0, 0.9)
	await get_tree().create_timer(0.8, false).timeout
	await setal(_apu, 496, 20)
	_figurak.erase(_apu)
	_apu.queue_free()
	_apu = null

func _process(dt: float) -> void:
	super._process(dt)
	_terr_jar(dt)
	_kramp = maxf(0.0, _kramp - dt)
	if _terr:
		_teve_ele(_terr)
		_fejet_le(_terr)
	if _ev > 0:
		_izzo = maxf(0.0, _izzo - dt)
		var jo := _izzo > 0.8 or (_izzo > 0.0 and fposmod(_izzo * 9.0, 1.0) < 0.5)
		_feny.set_shader_parameter("szint", _szint + Vector3(0, 0.3 if jo else 0.0, 0))
	for h in _esik:
		if h.le > 0.0 or h.v < 0.0:
			h.v += 260.0 * dt
			h.le -= h.v * dt
			if h.le <= 0.0:
				h.le = 0.0
				if h.v > 60.0:
					Beall.hang("dobban", -20.0, 1.3)
					h.v = -h.v * 0.28
					h.le = 0.01
				else:
					h.v = 0.0

func _nappal() -> float:
	return 1.0 - _eg2.modulate.a if _eg2 else 1.0

# --- rajz ---
func _holmi(r: Rajz, k: int, x: float, y: float, bal := false) -> void:
	r.draw_set_transform(Vector2(x, y), 0.0, Vector2(-1 if bal else 1, 1))
	Dupla.rajz(r, _kacat, Rect2(-12, -24, 24, 24), Rect2(k * 24, 0, 24, 24))
	r.draw_set_transform(Vector2.ZERO)

func _kacat_rajz(r: Rajz) -> void:
	for h in _esik:
		var q: Array = HOLMI[h.i]
		_holmi(r, q[0], q[1], q[2] - h.le)
	if Beall.allat:
		_halmok(r, 3)      # a cirmos, Gömbi, Argosz; Krampusznak urnája van, bent (Virág, 2026-12-28)
	# Krampusz, aztán Dorka
	if _ev < 2 and Beall.allat:
		_krampusz(r)
	_ajto_rajz(r)
	if _kep > 0.0:      # félrecsúszott kép
		if _ev == 2 and Beall.levele == 3:      # anyu a kép mögé dugta
			r.p(103, 149, 8, 6, Color("b09a72"))
			r.p(103, 149, 7, 5, Color("ecdfc0"))
			r.p(107, 149, 1, 5, Color("c23446"))
		Dupla.rajz(r, _haz.texture, Rect2(98, 136, 22, 15), Rect2(578, 152, 22, 15))
		for x in 22:
			Dupla.rajz(r, _haz.texture, Rect2(98 + x, 134 + int(x * 0.24), 1, 15), Rect2(578 + x, 136, 1, 15))
	_rajzok_fal(r)
	# a samli a tévé előtt
	r.p(_samlix() - 6, 178, 14, 2, Color("9a6a42"))
	r.p(_samlix() - 6, 180, 14, 1, Color("5a3a26"))
	r.p(_samlix() - 5, 181, 2, 9, Color("6e4a30"))
	r.p(_samlix() + 5, 181, 2, 9, Color("6e4a30"))
	if _ev > 0 and not _elvitt():      # nagyi kekszesdoboza a fotelján; gombok vannak benne
		r.p(307, 232, 16, 6, Color("26406a"))
		r.p(308, 231, 14, 1, Color("94bcd8"))
		r.p(307, 232, 16, 1, Color("3e6cae"))
		r.p(309, 234, 4, 2, Color("d8c596"))
		r.p(307, 237, 16, 1, Color("16244a"))
	if _ev > 0 or _keret:      # a járókeret a fotel mellett
		for q in [[349, 0], [357, 1]]:
			for j in 24:
				r.p(q[0] + (j / 9) * (1 if q[1] else -1), 232 + j, 1, 1, Color("b2b2bc") if q[1] else Color("7c8094"))
		r.p(348, 231, 11, 1, Color("3e3c40"))
		r.p(348, 243, 10, 1, Color("7c8094"))

# Bluem rajzai: évről évre több, mind keretben, és mind állat vagy családtag (Virág, 2026-12-28).
# A sajátja helyére a végén Krampusz kerül; ha a sajátját sosem adta oda, ott üres keret vár.
var _rajzok: Texture2D = load("res://art/haz/haz_rajzok.png")
var _krampifal: Texture2D = load("res://art/haz/haz_krampi_fal.png")
const RAJZHELY := [[125, 153], [143, 153], [101, 158], [143, 167], [382, 128], [125, 167]]
func _rajzok_fal(r: Rajz) -> void:
	var mind: Array = [0, 4, 1, 3, 2, 5] if Beall.allat else [6, 4, 7, 5]
	for i in mini([3, 5, 6][_ev], mind.size()):
		r.p(RAJZHELY[i][0] + 1, RAJZHELY[i][1] + 1, 16, 13, Color(0.1, 0.06, 0.08, 0.35))
		Dupla.rajz(r, _rajzok, Rect2(RAJZHELY[i][0], RAJZHELY[i][1], 16, 13), Rect2(mind[i] * 16, 0, 16, 13))
	var hol := Vector2(125, 131)
	if _ev == 2 and Beall.allat and Beall.krampi:
		r.p(hol.x + 1, hol.y + 1, 32, 20, Color(0.03, 0.03, 0.06, 0.4))
		Dupla.rajz(r, _krampifal, Rect2(hol, Vector2(32, 20)), Rect2(0, 0, 32, 20))
	elif Beall.rajza == 1:      # amit a vendégeknek megmutatott, azóta itt lóg
		RajzProg.falra(r, hol, true)
	elif _ev == 2 and Beall.allat:
		r.p(hol.x + 1, hol.y + 1, 32, 20, Color(0.03, 0.03, 0.06, 0.4))
		r.p(hol.x, hol.y, 32, 20, Color("6e4a30"))
		r.p(hol.x, hol.y, 32, 1, Color("9a6a42"))
		r.p(hol.x + 2, hol.y + 2, 28, 16, Color("b8ae9c"))
	if _ev == 2 and Beall.allat:      # Krampusz urnája a szekrény tetején
		r.p(245, 130, 8, 9, Color("3c4a5c"))
		r.p(244, 132, 10, 5, Color("3c4a5c"))
		r.p(246, 139, 6, 2, Color("2a3444"))
		r.p(245, 132, 2, 5, Color("6c8094"))
		r.p(246, 128, 6, 2, Color("b08a4c"))
		r.p(248, 127, 2, 1, Color("d8b46c"))
		r.p(244, 134, 10, 1, Color("b08a4c"))

# Bluem szobája a középső szinten; a végén bent Dorka üres ágya állja el az útját
func _ajto_rajz(r: Rajz) -> void:
	r.p(225, 141, 25, 48, Color("ece6da"))
	r.p(249, 141, 1, 48, Color("b8b0a4"))
	r.p(228, 144, 19, 45, Color("b8a172"))
	for q in [[231, 149], [240, 153], [234, 158], [243, 163], [230, 167]]:
		r.p(q[0], q[1], 2, 2, Color("a8386e"))
	r.p(228, 181, 19, 8, Color("6a4026"))
	r.p(230, 172, 16, 5, Color("c23446"))      # az ágya
	r.p(230, 177, 16, 4, Color("8a5632"))
	r.p(230, 170, 5, 3, Color("ece6da"))
	if _ev > 0:      # dobozok az ágyon
		r.p(236, 165, 9, 7, Color("b8a172"))
		r.p(236, 165, 9, 1, Color("d8c596"))
		r.p(239, 159, 7, 6, Color("8c7a52"))
	var w := roundf(lerpf(19.0, 3.0, _nyit))
	r.p(247 - w, 144, w, 45, Color("d8d0c2"))
	r.p(247 - w, 144, 1, 45, Color("b8b0a4"))
	if w > 9:
		for y in [148, 168]:
			r.p(250 - w, y, w - 6, 16, Color("c8c0b4"))
		r.p(249 - w, 166, 1, 3, Color("a46c3e"))
	if _ev == 2 and Beall.allat:      # Dorka a szőnyegen fekszik, a családnál; az ágya bent van, üresen
		_holmi(r, 17, DORKA, 189.0 - (1.0 if fposmod(_t, 2.9) < 0.25 else 0.0), _bl != null and _bl.position.x < DORKA)

const DORKA := 256.0
# a saját szobája, ugyanonnan nézve, mint régen (szobam.gd); amíg bent van, a ház és a tévé odakint megy tovább
func _bemegy() -> void:
	if not _szabad:
		return
	_szabad = false
	_celpontja = -1.0
	sugo("")
	create_tween().tween_property(self, "_nyit", 1.0, 0.3)
	Beall.hang("kattan", -14.0, 0.8)
	await _sotet(true, 0.5)
	_fal = -9.0
	var sz := Szobam.new()
	sz.most = true
	sz.z_index = 40
	_bl.visible = false
	add_child(sz)
	_fedo.color.a = 0.0
	await sz.vege
	_fedo.color.a = 1.0
	sz.queue_free()
	_kam.make_current()
	_fal = 0.0
	_bl.visible = true
	_nyit = 0.0
	Beall.hang("dobban", -16.0, 0.9)
	_szabad = true
	sugo("sug_haz")
	await _sotet(false, 0.5)

func _szobanal() -> void:
	if _ev == 2:
		await _bemegy()
		return
	var tw := create_tween()
	tw.tween_property(self, "_nyit", 0.0 if _nyit > 0.5 else 1.0, 0.4)
	Beall.hang("kattan", -14.0, 0.8)

func _elol_rajz(r: Rajz) -> void:
	super._elol_rajz(r)
	if _kezben and _bl and _bl.visible:      # a levél Bluem kezében
		_papirlap(r, _bl.position + Vector2(-7 if _bl.flip_h else 3, -19))
	if _anyunal:
		_papirlap(r, _csalad.anyu.position + LAPJA)
	if _elvitt() and _bl and _bl.visible:      # a gombos doboz kilóg a szatyorból
		var q: AnimatedSprite2D = _terr if _terr else _bl
		r.p(q.position.x + (3 if not q.flip_h else -13), q.position.y - 21, 10, 5, Color("26406a"))
		r.p(q.position.x + (3 if not q.flip_h else -13), q.position.y - 21, 10, 1, Color("94bcd8"))
	if _viszi >= 0:
		if _apu:
			_holmi(r, _viszi, _apu.position.x - 12, _apu.position.y - 11)
		elif _terr and _ev == 2:      # ő viszi
			_holmi(r, _viszi, _terr.position.x + (8 if not _terr.flip_h else -8), _terr.position.y - 4)
		elif _bl and _bl.visible:
			_holmi(r, _viszi, _bl.position.x + (8 if not _bl.flip_h else -8), _bl.position.y - 4)

const LAPJA := Vector2(-14, -28)
func _papirlap(r: Rajz, p: Vector2) -> void:
	r.p(p.x, p.y, 5, 6, Color("8a7450"))
	r.p(p.x, p.y, 5, 5, Color("ecdfc0"))
	for i in 2:
		r.p(p.x + 1, p.y + 1 + i * 2, 3, 1, Color("8c8494"))

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if _kinn:
		_bem = "be"
		return true
	if not _szabad or _ul or _fog or _beszel or _celpontja >= 0.0:
		return false
	for d in _dolgok:
		if d.get("mit", "") == ("doboz" if _gombert else "kapu" if _volt.get("kesz", false) else "ul"):
			_celdolog = d
			_celpontja = d.s
			return true
	return false
