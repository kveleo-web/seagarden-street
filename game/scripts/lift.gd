extends Jelenet
# Intermezzo, a keret eleje: egy másik őszi hétfő, túlzsúfolt lift az irodában. Valaki dobozban rántott húst hozott.
# Bluem odanéz, beleszagol, és a kép átmegy 1987-be (halasbode.gd). Hozzá senki nem szól; mellette a kiárusításról beszélnek,
# aztán arról, ki hova költözött (Virág, 2026-12-27). Csak hallani őket. Ahogy beleszagol a dobozba, elhalkulnak.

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

# Bent, a tömegben: saját, nagy méretű figurák és liftbelső (nem a kicsik nagyítva). A lábak nincsenek a képen.
var _lift_bent := false
var _doboz_hol := Vector2(248, 205)
func _bent() -> void:
	var r := ColorRect.new()
	r.color = Color(0.04, 0.05, 0.09, 0.0)
	r.size = Vector2(480, 270)
	r.z_index = 50
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(r)
	var tw := create_tween()
	tw.tween_property(r, "color:a", 1.0, 0.35)
	await tw.finished
	for n in get_children():
		if n != ui and not n is CanvasModulate:
			n.queue_free()
	_figurak.clear()
	_emberek.clear()
	_mogott.clear()
	_lift_bent = true
	hatter(load("res://art/intermezzo/lift_bent.png"))
	Rajz.uj(self, -9, _fal_rajz)
	for a in [["kollega_de", 34, 281, false], ["elado", 128, 279, false], ["ovono", 208, 280, true], ["vevo_a", 344, 280, true], ["neni", 452, 283, true]]:
		var f := figura(a[0] + "_kozel", a[1], a[2], a[3])
		f.modulate = Color(0.55, 0.58, 0.74)
		f.set_meta("hang", -80.0)
		_mogott.append(f)
	for a in [["vevo_a", 82, 290, true], ["vevo_b", 156, 292, false], ["ovono", 366, 291, false], ["elado", 422, 290, true], ["kollega", 214, 293, false]]:
		var f := figura(a[0] + "_kozel", a[1], a[2], a[3])
		f.modulate = Color(0.92, 0.92, 0.98)
		f.set_meta("hang", -80.0)
		_emberek.append(f)
	_emberek[4].play("nyul")      # tartja a dobozt
	_emberek[4].frame = 2
	_emberek[4].pause()
	bluem = figura("bluem_felnott_kozel", 304, 293, true)
	Rajz.uj(self, 2, _doboz_rajz)
	fenyforras([[Vector2(146, 24), 260.0, Color(0.92, 0.96, 1.0, 0.7)], [Vector2(334, 24), 260.0, Color(0.92, 0.96, 1.0, 0.7)], [_doboz_hol, 70.0, Color(1.0, 0.76, 0.42, 0.7)]])
	legkor({"feny": Vector2(240, 120), "sugar": Vector2(330, 220), "sotet": 0.5}, 480.0, 4)
	_goz = Node2D.new()
	_goz.z_index = 5
	_goz.draw.connect(_goz_rajz)
	add_child(_goz)
	kamerat(1.0, 135.0, self)
	tw = create_tween()
	tw.tween_property(r, "color:a", 0.0, 0.5)
	await tw.finished
	r.queue_free()

func _fal_rajz(r: Rajz) -> void:
	# emeletenként egy fénycsík fut le a tükörben, ahogy az ajtó résén bevilágít a folyosó
	var y := roundf(fposmod(_ut * 0.9, 158.0)) - 12.0
	for q in 14:
		var sy := 62.0 + y + q
		if sy > 62.0 and sy < 108.0:
			r.p(239, sy, 5, 1, Color(0.96, 0.83, 0.55, 0.5 * sin((q + 0.5) / 14.0 * PI)))
	Iras.rajzol(r, str(clampi(1 + int(_ut / 176.0), 1, 6)), Vector2(409, 81), Color("f8b85a"))
	var x := 326.0
	r.p(x, 60, 13, 12, Color("f8b85a"))
	r.p(x + 2, 72, 4, 2, Color("f8b85a"))
	Iras.rajzol(r, "b", Vector2(x + 4, 61), Color("161922"))
	Iras.rajzol(r, "BLEIBE", Vector2(x, 78), Color("e8ecf4"))
	Iras.rajzol(r, "OBEN", Vector2(x, 90), Color("e8ecf4"))

func _doboz_rajz(r: Rajz) -> void:      # papírdoboz nyitott fedéllel; a sarkán zsírfolt
	var p := _doboz_hol
	r.p(p.x - 19, p.y - 25, 3, 26, Color("d8c596"))
	r.p(p.x - 20, p.y - 27, 3, 24, Color("ecdeb8"))
	r.p(p.x - 14, p.y - 5, 28, 6, Color("a85a1e"))
	for i in 5:      # rántott hús, egymásra dőlve
		var h: float = [4, 6, 5, 7, 4][i]
		r.p(p.x - 14 + i * 6, p.y - 3 - h, 7, h + 3, Color("c8742a") if i % 2 else Color("e08a2a"))
		r.p(p.x - 13 + i * 6, p.y - 3 - h, 4, 1, Color("f8b85a"))
		r.p(p.x - 12 + i * 6, p.y - h, 1, 1, Color("8a4a1c"))
		r.p(p.x - 9 + i * 6, p.y - h + 1, 1, 1, Color("f8b85a"))
	r.p(p.x - 18, p.y, 35, 15, Color("d8c596"))
	r.p(p.x - 18, p.y, 35, 1, Color("ecdeb8"))
	r.p(p.x + 12, p.y + 1, 5, 14, Color("b8a172"))
	r.p(p.x - 18, p.y + 14, 35, 1, Color("8a7450"))
	r.p(p.x + 3, p.y + 9, 7, 5, Color("b8965a"))
	r.p(p.x + 5, p.y + 7, 4, 2, Color("b8965a"))
	r.p(p.x - 15, p.y + 11, 3, 2, Color("e8b896"))      # a hüvelykujj a doboz oldalán
	r.p(p.x - 16, p.y + 12, 3, 3, Color("daa07c"))

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_ut += _emel * dt
	if is_instance_valid(_akna):
		_akna.queue_redraw()
	if is_instance_valid(_goz):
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
	if _lift_bent:
		for i in 9:
			var u := fposmod(_t * 0.2 + i / 9.0, 1.0)
			var gx := _doboz_hol.x + sin(_t * 0.8 + i * 1.9) * 7.0 + u * _goz_x * 2.4
			var gy := _doboz_hol.y - 10.0 - u * 56.0
			var gw := 5.0 + u * 15.0
			for q in 9:
				var e := absf(q - 4) * 1.6
				_goz.draw_rect(Rect2(roundf(gx - gw / 2 + e + sin(q * 0.8 + _t + i) * 2.0), roundf(gy + q * 2), maxf(1.0, gw - e * 2), 1), Color(1, 0.96, 0.86, 0.26 * (1.0 - u)))
		return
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
		if f == _emberek[4]:
			continue
		_piszka.be(Rect2(f.position.x - 13, 164, 26, 62), func():
			var x: float = f.position.x
			var ir: float = signf(x - bluem.position.x)
			f.flip_h = ir < 0.0
			await setal(f, x + ir * 10.0, 22.0)
			await var_(1.4)
			await setal(f, x, 14.0), 4.5)
	var lap := Targy.uj(self, "res://art/intermezzo/lift_bent.png", Rect2(62, 58, 40, 50), [[Rect2(62, 192, 40, 50), Vector2(62, 58)]], PackedVector2Array(), -9)
	_piszka.be(Rect2(62, 54, 40, 54), func():
		lap.lok(4.0, 6.0)
		Beall.hang("betu", -8.0, 0.7), 2.0)
	_piszka.be(Rect2(394, 98, 36, 62), func():
		for i in 10:
			if not _gomb.has(i):
				_gomb[i] = true
				break
		Beall.hang("csippan", -16.0, 1.5), 0.3)
	_piszka.be(Rect2(399, 161, 10, 10), func():      # a piros gomb: a lift megáll, a fény lejjebb megy; aztán megy tovább, mintha mi sem történt volna
		Beall.hang("kattan", -8.0, 0.6)
		var tw := create_tween()
		tw.tween_property(self, "_emel", 0.0, 0.5)
		tw.parallel().tween_property(_meleg, "color", Color(0.62, 0.62, 0.74), 0.5)
		tw.tween_interval(2.0)
		tw.tween_property(self, "_emel", 100.0, 1.2)
		tw.parallel().tween_property(_meleg, "color", Color.WHITE, 0.8), 6.0)
	_piszka.be(Rect2(176, 56, 60, 44), func():
		_para = 1.0
		Beall.hang("eso", -14.0, 0.8)
		create_tween().tween_property(self, "_para", 0.0, 5.0), 5.0)
	Rajz.uj(self, -8, func(r: Rajz):
		for i in _gomb:
			r.p(401 + (i % 2) * 13, 101 + (i / 2) * 12, 8, 7, Color("f6b85a"))
			r.p(404 + (i % 2) * 13, 103 + (i / 2) * 12, 2, 3, Color("6e3a12"))
		if _para > 0.0:
			for y in range(48, 108):
				for x in range(166, 314, 2):
					var d := Vector2((x - 206) / 40.0, (y - 78) / 28.0).length()
					if (Para.BAYER[(y % 4) * 4 + (x / 2) % 4] + 0.5) / 16.0 < _para * (1.15 - d) and not (absf(y - 78 - sin(x * 0.12) * 9.0) < 2.0 and _para < 0.9):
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

# A lift csendje (Virág, 2026-12-27): dzseki, táska, papírzacskó, sóhaj, belépőkártyán doboló ujjak. Mindig látszik is, kitől jön.
var _dob := 0.0
func _neszek() -> void:
	var kartya := Rajz.uj(self, 1, func(r: Rajz):
		if _emberek.size() < 3 or not is_instance_valid(_emberek[2]):
			return
		var p: Vector2 = _emberek[2].position + Vector2(-3, -76)
		r.p(p.x + 4, p.y - 14, 1, 14, Color("3a5a8a"))
		r.p(p.x, p.y, 10, 14, Color("ece6da"))
		r.p(p.x, p.y, 10, 3, Color("f6b85a"))
		r.p(p.x + 2, p.y + 5, 4, 5, Color("8a92a8"))
		for i in 4:      # négy ujj, kisujjtól a mutatóujjig
			var le := _dob > 0.0 and fposmod(_dob * 2.1 + i * 0.16, 1.0) < 0.3
			r.p(p.x + 1 + i * 2, p.y + (9 if le else 11), 2, 7, Color("daa07c") if i % 2 else Color("e8b896"))
		r.p(p.x, p.y + 16, 10, 4, Color("daa07c")))
	kartya.z_index = 2
	var i := 0
	while is_inside_tree() and _lift_bent:
		await var_(randf_range(0.7, 2.1))
		var n: String = ["nesz_dzseki1", "nesz_dobol", "nesz_papir", "nesz_sohaj", "nesz_taska", "nesz_dzseki2", "nesz_dobol"][i % 7]
		i += 1
		Beall.hang(n, -7.0 if n != "nesz_sohaj" else -4.0, randf_range(0.94, 1.06))
		if n == "nesz_dobol":
			_dob = 1.6
			while _dob > 0.0:
				await get_tree().process_frame
				_dob -= get_process_delta_time()
			continue
		var f: AnimatedSprite2D = _emberek[{"nesz_dzseki1": 0, "nesz_papir": 3, "nesz_sohaj": 1, "nesz_taska": 1, "nesz_dzseki2": 2}[n]]
		var y := f.position.y
		var tw := f.create_tween().set_trans(Tween.TRANS_SINE)
		if n == "nesz_sohaj":      # a válla megemelkedik, aztán lejjebb ereszkedik
			tw.tween_property(f, "position:y", y - 2.0, 0.5)
			tw.tween_property(f, "position:y", y + 1.0, 1.0)
			tw.tween_property(f, "position:y", y, 0.6)
		else:
			for q in 4:
				tw.tween_property(f, "position:y", y - (q + 1) % 2, 0.18)
			tw.tween_property(f, "position:y", y, 0.1)

# Helyet találni (Virág, 2026-12-27): a rés, ahol elfér, a tömeggel együtt vándorol. Akihez hozzáér, az elhúzódik és ránéz.
var _erint := 0.0
func _helykereses(mp: float) -> void:
	var bal: AnimatedSprite2D = _emberek[1]
	var kozt: AnimatedSprite2D = _emberek[2]
	var szel: AnimatedSprite2D = _emberek[3]
	var regi := [bal.position.x, kozt.position.x, szel.position.x]
	var z := bal.z_index
	bal.z_index = 1
	iranyit(bluem, 292, 420, 34)
	sugo("sug_lift")
	var t := 0.0
	var c := 322.0
	var cel := 322.0
	var kov := 2.4
	while t < mp:
		var dt := get_process_delta_time()
		t += dt
		kov -= dt
		if kov < 0.0:      # emeletenként átrendeződnek
			kov = randf_range(2.6, 3.6)
			cel = clampf(cel + (36.0 if cel < 345.0 else -36.0) * (1.0 if randf() < 0.75 else -0.6), 312.0, 384.0)
			Beall.hang("ding", -22.0, 0.7)
		c = move_toward(c, cel, dt * 15.0)
		var res := lerpf(29.0, 22.0, t / mp)
		for q in [[bal, c - res], [kozt, c + res], [szel, c + res + 44.0]]:
			var f: AnimatedSprite2D = q[0]
			var d: float = q[1] - f.position.x
			if absf(d) > 1.5:
				f.position.x += signf(d) * minf(absf(d), dt * (46.0 if absf(d) > 30.0 else 20.0))
				if f.animation != "walk":
					f.play("walk")
					f.speed_scale = 0.5
			elif f.animation == "walk":
				allj(f)
		_erint = maxf(0.0, _erint - dt)
		for f in [bal, kozt]:
			if absf(f.position.x - bluem.position.x) < 15.0 and _erint <= 0.0:
				_erint = 1.1
				Beall.hang("nesz_dzseki1", -3.0, 1.1)
				f.flip_h = bluem.position.x < f.position.x      # ránéz
				bluem.position.x = clampf(bluem.position.x + signf(bluem.position.x - f.position.x) * 7.0, 292, 420)
		await get_tree().process_frame
	elenged()
	sugo("")
	setal(bal, regi[0], 40, false)
	setal(kozt, regi[1], 26, false)
	setal(szel, regi[2], 26, false)
	await setal(bluem, 304, 26)
	bluem.flip_h = true
	bal.z_index = z

# A kantinos apuka megmutatja a kicsit. Bluemben sorra jön föl, mit mondhatna; amit nem nyel le, az hangzik el (Virág, 2026-12-27).
var _apuka_ := false
func _kicsi() -> void:
	_apuka_ = true
	Beall.kati = 0
	for p in get_children():
		if p is AudioStreamPlayer and p.is_in_group("foszlany"):
			create_tween().tween_property(p, "volume_db", -22.0, 0.8)
	var a: AnimatedSprite2D = _mogott[3]
	var h := a.position.x
	create_tween().tween_property(a, "modulate", Color(0.96, 0.95, 0.98), 0.6)
	a.z_index = 1
	await setal(a, 340, 16)
	a.flip_h = true
	bluem.flip_h = false
	await mond(a, "li_1", {"auto": 1.2, "vazlat": false})
	a.play("nyul")
	await var_(0.35)
	a.pause()
	var tel := Rajz.uj(self, 3, func(r: Rajz):      # a telefon a kezében, rajta a kicsi
		var p := a.position + Vector2(-26, -66)
		Ragyogas.fenyfolt(r, p + Vector2(4, 7), 40, 40, Color(0.8, 0.9, 1.0, 0.3))
		r.p(p.x, p.y, 9, 15, Color("1e1a28"))
		r.p(p.x + 1, p.y + 1, 7, 12, Color("c4e4dc"))
		r.p(p.x + 2, p.y + 4, 5, 5, Color("e8b896"))
		r.p(p.x + 1, p.y + 9, 7, 4, Color("f6f0e0"))
		r.p(p.x + 3, p.y + 6, 1, 1, Color("4a2e2a"))
		r.p(p.x + 5, p.y + 6, 1, 1, Color("4a2e2a")))
	var mondta := ""
	for k in ["li_9", "li_10", "li_kati"]:
		if not await Nyel.fut(self, bluem, k, 3.6):
			mondta = k
			break
		await var_(0.3)
	var o := {"auto": 1.4, "vazlat": false}
	match mondta:
		"li_9":
			Beall.kati = 3
			await mond(a, "li_9v", o)
			tel.queue_free()
			allj(a)
			a.flip_h = false
			await var_(2.6)
		"li_10":
			Beall.kati = 1
			await mond(a, "li_10v", o)
			await var_(1.2)
			await mond(a, "li_10w", o)
			await var_(1.8)
		"li_kati":
			Beall.kati = 2
			await var_(0.9)
			await mond(a, "li_kv", o)
			await var_(2.4)      # nézi tovább a képet, és nem lapoz
		_:
			await mond(bluem, "li_cuki", o)
			await mond(a, "li_ugye", o)
	if is_instance_valid(tel):
		tel.queue_free()
	allj(a)
	setal(a, h, 14, false)
	a.z_index = 0
	create_tween().tween_property(a, "modulate", Color(0.55, 0.58, 0.74), 1.5)
	bluem.flip_h = true
	_apuka_ = false

var _hallani := true
func _beszelnek() -> void:
	await Beall.foszlany(self, "lift", -5.0)
	while _apuka_:      # amíg vele beszél, a többiek hallgatnak
		await get_tree().process_frame
	await var_(0.8)
	if _hallani:
		await Beall.foszlany(self, "koltozes", -6.0)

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
	await _bent()
	_beszelnek()
	_neszek()
	if Beall.illat >= 4:      # a teszterek: aki teheti, elhúzódik
		illatos(bluem, 1.9)
		for f in _emberek:
			if f != _emberek[4]:
				setal(f, f.position.x + (15.0 if f.position.x > bluem.position.x else -13.0), 12.0, false)
	await _helykereses(17.0)
	await _kicsi()
	await setal(_emberek[1], 164, 18)
	await var_(0.4)
	_emberek[2].flip_h = true
	create_tween().tween_property(self, "_goz_x", 12.0, 1.4)      # a gőz eléri Bluemet
	await var_(1.0)
	_apro()
	jelek.append(_doboz_hol - Vector2(0, 26))
	await _var_ra("sug_doboz", 45.0)      # van idő végighallgatni őket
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
	_hallani = false
	for p in get_children():
		if p is AudioStreamPlayer and p.is_in_group("foszlany"):
			create_tween().tween_property(p, "volume_db", -50.0, 1.4)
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
