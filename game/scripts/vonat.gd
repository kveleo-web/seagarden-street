extends Jelenet
# Péntek este, Bluem 26: haza a Seagarden Streetre, vonattal (Virág, 2026-12-26: térkép a hazajutáshoz, vonatos kaland).
# A peronon várni kell. A vonat útközben kettéválik: az eleje megy haza, a hátulja a fürdőbe. Ezt érthetően senki nem mondja.
# Ami segít: a hangosbemondó foszlányai, amit az utasok beszélnek, és a telefon térképén a letérő pont.
# Ha hátul marad, későn ér haza, de hazaér.

const KEP := preload("res://art/vonat/vonat.png")
const EG := preload("res://art/vonat/vonat_eg.png")
const KACAT := preload("res://art/haz/haz_kacat.png")
const PERON := 236.0
const FOLYOSO := 238.0
const ELOL := 480.0
const ABLAK := [24.0, 148.0, 272.0, 576.0, 700.0, 824.0]

var hatul := false            # próbához: a kocsiban kezd
var allomas := false          # próbához: a kisállomáson kezd
var bluem: AnimatedSprite2D
var _f: Node2D                # az éppen látszó helyszín
var _fazis := ""
var _t := 0.0
var _ut := 0.0                # mióta megy a vonat
var _seb_v := 0.0             # a táj sebessége
var _cel_v := 0.0
var _tav := 0.0
var _le := false
var _kesett := false
var _volt := {}
var _tabla := {"vagany": "7", "keses": 10}
var _vonat_x := 700.0
var _varok: Array = []
var _ulo: Sprite2D
var _ulhely := 0.0
var _ulido := 0.0
var _neni: Sprite2D
var _zold: Sprite2D
var _kalapos: Sprite2D
var _feny := 1.0
var _ablak := {}              # melyik ablak mennyire van letolva
var _zaj := 0.0
var _kalauz: AnimatedSprite2D
var _csengo := 0.0
signal _kesz

func _ready() -> void:
	super._ready()
	bluem = figura("bluem_26", -14, PERON)
	bluem.z_index = 2
	kamerat(1.0, 135.0, bluem, 480)
	Telefon.ad(self, 26, func(): return (jatekos != null and not _foglalt) or (_ulo != null and _ulido > 0.6), func(f): _foglalt = f, _hol_tart)
	if allomas:
		_allomas()
	elif hatul:
		_kocsi()
	else:
		_peron()

func _hol_tart() -> Dictionary:
	match _fazis:
		"peron": return {"u": 0.0, "le": false, "ido": "tf_ut", "jel": 4}
		"allomas": return {"u": lerpf(0.93, 1.0, clampf(bluem.position.x / 960.0, 0.0, 1.0)), "le": false, "ido": "tf_kocsi", "jel": 2}
	var u := minf(_ut, 62.0) / 62.0 * 0.571
	if _ut > 71.0 and not _le:
		u = lerpf(0.571, 0.93, clampf((_ut - 71.0) / 16.0, 0.0, 1.0))
	return {"u": u, "le": _le, "leu": clampf((_ut - 71.0) / 16.0, 0.0, 0.8), "ido": "tf_vonat", "jel": 0 if _ut > 30.0 and _ut < 46.0 else 3 if _ut < 20.0 else 2}

func _hely_kepe(i: int, x := 0.0, z := -10) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = KEP
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(i * 480, 0, 480, 270)
	s.position.x = x
	s.z_index = z
	_f.add_child(s)
	return s

func _uj_hely(nev: String, szel: int) -> void:
	helyek.clear()
	if _f:
		_f.queue_free()
	_f = Node2D.new()
	add_child(_f)
	_fazis = nev
	kamera.limit_right = szel
	kamera.limit_top = -20 if nev == "kocsi" else 0      # a kocsi teteje el van metszve, fölötte az ég
	kamera.limit_bottom = 250 if nev == "kocsi" else 270
	kamera.reset_smoothing()

func _bemondo(kulcs: String, auto := 2.2) -> void:
	Beall.hang("ding", -14.0, 0.8)
	await get_tree().create_timer(0.45, false).timeout
	Beall.hang(kulcs, -10.0 if kulcs.begins_with("vo_p") else -9.0)
	# a felirat addig marad, amíg a bemondó beszél (a visszhang végét már nem várja meg)
	auto = maxf(auto, Beall.hossz(kulcs) - (2.0 if kulcs.begins_with("vo_p") else 0.4) - Beall.t(kulcs).length() / Beall.betutempo())
	_bemondja = true
	await mond(null, kulcs, {"hol": Vector2(240, 58), "auto": auto})
	_bemondja = false

# --- a peron ---
func _peron() -> void:
	_uj_hely("peron", 480)
	_hely_kepe(0)
	Rajz.uj(_f, -9, _vonat_rajz)
	Rajz.uj(_f, -8, _peron_elol)
	fenyforras([[Vector2(162, 40), 200.0, Color(1.0, 0.86, 0.66, 0.7)], [Vector2(316, 40), 200.0, Color(1.0, 0.86, 0.66, 0.7)], [Vector2(440, 40), 160.0, Color(1.0, 0.86, 0.66, 0.6)]])
	legkor({"feny": Vector2(240, 120), "sugar": Vector2(330, 180), "sotet": 0.5, "por": 0.3}, 480.0)
	get_child(-1).size.y = 290.0
	get_child(-1).position.y = -20.0
	Beall.hatterhang("plaza", -20.0)
	var a := figura("vevo_a", 338, 230, true)
	var n := figura("neni", 372, 232, true)
	Cselekves.ad(self, a, "vevo_a_ujsag")
	Cselekves.ad(self, n, "neni_eszik")
	Cselekves.allat(self, "galamb", 300, 231, false).modulate = Color(0.8, 0.8, 0.95)      # a pogácsára vár
	_varok = [a, n]
	for f in _varok:
		f.z_index = 1
	await setal(bluem, 70, 40)
	diszlet(14, 62, _automata, Rect2(18, 146, 34, 64), Vector2(35, 160))
	targy(130, 206, _kijelzo, Rect2(112, 50, 112, 44), Vector2(168, 92))
	diszlet(262, 322, _pad, Rect2(260, 174, 64, 36), Vector2(292, 180))
	diszlet(412, 466, _menetrend, Rect2(418, 118, 46, 62), Vector2(441, 126))
	iranyit(bluem, 16, 466, 50)
	fuleles(bluem)
	_allomasi = [tergi("zsongas", Vector2(18, 175), -9.0, 150.0, 0.9), tergi("zsongas", Vector2(151, 70), -15.0, 190.0, 1.6), tergi("varos_t", Vector2(470, 120), -8.0, 420.0)]
	sugo("sug_szobam")
	await get_tree().create_timer(8.0, false).timeout
	_tabla.keses = 25
	await _bemondo("vo_p1")
	await get_tree().create_timer(5.5, false).timeout
	_tabla.vagany = "3"
	await _bemondo("vo_p2")
	for f in _varok:      # futás a harmadik vágányra
		_el_onnan(f, 510.0)
	await get_tree().create_timer(1.2, false).timeout
	await _rohan()
	_tabla.keses = 40
	# itt áll be
	Beall.hatterhang("motor", -20.0, true)
	var tw := create_tween()
	tw.tween_property(self, "_vonat_x", 0.0, 3.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	Beall.hang("dobban", -10.0, 0.7)
	hely(204, 272, _felszall, false, false, Vector2(238, 96))
	helyek[-1].klikk = Rect2(206, 98, 64, 100)
	for f in _varok:
		_el_onnan(f, 238.0)

# az aluljárón át a hármasra: rohanas.gd. Ha lekési, vár a következőre: sötétebb lesz, és megint ugyanaz.
func _rohan() -> void:
	while _foglalt or _ulo != null:
		await get_tree().process_frame
	elenged()
	sugo("")
	helyek.clear()
	var fed := ColorRect.new()
	fed.size = Vector2(480, 270)
	fed.color = Color(0.03, 0.03, 0.05, 0.0)
	fed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fed)
	var kor := 0
	while true:
		await create_tween().tween_property(fed, "color:a", 1.0, 0.35).finished
		var ro := Rohanas.new()
		ro.kor = kor
		ro.process_priority = 1
		visible = false
		get_parent().add_child(ro)
		create_tween().tween_property(fed, "color:a", 0.0, 0.35)
		var jo: bool = await ro.vege
		await create_tween().tween_property(fed, "color:a", 1.0, 0.2).finished
		ro.queue_free()
		visible = true
		kamera.make_current()
		if jo:
			break
		kor += 1
		_tabla.keses += 25
		bluem.position = Vector2(300, PERON)
		bluem.flip_h = false
		bluem.z_index = 2
		await create_tween().tween_property(fed, "color:a", 0.0, 0.5).finished
		await var_(1.6)      # nézi az üres sínt
		await _bemondo("vo_p2", 1.0)
	bluem.position = Vector2(380, PERON)
	Beall.hatterhang("plaza", -20.0)
	create_tween().tween_property(fed, "color:a", 0.0, 0.5)
	iranyit(bluem, 16, 466, 50)

func _el_onnan(f: AnimatedSprite2D, x: float) -> void:
	await setal(f, x, 62)
	if x < 400.0 and is_instance_valid(f):
		var tw := create_tween()
		tw.tween_property(f, "modulate:a", 0.0, 0.4)

func _automata() -> void:
	bluem.flip_h = bluem.position.x > 35.0
	bluem.play("nyul")
	await var_(0.6)
	Beall.hang("kattan", -14.0, 0.8)
	await var_(0.8)
	allj(bluem)
	if _volt.get("aut", 0) == 1:
		Beall.hang("dobban", -12.0, 1.4)      # csak kiesik
		await var_(0.5)
	_volt["aut"] = _volt.get("aut", 0) + 1
	if _volt["aut"] == 1:
		await mond(null, "vo_aut", {"hol": Vector2(90, 140), "auto": 1.6})

func _kijelzo() -> void:
	await var_(0.6)
	if not _volt.get("neni", false) and _vonat_x > 600.0 and _tabla.vagany == "7":
		_volt["neni"] = true
		await mond(_varok[1], "vo_n1", {"auto": 1.6})

func _menetrend() -> void:
	bluem.flip_h = bluem.position.x > 441.0
	await mond(null, "vo_mr", {"hol": Vector2(400, 116), "auto": 2.0})

func _pad() -> void:
	_leulni(292.0, 211.0, false)

func _felszall() -> void:
	elenged()
	bluem.play("walk")
	var tw := create_tween().set_parallel()
	tw.tween_property(bluem, "position", Vector2(238, 208), 0.8)
	tw.tween_property(bluem, "modulate:a", 0.0, 0.8)
	await tw.finished
	await _atmenet(_kocsi)

func _atmenet(fn: Callable) -> void:
	await Beall.kimerevit()
	fn.call()
	await Beall.elvag()

func _vonat_rajz(r: Rajz) -> void:
	if _vonat_x < 480.0:
		for i in [-1, 0, 1]:
			r.draw_texture_rect_region(KEP, Rect2(_vonat_x + i * 480, 0, 480, 270), Rect2(480, 0, 480, 270))

# ami a szerelvény előtt áll: oszlopok, pad, kuka, automata, menetrend; és a kijelző sorai
func _peron_elol(r: Rajz) -> void:
	for q in [[81, 32, 14, 176], [235, 32, 14, 176], [389, 32, 14, 176]]:
		if _vonat_x < 480.0:
			r.draw_texture_rect_region(KEP, Rect2(q[0] + 3, q[1], 8, q[3]), Rect2(q[0] + 3, q[1], 8, q[3]))
	if _vonat_x < 480.0:
		for q in [[262, 178, 60, 3], [262, 184, 60, 3], [262, 192, 60, 5], [266, 176, 3, 34], [314, 176, 3, 34], [332, 186, 18, 24], [20, 148, 30, 62], [420, 120, 42, 58], [438, 178, 4, 30]]:
			r.draw_texture_rect_region(KEP, Rect2(q[0], q[1], q[2], q[3]), Rect2(q[0], q[1], q[2], q[3]))
	var c := Color("f6b85a")
	Iras.rajzol(r, "17.10", Vector2(118, 57), c)
	Iras.rajzol(r, "Seagarden", Vector2(146, 57), c)
	Iras.rajzol(r, _tabla.vagany, Vector2(212, 57), c)
	Iras.rajzol(r, "20.34", Vector2(118, 83), Color("a8762e"))
	Iras.rajzol(r, "Huntázia", Vector2(146, 83), Color("a8762e"))
	Iras.rajzol(r, "1", Vector2(212, 83), Color("a8762e"))
	var s := Beall.t("vo_keses") % _tabla.keses
	if fposmod(_t, 1.6) < 1.2:
		Iras.rajzol(r, s, Vector2(118, 69), Color("ff6a62"))

# --- a kocsik ---
var _allomasi: Array = []
func _kocsi() -> void:
	for p in _allomasi:
		p.queue_free()
	_allomasi.clear()
	for f in _varok:
		_figurak.erase(f)
		f.queue_free()
	_varok = []
	_uj_hely("kocsi", 960)
	Rajz.uj(_f, -12, _taj)
	_hely_kepe(2)
	_hely_kepe(3, ELOL)
	Rajz.uj(_f, -6, _csomagok)
	Rajz.uj(_f, 7, _sotet_rajz)
	fenyforras([[Vector2(180, 73), 230.0, Color(1.0, 0.92, 0.72, 0.8)], [Vector2(420, 73), 200.0, Color(1.0, 0.92, 0.72, 0.7)], [Vector2(720, 73), 260.0, Color(1.0, 0.92, 0.72, 0.8)]])
	_neni = _ulni("neni", ABLAK[0] + 21.0, 216.0, false)
	_zold = _ulni("vevo_b", ABLAK[0] + 75.0, 216.0, true)
	_kalapos = _ulni("vevo_a", ABLAK[2] + 75.0, 216.0, true)
	_ulni("kollega", ABLAK[3] + 21.0, 216.0, false)
	_ulni("vevo_b", ABLAK[5] + 75.0, 216.0, true)
	bluem.position = Vector2(-14, FOLYOSO)
	bluem.modulate.a = 1.0
	kamera.reset_smoothing()
	Beall.hatterhang("motor", -17.0)
	Beall.hatterhang("", 0, true)
	_cel_v = 150.0
	await setal(bluem, 40, 40)
	for i in 6:
		var x: float = ABLAK[i]
		var n := i
		targy(x + 40, x + 60, func(): _ablakot(n), Rect2(x + 12, 106, 72, 38), Vector2(x + 48, 122))
	for x in [ABLAK[1] + 21.0, ABLAK[4] + 21.0]:
		targy(x - 14, x + 14, func(): _leulni(x, 216.0, false), Rect2(x - 20, 146, 34, 72), Vector2(x, 184))
	targy(396, 412, func(): _vesz(), Rect2(396, 126, 18, 22), Vector2(405, 136))
	hely(424, 470, func(): await _atjaro(true), false, false, Vector2(445, 140))
	hely(500, 546, func(): await _atjaro(false), false, false, Vector2(523, 140))
	for q in [-2, -1]:
		helyek[q].klikk = Rect2(419 if q == -2 else 497, 100, 52, 104)
	iranyit(bluem, 12, 470, 50)
	_menet()

func _ulni(nev: String, x: float, talp: float, balra: bool) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://art/haz/%s_ul.png" % nev)
	s.hframes = 3
	s.flip_h = balra
	s.position = Vector2(x, talp)
	s.offset = Vector2(0, -29)
	s.z_index = -5
	s.set_meta("mag", 46)
	_f.add_child(s)
	return s

func _elol() -> bool:
	return (_ulhely if _ulo else bluem.position.x) > ELOL

func _var_ut(t: float) -> void:
	while _ut < t:
		await get_tree().process_frame

# A két néni a fürdőbe megy (Virág, 2026-12-27). Egy ismerősük lányáról beszélnek, aki egyedül szokott ezzel a vonattal hazajárni.
# Nem Bluemről van szó. Ha elmegy az áram, elhallgatnak; a másik kocsiba alig hallatszik át.
const SOROK := {"hu": [0.0, 3.6, 5.1, 7.6, 10.4, 13.9, 17.4, 21.3, 22.1, 24.2, 26.1, 29.9, 31.0, 34.2, 35.7, 37.5, 38.4, 39.7, 40.7, 44.6, 46.0, 48.2, 50.6, 52.6, 53.6, 55.2], "en": [0.0, 6.0, 7.9, 10.6, 14.6, 19.3, 22.8, 27.8, 28.7, 31.5, 34.6, 39.0, 40.6, 44.2, 45.7, 48.0, 49.7, 51.4, 52.6, 56.8, 58.3, 62.2, 65.1, 67.4, 69.1, 71.5]}
var _beszelnek := false
var _bemondja := false
func _ketten() -> void:
	var n := "vonat_" + Beall.nyelv
	var sorok: Array = SOROK[Beall.nyelv]
	var p := Beall.szol(self, n, -50.0)
	var f := Node2D.new()
	f.set_meta("szorny", 0.0)
	add_child(f)
	szorny(f)
	_beszelnek = true
	var ido := 0.0
	var hossz := Beall.hossz(n)
	while ido < hossz and _fazis == "kocsi" and _ut < 63.0 and is_instance_valid(p):
		await get_tree().process_frame
		if not is_instance_valid(p):      # a várakozás közben is megszűnhet
			break
		var dt := get_process_delta_time()
		var csend := _feny < 0.5
		var hol: float = _ulhely if _ulo else bluem.position.x
		var cel := -23.0 if _elol() else lerpf(-5.0, -10.0, clampf((hol - 60.0) / 380.0, 0.0, 1.0))
		if csend:
			cel = -50.0
		elif _bemondja or _telefonozik():
			cel -= 6.0
		p.volume_db = move_toward(p.volume_db, cel, dt * (130.0 if csend else 45.0))
		p.stream_paused = csend and p.volume_db < -49.0
		f.set_meta("szorny", 0.15 if csend else (0.35 if _elol() else 1.0) * minf(1.2, 0.2 + ido / hossz * 1.2))
		if p.stream_paused:
			_neni.frame = 0
			_zold.frame = 0
			continue
		ido += dt
		var i := 0
		while i + 1 < sorok.size() and sorok[i + 1] <= ido:
			i += 1
		var kez := 1 + (i / 2) % 2 if ido - sorok[i] < 1.1 and i % 4 != 3 else 0      # nem minden mondathoz mozdul
		_neni.frame = kez if i % 2 == 0 else 0
		_zold.frame = kez if i % 2 == 1 else 0
	_beszelnek = false
	f.queue_free()
	if is_instance_valid(_neni):
		_neni.frame = 0
		_zold.frame = 0
	if is_instance_valid(p):
		create_tween().tween_property(p, "volume_db", -50.0, 0.4)

func _menet() -> void:
	_ketten()
	await _var_ut(4.0)
	await _bemondo("vo_h1", 2.6)
	await _var_ut(20.0)
	await _letette(33.0)
	if _ut < 33.0:
		await _jegyek()
	await _var_ut(36.0)
	_cel_v = 0.0      # nyílt pálya
	await _var_ut(39.0)
	Beall.hang("dobban", -12.0, 0.6)
	_feny = 0.0
	Beall.hatterhang("", 0)
	await _var_ut(42.5)
	_feny = 1.0
	Beall.hang("kattan", -12.0, 0.8)
	Beall.hatterhang("motor", -17.0)
	await _bemondo("vo_h2", 2.2)
	_cel_v = 150.0
	await _var_ut(50.0)
	await _letette(58.0)
	if not _elol():
		await mond(_kalapos, "vo_k1", {"auto": 1.6})
		_kalapos.visible = false
		var f := figura("vevo_a", _kalapos.position.x, FOLYOSO - 6)
		f.z_index = 1
		_el_onnan2(f)
	await _var_ut(60.0)
	_cel_v = 0.0
	while _beszelnek and _ut < 63.0:
		await get_tree().process_frame
	if not _elol() and not _telefonozik():      # aztán ugyanolyan kedvesen odafordul Bluemhez
		_neni.frame = 1
		await mond(_neni, "vo_n2", {"auto": 1.8})
		_neni.frame = 0
	await _var_ut(63.0)
	await _bemondo("vo_h3", 2.6)
	await _var_ut(70.0)
	while _ulo == null and _foglalt and not _telefonozik():      # az átjáróban nem válik ketté
		await get_tree().process_frame
	_le = not _elol()
	_kesett = _le
	Beall.hang("dobban", -4.0, 0.5)
	_zaj = 0.5
	for h in helyek.duplicate():
		if h.klikk.size == Vector2(52, 104):
			h.fn = func(): Beall.hang("kattan", -10.0, 0.7)
	_ut = 71.0
	_cel_v = -120.0 if _le else 150.0
	await _var_ut(77.0)
	if _le:
		await mond(_neni, "vo_n3", {"auto": 1.8})
	await _var_ut(87.0)
	_cel_v = 0.0
	await _bemondo("vo_h5" if _le else "vo_h4", 1.6)
	while _telefonozik():
		await get_tree().process_frame
	if _ulo:
		_felall()
	elenged()
	await _atmenet(_allomas)

func _letette(meddig := 19.0) -> void:      # telefonálás közben nem szólnak bele
	while _telefonozik() and _ut < meddig:
		await get_tree().process_frame

func _telefonozik() -> bool:
	for n in ui.get_children():
		if n is Telefon and n.nyitva:
			return true
	return false

func _el_onnan2(f: AnimatedSprite2D) -> void:
	await setal(f, 446, 44)
	Beall.hang("kattan", -16.0, 0.8)
	_figurak.erase(f)
	f.queue_free()

func _jegyek() -> void:
	var elol := _elol()
	_kalauz = figura("kalauz", 552 if elol else 446, FOLYOSO - 4, not elol)
	_kalauz.z_index = 1
	Beall.hang("kattan", -14.0, 0.8)
	await mond(_kalauz, "vo_j1", {"auto": 1.2})
	var cel: float = _ulhely if _ulo else bluem.position.x
	if (cel > ELOL) == elol:
		await setal(_kalauz, clampf(cel + (-26.0 if elol else 26.0), 30.0, 900.0), 40)
		if _ulo == null and jatekos:
			bluem.flip_h = _kalauz.position.x < bluem.position.x
		_kalauz.play("nyul")
		await var_(0.8)
		Beall.hang("csippan", -20.0, 0.7)
		await mond(_kalauz, "vo_j2" if elol else "vo_j3", {"auto": 1.4})
		allj(_kalauz)
	await setal(_kalauz, 960.0 if elol else 446.0, 44)
	_figurak.erase(_kalauz)
	_kalauz.queue_free()
	_kalauz = null

func _atjaro(elore: bool) -> void:
	bluem.play("nyul")
	await var_(0.4)
	Beall.hang("dobban", -14.0, 0.9)
	var tw := create_tween()
	tw.tween_property(bluem, "modulate:a", 0.0, 0.25)
	await tw.finished
	bluem.position.x = 523.0 if elore else 445.0
	bluem.flip_h = not elore
	iranyit(bluem, 494 if elore else 12, 930 if elore else 470, 50)
	tw = create_tween()
	tw.tween_property(bluem, "modulate:a", 1.0, 0.25)
	await tw.finished
	allj(bluem)

func _ablakot(i: int) -> void:
	bluem.play("nyul")
	await var_(0.5)
	var ki: float = _ablak.get(i, 0.0)
	Beall.hang("dobban", -16.0, 1.3)
	var tw := create_tween()
	tw.tween_method(func(v): _ablak[i] = v, ki, 0.0 if ki > 0.5 else 1.0, 0.4)
	await tw.finished
	allj(bluem)
	if _ablak[i] > 0.5:
		Beall.hang("morajlas", -22.0, 1.8)
		if not _volt.get("huzat", false) and not _elol():
			_volt["huzat"] = true
			await mond(_neni, "vo_huz", {"auto": 1.4})
			tw = create_tween()
			tw.tween_method(func(v): _ablak[i] = v, 1.0, 0.0, 0.4)

func _vesz() -> void:      # majdnem
	bluem.play("nyul")
	await var_(1.2)
	allj(bluem)

func _leulni(x: float, talp: float, balra: bool) -> void:
	bluem.visible = false
	elenged()
	_ulhely = x
	_ulido = 0.0
	_ulo = _ulni("bluem_26", x, talp, balra)
	Beall.hang("lepes", -16.0, 0.7)
	sugo("sug_haz_ul")

func _felall() -> void:
	_ulo.queue_free()
	_ulo = null
	bluem.visible = true
	bluem.position.x = _ulhely
	sugo("")
	if _fazis == "peron":
		iranyit(bluem, 16, 466, 50)
	else:
		iranyit(bluem, 494 if _ulhely > ELOL else 12, 930 if _ulhely > ELOL else 470, 50)

func _unhandled_input(e: InputEvent) -> void:
	if _ulo:
		if _ulido > 0.6 and not _foglalt and (e.is_action_pressed("ok") or e.is_action_pressed("balra") or e.is_action_pressed("jobbra") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
			get_viewport().set_input_as_handled()
			_felall()
		return
	super._unhandled_input(e)

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_ulido += dt
	_zaj = maxf(0.0, _zaj - dt)
	_csengo = maxf(0.0, _csengo - dt)
	if _fazis != "kocsi":
		return
	_ut += dt * (0.78 if _beszelnek else 1.0)      # amíg beszélnek, lassabban telik az út
	_seb_v = move_toward(_seb_v, _cel_v, 60.0 * dt)
	var e := _tav
	_tav += _seb_v * dt
	if int(e / 170.0) != int(_tav / 170.0) and absf(_seb_v) > 20.0:      # sínillesztés
		Beall.hang("lepes", -24.0, 0.5)
		_zaj = maxf(_zaj, 0.12)
		await get_tree().create_timer(0.16, false).timeout
		Beall.hang("lepes", -26.0, 0.45)

# --- a táj az ablakok mögött: alkonyból éjszaka ---
func _taj(r: Rajz) -> void:
	var ej := smoothstep(10.0, 60.0, _ut)
	for i in 14:
		var u := i / 13.0
		r.p(0, 60 + i * 8, 960, 8, Color("2f5677").lerp(Color("f0bba8"), u * u).lerp(Color("131624").lerp(Color("222b42"), u), ej))
	for i in 5:
		r.p(0, -20 + i * 16, 960, 16, Color("1f3a5a").lerp(Color("2f5677"), i / 4.0).lerp(Color("0f1220").lerp(Color("131624"), i / 4.0), ej))
	if ej > 0.4:
		for i in 90:
			r.p(fposmod(i * 97.0 - _tav * 0.004, 960.0), -18 + (i * 37) % 144, 1, 1, Color(1, 0.97, 0.85, (ej - 0.4)))
	var m := Color(1, 1, 1).lerp(Color(0.42, 0.46, 0.62), ej)
	var fe := roundf(fposmod(_tav * 0.03 + _t * 0.7, 480.0))
	for i in 3:
		r.draw_texture(EG, Vector2(i * 480 - fe, -20), Color(0.78, 0.78, 0.9).lerp(Color(0.34, 0.38, 0.52), ej))
	var a := roundf(fposmod(_tav * 0.18, 480.0))
	var b := roundf(fposmod(_tav, 480.0))
	for i in 3:
		r.draw_texture_rect_region(KEP, Rect2(i * 480 - a, -44, 480, 270), Rect2(5 * 480, 0, 480, 270), m)
	for i in 3:
		r.draw_texture_rect_region(KEP, Rect2(i * 480 - b, -10, 480, 170), Rect2(6 * 480, 0, 480, 170), m)
		r.draw_texture_rect_region(KEP, Rect2(i * 480 - b, 118, 480, 100), Rect2(6 * 480, 170, 480, 100), m)
	# sötétben a kocsi fénye visszatükröződik az üvegen
	if _feny > 0.5:
		for x in ABLAK:
			r.p(x + 22, 111, 40, 2, Color(1.0, 0.96, 0.77, 0.3 * ej))
			r.p(x + 8, 108, 80, 36, Color(1.0, 0.9, 0.7, 0.05 * ej))

func _csomagok(r: Rajz) -> void:
	var z := 1.0 if _zaj > 0.0 else 0.0
	for q in [[2, 46, 0], [9, 96, 1], [15, 200, 0], [2, 300, 1], [9, 342, 0], [2, 596, 1], [12, 646, 0], [9, 846, 1], [2, 896, 0]]:
		r.draw_texture_rect_region(KACAT, Rect2(q[1] - 12, 98 - 24 - (z if q[2] == 0 else 0.0), 24, 24), Rect2(q[0] * 24, 0, 24, 24))
	for x in ABLAK:      # a csomagtartó elülső csöve a csomagok előtt
		for i in range(1, 96, 5):
			r.p(x + i, 89, 1, 10, Color("9a928a"))
		for a in [-5, 49]:
			r.p(x + a + 3, 86, 46, 1, Color("ece6d8"))
			r.p(x + a + 3, 87, 46, 1, Color("d8d0c2"))
	for i in _ablak:      # letolt ablak: a felső tábla az alsó előtt
		var v: float = _ablak[i]
		if v > 0.0:
			var y := roundf(v * 14.0)
			r.p(ABLAK[i] + 8, 120, 80, y, Color(0.7, 0.8, 0.86, 0.16))
			r.p(ABLAK[i] + 7, 120 + y, 82, 3, Color("7c8094"))
			r.p(ABLAK[i] + 7, 120 + y, 82, 1, Color("b2b2bc"))

func _sotet_rajz(r: Rajz) -> void:
	if _feny < 0.5:
		r.p(0, 69, 960, 201, Color(0.03, 0.04, 0.1, 0.72))

# --- a kisállomás ---
# Virág képei alapján (2026-12-30: „Mehet az állomás”): leszáll, a vonat továbbmegy az épület mögött, ő pedig végigsétál a peronon a térig, ahol apu várja.
const AEG := preload("res://art/vonat/allomas_eg.png")
const AMESSZE := preload("res://art/vonat/allomas_messze.png")
const AKOZEL := [preload("res://art/vonat/allomas.png"), preload("res://art/vonat/allomas_keso.png")]
const APU_X := 946.0
var _el := {"vonat": 28.0, "daru": 0.0, "ajto": 0.0, "motor": 0.0, "sun": -1.0, "ablak": 0.0}
func _allomas() -> void:
	if _ulo:
		_ulo = null
	_uj_hely("allomas", 1200)
	Rajz.uj(_f, -12, _allomas_hatter)
	var kep := Sprite2D.new()
	kep.texture = AKOZEL[1 if _kesett else 0]
	kep.centered = false
	kep.z_index = -10
	_f.add_child(kep)
	Rajz.uj(_f, -9, _allomas_rajz)
	Rajz.uj(_f, 1, _apu_kocsija)
	if _kesett:
		_kocsi_.x = APU_X
	else:
		_kocsi_.x = 1240.0
	fenyforras([[Vector2(1065, 100), 120.0, Color(1.0, 0.86, 0.62, 0.7)]] if _kesett else [[Vector2(453, 100), 130.0, Color(1.0, 0.86, 0.62, 0.7)], [Vector2(692, 178), 120.0, Color(1.0, 0.8, 0.5, 0.7)], [Vector2(1065, 100), 120.0, Color(1.0, 0.86, 0.62, 0.7)]])
	bluem.visible = true
	bluem.position = Vector2(236, 208)
	bluem.modulate.a = 1.0
	kamera.reset_smoothing()
	Beall.hatterhang("", 0)
	_seb_v = 0.0
	bluem.play("walk")
	var tw := create_tween()
	tw.tween_property(bluem, "position:y", 230.0, 0.8)
	await tw.finished
	allj(bluem)
	Beall.hang("dobban", -12.0, 0.8)
	Beall.hatterhang("motor", -17.0)
	tw = create_tween()
	tw.tween_property(self, "_el:vonat", 620.0, 5.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): Beall.hatterhang("", 0))
	await var_(1.6)
	Beall.hang("ding", -12.0, 1.4)
	await mond(null, "vo_s2" if _kesett else "vo_s1", {"hol": Vector2(240, 56), "auto": 2.0})
	diszlet(214, 300, func(): _el.daru = 1.6; Beall.hang("dobban", -20.0, 0.5), Rect2(238, 92, 72, 90), Vector2(290, 120))      # a vízdaru megmozdul
	diszlet(96, 212, func(): _el.motor = 2.2; Beall.hang("kattan", -14.0, 0.7), Rect2(98, 132, 156, 50), Vector2(160, 150))      # a motorkocsiban fölkapcsolódik a lámpa
	diszlet(360, 440, func(): _el.ablak = 0.0 if _el.ablak > 0.0 else 1.0; Beall.hang("kattan", -18.0, 1.1), Rect2(346, 62, 104, 118), Vector2(420, 100))      # az őrház
	diszlet(794, 850, func(): _csengo = 0.6; Beall.hang("csippan", -16.0, 2.0), Rect2(800, 180, 50, 30), Vector2(828, 182))      # a bicikli másé
	diszlet(866, 912, func(): _el.sun = 0.0; Beall.hang("nesz_papir", -20.0, 1.3), Rect2(872, 200, 60, 40), Vector2(896, 212), true)      # valami motoz az avarban
	iranyit(bluem, 20, 916, 50)
	sugo("sug_szobam")
	while bluem.position.x < 640.0:
		await get_tree().process_frame
	if not _kesett:
		Beall.hatterhang("motor", -20.0)
		_kocsi_.feny = 1.0
		tw = create_tween()
		tw.tween_property(self, "_kocsi_:x", APU_X, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await tw.finished
		Beall.hatterhang("", 0)
	while bluem.position.x < 800.0:      # apu akkor száll ki, amikor meglátja
		await get_tree().process_frame
	_kocsi_.ki = 0
	Beall.hang("dobban", -12.0, 1.1)
	var apu := figura("apu_dzseki", APU_X + 68.0, 248, true)
	apu.z_index = 3
	await setal(apu, APU_X - 6.0, 44)
	tw = create_tween()
	tw.tween_property(apu, "position:y", 232.0, 0.3)
	while _foglalt:
		await get_tree().process_frame
	elenged()
	bluem.flip_h = false
	if _kesett:
		await mond(bluem, "vo_a2", {"auto": 1.2})
		await mond(apu, "vo_a3", {"auto": 1.2})
	else:
		await mond(apu, "vo_a1", {"auto": 1.2})
	helyek.clear()
	hely(APU_X - 42.0, 1200, func(): _kesz.emit(), false, false, Vector2(APU_X + 72.0, 186))
	helyek[-1].klikk = Rect2(APU_X, 188, 144, 58)
	iranyit(bluem, 20, APU_X - 26.0, 50)
	await _kesz
	elenged()
	_beul(apu, APU_X + 66.0, 248.0, 3)
	await _beul(bluem, APU_X + 58.0, 226.0, 0)      # az anyósülés a túloldalon van
	await var_(0.3)
	_kocsi_.ki = 2
	Beall.hang("dobban", -12.0, 1.0)
	await var_(0.7)
	_kocsi_.feny = 1.0
	_kocsi_.indul = _t
	Beall.hatterhang("motor", -19.0)
	tw = create_tween()
	tw.tween_property(self, "_kocsi_:x", APU_X - 492.0, 4.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	vege.emit(true)

# ha a játékos nem nyúl hozzá, elindul apu felé (Beall.MAGATOL)
func magatol() -> bool:
	if _fazis == "allomas" and jatekos != null and not _foglalt and _cel < 0.0 and jatekos.position.x < 820.0:
		_cel = 860.0
		return true
	return super.magatol()

func _beul(f: AnimatedSprite2D, x: float, talp: float, z: int) -> void:
	f.z_index = z
	var tw := create_tween()
	tw.tween_property(f, "position:y", talp, 0.4)
	await setal(f, x, 40)
	Beall.hang("dobban", -15.0, 1.2)
	tw = create_tween()
	tw.tween_property(f, "modulate:a", 0.0, 0.3)
	await tw.finished

# Apu kocsija (Virág, 2026-12-27: a szülei sosem aludtak, ha hazaért; apu kijön elé). Aki későn ér ide, azt már lehullott levelek
# borította kocsi várja, kialudt lámpákkal. Hogy mióta áll ott, arra apu mást mond.
const KOCSI := preload("res://art/vonat/apu_kocsi.png")
var _kocsi_ := {"x": 520.0, "ki": 1, "feny": 0.0, "indul": -1.0}
func _apu_kocsija(r: Rajz) -> void:
	var x := roundf(_kocsi_.x)
	var y := 190.0
	r.p(x + 8, y + 53, 126, 3, Color(0.03, 0.03, 0.07, 0.5))
	if _kocsi_.feny > 0.0:
		for i in 90:
			for j in range(-4 - i / 5, 5 + i / 4):
				if y + 30 + j < 246.0:
					r.p(x + 5 - i, y + 30 + j, 1, 1, Color(1.0, 0.93, 0.7, 0.17 * (1.0 - i / 90.0)))
	r.draw_texture_rect_region(KOCSI, Rect2(x, y, 144, 56), Rect2(_kocsi_.ki * 144, 0, 144, 56))
	if _kocsi_.feny <= 0.0:      # kialudt lámpa
		for q in [[16, 27, 2], [13, 28, 6], [9, 29, 10], [7, 30, 13], [8, 31, 9], [9, 32, 4]]:
			r.p(x + q[0], y + q[1], q[2], 1, Color("8a989e"))
	if _kocsi_.feny > 0.0:
		r.p(x + 9, y + 29, 8, 3, Color("fffbe6"))
		r.p(x + 130, y + 23, 3, 4, Color("ff6a62"))
	if _kesett:
		var u: float = 0.0 if _kocsi_.indul < 0.0 else _t - _kocsi_.indul
		var hely_ := [[64, 2, 0], [71, 3, 1], [90, 2, 2], [98, 3, 0], [20, 24, 1], [27, 23, 0], [35, 21, 2], [47, 14, 1], [118, 8, 0], [83, 2, 1]]
		for i in hely_.size():      # induláskor hátrafelé leperegnek
			var h: Array = hely_[i]
			var e := maxf(0.0, u - 0.8 - i * 0.12)
			var ly := minf(y + h[1] + e * e * 34.0, 238.0 + i % 4)
			var lx: float = x + h[0] if e <= 0.0 else APU_X + h[0] + e * 3.0
			r.p(lx, ly, 3, 1, [Color("a85a1e"), Color("c8962c"), Color("7a5a44")][h[2]])
			r.p(lx + 1, ly - 1, 1, 1, [Color("a85a1e"), Color("c8962c"), Color("7a5a44")][h[2]])

# az ég a képernyővel marad, a panelek és a templom lassabban jön, mint a peron
func _allomas_hatter(r: Rajz) -> void:
	var k := kamera.get_screen_center_position().x - 240.0
	r.draw_texture(AEG, Vector2(k, 0))
	r.draw_texture(AMESSZE, Vector2(k * 0.62, 0))

func _allomas_rajz(r: Rajz) -> void:
	var dt := get_process_delta_time()
	for n in ["daru", "motor"]:
		_el[n] = maxf(0.0, _el[n] - dt)
	if _el.motor > 0.0 and _el.vonat > 500.0 and not (_el.motor > 1.8 and _el.motor < 2.0):
		for x in [126, 151, 176, 201]:
			r.p(x, 145, 11, 12, Color("d8a860"))
			r.p(x + 12, 145, 10, 12, Color("d8a860"))
			r.p(x, 153, 22, 4, Color("8a5a40"))
	if _kesett != (_el.ablak > 0.0):      # az őrházban lámpát oltanak, vagy gyújtanak
		var c := [Color("f0c070"), Color("e0a858")] if _kesett else [Color("1a2138"), Color("1a2138")]
		for x in [410, 421]:
			r.p(x, 92, 9, 11, c[0])
			r.p(x, 104, 9, 3, c[1])
	if _el.daru > 0.0:      # csepeg
		var u: float = 1.6 - _el.daru
		r.p(245, 149 + minf(u * u * 60.0, 32.0), 1, 2, Color("8ea4c0"))
	if _csengo > 0.0 and fposmod(_csengo, 0.1) < 0.05:
		r.p(832, 185, 3, 2, Color("f6b85a"))
	# a vonat az épület és a peronlámpa mögött megy el
	if _el.vonat < 516.0:
		for i in 3:
			var vx: float = roundf(_el.vonat) + i * 480.0
			var sz := minf(480.0, 516.0 - vx)
			if sz > 0.0:
				r.draw_texture_rect_region(KEP, Rect2(vx, 84, sz, 118), Rect2(480, 82, sz, 118))
		r.p(_el.vonat, 92, 3, 100, Color("171320"))
		r.p(_el.vonat + 4, 176, 5, 4, Color("e0483c"))
		r.draw_texture_rect_region(AKOZEL[1 if _kesett else 0], Rect2(450, 95, 34, 5), Rect2(450, 95, 34, 5))
		r.draw_texture_rect_region(AKOZEL[1 if _kesett else 0], Rect2(479, 100, 5, 108), Rect2(479, 100, 5, 108))
		r.draw_texture_rect_region(AKOZEL[1 if _kesett else 0], Rect2(500, 50, 16, 20), Rect2(500, 50, 16, 20))
	for i in 7:      # a hársfa levelei
		var u := fposmod(_t * 0.11 + i * 0.37, 1.0)
		var y := 96.0 + u * 122.0
		if u < 0.96:
			r.p(roundf(890.0 + i * 13.0 + sin(_t * 1.1 + i * 2.0) * 7.0 - u * 14.0), y, 3 if sin(_t * 3.0 + i) > 0.0 else 2, 1, [Color("8a6a34"), Color("a8803a"), Color("6c4a30")][i % 3])
	if _el.sun >= 0.0:      # sündisznó
		_el.sun += dt
		var sx: float = roundf(896.0 - maxf(0.0, _el.sun - 1.0) * 16.0)
		if sx > 700.0:
			var l := int(_el.sun * 7.0) % 2
			for q in [[2, 0, 6, 1], [1, 1, 9, 1], [1, 2, 10, 3], [0, 4, 11, 1]]:
				r.p(sx + q[0], 209 + q[1], q[2], q[3], Color("3a2e34"))
			for q in [[3, 1], [6, 1], [5, 3], [8, 2], [9, 3]]:
				r.p(sx + q[0], 209 + q[1], 1, 1, Color("7c6656"))
			r.p(sx - 1, 212, 3, 2, Color("8c7060"))
			r.p(sx - 2, 213, 1, 1, Color("16121c"))
			r.p(sx + 2 + l, 214, 2, 1, Color("5c463c"))
			r.p(sx + 8 - l, 214, 2, 1, Color("5c463c"))
