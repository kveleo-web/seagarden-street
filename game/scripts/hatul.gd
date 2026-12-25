extends Jelenet
# 1988 ősze, este, a határnál, a FranChia hátsó ülésén. Bluem körülnéz: akire ránéz, az világosabb lesz,
# és Space-re megszólal. Papa anyu németjét bántja, anyu a végén elhallgat. Nagyi szendvicset kínál, és nem
# hagyja abba: a keze akkor is bejön a képbe, amikor Bluem mást néz.
# A bal szélen a párás oldalablak: arra rajzolhat az ujjával. Közben leáll a motor, és odakint valaki megáll az
# ablak előtt egy zseblámpával. Nem történik semmi, elmegy. Utána Bluem elalszik.
# A család tagjai: docs/fejezetek/01-ovi-1988.md. A mondatok vázlatok.

const SOR := ["ablak", "nagyi", "apu", "anyu", "papa"]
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
var _all := false          # a határon áll a sor, a táj sem mozdul
var _kinalt := 0           # hányszor kínálta nagyi
var _evett := false
var _var_dontes := false
signal _dontes(elveszi)
var _kez: Sprite2D
var _kez_tex: Array = []   # [egész, megharapott]
var _arny: Array = []      # a határőr: a pára mögött és rajta átderengve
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
	_oldal.add_child(Hatas.uj("eso", [Rect2(44, 30, 392, 160)], 46, [Color(0.75, 0.82, 0.95, 0.4), Color(0.6, 0.7, 0.9, 0.3)]))
	for i in 2:
		var ar := Sprite2D.new()
		ar.texture = load("res://art/auto/hatar_arny.png")
		ar.centered = false
		ar.position = Vector2(470, 14)
		ar.modulate.a = 1.0 if i == 0 else 0.5
		ar.visible = false      # az első nézetbe belógna
		_arny.append(ar)
	_oldal.add_child(_arny[0])
	_para = Para.new()
	_oldal.add_child(_para)
	_feny = Sprite2D.new()
	_feny.texture = _fenyfolt()
	_feny.visible = false
	_oldal.add_child(_feny)
	_oldal.add_child(_arny[1])
	var k := Sprite2D.new()
	k.texture = load("res://art/auto/oldalablak.png")
	k.centered = false
	k.modulate = Color(0.8, 0.82, 0.95)
	_oldal.add_child(k)
	var egesz: Image = (load("res://art/auto/nagyi_kez.png") as Texture2D).get_image()
	egesz.convert(Image.FORMAT_RGBA8)
	var harapott: Image = egesz.duplicate()
	for h in [Vector3(25, 36, 13), Vector3(27, 57, 12), Vector3(42, 23, 11)]:
		for y in range(int(h.y - h.z), int(h.y + h.z) + 1):
			for x in range(maxi(0, int(h.x - h.z)), int(h.x + h.z) + 1):
				if y >= 0 and y < 68 and Vector2(x, y).distance_to(Vector2(h.x, h.y)) <= h.z:
					harapott.set_pixel(x, y, Color(0, 0, 0, 0))
	_kez_tex = [ImageTexture.create_from_image(egesz), ImageTexture.create_from_image(harapott)]
	_kez = Sprite2D.new()
	_kez.centered = false
	_kez.texture = _kez_tex[0]
	_kez.modulate = Color(0.86, 0.84, 0.92)
	_kez.visible = false
	_kez.z_index = 2
	ui.add_child(_kez)

# a zseblámpa a párán: kerek, pöttyösen felbomló folt
func _fenyfolt() -> ImageTexture:
	var im := Image.create(190, 190, false, Image.FORMAT_RGBA8)
	for y in 190:
		for x in 190:
			var d := Vector2(x - 95, y - 95).length() / 95.0
			var e := (1.0 - d) * 1.5
			if e * 16.0 > Para.BAYER[(y % 4) * 4 + x % 4] + 0.5:
				im.set_pixel(x, y, Color(1.0, 0.95, 0.76, 0.85 if d < 0.3 else 0.5))
	return ImageTexture.create_from_image(im)

func _process(dt: float) -> void:
	super._process(dt)
	# a kocsisor araszol: elindul, megáll
	_tav += dt
	var v := 0.0 if _all else clampf(sin(_tav * 0.55) * 26.0, 0.0, 14.0)
	_tajx = fmod(_tajx + v * dt, 480.0)
	_taj.region_rect.position.x = -floorf(_tajx)
	_szem.queue_redraw()

func _indul() -> void:
	await var_(1.0)
	_nezelodik = true
	bemenet = _nez
	sugo("sug_hatul")
	# ha a játékos csak ül, anyu magától is gyakorol
	await var_(9.0)
	if _nezelodik and not _beszel and _volt.is_empty():
		_megszolal("anyu")

func _nez(e: InputEvent) -> void:
	if _var_dontes:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_var_dontes = false      # a szendvicsre kattint: elveszi; máshova: elfordul
			_dontes.emit(_kez.get_rect().grow(8).has_point(_kez.get_transform().affine_inverse() * e.position))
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
		_ranez(mini(_hol + 1, SOR.size() - 1) if _hol >= 0 else 3)
	elif _beszel:
		return
	elif e.is_action_pressed("ok") and _hol > 0:
		_megszolal(SOR[_hol])
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in range(1, SOR.size()):
			if Szelvedo.HELY[SOR[i]].has_point(e.position):
				_megszolal(SOR[i])
				return
		if e.position.x < 80:
			_ranez(0)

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
	_beszel = true
	sugo("")
	_hol = SOR.find(ki)
	szel.ranez(ki)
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
			if not _volt.has("apu"):
				await _mond("apu", "a_apu1")
				_volt["apu"] = true
	# nagyi akkor is kínál, amikor Bluem mást néz
	if ki != "nagyi" and not _evett and _kinalt < 4:
		await var_(0.5)
		await _kinal()
	_beszel = false
	if _volt.has("anyu") and _volt.has("apu") and (_evett or _kinalt >= 3):
		await var_(0.8)
		_ablakhoz()
	elif _hol == 0:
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
	s.modulate = Color(0.9, 0.88, 0.95, 0.0)
	ui.add_child(s)
	ui.move_child(s, 0)
	return s

func _kez_megy(p: Vector2, t: float) -> void:
	var tw := create_tween()
	tw.tween_property(_kez, "position", p, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	_kez.position = p

func _kinal() -> void:
	if _evett:
		if not _volt.has("masik"):
			_volt["masik"] = true
			await _mond("nagyi", "a_nagyi_meg")
			await mond(null, "a_bluem3", {"hol": Vector2(240, 246), "auto": 1.1})
		else:
			await var_(1.0)
		return
	if _kinalt >= 4:
		await var_(1.3)      # megsértődött
		return
	_kinalt += 1
	_volt["nagyi"] = true
	var arc: Sprite2D = null
	var ki := Vector2(140, 280)
	var be := Vector2(134, 126)
	_kez.flip_h = false
	if _kinalt in [1, 3]:
		arc = _kep("nagyi")
		var tw := create_tween()
		tw.tween_property(arc, "modulate:a", 1.0, 0.25)
		await tw.finished
	else:
		# előre néz, de a kéz balról bejön elé, egyre beljebb
		_kez.flip_h = true
		ki = Vector2(-200, 230)
		be = Vector2(-10 + _kinalt * 14, 112)
	_kez.texture = _kez_tex[0]
	_kez.position = ki
	_kez.visible = true
	_kez_megy(be, 0.8)
	await mond(null, "a_nagyi%d" % _kinalt, {"hol": Vector2(392, 92) if arc else FEJ["nagyi"], "auto": 0.7})
	sugo("sug_kinal")
	_var_dontes = true
	_siet(be)
	var elveszi: bool = await _dontes
	sugo("")
	if elveszi:
		_evett = true
		Beall.hang("harsanas", -14.0, 1.25)
		_kez.texture = _kez_tex[1]
		await var_(0.7)
		await mond(null, "a_nagyi_na", {"hol": Vector2(392, 92) if arc else FEJ["nagyi"], "auto": 1.3})
	else:
		await mond(null, "a_bluem%d" % mini(_kinalt, 3), {"hol": Vector2(240, 250), "auto": 0.9})
	if arc:
		create_tween().tween_property(arc, "modulate:a", 0.0, 0.4)
	await _kez_megy(ki, 0.7)
	_kez.visible = false
	if arc:
		arc.queue_free()

# ha Bluem nem dönt, a szendvics egyre közelebb jön
func _siet(be: Vector2) -> void:
	for i in 4:
		await var_(2.2)
		if not _var_dontes:
			return
		await _kez_megy(be + Vector2(8 if _kez.flip_h else 0, -9) * (i + 1), 0.5)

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
	while true:
		await get_tree().process_frame
		if get_tree().paused:
			continue
		ido += get_process_delta_time()
		if not tett and not _evett and ido > 4.0:
			tett = true
			_letesz()
		if not volt_or and (ido > 11.0 or (_para.rajzolt > 420.0 and ido > 6.5)):
			volt_or = true
			await _megallnak()
		var kesz: bool = jobb or Input.is_action_just_pressed("ok")
		jobb = false
		if volt_or and kesz:
			break
		if not volt_or and kesz:
			ido = 100.0
	sugo("")
	_para.aktiv = false
	await _elalszik()
	vege.emit(null)

# nagyi a rajzoláshoz is odanyújtja; ott is tartja
func _letesz() -> void:
	_kez.flip_h = false
	_kez.texture = _kez_tex[0]
	_kez.position = Vector2(490, 170)
	_kez.visible = true
	_kez_megy(Vector2(318, 128), 1.0)
	await mond(null, "a_nagyi5", {"hol": Vector2(420, 128), "auto": 1.1})

# Leáll a motor, a táj megáll. Odakint lépések, egy zseblámpa fénye a párán, aztán valaki az ablak előtt.
# Senki nem szól. Nincs semmi baj, és ezt senki nem mondja ki.
func _megallnak() -> void:
	sugo("")
	_all = true
	Beall.hatterhang("", 0)
	Beall.hatterhang("eso", -30.0, true)
	await var_(1.6)
	_para.aktiv = false
	if _kez.visible:
		_kez_megy(Vector2(490, 180), 1.8)      # nagyi is visszahúzza a kezét
	_feny.visible = true
	for a in _arny:
		a.visible = true
	_feny.position = Vector2(520, 150)
	_feny_megy(Vector2(400, 90), 1.6)
	for i in 5:
		Beall.hang("lepes", -22.0 + i * 3.0, 0.62)
		await _arny_lep(-63.0)
	_feny_megy(Vector2(120, 130), 1.5)
	await var_(1.7)
	_feny_megy(Vector2(248, 92), 1.0)
	await var_(3.6)
	Beall.hang("kattan", -14.0, 0.7)
	_feny.visible = false
	await var_(2.2)
	for i in 6:
		Beall.hang("lepes", -8.0 - i * 3.0, 0.62)
		await _arny_lep(-63.0)
	for a in _arny:
		a.visible = false
	_kez.visible = false
	await var_(1.0)
	_all = false
	Beall.hatterhang("motor", -20.0)
	Beall.hatterhang("eso", -16.0, true)
	_para.aktiv = true
	sugo("sug_para")

func _feny_megy(p: Vector2, t: float) -> void:
	create_tween().tween_property(_feny, "position", p, t).set_trans(Tween.TRANS_SINE)

func _arny_lep(dx: float) -> void:
	var tw := create_tween().set_parallel()
	for a in _arny:
		tw.tween_property(a, "position:x", a.position.x + dx, 0.5).set_trans(Tween.TRANS_SINE)
	await tw.finished
	await var_(0.1)

# két lassú pislogás, a harmadikra csukva marad
func _elalszik() -> void:
	for p in [[0.55, 0.9, 0.12, 0.7], [0.8, 1.1, 0.3, 0.8], [1.0, 1.5, 1.0, 0.1]]:
		var tw := create_tween()
		tw.tween_property(self, "_csukva", p[0], p[1]).set_trans(Tween.TRANS_SINE)
		tw.tween_property(self, "_csukva", p[2], p[3]).set_trans(Tween.TRANS_SINE)
		await tw.finished
