extends Jelenet
# Intermezzo, a keret eleje: egy másik őszi hétfő, túlzsúfolt lift az irodában. Valaki dobozban rántott húst hozott.
# Bluem odanéz, beleszagol, és a kép átmegy 1987-be (halasbode.gd). Senki nem beszél.

var bluem: AnimatedSprite2D
var _emberek: Array = []
var _mogott: Array = []
var _akna: Node2D
var _goz: Node2D
var _t := 0.0
var _emel := 0.0
var _ut := 0.0
var _meleg: CanvasModulate
var _goz_x := 0.0           # meddig ért el a gőz

func _ready() -> void:
	super._ready()
	hatter(load("res://art/intermezzo/lift.png"))
	_akna = Node2D.new()
	_akna.z_index = -5
	_akna.draw.connect(_akna_rajz)
	add_child(_akna)
	# hátsó sor, aztán az első: vállak érnek össze
	var hatul := [["kollega", 136, 203, false], ["elado", 178, 203, true], ["vevo_b", 228, 203, false], ["vevo_a", 284, 203, true], ["ovono", 334, 203, true]]
	var elol := [["vevo_a", 152, 206, false], ["neni", 194, 206, true], ["vevo_b", 264, 206, false], ["elado", 312, 206, true], ["kollega", 212, 208, false]]
	for a in hatul + elol:
		var f := figura(a[0], a[1], a[2], a[3])
		f.modulate = Color(0.62, 0.64, 0.76) if a in hatul else Color(0.88, 0.89, 0.95)
		f.set_meta("hang", -80.0)
		if a in elol:
			_emberek.append(f)
		else:
			_mogott.append(f)
	bluem = figura("felnott", 240, 208, true)
	var doboz := Node2D.new()
	doboz.draw.connect(func():
		# papírdoboz, nyitott fedéllel, sarkán zsírfolt
		doboz.draw_rect(Rect2(219, 180, 15, 7), Color("8a5632"))
		doboz.draw_rect(Rect2(219, 180, 15, 5), Color("d8c596"))
		doboz.draw_rect(Rect2(219, 180, 4, 7), Color("b8a172"))
		doboz.draw_rect(Rect2(221, 178, 11, 2), Color("e08a2a"))
		doboz.draw_rect(Rect2(223, 177, 5, 1), Color("f8b85a"))
		doboz.draw_rect(Rect2(217, 172, 2, 9), Color("ecdeb8")))
	add_child(doboz)
	fenyforras([[Vector2(150, 80), 130.0, Color(0.92, 0.96, 1.0, 0.75)], [Vector2(232, 80), 130.0, Color(0.92, 0.96, 1.0, 0.75)], [Vector2(226, 176), 34.0, Color(1.0, 0.76, 0.42, 0.7)]])      # két mennyezeti cső, a doboz melege
	legkor({"feny": Vector2(240, 130), "sugar": Vector2(190, 130), "sotet": 0.55}, 480.0, 4)
	_goz = Node2D.new()
	_goz.z_index = 5
	_goz.draw.connect(_goz_rajz)
	add_child(_goz)
	_meleg = CanvasModulate.new()
	add_child(_meleg)
	_fut()

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_ut += _emel * dt
	_akna.queue_redraw()
	_goz.queue_redraw()

func _akna_rajz() -> void:
	# az akna kapaszkodói lefelé futnak, ahogy a lift emelkedik
	for x in [[0, 112], [368, 112]]:
		_akna.draw_rect(Rect2(x[0], 0, x[1], 270), Color("0a0c14"))
		for i in 8:
			var y := fposmod(_ut + i * 44.0, 352.0) - 40.0
			_akna.draw_rect(Rect2(x[0] + 16, roundf(y), x[1] - 40, 4), Color("171927"))
			_akna.draw_rect(Rect2(x[0] + 16, roundf(y), x[1] - 40, 1), Color("22283e"))
		_akna.draw_rect(Rect2(x[0] + 44, 0, 3, 270), Color("22283e"))
	var emelet := clampi(1 + int(_ut / 176.0), 1, 6)
	Iras.rajzol(_akna, str(emelet), Vector2(347, 111), Color("f8b85a"))

func _goz_rajz() -> void:
	for i in 7:
		var f := fposmod(_t * 0.22 + i / 7.0, 1.0)
		var x := 227.0 + sin(_t * 0.8 + i * 1.9) * 4.0 + f * _goz_x
		var y := 177.0 - f * 32.0
		var w := 3.0 + f * 9.0
		for q in 5:
			var e := absf(q - 2) * 2.0
			_goz.draw_rect(Rect2(roundf(x - w / 2 + e + (i + q) % 3), roundf(y + q * 2), maxf(1.0, w - e * 2), 1), Color(1, 0.96, 0.86, 0.34 * (1.0 - f)))

# A dobozra kattint (vagy Space): odanéz. Aztán beleszagol, és a rántott hús helyén, ugyanabban a formában
# ott van a halasbódé sült hala; a halasbode.gd ugyanezzel a képpel indul.
signal _tett
var _var_tett := false
func _unhandled_input(e: InputEvent) -> void:
	if _var_tett and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_var_tett = false
		get_viewport().set_input_as_handled()
		_tett.emit()
		return
	super._unhandled_input(e)

# magától is továbbmegy, ha a játékos csak nézi
func _var_ra(kulcs: String, t: float) -> void:
	sugo(kulcs)
	_var_tett = true
	get_tree().create_timer(t, false).timeout.connect(func():
		if _var_tett:
			_var_tett = false
			_tett.emit())
	await _tett
	sugo("")

func _kep(ut: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(ut)
	s.centered = false
	s.modulate.a = 0.0
	_kozel.add_child(s)
	return s

# apróságok a zsúfolt liftben: akihez hozzáér, az elhúzódik; gombok, hirdetés, tükör
var _piszka: Piszka
var _gomb := {}
var _para := 0.0
func _apro() -> void:
	_piszka = Piszka.uj(self)
	for f in _emberek:
		if absf(f.position.x - bluem.position.x) < 24.0 or f.position.x < 140.0:
			continue
		_piszka.be(Rect2(f.position.x - 7, 152, 14, 32), func():
			var x: float = f.position.x
			var ir: float = signf(x - bluem.position.x)
			f.flip_h = ir < 0.0
			await setal(f, x + ir * 7.0, 16.0)
			await var_(1.4)
			await setal(f, x, 9.0), 4.5)
	var lap := Targy.uj(self, "res://art/intermezzo/lift.png", Rect2(127, 95, 26, 33), [[Rect2(127, 132, 26, 33), Vector2(127, 95)]], PackedVector2Array(), -9)
	_piszka.be(Rect2(127, 95, 26, 33), func():
		lap.lok(4.0, 6.0)
		Beall.hang("betu", -8.0, 0.7), 2.0)
	_piszka.be(Rect2(342, 118, 14, 36), func():
		for i in 10:
			if not _gomb.has(i):
				_gomb[i] = true
				break
		Beall.hang("csippan", -16.0, 1.5), 0.3)
	_piszka.be(Rect2(210, 96, 60, 34), func():
		_para = 1.0
		Beall.hang("eso", -14.0, 0.8)
		create_tween().tween_property(self, "_para", 0.0, 5.0), 5.0)
	Rajz.uj(self, -8, func(r: Rajz):
		for i in _gomb:
			r.p(345 + (i % 2) * 6, 121 + (i / 2) * 7, 4, 3, Color("f6b85a"))
		if _para > 0.0:
			for y in range(96, 144):
				for x in range(208, 272, 2):
					var d := Vector2((x - 238) / 30.0, (y - 118) / 22.0).length()
					if (Para.BAYER[(y % 4) * 4 + (x / 2) % 4] + 0.5) / 16.0 < _para * (1.15 - d) and not (absf(y - 118 - sin(x * 0.16) * 7.0) < 1.6 and _para < 0.9):
						r.p(x, y, 2, 1, Color(0.8, 0.88, 0.86, 0.6)))

var _kozel: Node2D
var _gozol := 0.0      # a közelképen a gőz: beszippantáskor felerősödik, és Bluem felé jön
func _kozel_goz(n: Node2D) -> void:
	for i in 9:
		var f := fposmod(_t * 0.16 + i / 9.0, 1.0)
		var x := 150.0 + (i * 53) % 170 + sin(_t * 0.7 + i * 1.7 + f * 4.0) * 9.0
		var y := 150.0 - f * 130.0
		var w := (10.0 + f * 34.0) * (1.0 + _gozol)
		for q in 14:
			var h := w * sin((q + 0.5) / 14.0 * PI)
			for px in range(int(-h / 2.0), int(h / 2.0)):
				var ax := int(x) + px + int(sin(q * 0.6 + _t) * 3.0)
				var ay := int(y) + q * 2
				if (Para.BAYER[(ay % 4) * 4 + posmod(ax, 4)] + 0.5) / 16.0 < (0.34 + 0.3 * _gozol) * sin(f * PI):
					n.draw_rect(Rect2(ax, ay, 1, 1), Color(1, 0.97, 0.88, 0.55))

func _fut() -> void:
	Beall.hatterhang("zsongas", -22.0)
	_kozel = Node2D.new()
	ui.add_child(_kozel)
	ui.move_child(_kozel, 0)
	var hus := _kep("res://art/intermezzo/rantott_hus.png")
	var hal := _kep("res://art/intermezzo/hal_papiron.png")
	var goz := Node2D.new()
	goz.visible = false
	goz.draw.connect(func(): _kozel_goz(goz))
	_kozel.add_child(goz)
	create_tween().tween_property(self, "_emel", 100.0, 1.4)
	await var_(2.2)
	# bent, a tömegben: a figurák kétszer akkorák
	kamerat(2.0, 150.0, bluem)
	kamera.limit_bottom = 400
	bluem.flip_h = true
	await setal(_emberek[0], 157, 14)
	await var_(0.4)
	_emberek[3].flip_h = false
	create_tween().tween_property(self, "_goz_x", 12.0, 1.4)      # a gőz eléri Bluemet
	await var_(1.0)
	_apro()
	jelek.append(kepernyo(Vector2(226, 164)))
	await _var_ra("sug_doboz", 9.0)
	jelek.clear()
	_piszka.el = false
	goz.visible = true
	var tw := create_tween()
	tw.tween_property(hus, "modulate:a", 1.0, 0.45)
	await tw.finished
	var ujra := func(): goz.queue_redraw()
	get_tree().process_frame.connect(ujra)
	await var_(0.9)
	await _var_ra("sug_szag", 9.0)
	# beleszagol: a lift zaja eltompul, a kép melegszik, a hús hallá válik
	Beall.hatterhang("", 0)
	create_tween().tween_property(self, "_gozol", 1.0, 1.2)
	create_tween().tween_property(hus, "modulate", Color(1.12, 1.0, 0.84), 1.2)
	await var_(1.1)
	Beall.hatterhang("plaza", -26.0)
	var tw2 := create_tween()
	tw2.tween_property(hal, "modulate:a", 1.0, 1.8)
	await tw2.finished
	var tw3 := create_tween()
	tw3.tween_property(goz, "modulate:a", 0.0, 1.0)
	await tw3.finished
	get_tree().process_frame.disconnect(ujra)
	await var_(0.6)
	vege.emit(null)
