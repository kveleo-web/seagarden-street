extends "res://scripts/lakas.gd"
# A hétfők köre otthon (Virág, 2026-12-28). Reggel: a szekrényből kiveszi, melyik Bluem lesz aznap. Este: a telefonján ott a következő holmi;
# megrendeli vagy leteszi. Hogy melyik a jó, azt semmi nem mondja. Itt senki nem szól közbe.
# vege: reggel amit fölvett; este „rendel”, „letesz”.

var reggel := true
var visel := "zold"
var _valasztott := false
var _lap := {}              # a nyitott választék: {mit: "ruha"/"tel", be, sel}
var _felvillan := 0.0
var _megjon := ""            # amit este megrendelt
signal _dont(i: int)

func _ready() -> void:
	if not reggel:
		visel = Beall.kor.get("visel", "zold")
	super._ready()
	var fent := Rajz.uj(ui, 5, _lap_rajz)
	fent.z_index = 5
	# minden rendelés dobozai: hétről hétre kevesebb a hely
	Rajz.uj(self, 3, func(r: Rajz):
		for i in mini(Beall.kor.get("doboz", 0), 6):
			var h: Vector2 = [Vector2(110, 240), Vector2(262, 240), Vector2(110, 222), Vector2(428, 240), Vector2(262, 222), Vector2(112, 206)][i]
			r.draw_texture_rect_region(T, Rect2(h - Vector2(20, 40), Vector2(40, 40)), Rect2([0, 40, 0, 40, 80, 40][i], 0, 40, 40)))

func _este() -> bool:
	return not reggel

func _olt() -> void:
	var a := bluem.animation
	bluem.sprite_frames = Ruha.frames(ALAK[("bluem_f%d" % Beall.fules) if _fules else "felnott"][0], visel)
	bluem.play(a)

func _fuleset_vesz() -> void:
	super._fuleset_vesz()
	_olt()

func _futas() -> void:
	if reggel:
		bluem = figura("felnott", 122, 240, true)
		bluem.z_index = 2
		Beall.hang("csippan", -14.0, 0.8)
		create_tween().tween_property(self, "_sotet", 0.0, 1.4)
		await var_(0.9)
		_szintre(0)
		sugo("")
		return
	_ajto = 1.0
	bluem = figura("felnott", 311, 238)
	bluem.z_index = 2
	_olt()
	await var_(0.5)
	Beall.hang("dobban", -16.0, 1.1)
	create_tween().tween_property(bluem, "position:y", 240.0, 0.4)
	create_tween().tween_property(self, "_sotet", 0.0, 0.4)
	await var_(0.6)
	_ajto = 0.0
	Beall.hang("kattan", -12.0, 1.2)
	_szintre(0)
	sugo("sug_letra")
	_felvillan = 1.0

func _helyek() -> void:
	super._helyek()
	if reggel and _szint == 0:
		targy(60, 88, _szekreny, Rect2(64, 152, 18, 88), Vector2(73, 156))
		helyek[-1]["fo"] = not _valasztott
		targy(302, 322, _indul, Rect2(296, 146, 30, 94), Vector2(311, 150))
		helyek[-1]["fo"] = _valasztott
	helyek = helyek.filter(func(h): return not h.fn in ([_bejarat, _lefekszik] if reggel else [_bejarat]))

# az esti fény csak este ül a lakásra
func _estifeny() -> void:
	if not reggel:
		super()

# --- reggel ---
func _van() -> Array:
	return ["zold"] + (Beall.kor.get("van", []) as Array)

func _szekreny() -> void:
	if not reggel:
		await super._szekreny()
		return
	bluem.flip_h = true
	bluem.play("nyul")
	Beall.hang("dobban", -18.0, 1.3)
	await var_(0.3)
	var v := _van()
	var i := await _kerdez("ruha", v.size(), maxi(0, v.find(visel)), "sug_ruha")
	if i >= 0:
		visel = v[i]
		_valasztott = true
		Beall.hang("nesz_dzseki1", -8.0)
		if visel == "parfum":
			Mutatvany.szor(self, 3, 26, Rect2(bluem.position.x - 6, 196, 12, 8), Vector2(-14, 14), Vector2(-10, 4), 6.0, 1.6, [Color("ffb4a0"), Color("f6b85a"), Color("c8a0dc")])
	allj(bluem)
	_olt()
	_helyek()

func _indul() -> void:
	if not _valasztott:      # felöltözve indul
		await setal(bluem, 78, 60)
		await _szekreny()
		return
	elenged()
	helyek.clear()
	sugo("")
	if _fules:
		_fuleset_vesz()
	await setal(bluem, 311, 60)
	Beall.hang("kattan", -12.0, 0.8)
	_ajto = 1.0
	await var_(0.4)
	if visel == "csizma":
		for i in 3:
			Beall.hang("koppan", -10.0 - i * 4.0, 1.2)
			await var_(0.26)
	vege.emit(visel)

# --- este ---
var _dontott := ""
func _kanape() -> void:
	if _dontott == "" and not reggel:
		await _telefonos()
	else:
		await super._kanape()

func _lefekszik() -> void:
	if _dontott == "":
		await _telefonos()
	jatekos = null
	helyek.clear()
	sugo("")
	if _dontott == "letesz" and Beall.rajza == 2:      # a telefon helyett a régi rajza alá áll le
		await _rajzhoz()
	await super._lefekszik()

func _kovetkezo() -> String:
	for k in Ruha.SOR:
		if not k in Beall.kor.get("van", []):
			return k
	return "parfum"

func _nyilt() -> bool:      # van-e bárki vagy bármi, amibe kapaszkodhat
	return Beall.zsolti or Beall.kati == 2 or Beall.kathe

func _telefonos() -> void:
	bluem.play("nyul")
	bluem.frame = 6
	bluem.pause()
	Beall.hang("ertesites", -12.0)
	var i := await _kerdez("tel", 1, 0, "sug_kosar")
	if i < 0:      # leteszi; a kijelző még egyszer felvillan
		Beall.hang("koppan", -16.0, 0.8)
		allj(bluem)
		await var_(2.2)
		Beall.hang("ertesites", -9.0)
		_felvillan = 1.0
		await var_(0.8)
		bluem.play("nyul")
		bluem.frame = 6
		bluem.pause()
		i = await _kerdez("tel", 1, 0, "sug_kosar")
	allj(bluem)
	if i >= 0:
		_dontott = "rendel"
		_megjon = _kovetkezo()
		Beall.hang("ertesites", -14.0, 1.2)
		Menekules.indul(self, {"kabat": "part", "csizma": "csillag", "parfum": "viz"}[_kovetkezo()], 6.0)
		await get_tree().create_timer(6.4, false).timeout
	else:
		_dontott = "letesz"
		Beall.hang("koppan", -14.0, 0.7)
		_tel_lent = bluem.position + Vector2(8, 0)
		await var_(0.8)

var _tel_lent := Vector2.ZERO
func _rajzhoz() -> void:
	if _szint == 2:
		var p := PackedVector2Array()
		for i in 25:
			p.append(LAB[2].lerp(LAB[3], i / 24.0))
		await setal(bluem, LAB[3].x, 60)
		utvonal(bluem, p)
		await setal(bluem, LAB[2].x, 40)
		bluem.remove_meta("ut")
		bluem.position.y = TALP[0]
		_szint = 0
	await setal(bluem, 252, 40)
	await _rajzat()
	await var_(1.6)
	await setal(bluem, LAB[2].x, 50)
	var q := PackedVector2Array()
	for i in 25:
		q.append(LAB[2].lerp(LAB[3], i / 24.0))
	utvonal(bluem, q)
	await setal(bluem, LAB[3].x, 40)
	bluem.remove_meta("ut")
	bluem.position.y = TALP[2]
	_szint = 2

# --- választék: a szekrény rúdja vagy a telefon ---
func _hely_k(i: int, n: int) -> float:
	return 240.0 + (i - (n - 1) / 2.0) * 58.0

func _kerdez(mit: String, n: int, sel: int, kulcs: String) -> int:
	_foglalt = true
	_lap = {"mit": mit, "n": n, "sel": sel, "be": 0.0, "el": false}
	sugo(kulcs)
	bemenet = _lapon
	var i: int = await _dont
	bemenet = Callable()
	_lap.el = true
	sugo("")
	return i

func _lapon(e: InputEvent) -> void:
	if _lap.be < 0.6:
		return
	var n: int = _lap.n
	if e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		if n > 1:
			_lap.sel = posmod(_lap.sel + (1 if e.is_action_pressed("jobbra") else -1), n)
			Beall.hang("nesz_dzseki2", -18.0, 1.3)
	elif e.is_action_pressed("ok"):
		_dont.emit(_lap.sel)
	elif e.is_action_pressed("megse") or e.is_action_pressed("vissza"):
		_dont.emit(-1)
	elif e is InputEventMouseMotion:
		for i in n:
			if absf(e.position.x - _hely_k(i, n)) < 27.0 and _lap.mit == "ruha":
				_lap.sel = i
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if _lap.mit == "tel":
			_dont.emit(0 if Rect2(192, 34, 96, 176).has_point(e.position) else -1)
		else:
			for i in n:
				if absf(e.position.x - _hely_k(i, n)) < 27.0 and e.position.y > 60.0 and e.position.y < 190.0:
					_dont.emit(i)
					return
			_dont.emit(-1)

func _lap_rajz(r: Rajz) -> void:
	if _lap.is_empty():
		return
	_lap.be = move_toward(_lap.be, 0.0 if _lap.el else 1.0, r.dt * 3.5)
	var b: float = _lap.be
	if b <= 0.0:
		return
	r.draw_rect(Rect2(0, 0, 480, 246), Color(0.05, 0.03, 0.08, 0.62 * b))
	var le := roundf((1.0 - b) * (1.0 - b) * 200.0)
	if _lap.mit == "ruha":
		var v := _van()
		r.p(110, 76 - le, 260, 3, Color("6e4a30"))
		r.p(110, 76 - le, 260, 1, Color("a8744a"))
		for i in v.size():
			var x := _hely_k(i, v.size())
			var s: bool = i == _lap.sel
			if s:
				Ragyogas.fenyfolt(r, Vector2(x, 110 - le), 90, 110, Color(1.0, 0.84, 0.56, 0.4 * b))
			r.draw_set_transform(Vector2(x, 78 - le + (3 if s else 0)), 0.0, Vector2.ONE)
			if v[i] in ["csizma", "parfum"]:      # kis polcon, két szíjon
				var le2 := 50 if v[i] == "csizma" else 53
				for sx in [-18, 17]:
					r.p(sx, 0, 1, le2, Color("6e4a30"))
				r.p(-20, le2, 40, 3, Color("6e4a30"))
				r.p(-20, le2, 40, 1, Color("a8744a"))
			Ruha.rajz(r, v[i], 0, 0)
			r.draw_set_transform(Vector2.ZERO)
		return
	# a telefon, nagyban
	var o := Vector2(240, 36 + le)
	Ragyogas.fenyfolt(r, o + Vector2(0, 84), 260, 260, Color(0.7, 0.85, 1.0, 0.3 * b))
	r.p(o.x - 46, o.y + 2, 92, 170, Color("16121a"))
	r.p(o.x - 44, o.y, 88, 174, Color("16121a"))
	r.p(o.x - 44, o.y, 88, 1, Color("52628a"))
	r.p(o.x - 41, o.y + 8, 82, 156, Color("f1ead9"))
	r.p(o.x - 41, o.y + 8, 82, 92, Color("d9c6b0"))
	r.p(o.x - 41, o.y + 84, 82, 16, Color("c4ac92"))
	r.p(o.x - 8, o.y + 3, 16, 2, Color("38333f"))
	r.draw_set_transform(o + Vector2(0, 26), 0.0, Vector2.ONE)
	Ruha.rajz(r, _kovetkezo(), 0, 0)
	r.draw_set_transform(Vector2.ZERO)
	var ar: String = Ruha.AR[_kovetkezo()] + " Ft"
	Iras.rajzol(r, ar, o + Vector2(-roundf(Iras.szeles(ar) / 2.0), 106), Color("2a2430"))
	r.p(o.x - 32, o.y + 126, 64, 22, Color("c8742a"))
	r.p(o.x - 32, o.y + 126, 64, 1, Color("e9b858"))
	r.p(o.x - 32, o.y + 147, 64, 1, Color("8a4a1c"))
	r.minta(["#..........", "##.........", ".#########.", ".########..", "..#######..", "..######...", "..#######..", "..........", "..##..##..."], o + Vector2(-5, 132), {"#": Color("fff4dc")})

func _tel_rajz(r: Rajz) -> void:
	super._tel_rajz(r)
	if _tel_lent != Vector2.ZERO:      # kijelzővel lefelé
		r.p(_tel_lent.x, _tel_lent.y - 2, 9, 2, Color("16121a"))
		r.p(_tel_lent.x, _tel_lent.y - 2, 9, 1, Color("38333f"))

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func _magacel() -> Dictionary:
	if not reggel:
		return super._magacel()
	return _keres_hely("_maszik") if _szint > 0 else _keres_hely("_indul" if _valasztott else "_szekreny")

# Nyitott szekrénynél fölveszi, ami épp elöl van; a telefont magától leteszi, nem rendel (különben a kör sosem érne véget).
func magatol() -> bool:
	if bemenet == _lapon and _lap.get("be", 0.0) >= 0.6:
		_dont.emit(-1 if _lap.mit == "tel" else _lap.sel)
		return true
	return super.magatol()
