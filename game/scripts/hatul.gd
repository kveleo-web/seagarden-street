extends Jelenet
# 1988 ősze, este, a határnál, a FranChia hátsó ülésén. Bluem körülnéz: akire ránéz, az világosabb lesz,
# és Space-re megszólal. Papa anyu németjét bántja, anyu a végén elhallgat. Nagyi szendvicset kínál, és nem
# hagyja abba: a keze akkor is bejön a képbe, amikor Bluem mást néz.
# A bal szélen a párás oldalablak: arra rajzolhat az ujjával. Közben leáll a motor, és odakint valaki megáll az
# ablak előtt egy zseblámpával. Nem történik semmi, elmegy. Utána Bluem elalszik.
# A család tagjai: docs/fejezetek/01-ovi-1988.md. A mondatok vázlatok.

const SOR := ["ablak", "nagyi", "apu", "radio", "anyu", "papa"]
const FEJ := {"nagyi": Vector2(30, 122), "apu": Vector2(135, 110), "anyu": Vector2(345, 108), "papa": Vector2(456, 116)}

var szel: Szelvedo       # az átcsúszásból jön; közvetlen indításnál maga hozza létre
var _tarto: Node2D
var _oldal: Node2D
var _taj: Sprite2D
var _tajx := 0.0
var _para: Para
var _szem: Node2D
var _csukva := 0.0
var _hol := -1
var _volt := {}
var _beszel := false
var _nezelodik := false
var _tav := 0.0
var _kerek: AudioStreamPlayer
var _all := false          # a határon áll a sor, a táj sem mozdul
var _elozov := 0.0
var _kepfeny: Array = []      # a közelkép két fényrétege
var _kinalt := 0           # hányszor kínálta nagyi
var evett := false
var _var_dontes := false
signal _dontes(elveszi)
var _kez: Kar
var _radio: Radio
var _arny: Array = []      # a határőr: a pára mögött és rajta átderengve
const ORFENT := 12.0       # a lap teteje az oldalablakban
const ARC := Rect2(212, 62, 44, 36)      # itt áll meg az őr arca az ablak mögött
const ORKOZEP := 260.0     # a (tükrözött) lapon itt van a test közepe
var _feny: Sprite2D

func _ready() -> void:
	super._ready()
	_tarto = Node2D.new()
	add_child(_tarto)
	if szel == null:
		szel = Szelvedo.new()
	elif szel.get_parent():
		szel.get_parent().remove_child(szel)
	szel.z_index = 0
	szel.modulate = Color.WHITE
	_tarto.add_child(szel)
	szel.ritmus = 2.2
	_oldalt()
	_szem = Node2D.new()
	_szem.z_index = 60
	_szem.draw.connect(func():
		var h := 135.0 * _csukva
		if h > 0.0:
			_szem.draw_rect(Rect2(0, 0, 480, h), Color(0.03, 0.03, 0.05))
			_szem.draw_rect(Rect2(0, 270 - h, 480, h), Color(0.03, 0.03, 0.05)))
	ui.add_child(_szem)
	Beall.hatterhang("motor", -20.0)
	_kerek = Beall.hurok(self, "kerek")      # a gumi a vizes úton: olyan hangos, amilyen gyorsan megy a kocsi
	Beall.hatterhang("eso", -16.0, true)
	_indul()

func _oldalt() -> void:
	_oldal = Node2D.new()
	_oldal.position.x = -480
	_tarto.add_child(_oldal)
	# körbeérő táj: a kivágás csúszik, a kép nem lóg át az előre néző képbe
	_taj = Sprite2D.new()
	_taj.texture = load("res://art/auto/taj.png")
	_taj.centered = false
	_taj.region_enabled = true
	_taj.region_rect = Rect2(0, 0, 480, 270)
	_taj.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_taj.modulate = Color(1.25, 1.25, 1.3)
	_oldal.add_child(_taj)
	var esik := Hatas.uj("eso", [Rect2(22, 15, 196, 80)], 30, [Color(0.75, 0.82, 0.95, 0.4), Color(0.6, 0.7, 0.9, 0.3)])
	esik.scale = Vector2(2, 2)      # kétszeres képpont, mint a kocsi
	_oldal.add_child(esik)
	for i in 2:
		var ar := Sprite2D.new()
		ar.texture = load("res://art/auto/szorny_kozel.png")
		ar.hframes = 10
		ar.vframes = 15
		ar.centered = false
		ar.flip_h = true
		ar.position = Vector2(480, ORFENT)
		ar.visible = false      # az első nézetbe belógna
		_arny.append(ar)
	_oldal.add_child(_arny[0])
	szorny(_arny[0])
	_para = Para.new()
	_oldal.add_child(_para)
	_feny = Sprite2D.new()
	_feny.texture = _fenyfolt()
	_feny.visible = false
	_oldal.add_child(_arny[1])
	_oldal.add_child(_feny)      # a lámpa a kezében van, a teste előtt
	for d in [[_arny[1], true, 0.55], [_feny, false, 1.0]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/para_mogott.gdshader")
		m.set_shader_parameter("arny", d[1])
		m.set_shader_parameter("ero", d[2])
		d[0].material = m
	var k := Sprite2D.new()
	k.texture = load("res://art/auto/oldalablak.png")
	k.centered = false
	k.modulate = Color(0.8, 0.82, 0.95)
	_oldal.add_child(k)
	_kez = Kar.new()
	_kez.modulate = Color(0.86, 0.84, 0.92)
	_kez.visible = false
	_kez.z_index = 2
	ui.add_child(_kez)
	_radio = Radio.new()
	_radio.adok = [1]
	_radio.skala = Rect2(212, 204, 56, 8)
	_radio.hol = Vector2(240, 192)
	_tarto.add_child(_radio)

# a zseblámpa a párán: kerek, puha szélű folt
func _fenyfolt() -> ImageTexture:
	var im := Image.create(190, 190, false, Image.FORMAT_RGBA8)
	for y in 190:
		for x in 190:
			var d := Vector2(x / 2 * 2 - 94, y / 2 * 2 - 94).length() / 95.0
			var e := (1.0 - d) * 1.5
			if e > 0.0:
				im.set_pixel(x, y, Color(1.0, 0.95, 0.76, minf(1.0, e) * lerpf(0.85, 0.5, smoothstep(0.15, 0.45, d))))
	return ImageTexture.create_from_image(im)

func _process(dt: float) -> void:
	super._process(dt)
	# a kocsisor araszol: elindul, megáll
	_tav += dt
	var v := 0.0 if _all else clampf(sin(_tav * 0.55) * 26.0, 0.0, 14.0)
	_kerek.volume_db = lerpf(_kerek.volume_db, linear_to_db(0.0001 + v / 14.0 * 0.16), minf(1.0, dt * 4.0))
	# a kinti fény bejön a kocsiba: fékezéskor és állva piros, haladás közben a lámpák sorban végigfutnak rajtuk
	var fek := 1.0 if v < _elozov or v <= 0.0 else 0.0
	_elozov = v
	szel.piros = move_toward(szel.piros, fek, dt * (6.0 if fek > 0.0 else 2.5))
	szel.kek = move_toward(szel.kek, 0.55 + 0.45 * sin(_tajx * TAU / 120.0), dt * 1.6)
	for s in _kepfeny:
		if is_instance_valid(s[0]):
			s[0].self_modulate.a = szel.feny_ereje(s[1])
	_tajx = fmod(_tajx + v * dt, 480.0)
	_taj.region_rect.position.x = -floorf(_tajx * 0.5) * 2.0
	_szem.queue_redraw()
	_nyilak()

func _indul() -> void:
	await var_(1.0)
	_nezelodik = true
	bemenet = _nez
	sugo("sug_hatul")
	# ha a játékos csak ül, anyu magától is gyakorol
	await var_(4.0)
	if _nezelodik and not _beszel and _volt.is_empty():
		_megszolal("anyu")

const NYIL := {"nagyi": Vector2(38, 70), "apu": Vector2(241, 33), "radio": Vector2(240, 196), "anyu": Vector2(344, 88), "papa": Vector2(444, 74)}

# kit vagy mit talál el az egér: a tükörből apa néz vissza
func _kire(p: Vector2) -> String:
	if p.x < 62.0 and p.y < 78.0:
		return "ablak"      # az oldalablak nagyi feje mellett
	for k in Szelvedo.TARGY:
		if Szelvedo.TARGY[k].grow(5).has_point(p):
			return "apu" if k == "tukor" else k
	for k in Szelvedo.HELY:
		if Geometry2D.is_point_in_polygon(p, PackedVector2Array(Szelvedo.HELY[k])):
			return k
	return ""

func _nyilak() -> void:
	jelek = []
	if not _nezelodik or _beszel or _var_dontes:
		return
	for k in NYIL:
		if not _volt.has(k) and not (k == "papa" and _volt.has("anyu")) and not (k == "radio" and _radio.be):
			jelek.append(NYIL[k])

func _nez(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		# akire az egér mutat, kivilágosodik
		if _nezelodik and not _beszel and not _var_dontes:
			var i := SOR.find(_kire(e.position))
			if i > 0 and i != _hol:
				_hol = i
				szel.ranez(SOR[i])
		return
	if _var_dontes:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_var_dontes = false      # a szendvicsre kattint: elveszi; máshova: elfordul
			_dontes.emit(_kez.a_szendvicsen(e.position))
		elif e.is_action_pressed("ok"):
			_var_dontes = false
			_dontes.emit(true)
		elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra") or e.is_action_pressed("megse") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT):
			_var_dontes = false
			_dontes.emit(false)
		return
	if not _nezelodik:
		return
	if e.is_action_pressed("balra"):
		_ranez(maxi(_hol - 1, 0) if _hol >= 0 else 2)
	elif e.is_action_pressed("jobbra"):
		_ranez(mini(_hol + 1, SOR.size() - 1) if _hol >= 0 else 4)
	elif _beszel:
		return
	elif e.is_action_pressed("ok") and _hol > 0:
		_megszolal(SOR[_hol])
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var ki := _kire(e.position)
		if ki == "ablak":
			_ranez(0)
		elif ki != "":
			_megszolal(ki)

func _ranez(i: int) -> void:
	if i == _hol:
		return
	_hol = i
	if _beszel:
		return      # előbb végighallgatja, a tekintete utána megy tovább
	if i == 0:
		_ablakhoz()
	else:
		szel.ranez(SOR[i])

func _megszolal(ki: String) -> void:
	_hol = SOR.find(ki)
	szel.ranez(ki)
	if ki == "radio":
		_radio.kapcsol()
		return
	_beszel = true
	sugo("")
	# a buborékok maguktól lépnek tovább, mert itt a bemenet a nézelődésé
	match ki:
		"anyu", "papa":
			if not _volt.has("anyu"):
				szel.ranez("anyu")
				await _mond("anyu", "a_anyu1", true)
				await _kozelrol("papa", ["a_papa1"])
				await _mond("anyu", "a_anyu2", true)
				await _kozelrol("papa", ["a_papa3", "a_papa2"])
				_volt["anyu"] = true
			elif ki == "papa" and not _volt.has("papa2"):
				_volt["papa2"] = true
				await _kozelrol("papa", ["a_papa4"])
			else:
				await var_(1.3)      # hallgatnak
		"nagyi":
			await _kinal()
		"apu":
			szel.pislog()
			if not _volt.has("apu"):
				_volt["apu"] = true
				await _mond("apu", "a_apu1")
			else:
				await _mond("apu", "a_apu3" if _radio.be and not _volt.has("halk") else "a_apu2")
				if _radio.be:
					_volt["halk"] = true
	# nagyi akkor is kínál, amikor Bluem mást néz
	if ki != "nagyi" and not evett and _kinalt < 2:
		await var_(0.5)
		await _kinal()
	if _volt.has("anyu") and (evett or _kinalt >= 2):
		await var_(0.8)      # közben nem szólalhat meg senki: nagyi újabb kínálására az ablaknál már nem lehetne felelni, és ott ragadna a képen
		_beszel = false
		_ablakhoz()
		return
	_beszel = false
	if _hol == 0:
		_ablakhoz()
	else:
		szel.ranez(SOR[_hol])
		sugo("sug_hatul")

# egy arc közelről, egy-egy bántó vagy kérlelő mondatnál
func _kozelrol(ki: String, sorok: Array) -> void:
	var s := _kep(ki)
	var tw := create_tween()
	tw.tween_property(s, "modulate:a", 1.0, 0.25)
	await tw.finished
	await var_(0.5)
	for k in sorok:
		await mond(null, k, {"hol": Vector2(96, 88), "auto": 1.7})
		await var_(0.3)
	var tw2 := create_tween()
	tw2.tween_property(s, "modulate:a", 0.0, 0.3)
	await tw2.finished
	s.queue_free()

func _kep(ki: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://art/auto/%s_kozel.png" % ki)
	s.centered = false
	s.modulate = Color(1, 1, 1, 0)
	ui.add_child(s)
	ui.move_child(s, 0)
	_kepfeny.clear()
	for sz in ["kek", "piros"]:
		var f := Szelvedo.fenyreteg("%s_%s" % [ki, sz], sz)
		s.add_child(f)
		_kepfeny.append([f, sz])
	return s

var _kez_tw: Tween
func _kez_megy(p: Vector2, t: float, nagy := 0.0) -> void:
	if _kez_tw:      # egyszerre egy mozdulat; az új a látható állásból indul
		_kez_tw.kill()
	var tw := create_tween().set_parallel()
	_kez_tw = tw
	tw.tween_property(_kez, "nagy", nagy if nagy > 0.0 else Kar.MERET[0], t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_kez, "hova", p, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	while tw.is_valid() and tw.is_running():
		await get_tree().process_frame

func _kinal() -> void:
	if evett:
		if not _volt.has("masik"):
			_volt["masik"] = true
			await _mond("nagyi", "a_nagyi_meg")
			await mond(null, "a_bluem3", {"hol": Vector2(240, 246), "auto": 1.1})
		else:
			await var_(1.0)
		return
	if _kinalt >= 2:
		await var_(1.3)      # megsértődött
		return
	_kinalt += 1
	_volt["nagyi"] = true
	var arc: Sprite2D = null
	var egy := 0 if _kinalt == 1 else 2      # először szemből két kézzel nyújtja, oldalról eggyel
	_kez.valtozat = egy
	_kez.modulate = Color(1, 1, 1, 0)
	_kez.visible = true
	var be := Kar.ELOL
	var ki := Kar.ELOL + Vector2(0, 32)
	if _kinalt == 1:
		# szemből: a szendvics már ott van a kezében, az ölében; onnan emeli fel
		_kez.beallit(Vector2.ZERO, ki, true)
		arc = _kep("nagyi")
		var tw := create_tween().set_parallel()
		tw.tween_property(arc, "modulate:a", 1.0, 0.25)
		tw.tween_property(_kez, "modulate:a", 1.0, 0.25)
		await tw.finished
		await var_(0.7)
	else:
		# Bluem előre néz, de nagyi karja a bal oldali ülésről elé nyúlik
		szel.ranez("nagyi")
		ki = Vector2(-290, 190)
		be = Vector2(62 + _kinalt * 6, 112)
		_kez.beallit(Vector2(-60, 300), ki)
		_kez.modulate = Color(0.86, 0.85, 0.93)
	_kez_megy(be, 1.0)
	await mond(null, "a_nagyi%d" % _kinalt, {"hol": Vector2(392, 92) if arc else FEJ["nagyi"], "auto": 0.7})
	sugo("sug_kinal")
	_var_dontes = true
	_siet(be)
	var elveszi: bool = await _dontes
	sugo("")
	if elveszi:
		evett = true
		Beall.hang("szendvics", -8.0)
		_kez.valtozat = egy + 1
		await var_(0.7)
		await mond(null, "a_nagyi_na", {"hol": Vector2(392, 92) if arc else FEJ["nagyi"], "auto": 1.3})
	else:
		# elfordul: a kéz megáll, aztán még egyszer utána nyúl
		var hol := _kez.hova
		await _kez_megy(hol.lerp(ki, 0.16), 0.3, maxf(Kar.MERET[0], _kez.nagy - 0.1))
		await var_(0.25)
		await _kez_megy(hol + Vector2(0 if arc else 12, -10), 0.5, minf(_kez.nagy + 0.12, 1.4))
		await mond(null, "a_bluem%d" % mini(_kinalt, 3), {"hol": Vector2(240, 250), "auto": 0.9})
	if arc:
		await _kez_megy(ki, 0.7)       # visszateszi az ölébe
		var tw3 := create_tween().set_parallel()
		tw3.tween_property(arc, "modulate:a", 0.0, 0.35)
		tw3.tween_property(_kez, "modulate:a", 0.0, 0.35)
		await tw3.finished
	else:
		await _kez_megy(ki, 0.8)
	_kez.visible = false
	if arc:
		arc.queue_free()

# ha Bluem nem dönt, a szendvics egyre közelebb jön, és egyre több helyet foglal; nagyi maga nem mozdul
func _siet(be: Vector2) -> void:
	var en := _kinalt
	for i in 4:
		await var_(2.2)
		if not _var_dontes or en != _kinalt:
			return
		await _kez_megy(be + (Vector2(8, -2) if _kinalt == 2 else Vector2(0, -3)) * (i + 1), 0.9, Kar.MERET[i + 1])

func _mond(ki: String, kulcs: String, idegen := false) -> void:
	await mond(null, kulcs, {"hol": FEJ[ki], "auto": 1.5, "idegen": idegen})

func _ablakhoz() -> void:
	if not _nezelodik:
		return
	_nezelodik = false
	bemenet = Callable()
	sugo("")
	szel.ranez("")
	var tw := create_tween()
	tw.tween_property(_tarto, "position:x", 480.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	_para.aktiv = true
	sugo("sug_para")
	var ido := 0.0
	var tett := false
	var volt_or := false
	jobb = false
	var utana := 0.0      # az őr után, rajzolás nélkül
	var vonal := 0.0
	while true:
		await get_tree().process_frame
		if get_tree().paused:
			continue
		ido += get_process_delta_time()
		if not tett and not evett and ido > 4.0:
			tett = true
			_letesz()
		if not volt_or and (ido > 5.5 or (_para.rajzolt > 420.0 and ido > 4.0)):
			volt_or = true
			await _megallnak()
		var kesz: bool = jobb or Input.is_action_just_pressed("ok")
		jobb = false
		if volt_or:
			utana = 0.0 if _para.rajzolt > vonal else utana + minf(get_process_delta_time(), 0.1)
			vonal = _para.rajzolt
		if volt_or:      # Bluem szeme magától nehezedik el, ha nem rajzol; amíg rajzol, nyitva marad. A gomb rögtön lecsukja.
			_csukva = move_toward(_csukva, 0.62 * smoothstep(2.0, 11.0, utana if _para.rajzolt > 0.0 else 0.0), minf(get_process_delta_time(), 0.1) * (0.9 if utana == 0.0 else 0.25))
			if kesz or (utana > 12.5 and (_para.rajzolt > 0.0 or Beall.magatol_be)):
				break
		if not volt_or and kesz:
			ido = 100.0
	sugo("")
	_para.aktiv = false
	await _elalszik()
	vege.emit(null)

# nagyi a rajzoláshoz is odanyújtja; ott is tartja
func _letesz() -> void:
	# mellette ül, bal felől: a karja alulról nyúlik be
	_kez.valtozat = 2
	_kez.modulate = Color(0.8, 0.79, 0.9)
	_kez.beallit(Vector2(-80, 320), Vector2(-300, 230))
	_kez.visible = true
	_kez_megy(Vector2(-26, 150), 1.0)
	await mond(null, "a_nagyi5", {"hol": Vector2(110, 128), "auto": 1.1})

# Leáll a motor, a táj megáll. Miközben Bluem rajzol, az ablak széle mögül előbb csak egy karom nyúl be, aztán belép egy
# szarvas alak. Mire bevilágít, őr. Ahol Bluem letörölte a párát, ott az arca is látszik; a párán át csak az árnya.
# Senki nem szól. Nincs semmi baj, és ezt senki nem mondja ki.
func _megallnak() -> void:
	sugo("")
	_all = true
	if _radio.be:
		_radio.ki()                       # apa kikapcsolja
	Beall.hatterhang("", 0)
	Beall.hatterhang("eso", -30.0, true)
	await var_(1.0)
	if _kez.visible:
		_kez_megy(Vector2(-310, 240), 1.6)      # nagyi is visszahúzza a kezét
	for m in [_arny[1].material, _feny.material]:
		m.set_shader_parameter("para", _para._tex)
		m.set_shader_parameter("eltol", _para.global_position)
	_arny[0].set_meta("szorny", 0.5)
	for a in _arny:
		a.position.x = 706.0 - ORKOZEP
		a.visible = true
	await _or_jar(628.0, 90.0, 173.0, -20.0, -14.0)      # csak a karma látszik
	await var_(1.0)
	_arny[0].set_meta("szorny", 1.0)
	await _or_jar(240.0, 118.0, 173.0, -12.0, -3.0)
	await var_(0.8)
	Beall.hang("ding", -26.0, 0.4)
	# lassan indul, lassan ér véget; semmi sem ugrik
	var t := 0.0
	while t < 1.0:
		await get_tree().process_frame
		t = minf(1.0, t + minf(get_process_delta_time(), 0.05) / 3.4)
		var e := smoothstep(0.0, 1.0, t)
		for a in _arny:
			a.frame = 48 + int(e * 101.0)
		_arny[0].set_meta("szorny", 1.0 - 0.8 * e)
	# Szemből álló őr lesz belőle: a körvonala folyamatosan alakul, vágás és fordulás nincs. Még sötét; a lámpa csak utána gyullad.
	_anyagos()
	var m0: ShaderMaterial = _arny[0].material
	m0.set_shader_parameter("fedes", 1.0)
	for a in _arny:
		a.material.set_shader_parameter("alakok", load("res://art/auto/or_alak.png"))
		a.material.set_shader_parameter("alak", 0.0)
		a.frame = 0
		a.texture = load("res://art/auto/or_szembol.png")
		a.hframes = 1
		a.vframes = 1
		a.flip_h = false
	var alakul := create_tween()
	alakul.tween_method(func(v: float):
		_arny[0].set_meta("szorny", 0.2 * (1.0 - v))
		for a in _arny:
			a.material.set_shader_parameter("alak", v), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	await alakul.finished
	await var_(0.4)
	Beall.hang("kattan", -12.0, 1.1)
	create_tween().tween_method(func(v: float): m0.set_shader_parameter("fedes", v), 1.0, 0.0, 1.9).set_trans(Tween.TRANS_SINE)
	_feny.position = Vector2(206, 172)
	_feny.scale = Vector2(0.4, 0.4)
	_feny.visible = true
	create_tween().tween_property(_feny, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_SINE)
	await var_(2.2)
	_feny_megy(Vector2(110, 134), 1.2)
	await var_(1.8)
	_feny_megy(Vector2(338, 128), 1.4)
	await var_(1.9)
	Beall.orarc = _para.tiszta(ARC) > 0.3      # letörölte a párát az arca előtt: egy ember állt ott
	Beall.hang("kattan", -14.0, 0.7)
	_feny.visible = false
	# leoltja, és hátralép a sötétbe; végig szemben marad
	create_tween().tween_method(func(v: float): m0.set_shader_parameter("fedes", v), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	await var_(0.8)
	var megy := create_tween().set_parallel()
	megy.tween_method(func(v: float):
		m0.set_shader_parameter("ero", v)
		_arny[1].material.set_shader_parameter("ero", 0.55 * v), 1.0, 0.0, 1.8).set_trans(Tween.TRANS_SINE)
	for i in 3:
		Beall.hang("lepes", -8.0 - i * 6.0, 0.7)
		await var_(0.6)
	for a in _arny:
		a.visible = false
	_kez.visible = false
	await var_(0.6)
	_all = false
	Beall.hatterhang("motor", -20.0)
	Beall.hatterhang("eso", -16.0, true)
	# az első pislogás: innentől lehet elaludni
	var tw := create_tween()
	tw.tween_property(self, "_csukva", 0.8, 0.45).set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_csukva", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	await tw.finished
	sugo("sug_alszik")

func _anyagos() -> void:
	if not _arny[0].material:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/para_mogott.gdshader")
		m.set_shader_parameter("arny", false)
		m.set_shader_parameter("ero", 1.0)
		m.set_shader_parameter("szin", Vector3(1.0, 0.97, 0.9))
		m.set_shader_parameter("para", _feher())
		_arny[0].material = m

func _feher() -> Texture2D:
	var k := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	k.fill(Color.WHITE)
	return ImageTexture.create_from_image(k)

func _feny_megy(p: Vector2, t: float) -> void:
	create_tween().tween_property(_feny, "position", p, t).set_trans(Tween.TRANS_SINE)

# lépked: a képkockát a megtett út adja (kor: egy teljes lépéspár hossza), így a talpon lévő láb nem csúszna
var _or_ut := 0.0
func _or_jar(cel: float, seb: float, kor: float, db0: float, db1: float) -> void:
	var x0: float = _arny[0].position.x + ORKOZEP
	var ut := 0.0
	var teljes := absf(cel - x0)
	var lab := -1
	while ut < teljes:
		await get_tree().process_frame
		var l := minf(teljes - ut, seb * minf(get_process_delta_time(), 0.05))
		ut += l
		_or_ut += l
		var f := int(_or_ut / kor * 48.0) % 48
		for a in _arny:
			a.frame = f
			a.position.x = x0 + signf(cel - x0) * ut - ORKOZEP
		if f / 24 != lab:
			lab = f / 24
			Beall.hang("lepes", lerpf(db0, db1, ut / teljes), 0.5)

# két lassú pislogás, a harmadikra csukva marad
func _elalszik() -> void:
	for p in [[0.55, 0.9, 0.12, 0.7], [0.8, 1.1, 0.3, 0.8], [1.0, 1.5, 1.0, 0.1]]:
		var tw := create_tween()
		tw.tween_property(self, "_csukva", maxf(p[0], _csukva), p[1]).set_trans(Tween.TRANS_SINE)
		tw.tween_property(self, "_csukva", p[2], p[3]).set_trans(Tween.TRANS_SINE)
		await tw.finished
