class_name Szobam
extends Jelenet
# Bluem szobája az emeleten (Virág, 2026-12-26): bezárkózva titkos gondolatok, de a többiek azt szeretik, ha nyitva az ajtó.
# Csukott ajtónál a gondolat megnő a falon; nyitottnál nem jön. Mindig benyit valaki, és nyitva hagyja. Bluem előbb hallja a
# lépteket, és látja a lábakat az ajtó alatt: ha időben abbahagyja, nem kérdeznek semmit. Szöveg nem magyarázza.

const TALP := 122.0
const LAP := [2, 4, 3]                 # napló: a város; magnó: az utca; ablak: a tengerkert
const HONNAN := [Vector2(46, 92), Vector2(154, 76), Vector2(108, 50)]
const HOL := [46.0, 152.0, 108.0]
const JON := [7.5, 8.0, 7.0, 6.5]      # ennyivel a becsukás után érkeznek
const KIK := [["anyu", "szob_v1"], ["papa_nyar", "szob_v2"], ["apu_nyar", "szob_v3"], ["anyu", "szob_v4"], ["nagyi_nyar", "szob_v5"]]

var most := false                      # negyvenegy évesen: ugyanaz a szoba, ugyanonnan nézve, és egy üres kutyaágy az útban
var ejjel := false                     # próbához: az estétől
var _bl: AnimatedSprite2D
var _tex: Texture2D = load("res://art/haz/szobam.png")
var _alom: Sprite2D
var _arny: Sprite2D
var _ajto := 0.0                       # 0 nyitva, 1 csukva
var _ajtocel := 0.0
var _gond := -1
var _tov := [0.0, 0.0, 0.0]
var _kesz_ := [false, false, false]
var _tart_ := 0.0
var _csukva := 0.0
var _hanyadik := 0
var _latogat := false
var _vendeg: AnimatedSprite2D
var _ul_: Sprite2D
var _t := 0.0
var _lepes := 0.0
var _alma := false
var _paplan := false
var _lampa := 0.0
var _alkony := 0.0      # 0: délután, 1: éjszaka
var _este_van := false
var _fedo: ColorRect
var _ej: ColorRect
var _eleg := false
var _gondolt := false
signal _elbujt

func _ready() -> void:
	super._ready()
	anyuzaj("anyu_szoba", -22.0)
	for d in [[0, -10], [1, -4]]:
		var s := hatter(_tex, 1, d[1])
		s.region_enabled = true
		s.region_rect = Rect2(d[0] * 240, 0, 240, 135)
	if Beall.var_all:      # a homokvár zászlaja egy pohárban, a polcon
		Rajz.uj(self, -4, func(r: Rajz):
			r.f(45, 38, 1, 14, Color("d8b088")); r.f(45.5, 38, 0.5, 14, Color("a8784e"))
			for i in 12:
				r.f(44.5 - i * 0.5, 38.5 + (0.5 if i % 6 > 3 else 0.0), 0.5, 4.0 - i / 4 * 0.5, Color("c85690") if i % 5 < 3 else Color("fff0b8"))
			r.f(44, 48, 3.5, 4, Color(0.74, 0.86, 0.9, 0.55)); r.f(44, 48, 0.5, 4, Color("e8f4f6")); r.f(47, 48, 0.5, 4, Color("8aa4b0")); r.f(44, 51.5, 3.5, 0.5, Color("8aa4b0")))
	Rajz.uj(self, -4, _paplan_rajz)
	_nappal()
	_alom = hatter(_tex, 1, -9)
	_alom.region_enabled = true
	_alom.region_rect = Rect2(480, 0, 240, 108)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/gondolat.gdshader")
	_alom.material = m
	Rajz.uj(self, -8, _alom_rajz)
	_arny = Sprite2D.new()     # az árnyéka, amilyennek képzeli
	_arny.texture = load("res://art/dupla/arny_felnott.png")
	_arny.hframes = 16
	_arny.scale = Vector2(0.5, 0.5)
	_arny.offset = Vector2(0, -87)
	_arny.modulate = Color(0.0, 0.0, 0.0, 0.0)
	_arny.z_index = -7
	add_child(_arny)
	Rajz.uj(self, -6, _ajto_rajz)
	Rajz.uj(self, -3, _res_rajz)
	Rajz.uj(self, 3, _elol_rajz)
	_ej = ColorRect.new()
	_ej.color = Color(0.05, 0.05, 0.14, 0.0)
	_ej.size = Vector2(240, 135)
	_ej.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ej.z_index = 5
	add_child(_ej)
	Rajz.uj(self, 6, _feny_rajz)
	var k := Camera2D.new()
	k.zoom = Vector2(2, 2)
	k.position = Vector2(120, 67.5)
	add_child(k)
	k.make_current()
	_k = k
	_fedo = ColorRect.new()
	_fedo.color = Color(0.03, 0.03, 0.05)
	_fedo.size = Vector2(480, 270)
	_fedo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_fedo)
	_bl = figura("bluem_kamasz", 206, TALP, true)
	_bl.z_index = 2
	_menet()

func _sotet(be: bool, t := 1.0) -> void:
	if t <= 2.0:
		await Beall.takar(_fedo, be)
		return
	var tw := create_tween()
	tw.tween_property(_fedo, "color:a", 1.0 if be else 0.0, t)
	await tw.finished

# Virág, 2026-12-29: gyerekként megszokja, merre van az ágy, az ablak, az asztal. Felnőttként ugyanarra indulna, és nem jut el odáig.
# Nincs felirat, zene, megoldás; az ágyat nem lehet elmozdítani. Az ajtó az egyetlen, amihez hozzáfér.
const AGYSZEL := 196.0
var _agy: Sprite2D
func _most() -> void:
	_resz_tini = true      # nincs gondolat, nincs benyitó
	hatter(load("res://art/haz/kamasz_poszter.png"), 1, -5)
	_ajto = 0.0
	_ajtocel = 0.0
	_agy = Sprite2D.new()
	_agy.texture = load("res://art/haz/kutyaagy.png")
	_agy.scale = Vector2(0.5, 0.5)
	_agy.centered = false
	_agy.position = Vector2(131, 107)
	_agy.z_index = 1
	add_child(_agy)
	_figurak.erase(_bl)
	_bl.queue_free()
	_bl = figura("felnott", 211, TALP)
	_bl.z_index = 2
	_bl.flip_h = true
	var ki := [false]
	targy(204, 226, func(): ki[0] = true, Rect2(194, 32, 36, 78), Vector2(214, 72))
	helyek[-1].fo = true
	helyek[-1]["mit"] = "ki"
	await _sotet(false, 1.0)
	iranyit(_bl, AGYSZEL, 222, 44)
	sugo("sug_szobam")
	var rajta := false
	while not ki[0]:
		await get_tree().process_frame
		var tol: bool = _bl.position.x <= AGYSZEL + 0.6 and (Input.get_axis("balra", "jobbra") < -0.1 or (_cel >= 0.0 and _cel <= AGYSZEL))
		if tol and not rajta:      # a cipője az ágy pereméhez ér; az ágy marad
			Beall.hang("nesz_dzseki2", -20.0, 0.7)
		rajta = tol
	elenged()
	sugo("")
	await setal(_bl, 214, 40)
	await _sotet(true, 1.0)

# Délután világos van odakint is (az ablak addig mindig éjszakát mutatott): kék ég, aztán lángoló, aztán a rajzolt este.
const EGEK := [{"2b3145": "9cc4d4", "272537": "8fb0a4", "322d45": "c8d8cc", "433e5e": "c8d8cc", "1f1d2c": "7c9c8c"}, {"2b3145": "7a6a9c", "272537": "5c4668", "322d45": "f0a070", "433e5e": "f0a070", "1f1d2c": "503c5c"}]
var _egek: Array = []
func _nappal() -> void:
	var p := Dupla.parja(_tex)
	if p == null or most or ejjel:
		return
	var im := p.get_image()
	if im.is_compressed():
		im.decompress()
	var hol := Rect2i(168, 44, 104, 90)
	for e in EGEK:
		var ki := Image.create(hol.size.x, hol.size.y, false, Image.FORMAT_RGBA8)
		var ures := true
		for y in hol.size.y:
			for x in hol.size.x:
				var c := im.get_pixel(hol.position.x + x, hol.position.y + y)
				if c.b > c.r and c.v < 0.42 and c.s < 0.6 and c.r < 0.3:      # az üveg mögötti kékek
					var jo: String = "2b3145"
					var d := 9.0
					for k in e:
						var q := Color(k)
						var m := absf(q.r - c.r) + absf(q.g - c.g) + absf(q.b - c.b)
						if m < d:
							d = m
							jo = k
					ki.set_pixel(x, y, Color(e[jo]))
					ures = false
		if ures:
			return
		var s := Sprite2D.new()
		s.texture = ImageTexture.create_from_image(ki)
		s.centered = false
		s.scale = Vector2(0.5, 0.5)
		s.position = Vector2(hol.position) / 2.0
		s.z_index = -10
		add_child(s)
		_egek.append(s)

func _menet() -> void:
	if most:
		await _most()
		vege.emit(true)
		return
	if not ejjel:
		targy(196, 226, _ajtonal, Rect2(194, 32, 36, 78), Vector2(200, 72))
		helyek[-1].fo = true
		targy(28, 64, _ir.bind(0), Rect2(8, 74, 76, 44), Vector2(46, 94))
		targy(92, 124, _ir.bind(2), Rect2(86, 20, 44, 52), Vector2(108, 34))
		targy(138, 170, _ir.bind(1), Rect2(140, 64, 44, 24), Vector2(154, 68))
		helyek[0]["mit"] = func(): return "ajtocs" if _ajtocel < 0.5 else "ajtony"
		for i in 3:
			helyek[i + 1]["mit"] = ["naplo", "ablak", "magno"][i]
		# csukott ajtónál indul, és rögtön a játékosé; az első benyitás így közben éri (Virág, 2026-12-29)
		_bl.position = Vector2(90, TALP)
		_ajto = 1.0
		_ajtocel = 1.0
		await _sotet(false, 1.0)
		iranyit(_bl, 20, 222, 44)
		sugo("sug_szobam")
		Beall.kesobb(26.0, func(): _eleg = true)      # akkor is este lesz, ha csak az ajtót csukogatja (Virág, 2026-12-27: „ne ejtsen foglyul”)
		while not _eleg or _latogat or _gond >= 0:
			helyek[0].fo = _ajtocel < 0.5      # nyitott ajtónál az ajtó a dolga, csukottnál a gondolatai
			for i in 3:
				helyek[i + 1].fo = _ajtocel > 0.5 and not _kesz_.max()
			await get_tree().process_frame
		while _latogat or _gond >= 0:
			await get_tree().process_frame
	# Este lesz, lassan (Virág, 2026-12-29: „nagyon hirtelen jön el az éjszaka”): délután óta sárgul, aztán kékül a szoba, közben Bluem végig jár-kel.
	# Vágás nincs; a végén a folyosón felkapcsolják a lámpát, és anyu kinyitja az ajtót.
	helyek.clear()
	_este_van = true
	if ejjel:
		_bl.position = Vector2(150, TALP)
		_ajto = 0.0
		_ajtocel = 0.0
		_alkony = 1.0
		_lampa = 1.0
	else:
		create_tween().tween_property(self, "_alkony", 1.0, 9.0 * (1.0 - _alkony))
		while _alkony < 0.86:
			await get_tree().process_frame
		_ajtocel = 0.0
		Beall.hang("kattan", -14.0, 0.8)
		create_tween().tween_property(self, "_lampa", 1.0, 1.4)
		await get_tree().create_timer(0.8, false).timeout
	# Mindig ugyanúgy (Virág, 2026-12-30: „következetlenül jön el, nem egyértelmű, hogy mit kell csinálni”): fény a folyosón, anyu megáll az ajtóban,
	# jó éjt kíván, elmegy. Innentől egyetlen dolog van, az ágy: a fénycsík oda esik, a jel fölötte áll, és bárhol nyomja meg, Bluem odamegy.
	if ejjel:
		await _sotet(false, 1.2)
	elenged()
	allj(_bl)
	var a := _ajtoban("anyu", 236, 107, true)
	a.modulate = Color(0.32, 0.26, 0.36)
	await setal(a, 211, 30)
	_bl.flip_h = false
	await _szol("anyu", "szob_ej", 1.6)
	await setal(a, 184, 30)
	a.queue_free()
	targy(-20, 260, func(): _elbujt.emit(), Rect2(8, 74, 76, 44), Vector2(46, 84))
	helyek[-1].fo = true
	helyek[-1]["mit"] = "paplan"
	Beall.kesobb(16.0, func(): if not _paplan: _elbujt.emit())
	iranyit(_bl, 20, 222, 40)
	sugo("sug_szobam")
	await _elbujt
	elenged()
	helyek.clear()
	sugo("")
	await setal(_bl, 62, 44)
	_bl.visible = false
	_paplan = true
	Beall.hang("lepes", -18.0, 0.7)
	await var_(1.2)
	await _paplan_alatt()
	await _sotet(true, 1.2)
	Beall.hatterhang("", 0, true)
	await _becs()
	await _tini()
	vege.emit(true)

# A zseblámpa a játékosé. A lépteket előbb hallani, mint ahogy anyu az ajtóhoz ér: ha a paplan alatt még ég a fény, megáll és néz, ha nem, továbbmegy.
func _paplan_alatt() -> void:
	_lampa = 2.0
	sugo("sug_zseb")
	bemenet = func(e: InputEvent):
		if not e.is_echo() and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
			_lampa = 1.0 if _lampa > 1.5 else 2.0
			Beall.hang("kattan", -20.0, 1.7)
	_kis_alom(1, 60.0)
	# Kétszer jön: először hosszan hallani, másodszor alig (Virág, 2026-12-31: nehezebb). Az álom csak égő lámpánál megy tovább; amíg nem alszik el, bármikor lecsukhatja.
	Beall.zseb = true
	for kor in 2:
		var t := 0.0
		while t < [2.6, 4.2][kor]:      # csak az égő lámpa ideje számít; aki lekapcsolta, és úgy hagyja, az elaludt
			await get_tree().process_frame
			t += get_process_delta_time() * (1.0 if _lampa > 1.5 else 0.5)
		await _ellenoriz(kor)
	bemenet = Callable()
	sugo("")
	_lampa = 1.0
	await var_(0.6)

func _ellenoriz(kor: int) -> void:
	for i in [4, 2][kor]:
		Beall.hang("lepes", -22.0 + i * (3.0 if kor == 0 else 6.0), 0.75)
		Beall.rezeg(0.0, 0.12 + 0.1 * i, 0.1)      # a padló a kézben: a léptek itt előbb érnek oda
		await get_tree().create_timer(0.42, false).timeout
	var a := _ajtoban("anyu", 236, 107, true)      # csak a nyitott ajtóban látszik
	a.modulate = Color(0.12, 0.1, 0.2)
	_vendeg = a
	await setal(a, 211, 30 if kor == 0 else 44)
	if _lampa > 1.5:      # kopogtat, amíg ki nem alszik
		Beall.zseb = false
		var k := 0
		var t := 0.0
		while _lampa > 1.5 and (t < 6.0 or not Beall.magatol_be):
			if t >= 0.6 + k * 1.8:
				k += 1
				for q in 2:
					Beall.hang("koppan", -15.0, 1.25)
					Beall.rezeg(0.3, 0.0, 0.08)
					await get_tree().create_timer(0.16, false).timeout
			await get_tree().process_frame
			t += get_process_delta_time()
		await get_tree().create_timer(0.7, false).timeout
	else:
		await get_tree().create_timer(1.1, false).timeout      # áll, és hallgatózik
		if _lampa > 1.5:      # túl hamar kapcsolta vissza
			Beall.zseb = false
			await get_tree().create_timer(0.8, false).timeout
	await setal(a, 184, 30)
	_vendeg = null
	a.queue_free()
	await var_(0.3)

func _kis_alom(i: int, t: float) -> void:
	_alom.region_rect.position.x = LAP[i] * 240
	_alom.material.set_shader_parameter("innen", Vector2(54, 84))
	_gond = -1
	var tw := create_tween()
	tw.tween_method(func(v): _alom.material.set_shader_parameter("be", v if _lampa > 1.5 else 0.0), 0.0, 0.36, 1.2)
	tw.tween_method(func(v): _alom.material.set_shader_parameter("be", v if _lampa > 1.5 else 0.0), 0.36, 0.36, t)
	tw.tween_method(func(v): _alom.material.set_shader_parameter("be", v if _lampa > 1.5 else 0.0), 0.36, 0.0, 0.25)
	await tw.finished

# --- az ajtó ---
func _ajtonal() -> void:
	if _latogat:
		return
	_ajtocel = 1.0 - _ajtocel
	_csukva = 0.0
	Beall.hang("dobban" if _ajtocel > 0.5 else "kattan", -16.0, 0.9)
	_bl.play("nyul")
	await var_(0.45)
	allj(_bl)

func _benyit() -> void:
	_latogat = true
	var k: Array = KIK[_hanyadik % KIK.size()]
	var rajtakap := _gond >= 0
	_hanyadik += 1
	if rajtakap:      # mohó volt: amit épp végiggondolt, az is odalett
		_kesz_[_gond] = false
		_tov[_gond] = 0.0
	_abba()
	_ajtocel = 0.0
	_ajto = 0.6
	Beall.hang("kattan", -10.0, 0.7)
	_vendeg = _ajtoban(k[0], 211, 107, true)
	_bl.flip_h = false
	await var_(0.7)
	if rajtakap:
		await _mondja(_vendeg, "szob_mita" if k[0] == "anyu" else "szob_mit")
		await _mondja(_bl, "szob_semmit")
	if k[0] == "papa_nyar":
		_alma = true
	await _mondja(_vendeg, k[1])
	await setal(_vendeg, 184, 26)
	_vendeg.queue_free()
	_vendeg = null
	_latogat = false
	Beall.gondolat = _kesz_.count(true)
	if _gondolt and (not false in _kesz_ or _hanyadik >= 3):      # egy végiggondolt gondolat elég, és nélküle is este lesz
		_eleg = true

# aki benyit, csak az ajtónyílásban látszik: a tok és a fal eltakarja
var _nyilas: Control
func _ajtoban(nev: String, x: float, talp: float, balra := false) -> AnimatedSprite2D:
	if not is_instance_valid(_nyilas):
		_nyilas = Control.new()
		_nyilas.position = Vector2(196, 34)
		_nyilas.size = Vector2(30, 73)
		_nyilas.clip_contents = true
		_nyilas.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nyilas.z_index = -9
		add_child(_nyilas)
		var b := Node2D.new()
		b.position = -_nyilas.position
		_nyilas.add_child(b)
	var f := figura(nev, x, talp, balra)
	f.reparent(_nyilas.get_child(0), false)
	return f

func _mondja(f: Node2D, kulcs: String) -> void:
	await mond(f, kulcs, {"auto": 1.2})

func _szol(_ki: String, kulcs: String, auto: float) -> void:
	await mond(null, kulcs, {"hol": Vector2(422, 80), "auto": auto})

# --- a gondolatok ---
func _ir(i: int) -> void:
	if _latogat:
		return
	_gond = i
	_gondolt = true
	_tart_ = 0.0
	_alom.region_rect.position.x = LAP[i] * 240
	_alom.material.set_shader_parameter("innen", HONNAN[i])
	_bl.position.x = HOL[i]
	if i == 0:
		_bl.visible = false
		_ul_ = Sprite2D.new()
		_ul_.texture = load("res://art/haz/bluem_kamasz_ul.png")
		_ul_.hframes = 3
		_ul_.position = Vector2(44, TALP)
		_ul_.offset = Vector2(0, -29)
		_ul_.z_index = 2
		add_child(_ul_)
	elif i == 1:
		_bl.play("nyul")
		Beall.hatterhang("radio", -20.0, true)
	else:
		_bl.flip_h = false
	sugo("sug_szobam2")
	await get_tree().process_frame
	while _gond >= 0:      # amíg abba nem hagyja, vagy be nem nyitnak
		await get_tree().process_frame

func _abba() -> void:
	if _gond < 0:
		return
	if _gond == 1:
		Beall.hatterhang("", 0, true)
	if _ul_:
		_ul_.queue_free()
		_ul_ = null
	_bl.visible = true
	allj(_bl)
	_gond = -1
	sugo("sug_szobam")

func _unhandled_input(e: InputEvent) -> void:
	if _gond >= 0:
		if e.is_action_pressed("ok") or e.is_action_pressed("vissza") or e.is_action_pressed("balra") or e.is_action_pressed("jobbra") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			get_viewport().set_input_as_handled()
			_abba()
		return
	if _tanc_megy:
		for i in 4:
			if e.is_action_pressed(UT[i]):
				_nyomta = i
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var d: Vector2 = vilag(e.position) - (_bl.position - Vector2(0, 26))
			_nyomta = (0 if d.x < 0 else 1) if absf(d.x) > absf(d.y) else (2 if d.y < 0 else 3)
		get_viewport().set_input_as_handled()
		return
	if _tukor_ and _tukor_.nyom(e):
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(e)

func _exit_tree() -> void:
	Dupla.be = false

func _process(dt: float) -> void:
	super._process(dt)
	Dupla.rendez(self, true)      # ez a szoba mindig közelről látszik
	if is_instance_valid(_nyilas):
		Dupla.rendez(_nyilas.get_child(0), true)
	_t += dt
	_jz.visible = not (_gond >= 0 or _latogat)      # gondolkodás közben az ajtórést kell látni, nem a címkéket
	for i in 3:
		_ful[i] = move_toward(_ful[i], 1.0 if _kesz_[i] else 0.0, dt * (0.7 if _kesz_[i] else 5.0))
	_ajto = move_toward(_ajto, _ajtocel, dt * 3.2)
	if not _este_van and not most and not _eleg:
		_alkony = minf(0.42, _alkony + dt * 0.42 / 30.0)      # a délután már a játék közben is fogy
	if not most:
		var kek := smoothstep(0.3, 0.8, _alkony)      # előbb meleg, aztán kék
		if _egek.size() == 2:
			_egek[0].modulate.a = 1.0 - smoothstep(0.1, 0.42, _alkony) if not _este_van and not _resz_tini else 0.0
			_egek[1].modulate.a = 1.0 - smoothstep(0.42, 0.85, _alkony) if not _resz_tini else 0.0
			_egek[0].visible = _egek[0].modulate.a > 0.0
		_ej.color = Color(lerpf(0.34, 0.05, kek), lerpf(0.13, 0.05, kek), lerpf(0.12, 0.14, kek), 0.5 * _alkony)
	if _becsben:
		_k.position.x = lerpf(_k.position.x, clampf(_bl.position.x, 120.0, 360.0), minf(1.0, dt * 3.0))
	if is_instance_valid(_bl) and not _becsben:      # a napfoltban világosabb, a falnál hűvösebb
		var nap := 1.0 - smoothstep(24.0, 46.0, absf(_bl.position.x - 138.0))
		_bl.self_modulate = Color(0.8, 0.74, 0.88).lerp(Color(1.06, 1.0, 0.92), nap * (1.0 - smoothstep(0.1, 0.6, _alkony)))
	if _resz_tini:
		return
	if _paplan or ejjel or _este_van:
		return
	var zart := _ajto > 0.95
	if zart and not _latogat:
		_csukva += dt * (0.45 if _gond >= 0 and not _kesz_[_gond] else 1.0)      # amíg gondolkodik, tovább hagyják
		var hatra: float = JON[mini(_hanyadik, JON.size() - 1)] - _csukva
		if hatra < 2.6:
			_lepes -= dt
			if _lepes <= 0.0:
				_lepes = 0.42
				if hatra > 0.7:
					Beall.rezeg(0.0, 0.1 + (2.6 - hatra) * 0.18, 0.1)
					Beall.hang("lepes", -20.0 + (2.6 - hatra) * 4.0, 0.75)
		if hatra <= 0.0:
			_benyit()
	# a gondolat
	for i in 3:
		if i == _gond:
			_tov[i] = move_toward(_tov[i], 1.0 if zart else 0.13, dt / (3.6 if _tov[i] < 1.0 and zart else 1.2))
			if _tov[i] >= 1.0:
				_tart_ += dt
				if _tart_ > 1.6 and not _kesz_[i]:
					_kesz_[i] = true      # kigyúl fölötte a füzér; ha rajtakapják, kialszik (este a galérián ugyanez a füzér lóg)
					Beall.hang("kattan", -22.0, 1.8)
	var b: float = _alom.material.get_shader_parameter("be") if _alom.material.get_shader_parameter("be") != null else 0.0
	if _gond >= 0:
		b = move_toward(b, _tov[_gond], dt * 1.4)
	else:
		b = move_toward(b, 0.0, dt * 5.0)
		for i in 3:      # ami egyszer megvolt, gyorsabban visszajön
			_tov[i] = minf(_tov[i], 0.6)
	_alom.material.set_shader_parameter("be", b)
	var utca: bool = _alom.region_rect.position.x == LAP[1] * 240.0
	_arny.modulate = Color(0.1, 0.06, 0.13, clampf((b - 0.6) * 3.0, 0.0, 1.0) if utca else 0.0)
	var ut := fposmod(_t * 26.0, 300.0) - 30.0
	_arny.position = Vector2(ut, 106)
	_arny.frame = int(fposmod(ut / 48.0, 1.0) * 16.0) % 16

# --- rajz ---
func _alom_rajz(r: Rajz) -> void:
	var b: Variant = _alom.material.get_shader_parameter("be")
	if b == null or b < 0.75:
		return
	var a := clampf((b - 0.75) * 5.0, 0.0, 1.0)
	match int(_alom.region_rect.position.x / 240.0):
		2:      # sárga villamos a hídon
			var x := fposmod(_t * 22.0, 320.0) - 50.0
			for k in 2:
				_apro_(r, 12, x + k * 17.5, 82, a)
		3:      # buborékok
			for i in 9:
				var y := 100.0 - fposmod(_t * (9.0 + i) + i * 23.0, 100.0)
				r.f(18 + i * 25 + sin(_t + i) * 3.0, y, 1.0 + 0.5 * (i % 2), 1.0 + 0.5 * (i % 2), Color(0.78, 0.95, 0.9, a * 0.8))

func _ajto_rajz(r: Rajz) -> void:
	# a tok és a folyosó a gondolat elé kerül; a látogató e mögött áll
	if _vendeg == null:
		Dupla.rajz(r, _tex, Rect2(192, 30, 38, 78), Rect2(192, 30, 38, 78))
	else:
		Dupla.rajz(r, _tex, Rect2(192, 30, 4, 78), Rect2(192, 30, 4, 78))
		Dupla.rajz(r, _tex, Rect2(226, 30, 4, 78), Rect2(226, 30, 4, 78))
		Dupla.rajz(r, _tex, Rect2(192, 30, 38, 4), Rect2(192, 30, 38, 4))
	var w := roundf(lerpf(4.0, 30.0, _ajto))
	var x := 226.0 - w      # jobbra nyílik
	r.p(x, 34, w, 73, Color("a386a4"))
	r.p(x, 34, 1, 73, Color("8c718a"))
	if w > 12:
		for y in [40, 74]:
			r.p(x + 4, y, w - 8, 26, Color("937892"))
			r.p(x + 5, y + 1, w - 9, 25, Color("9d809c"))
	if w > 12:      # a kazetták éle
		for y in [40.0, 74.0]:
			r.f(x + 4, y, w - 8, 0.5, Color("766076"))
			r.f(x + 4, y, 0.5, 26, Color("81687e"))
			r.f(x + 4.5, y + 25.5, w - 8.5, 0.5, Color("b092b3"))
			r.f(x + w - 4.5, y, 0.5, 26, Color("b092b3"))
	r.f(x + w - 0.5, 34, 0.5, 73, Color("b092b3"))
	r.p(x + 2, 70, 2, 3, Color("8c5f4b"))
	r.f(x + 2, 70, 1, 0.5, Color("b08c8c"))
	r.f(x + 2, 72.5, 2, 0.5, Color("633e2d"))
	if _ajto > 0.95:      # fény az ajtó alatt, és aki épp odaért
		r.p(196, 106, 30, 2, Color("f6d890"))
		var hatra: float = JON[mini(_hanyadik, JON.size() - 1)] - _csukva
		if hatra < 2.2:
			var lx := _labak(hatra)
			for q in [0, 7]:
				if lx + q < 226.0:
					r.f(lx + q, 106, minf(5.0, 226.0 - lx - q), 2, Color("3a2420"))

# a folyosó jobb vége felől jönnek, és az ajtó közepén állnak meg
func _labak(hatra: float) -> float:
	return lerpf(205.0, 227.0, clampf((hatra - 0.6) / 1.6, 0.0, 1.0))

# A folyosó fénye az ajtórésen át a padlóra fekszik, és benne a két láb árnyéka: ezt a szoba túlsó végéből is látni.
func _res_rajz(r: Rajz) -> void:
	_fuzer_rajz(r)
	if _ajto < 0.95 or _becsben or _resz_tini or _paplan:
		return
	var hatra: float = JON[mini(_hanyadik, JON.size() - 1)] - _csukva
	var lx := _labak(hatra) if hatra < 2.2 and not _este_van else 300.0
	for i in 22:      # fél képpontos sorok: lefelé szélesedik és halványodik
		var y := 108.0 + i * 0.5
		var d := i * 0.5
		var c := Color(1.0, 0.82, 0.5, [0.42, 0.26, 0.13][mini(i / 7, 2)])
		var bal := 196.0 - d
		var jobb_ := 226.0 + d
		for q in [0.0, 7.0]:      # a résfény a lábaknál megszakad
			var k: float = 211.0 + (lx + q - 211.0) * (1.0 + d / 15.0)
			var v: float = k + 5.0 * (1.0 + d / 15.0)
			k = snappedf(clampf(k, bal, jobb_), 0.5)
			v = snappedf(clampf(v, bal, jobb_), 0.5)
			if k > bal:
				r.f(bal, y, k - bal, 0.5, c)
			bal = v
		if jobb_ > bal:
			r.f(bal, y, jobb_ - bal, 0.5, c)

# Égősor a falon, három ívben: az ágy, az ablak és az asztal fölött. Amelyik gondolat végigment, annak az íve ég.
const IV := [[46.0, 80.0, 9.0, 4.0], [80.0, 139.0, 9.0, 5.0], [139.0, 190.0, 9.0, 5.0]]
const IVE := [0, 2, 1]      # napló, magnó, ablak
var _ful := [0.0, 0.0, 0.0]
func _fuzer_rajz(r: Rajz) -> void:
	if _becsben or _resz_tini or most:
		return
	for g in 3:
		var iv: Array = IV[IVE[g]]
		var w: float = iv[1] - iv[0]
		for i in int(w * 2.0):
			var u := i / (w * 2.0)
			r.f(iv[0] + i * 0.5, snappedf(iv[2] + sin(u * PI) * iv[3], 0.5), 0.5, 0.5, Color("3a2c44"))
		r.f(iv[0], iv[2] - 0.5, 0.5, 1, Color("c8b8a8"))
		r.f(iv[1], iv[2] - 0.5, 0.5, 1, Color("c8b8a8"))
		var n := int(w / 8.0)
		for i in n:
			var u := (i + 0.5) / n
			var p := Vector2(snappedf(iv[0] + u * w, 0.5), snappedf(iv[2] + sin(u * PI) * iv[3] + 0.5, 0.5))
			var e := clampf(_ful[g] * 2.0 - float(i) / n, 0.0, 1.0)      # sorban gyúlnak ki
			r.f(p.x, p.y, 1, 1, Color("6a5a68").lerp(Color("ffe2a0"), e))
			if e > 0.0:
				r.f(p.x - 0.5, p.y, 2, 1, Color(1.0, 0.75, 0.4, 0.35 * e))
				r.f(p.x, p.y - 0.5, 1, 2, Color(1.0, 0.75, 0.4, 0.35 * e))

const PAPLAN := preload("res://art/haz/paplan.png")      # tools/szobam_apro.py: ugyanazon a finom rácson, mint a szoba
const APROK := preload("res://art/haz/aprok.png")
func _apro_(r: Rajz, i: int, x: float, y: float, a := 1.0) -> void:
	r.draw_texture_rect_region(APROK, Rect2(roundf(x * 2.0) / 2.0, roundf(y * 2.0) / 2.0, 18, 12), Rect2(i * 36, 0, 36, 24), Color(1, 1, 1, a))

func _elol_rajz(r: Rajz) -> void:
	if _becsben:
		return
	var n := 0      # amit gyerekkorában nem mondott ki, az a párnája alatt van
	for k in Beall.szavak:
		if Beall.szavak[k] == "nyelt" and k in Szo.PAPIR:
			var c := Color(Szo.PAPIR[k])
			r.f(11.0 + n * 4.2, 101.0 - (n % 2) * 0.5, 4, 2 + n % 2, c)
			r.f(11.0 + n * 4.2, 102.5 + (n % 2) * 0.5, 4, 0.5, c.darkened(0.25))
			r.f(11.5 + n * 4.2, 102, 2.5, 0.5, Color("d8cdb8") if k == "karl" else Color("4a4250"))
			n += 1
	if _alma:
		_apro_(r, 0, 166, 79.5)
	if _ul_ and _gond == 0:      # a füzet az ölében
		_apro_(r, 1, 54, 100)
		var tx := 59.0 + sin(_t * 9.0) * 2.0
		for q in 5:
			r.f(tx + q * 0.5, 100.0 - q, 0.5, 1, Color("26406a"))

func _paplan_rajz(r: Rajz) -> void:      # az ágy lapjával egy rétegben, hogy ugyanúgy sötétedjen
	if _paplan and not _becsben:
		var le := 0.5 if sin(_t * 1.5) > 0.4 else 0.0      # lélegzik alatta: a púp teteje süllyed, a szegély áll
		var i := 122 if _lampa > 1.5 else 0
		r.draw_texture_rect_region(PAPLAN, Rect2(23, 97, 61, 19), Rect2(i, 32, 122, 38))
		r.draw_texture_rect_region(PAPLAN, Rect2(23, 81 + le, 61, 16 - le), Rect2(i, 0, 122, 32.0 - le * 2.0))

func _feny_rajz(r: Rajz) -> void:
	if _becsben or _lampa <= 0.0:
		return
	Kocka.sokszog(r, PackedVector2Array([Vector2(196, 107), Vector2(226, 107), Vector2(206, 135), Vector2(128, 135)]), Color(1.0, 0.86, 0.5, 0.2 * minf(1.0, _lampa)))
	Dupla.rajz(r, _tex, Rect2(196, 34, 26, 73), Rect2(196, 34, 26, 73), Color(1, 1, 1, 0.0 if _paplan and _van_valaki() else 0.75 * minf(1.0, _lampa)))
	if _lampa > 1.5:      # zseblámpa a paplan alatt
		Ragyogas.fenyfolt(r, Vector2(47, 95), 74, 52, Color(1.0, 0.76, 0.4, 0.3 + 0.03 * sin(_t * 5.0)))

func _van_valaki() -> bool:
	return _figurak.size() > 1

# --- az álom: karácsony Bécsben (Virág, 2026-12-27). Az egyik bódén fahéjas csillag van; ha elviszi a fáig, felszáll a tetejére, és végigfut a fény. ---
var _k: Camera2D
var _becsben := false
var _csillag := 0            # 0 a pulton, 1 nála van, 2 felért
var _csh := Vector2(110, 84)
var _fut_ := 0.0
const CSUCS := Vector2(270, 19)
signal _reggel
func _becs() -> void:
	var g := Node2D.new()
	g.z_index = 20
	add_child(g)
	for d in [["becs_alom", 0, 0], ["becs_fenyo", 238, 12]]:
		var s := Sprite2D.new()
		s.texture = load("res://art/haz/%s.png" % d[0])
		s.centered = false
		s.position = Vector2(d[1], d[2])
		g.add_child(s)
	Dupla.rendez(g, true)
	# járókelők: a havon, a pultok előtt mennek el, Bluem mögött; csak a foltjuk (Virág, 2026-12-28: „a pult mögötti objektumok mögé szorul”)
	for d in [["neni", 30.0, 112.0, 7.0], ["berlini_bacsi", 214.0, 114.0, 9.0], ["vevo_a", 330.0, 111.5, 11.0], ["szomszed_a", 455.0, 113.0, 8.0]]:
		_jarokelo(figura(d[0], d[1], d[2], d[1] > 240.0), d[3], g)
	Rajz.uj(g, 1, func(r: Rajz):
		for i in 34:      # égők a fán: lent halványan, a csillag után alulról fölfelé kigyúlnak
			var y := 88.0 - i * 2.1
			var k := 3.0 + fposmod(y - 22.0, 17.0) * 0.5 + (y - 22.0) * 0.23
			var x := 270.0 + sin(i * 2.4) * k
			var be: bool = i < _fenyek * 7 or (_csillag == 2 and _fut_ > i / 34.0)
			var c: Color = [Color("ffdc8a"), Color("f0a8c4"), Color("94d2c8"), Color("ff9a5a")][i % 4]
			if be:
				Ragyogas.fenyfolt(r, Vector2(x, y), 14, 14, Color(c, 0.28 + 0.1 * sin(r.t * 2.0 + i)))
			r.f(x, y, 1.5, 1.5, c if be else Color(c, 0.35))
		if _csillag == 2:
			Ragyogas.fenyfolt(r, Vector2(270, 60), 190, 170, Color(1.0, 0.8, 0.45, 0.3 * _fut_)))
	Rajz.uj(g, 2, _bodek)
	Rajz.uj(g, 6, func(r: Rajz):
		if _csillag < 2:      # a fa csúcsán hiányzik valami: halvány, üres csillaghely
			Ragyogas.fenyfolt(r, CSUCS, 40, 40, Color(1.0, 0.85, 0.5, (0.16 if _csillag == 0 else 0.4) + 0.08 * sin(r.t * 2.4)))
			for q in [[0, -4], [-4, -1], [4, -1], [-3, 4], [3, 4]]:
				r.p(CSUCS.x + q[0], CSUCS.y + q[1], 1, 1, Color(1.0, 0.94, 0.75, 0.55 + 0.3 * sin(r.t * 2.4)))
		if _csillag == 1:      # szikrák húznak tőle a fa felé
			for i in 7:
				var u := fposmod(r.t * 0.45 + i / 7.0, 1.0)
				var h := _csh.lerp(CSUCS, u * 0.6) + Vector2(0, sin(u * PI + i) * 5.0)
				r.f(h.x, h.y, 1 if i % 3 == 0 else 0.5, 0.5, Color(1.0, 0.86, 0.5, sin(u * PI) * 0.8))
		var a := 0.42 + 0.08 * sin(r.t * 1.6)
		Ragyogas.fenyfolt(r, _csh, 46, 46, Color(1.0, 0.78, 0.4, a))
		if _csillag == 1:      # körbeveszi, amerre megy
			Ragyogas.fenyfolt(r, _bl.position - Vector2(0, 22), 84, 92, Color(1.0, 0.76, 0.42, a * 0.7))
			for i in 4:
				Ragyogas.csillan(r, _bl.position + Vector2(cos(r.t * 1.1 + i * 1.57) * 20.0, -24 + sin(r.t * 1.1 + i * 1.57) * 17.0), fposmod(r.t * 0.6 + i * 0.25, 1.0), Color("fff0c0"), 2)
		_apro_(r, 2, _csh.x - 4, _csh.y - 3.5)
		_kavar = maxf(0.0, _kavar - r.dt * 0.22)
		_ho += r.dt * (1.0 - _kavar * 5.0)      # a megrázott hógömbtől fölfelé száll
		for i in 60:      # hó
			var m := 1.0 + i % 3 * 0.5
			r.f(fposmod(i * 47.3 + sin(r.t * 0.7 + i) * 8.0 + _kavar * sin(_ho * 0.5 + i * 0.9) * 26.0, 480.0), fposmod(i * 31.7 + _ho * 9.0 * m, 138.0) - 3.0, 1 if i % 4 == 0 else 0.5, 1 if i % 4 == 0 else 0.5, Color(1, 1, 1, 0.5 + 0.15 * (i % 3))))
	_becsben = true
	if Beall.zseb:      # anyu nem zavarta meg az elalvásban: a fán már ég pár fény
		_fenyek = 2
	levego.kezi = 0.5
	helyek.clear()
	_bl.visible = true
	_bl.z_index = 25
	_bl.position = Vector2(24, 126)
	_bl.flip_h = false
	_k.position.x = 120.0
	var z := Beall.zene(self, "stille", -12.0, true)
	await _sotet(false, 1.0)
	await setal(_bl, 54, 40)
	iranyit(_bl, 16, 440, 42)
	sugo("sug_szobam")
	targy(92, 130, func():
		if _csillag == 0:
			await mond(null, "becs_csill", {"hol": Vector2(124, 82), "auto": 1.2})
			_bl.play("nyul")
			await var_(0.5)
			_csillag = 1
			Beall.hang("ding", -14.0, 1.6)
			var h := _csh
			for i in 40:
				_csh = h.lerp(_bl.position - Vector2(0, 58), smoothstep(0.0, 1.0, i / 39.0))
				await get_tree().process_frame
			allj(_bl), Rect2(88, 70, 46, 42), Vector2(110, 80), true)
	helyek[-1].fo = true
	helyek[-1]["mit"] = "csillag"
	fuleles(_bl)
	tergi("eso", Vector2(50, 92), -14.0, 170.0, 2.3, g)      # sistereg a puncs
	for q in [[50, _puncs], [206, _magazin], [316, _hogomb], [376, _kisvonat], [434, _harang]]:
		targy(q[0] - 18, q[0] + 20, q[1], Rect2(q[0] - 24, 70, 50, 42), Vector2(q[0], 80), true)
		helyek[-1]["mit"] = "stand"
	get_tree().create_timer(44.0, false).timeout.connect(func():
		while _olvas and is_inside_tree():
			await get_tree().process_frame
		_reggel.emit())
	_fara()
	await _reggel
	_fut_ = maxf(_fut_, 0.01)
	elenged()
	sugo("")
	await _sotet(true, 1.6)
	z.queue_free()
	_becsben = false
	levego.kezi = 0.0
	levego._volt = false
	g.queue_free()

func _jarokelo(f: AnimatedSprite2D, seb: float, g: Node) -> void:
	f.z_index = 24
	f.scale = Vector2(0.5, 0.5)      # akkorák, mint az árusok, és a képpontjuk is a háttéré
	f.set_meta("kor_alap", 16.0)
	f.set_meta("kor", 16.0)
	f.modulate = Color(0.34, 0.3, 0.5)
	g.tree_exiting.connect(f.queue_free)
	while is_instance_valid(f) and is_instance_valid(g):
		await setal(f, -24.0 if f.flip_h else 504.0, seb, false)
		if is_instance_valid(f):
			f.flip_h = not f.flip_h

# A bódék (Virág, 2026-12-27: „a bécsi vásárban legyen akkor vmi”). Amihez hozzáér, attól egy fény a fára száll.
var _fenyek := 0
var _ho := 0.0
var _kavar := 0.0
var _bogre := 0.0
var _vonatka := -1.0
var _kong := 0.0
var _repul: Array = []       # [honnan, idő]
func _feny_fel(h: Vector2) -> void:
	_repul.append([h, 0.0])
	Beall.hang("ding", -18.0, 1.5 + _fenyek * 0.12)

func _puncs() -> void:      # kap egy bögre gyerekpuncsot, és melegíti rajta a kezét
	_bl.play("nyul")
	await var_(0.5)
	allj(_bl)
	_bogre = 9.0
	Beall.hang("koppan", -14.0, 1.4)
	await var_(1.0)
	_feny_fel(_bl.position + Vector2(8, -30))

func _hogomb() -> void:      # megrázza: az egész téren fölkavarodik a hó
	_bl.play("nyul")
	for i in 3:
		Beall.hang("csepp", -14.0, 1.8 + i * 0.2)
		await var_(0.22)
	_kavar = 1.0
	allj(_bl)
	await var_(1.2)
	_feny_fel(Vector2(304, 92))

func _kisvonat() -> void:      # elindul a bádogvonat, és amerre füttyent, kigyúlnak az ablakok
	_bl.play("nyul")
	await var_(0.4)
	allj(_bl)
	_vonatka = 0.0
	Beall.hang("csippan", -16.0, 0.7)
	await var_(2.4)
	_feny_fel(Vector2(390, 94))

# Egy osztrák női magazin a padon (Virág, 2026-12-30). A parfümreklám nője egy toronyház oldalában áll; utána ugyanaz a kék fátyol lobog a templomtorony csúcsán.
var _fatyol := 0.0
var _olvas := false
func _magazin() -> void:
	_bl.play("nyul")
	await var_(0.4)
	Beall.hang("nesz_papir", -10.0, 1.1)
	_olvas = true
	await Snitt.fut(self, "magazin", 9.0)
	_olvas = false
	Beall.hang("nesz_papir", -14.0, 0.9)
	allj(_bl)
	_fatyol = 0.01
	await var_(0.8)
	_feny_fel(Vector2(176, 10))

func _pad(r: Rajz) -> void:
	for q in [[194, 104, 26, 1.5, "7a5236"], [194, 106, 26, 1.5, "5c3a28"], [194, 111, 26, 2, "8a6040"], [194, 113, 26, 0.5, "4a2e20"], [196, 113, 1.5, 5, "2e2440"], [216.5, 113, 1.5, 5, "2e2440"], [196, 104, 1, 8, "2e2440"], [217, 104, 1, 8, "2e2440"],
			[194, 103, 26, 1, "e8e4f8"], [194, 110.5, 8, 0.5, "e8e4f8"], [213, 110.5, 7, 0.5, "e8e4f8"]]:
		r.f(q[0], q[1], q[2], q[3], Color(q[4]))
	r.f(195, 118, 25, 0.5, Color("8c88b8"))
	if not _olvas:
		r.f(203, 109, 8, 2, Color("f2ead8")); r.f(203, 111, 8, 0.5, Color("b4a894")); r.f(207, 109, 3.5, 2, Color("2458b0")); r.f(207, 109, 0.5, 2, Color("9c8e80")); r.f(204, 109.5, 2, 1, Color("9c3a48"))
	if _fatyol > 0.0:      # a torony csúcsáról lobog
		_fatyol = minf(1.0, _fatyol + r.dt * 0.35)
		var h := int(44.0 * smoothstep(0.0, 1.0, _fatyol))
		for i in h * 2:
			var u := i / 88.0
			var y := roundf((5.0 - sin(u * 3.0) * 1.0 + u * 9.0 + sin(u * 7.0 - r.t * 3.0) * 3.0 * u) * 2.0) / 2.0
			var m := 1.0 + 2.5 * sin(u * PI)
			r.f(177.0 + i * 0.5, y, 0.5, m, Color("3c5cdc"))
			r.f(177.0 + i * 0.5, y, 0.5, 0.5 if m < 2.5 else 1.0, Color("7c9cf4"))
			if i % 17 == 9:
				r.f(177.0 + i * 0.5, y + 1.0, 0.5, 0.5, Color("f4f0ff"))

func _harang() -> void:      # a kis csengőre a torony felel, a galambok fölszállnak róla
	_bl.play("nyul")
	Beall.hang("ding", -10.0, 2.2)
	await var_(0.5)
	allj(_bl)
	await var_(0.7)
	_kong = 0.001
	for i in 3:
		Beall.hang("ding", -7.0 - i * 3.0, 0.3)
		await var_(1.0)
	_feny_fel(Vector2(176, 30))

const ABLAKOK := [[353, 51], [371, 51], [363, 51], [363, 65], [413, 52], [441, 38], [441, 51], [451, 51], [461, 70], [320, 57], [298, 57], [308, 57], [339, 57], [254, 48], [257, 70], [266, 62], [287, 75], [64, 40], [73, 40], [54, 54]]
func _bodek(r: Rajz) -> void:
	# árusok a pult mögött: arcuk nincs, afelé fordulnak, aki jön
	for q in [[66, "4a6a58", "8a3a3a"], [128, "7a4a5a", "e8dcc0"], [332, "3a5a7a", "4a2e1e"], [391, "6a5a3a", "3a4a68"], [450, "5a3a5a", "c89a4a"]]:
		var kozel: bool = absf(_bl.position.x - q[0]) < 44.0
		var b := (1.0 if _bl.position.x > q[0] else -1.0) if kozel else 0.0
		var y := 1.0 if kozel and fposmod(r.t, 2.6) < 0.4 else 0.0
		var ru := Color(q[1])
		r.f(q[0] - 1.5, 89, 3.5, 3, Color("a8704e"))      # nyak, váll, kabát
		r.f(q[0] - 3, 91, 7, 1, ru)
		r.f(q[0] - 4.5, 92, 10, 5, ru)
		r.f(q[0] - 4.5, 93, 1.5, 4, ru.darkened(0.25))
		r.f(q[0] + 4, 92.5, 1, 4, ru.lightened(0.14))
		r.f(q[0] - 1.5, 91, 4, 1.5, Color(q[2]))
		r.f(q[0] - 2 + b, 83.5 + y, 4.5, 6, Color("d8a078"))      # fej: egyenes, hosszúkás
		r.f(q[0] - 1.5 + b, 89.5 + y, 3.5, 0.5, Color("d8a078"))
		r.f(q[0] - 2 + b, 84 + y, 1, 5, Color("b87a5a"))
		r.f(q[0] - 2.5 + b, 81.5 + y, 5.5, 2.5, Color(q[2]))
		r.f(q[0] - 2 + b, 81 + y, 4, 0.5, Color(q[2]).lightened(0.12))
		r.f(q[0] - 2.5 + b, 84 + y, 0.5, 2, Color(q[2]))
	_pad(r)
	# puncsosüst gőze
	for i in 5:
		var u := fposmod(r.t * 0.35 + i * 0.2, 1.0)
		r.f(36 + sin(u * 5.0 + i) * 3.0, 92 - u * 24.0, 1.0 + u, 1.0 + u, Color(1, 0.96, 0.9, 0.4 * (1.0 - u)))
	if _bogre > 0.0:
		_bogre -= r.dt
		var p := _bl.position + Vector2(-9 if _bl.flip_h else 6, -28)
		Ragyogas.fenyfolt(r, p + Vector2(2, 0), 34, 34, Color(1.0, 0.7, 0.35, 0.35 * minf(1.0, _bogre)))
		_apro_(r, 3, p.x, p.y)
		for i in 3:
			var u := fposmod(r.t * 0.5 + i * 0.33, 1.0)
			r.f(p.x + 1.5 + sin(u * 6.0 + i), p.y - 2 - u * 11.0, 0.5, 1.5, Color(1, 1, 1, 0.5 * (1.0 - u)))
	# hógömb a pulton; benne egy szürke panel, egyetlen égő ablakkal
	var hx := 303.0 + (sin(r.t * 40.0) if _kavar > 0.93 else 0.0)
	_apro_(r, 4, hx - 4, 90)
	# bádogvonat a pulton körbe
	if _vonatka >= 0.0:
		_vonatka += r.dt
		var v := 356.0 + fposmod(_vonatka * 13.0, 38.0)
		for i in 3:
			var x := v - i * 5.5
			if x < 355.0 or x > 392.0:
				continue
			_apro_(r, 5 + i, x, 92)
		for i in ABLAKOK.size():
			var f := clampf(_vonatka * 1.6 - i * 0.22, 0.0, 1.0)
			if f > 0.0:
				Ragyogas.fenyfolt(r, Vector2(ABLAKOK[i][0], ABLAKOK[i][1]), 16, 18, Color(1.0, 0.8, 0.45, 0.5 * f))
	else:
		for i in 3:
			_apro_(r, 7 - i, 358 + i * 5.5, 92)
	# csengő a pulton; galambok a toronyról
	_apro_(r, 8, 419, 91.5)
	if _kong > 0.0:
		_kong += r.dt
	for i in 5:
		var u := maxf(0.0, _kong - i * 0.18)
		var g := Vector2(168 + i * 4 + u * (18 + i * 11) * (1 if i % 2 else -1), 34 + i % 2 * 8 - u * 9.0 - sin(u * 2.0 + i) * 3.0)
		if g.y > -6.0:
			_apro_(r, 9 if u <= 0.0 else 10 if fposmod(r.t * 7.0 + i, 1.0) < 0.5 else 11, g.x, g.y)
	# fények útban a fa felé
	for q in _repul.duplicate():
		q[1] += r.dt / 1.7
		var u := smoothstep(0.0, 1.0, q[1])
		var cel := Vector2(270, 88 - _fenyek * 15)
		var h: Vector2 = q[0].lerp(cel, u) - Vector2(0, sin(u * PI) * 26.0)
		Ragyogas.fenyfolt(r, h, 22, 22, Color(1.0, 0.85, 0.5, 0.6))
		r.f(h.x - 0.5, h.y - 1, 1, 2, Color("fff0c0"))
		r.f(h.x - 1, h.y - 0.5, 2, 1, Color("fff0c0"))
		if q[1] >= 1.0:
			_repul.erase(q)
			_fenyek += 1
			Beall.hang("ding", -16.0, 1.2)

# Mióta nem csinált semmit. Aki elakad, annál is továbbmegy az idő (Virág, 2026-12-28).
var _tetlen := 0.0
func _elakadt(mp: float) -> bool:
	_tetlen = 0.0 if jatekos == null or _foglalt or _tanc_megy or _tukor_ or _hang_ else _tetlen + get_process_delta_time()
	return _tetlen > mp and Beall.magatol_be

func _fara() -> void:
	_tetlen = 0.0
	var magatol := false
	while _becsben and _csillag < 2:
		await get_tree().process_frame
		if _olvas:
			_tetlen = 0.0
			continue
		if not magatol and _elakadt(16.0):
			magatol = true
			if _csillag == 0:
				_csh = _bl.position + Vector2(0, -58)
				_csillag = 1
		if _csillag == 1:
			var cel := _bl.position + Vector2(0, -58.0 + sin(_t * 2.0) * 2.0)
			_csh = _csh.lerp(cel, 0.08)
			if magatol or (_bl.position.x > 226.0 and _bl.position.x < 320.0):
				var h := _csh
				for i in 90:
					_csh = h.lerp(CSUCS, smoothstep(0.0, 1.0, i / 89.0)) + Vector2(sin(i * 0.07) * 14.0 * (1.0 - i / 89.0), 0)
					await get_tree().process_frame
				_csillag = 2
				Beall.hang("ding", -12.0, 1.3)
				await create_tween().tween_property(self, "_fut_", 1.0, 2.0).finished
				var t := 0.0      # ha maradt még valami, körbejárhatja a kivilágított teret
				while t < (2.5 if _fenyek >= 4 else 5.0):
					t += get_process_delta_time()
					await get_tree().process_frame
				_reggel.emit()

# --- reggel: tizennégy éves. Minden más lett, és semmi sem menő (Virág, 2026-12-27). ---
var _resz_tini := false
var _indul := false
var _tukor_: TiniTukor
var _hang_: Hangolo
func _tini() -> void:
	helyek.clear()
	_ej.color = Color(0.4, 0.3, 0.2, 0.0)
	_paplan = false
	_lampa = 0.0
	_ajto = 1.0
	_ajtocel = 1.0
	_resz_tini = true
	_k.position.x = 120.0
	hatter(load("res://art/haz/kamasz_poszter.png"), 1, -5)
	_figurak.erase(_bl)
	_bl.queue_free()
	_bl = figura("bluem_tini", 58, TALP)
	Rajz.uj(self, -4, _rajong)
	_bl.z_index = 2
	await _sotet(false, 1.4)
	await setal(_bl, 84, 30)
	iranyit(_bl, 20, 222, 42)
	sugo("sug_szobam")
	targy(196, 226, func(): _indul = true, Rect2(194, 32, 36, 78), Vector2(200, 72))
	helyek[-1].fo = true
	targy(52, 84, _puszi, Rect2(50, 61, 29, 33), Vector2(64, 66))
	targy(138, 172, _hangol, Rect2(140, 64, 44, 24), Vector2(154, 68))
	helyek[-1].fo = true
	targy(94, 122, _tukorhoz, Rect2(86, 20, 44, 52), Vector2(108, 34))
	helyek[-1].fo = true
	targy(174, 194, _tancol, Rect2(139, 14, 48, 47), Vector2(164, 18))
	helyek[-1].fo = true
	for i in 5:
		helyek[i]["mit"] = ["ki", "puszi", "radio", "tukor", "tanc"][i]
	_tetlen = 0.0
	while not _indul and not _elakadt(20.0):
		await get_tree().process_frame
	elenged()
	sugo("")
	_ajtocel = 0.0
	Beall.hang("kattan", -10.0, 0.7)
	await var_(0.5)
	await setal(_bl, 214, 40)
	await _sotet(true, 1.0)

# a szőke az ágy fölött: körülnéz, odahajol, és persze benyitnak
var _volt_puszi := false
var _nyom := 0            # hány rúzsnyom van már rajta; megmaradnak
var _nez := 0.0           # visszanéz rá, amíg csukva az ajtó
const NYOM := [Vector2(69, 78), Vector2(59.5, 74.5), Vector2(66, 67), Vector2(61, 81.5), Vector2(71, 72), Vector2(57, 68), Vector2(64, 86), Vector2(73, 84)]
func _rajong(r: Rajz) -> void:
	for i in mini(_nyom, NYOM.size()):
		var c := Color("b82a48") if i % 2 == 0 else Color("a83a70")
		var p: Vector2 = NYOM[i]
		r.f(p.x, p.y, 1, 0.5, c)
		r.f(p.x + 1.5, p.y, 1, 0.5, c)
		r.f(p.x - 0.5, p.y + 0.5, 3.5, 0.5, c)
		r.f(p.x, p.y + 1.5, 2.5, 0.5, c)
		r.f(p.x + 0.5, p.y + 2, 1.5, 0.5, c)
	if _nez <= 0.0:
		return
	Ragyogas.fenyfolt(r, Vector2(65, 76), 60, 66, Color(1.0, 0.72, 0.62, 0.3 * _nez))
	if _nez > 0.5:      # a szeme felé fordul, a szája sarka fölmegy
		for x in [60.5, 66.5]:
			r.f(x, 74.5, 2.5, 1, Color("8a6a74"))
			r.f(x + 1.5, 74.5, 1, 1, Color("34506c"))
		r.f(62, 80, 5.5, 0.5, Color("9a4a44"))
		r.f(61.5, 79.5, 0.5, 0.5, Color("9a4a44"))
		r.f(67.5, 79.5, 0.5, 0.5, Color("9a4a44"))
		r.f(63, 80.5, 3.5, 0.5, Color("a88a90"))
		r.f(63, 81, 3.5, 0.5, Color("c07a68"))

func _puszi() -> void:
	_bl.flip_h = false
	await var_(0.4)
	_bl.flip_h = true
	await var_(0.5)
	await setal(_bl, 76, 22)      # odaáll elé, egy darabig csak nézi
	_bl.flip_h = true
	var tw := create_tween()
	tw.tween_property(self, "_nez", 1.0, 1.1)
	await var_(1.3)
	_bl.play("nyul")
	await var_(0.5)
	_nyom += 1
	Beall.hang("csepp", -20.0, 1.7)
	await var_(0.9)
	if _volt_puszi:
		allj(_bl)
		create_tween().tween_property(self, "_nez", 0.0, 1.6)
		return
	_volt_puszi = true
	tw.kill()
	_nez = 0.0
	_ajtocel = 0.0
	Beall.hang("kattan", -8.0, 0.8)
	_vendeg = _ajtoban("anyu", 211, 107, true)
	_bl.flip_h = false
	allj(_bl)
	await var_(0.5)
	await _mondja(_vendeg, "szob_mita")
	await _mondja(_bl, "szob_semmit")
	await var_(0.6)
	await setal(_vendeg, 184, 26)
	_vendeg.queue_free()
	_vendeg = null
	_ajtocel = 1.0

var _tukorben: Array = []
func _tukorhoz() -> void:
	sugo("")
	_tukor_ = TiniTukor.new()
	_tukor_.volt = _tukorben      # amit egyszer kinyomott, az úgy marad
	ui.add_child(_tukor_)
	_jz.visible = false
	await _tukor_.vege
	_tukorben = _tukor_.allas()
	for d in helyek:
		if d.get("mit") is String and d.mit == "tukor" and _tukorben.min() > 0.0:
			d.fo = false      # nem hívja vissza
	_tukor_.queue_free()
	_jz.visible = true
	_tukor_ = null
	sugo("sug_szobam")

func _hangol() -> void:
	sugo("")
	_hang_ = Hangolo.new()
	_hang_.j = self
	ui.add_child(_hang_)
	await _hang_.vege
	_hang_.queue_free()
	_hang_ = null
	sugo("sug_szobam")

# Tánc csukott ajtónál (Virág, 2026-12-27: gyors jelenet): a plakáton megmozdulnak, négy ütem múlva ő jön ugyanazzal.
# Ha lépés hallatszik a folyosón, mozdulatlanul kell állni, amíg elmennek; különben benyitnak.
const BPM := 118.0
const UT := ["balra", "jobbra", "fel", "le"]
var _mutat := -1
var _mutatt := 0.0
var _ugras := 0.0
var _tancfeny := 0.0
var _nyomta := -1
var _tanc_megy := false
func _tancol() -> void:
	sugo("sug_tanc")
	_ajtocel = 1.0
	_csukva = 0.0
	_tanc_megy = true
	_bl.position.x = 132
	allj(_bl)
	var z := AudioStreamPlayer.new()
	z.stream = Beall.koros("only4you")
	z.volume_db = -9.0
	add_child(z)
	z.play()
	var poszter: Texture2D = load("res://art/haz/kamasz_poszter.png")
	var r_ := Rajz.uj(self, -4, func(r: Rajz):
		# a plakáton az öt fiú egyszerre mozdul
		if _mutatt > 0.0:
			var e: Vector2 = [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3)][_mutat] * sin(minf(1.0, _mutatt * 2.2) * PI)
			r.p(139, 19, 48, 34, Color("4aa4aa"))
			Dupla.rajz(r, poszter, Rect2(141 + roundf(e.x), 20 + maxf(0.0, roundf(e.y)), 44, 33 - absf(roundf(e.y))), Rect2(141, 20 - minf(0.0, roundf(e.y)), 44, 33 - absf(roundf(e.y))))
			_mutatt -= r.dt
		if _tancfeny > 0.0:      # diszkófények, ahogy ő látja
			for i in 5:
				var f := r.t * (0.7 + i * 0.13) + i * 1.3
				Ragyogas.fenyfolt(r, Vector2(120 + cos(f) * 95.0, 62 + sin(f * 1.4) * 40.0), 40, 32, Color([Color("f0a8c4"), Color("94d2c8"), Color("f6b85a"), Color("7a5ab0"), Color("f2c14e")][i], 0.34 * _tancfeny)))
	var ut := 60.0 / BPM
	var jo := 0
	var lebukott := false
	for kor in 5:
		var minta := []
		for i in 4:
			minta.append(randi() % 4)
		var lepes := kor in [2, 4]      # ilyenkor jön valaki
		# mutatják
		for i in 4:
			_mutat = minta[i]
			_mutatt = 0.45
			await _utemre(z, ut)
		if lepes:
			_csukva = JON[mini(_hanyadik, JON.size() - 1)] - 2.0
			var mozdult := false
			create_tween().tween_property(z, "volume_db", -26.0, 0.25)      # lehalkítja
			sugo("")
			var t := 0.0
			_nyomta = -1
			while t < 3.4:
				var dt := get_process_delta_time()
				t += dt
				if fposmod(t, 0.44) < dt:
					Beall.hang("lepes", -17.0 + 8.0 * sin(t / 3.4 * PI), 0.75)
				_csukva += dt * (0.62 if t < 1.6 else 0.0)
				if t > 1.8:
					_csukva = move_toward(_csukva, 0.0, dt * 6.0)
				if _nyomta >= 0 and t > 0.35:
					mozdult = true
					break
				await get_tree().process_frame
			_csukva = 0.0
			if mozdult:
				lebukott = true
				break
			create_tween().tween_property(z, "volume_db", -9.0, 0.3)
			sugo("sug_tanc")
			await _utemre(z, ut)
			continue
		# ő jön
		for i in 4:
			_nyomta = -1
			var t := 0.0
			while t < ut * 1.5 and _nyomta < 0:
				t += get_process_delta_time()
				await get_tree().process_frame
			if _nyomta == minta[i]:
				jo += 1
				_tancfeny = minf(1.0, _tancfeny + 0.14)
				await _mozdulat(_nyomta, maxf(0.12, ut - t))
			else:      # rossz lábra lép
				_tancfeny = maxf(0.0, _tancfeny - 0.2)
				Beall.hang("dobban", -14.0, 0.8)
				_bl.position.x += 3.0 if i % 2 else -3.0
				await get_tree().create_timer(0.12, false).timeout
	_tanc_megy = false
	var tw := create_tween().set_parallel()
	tw.tween_property(z, "volume_db", -50.0, 0.4 if lebukott else 1.6)
	tw.tween_property(self, "_tancfeny", 0.0, 0.3 if lebukott else 2.4)
	allj(_bl)
	if lebukott:
		_ajtocel = 0.0
		Beall.hang("kattan", -8.0, 0.8)
		_vendeg = _ajtoban("anyu", 211, 107, true)
		_bl.flip_h = false
		await var_(0.6)
		await _mondja(_vendeg, "szob_mita")
		await _mondja(_bl, "szob_semmit")
		await setal(_vendeg, 184, 26)
		_vendeg.queue_free()
		_vendeg = null
	elif jo >= 9:      # végig megvolt: pukedli a plakátnak
		_bl.flip_h = false
		await _mozdulat(3, 0.8)
	await var_(0.8)
	z.queue_free()
	r_.queue_free()
	_ajtocel = 1.0
	sugo("sug_szobam")

func _utemre(z: AudioStreamPlayer, ut: float) -> void:      # a következő leütésig
	var p := z.get_playback_position()
	await get_tree().create_timer(maxf(0.1, ut - fmod(p, ut)), false).timeout

func _mozdulat(m: int, t: float) -> void:
	var y := _bl.position.y
	Beall.hang("lepes", -14.0, 1.3)
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	match m:
		0, 1:
			_bl.flip_h = m == 0
			_bl.play("nyul")
			tw.tween_property(_bl, "position:x", clampf(_bl.position.x + (-9.0 if m == 0 else 9.0), 104, 164), t * 0.6)
		2:
			_bl.play("nyul")
			tw.tween_property(_bl, "position:y", y - 9.0, t * 0.35)
			tw.tween_property(_bl, "position:y", y, t * 0.3)
		3:
			tw.tween_property(_bl, "scale:y", 0.86, t * 0.35)
			tw.tween_property(_bl, "scale:y", 1.0, t * 0.3)
	await get_tree().create_timer(t, false).timeout
	_bl.position.y = y
	_bl.scale.y = 1.0
	allj(_bl)
