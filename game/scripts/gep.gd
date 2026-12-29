extends Jelenet
# 3. fejezet: az otthoni gép (Virág, 2026-12-26). Egy holland testvérvárosból jött, használt. Bluem nem játszani szeret rajta,
# hanem rajzolgatni, és kipróbálni, melyik lemezen mi van. Hét lemez, a hollandját senki nem fordítja le.
# A ház bal alsó kapcsolójával bármikor vége; a sötét üvegben Bluem tükörképe marad.

const KEPER := Rect2(112, 10, 240, 150)
const RES := Vector2(212, 190)      # az első meghajtó rése
const CIMKE := ["SPEL 3", "boodschappen", "TOVENAAR", "tekenen", "NIET AANKOMEN!", "muziek", "?"]
const LISTA := ["melk", "kaas", "2 x drop", "batterijen", "bloemen voor mam"]
const DALLAM := [0, 4, 7, 4, 9, 7, 4, 2, 0, 4, 7, 12, 11, 7, 9, -1, 5, 9, 12, 9, 7, 4, 2, 4, 0, 2, 4, -1, 0, -1, -1, -1]
const ZOLD := Color("eef2ee")
const KEK := Color("2c5cb4")
const SAV := Color("2e1f4c")

var _lemezek: Texture2D = load("res://art/fejezet3/lemezek.png")
var _sel := 3
var _emel := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _bent := -1           # melyik lemez van a meghajtóban
var _be := 0.0            # a lemez útja a résig: 0 asztal, 1 bent
var _tolt := 0.0
var _fut := false         # fut a program
var _prog: Node2D
var _kep: Rajz
var _sorok: Array = []
var _irja := 0.0
var _pipa := [true, true, true, true, false]
var _pipasor := 4
var _hang := 0.0
var _hangi := -1
var _oszlop := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _beszelt := false      # a „?” lemez már találkozott Bluemmel
var _lepes := 0
var _nev := 0
var _ki := -1.0            # kikapcsolás óta
var _ido := 0.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet3/otthoni_gep.png"))
	_kep = Rajz.uj(self, -5, _kep_rajz)
	Rajz.uj(self, 2, _uveg_rajz)
	Rajz.uj(self, 3, _asztal_rajz)
	Beall.hatterhang("eso", -26.0)
	sugo("sug_gep")

func _unhandled_input(e: InputEvent) -> void:
	if bemenet.is_valid():      # épp a mondatát válogatja
		super._unhandled_input(e)
		return
	if _ki != -1.0:
		return
	var katt: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if _bent >= 0:
		if not _fut:
			return
		if e.is_action_pressed("megse") or (katt and Rect2(204, 182, 74, 18).has_point(e.position)):
			_kiad()
		elif _prog == null and (e.is_action_pressed("ok") or katt):
			_nyom()
		elif _bent == 1 and (e.is_action_pressed("fel") or e.is_action_pressed("le")):
			_pipasor = posmod(_pipasor + (1 if e.is_action_pressed("le") else -1), 5)
		elif _bent == 5:
			for i in 4:
				if e.is_action_pressed(["balra", "le", "jobbra", "fel"][i]):
					_szol([0, 4, 7, 12][i])
		return
	if e.is_action_pressed("jobbra") or e.is_action_pressed("le"):
		_valt(_sel + 1)
	elif e.is_action_pressed("balra") or e.is_action_pressed("fel"):
		_valt(_sel - 1)
	elif e.is_action_pressed("ok"):
		_dug()
	elif e is InputEventMouse:
		var m := _alatt(e.position)
		if m >= 0:
			_valt(m)
			if katt:
				_dug()

func _alatt(p: Vector2) -> int:
	if Rect2(88, 196, 34, 10).has_point(p):
		return 7
	for i in 7:
		if Rect2(_hely_x(i) - 3, 234, 42, 36).has_point(p):
			return i
	return -1

func _hely_x(i: int) -> float:
	return 62.0 + i * 42.0

func _valt(i: int) -> void:
	i = posmod(i, 8)
	if i != _sel:
		_sel = i
		Beall.hang("betu", -18.0, 0.9)

func _dug() -> void:
	if _sel == 7:
		_kikapcsol()
		return
	_bent = _sel
	_fut = false
	_tolt = 0.0
	sugo("")
	var tw := create_tween()
	tw.tween_property(self, "_be", 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	await tw.finished
	Beall.hang("kattan", -6.0, 0.9)
	await var_(0.25)
	Beall.hang("meghajto", -8.0)
	_tolt = 0.01
	await get_tree().create_timer(1.7, false).timeout
	if _bent == 0:      # ez nem indul el
		await get_tree().create_timer(0.4, false).timeout
		Beall.hang("meghajto", -8.0, 0.82)
		await get_tree().create_timer(1.6, false).timeout
		_tolt = -1.0
		Beall.hang("csippan", -12.0, 0.5)
		await var_(1.6)
		_kiad()
		return
	_tolt = 0.0
	_fut = true
	_irja = 0.0
	_lepes = 0
	_nev = 0
	match _bent:
		2:
			_prog = Varazslo.new()
			_prog.vege.connect(_kiad)
		3, 4:
			_prog = RajzProg.new()
			if _bent == 4:
				_prog.voor_papa()
			elif Beall.rajz.size() == RajzProg.W * RajzProg.H:
				_prog.kep = Beall.rajz.duplicate()
		5:
			_hang = 0.0
			_hangi = -1
		6:
			_sorok = ["HALLO BLUEM.", "IK WAS ER AL."] if _beszelt else ["HALLO.", "HOE HEET JE?"]
	if _prog:
		_prog.position = KEPER.position
		_prog.z_index = -4
		add_child(_prog)
	sugo("sug_rajz" if _bent in [3, 4] else "sug_var" if _bent == 2 else "sug_kiad")

func _kiad() -> void:
	if _bent < 0 or (not _fut and _tolt >= 0.0):
		return
	_fut = false
	_tolt = 0.0
	if _prog:
		if _bent == 3 and _prog.huzott > 0:
			Beall.rajz = _prog.kep.duplicate()
			_rajzolt = true
		_prog.queue_free()
		_prog = null
	sugo("")
	Beall.hang("kattan", -4.0, 1.2)
	var tw := create_tween()
	tw.tween_property(self, "_be", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
	await tw.finished
	_bent = -1
	if Beall.rajza == 0 and Beall.rajz.size() == RajzProg.W * RajzProg.H and _rajzolt:
		await _vendegek()
	sugo("sug_gep")

# Vendégek jöttek, és anyu kéri a rajzot (docs/sztori-a-kartyakbol.md: vendégek előtt rajzolnia kell, „milyen tehetséges a gyerek”).
# Mindkettőnek ára van: amit megmutat, az már az övék is, és rögtön kell a következő; amit megtart, arról senki nem tud.
var _rajzolt := false
func _vendegek() -> void:
	_ki = -2.0      # közben a géphez nem nyúl
	Beall.rajza = 1
	await var_(0.7)
	Beall.hang("ding", -14.0, 0.8)
	await var_(0.8)
	var ajto := {"hol": Vector2(420, 60), "auto": 1.6}
	await mond(null, "gp_a", ajto)
	var h := Node2D.new()
	h.position = Vector2(232, 176)
	add_child(h)
	var m: Array = await Mondat.fut(self, h, [["gp_e1", ["gp_v1", "gp_v2"]], ["gp_e2", ["gp_v3", "gp_v4"]]], 16.0)
	var megtart: bool = m.size() > 1 and m[1] != "gp_v1"
	if m.size() > 1:
		await mond_szoveg(h, Mondat.szoveg(m), {"auto": 1.2})
	else:      # nem jött ki belőle: sem az igen, sem a nem; anyu már viszi is
		if not m.is_empty():
			await mond_szoveg(h, Mondat.szoveg(m) + "...", {"auto": 0.5})
		await mond(null, "gp_fel", ajto)
		Beall.hang("nesz_papir", -12.0, 1.1)
	if megtart:
		Beall.rajza = 2
		await mond(null, "gp_jo", ajto)
		await var_(0.8)
	else:
		await mond(null, "gp_kep", ajto)
		await var_(1.1)
		await mond(null, "gp_meg", ajto)      # a másik felét már nem Bluemnek szánja
	h.queue_free()
	_ki = -1.0

# Space a szöveges lemezeken
func _nyom() -> void:
	match _bent:
		1:
			_pipa[_pipasor] = not _pipa[_pipasor]
			Beall.hang("csippan", -20.0, 1.2 if _pipa[_pipasor] else 0.9)
		5:
			_szol(9)
		6:
			if _irja < _hossz():
				return
			if _beszelt and _lepes == 0:
				return
			if _lepes == 0:
				_nev += 1
				Beall.hang("betu", -10.0, 1.1)
				if _nev >= 5:
					_lepes = 1
					_sorok = ["HALLO.", "HOE HEET JE?", "BLUEM", "", "DAG BLUEM.", "BEN JIJ ER MORGEN OOK?"]
					_irja = float("HALLO.HOE HEET JE?BLUEM".length())
			elif _lepes == 1:
				_lepes = 2
				_beszelt = true
				Beall.hang("betu", -10.0, 1.1)
				_irja = float(_hossz())
				_sorok += ["J", "", "TOT MORGEN."]

func _hossz() -> int:
	var n := 0
	for s in _sorok:
		n += (s as String).length()
	return n

func _szol(n: int) -> void:
	if n < 0:
		return
	_oszlop[n] = 1.0
	Beall.hang("ding", -16.0, 0.6 * pow(2.0, n / 12.0))

func _kikapcsol() -> void:
	_ki = 0.0
	sugo("")
	Beall.hang("kattan", -2.0, 0.6)
	await get_tree().create_timer(6.5, false).timeout
	vege.emit(null)

func _process(dt: float) -> void:
	super._process(dt)
	_ido += dt
	if _ki >= 0.0:
		_ki += dt
	for i in 7:
		_emel[i] = move_toward(_emel[i], 1.0 if i == _sel and _bent < 0 and _ki < 0.0 else 0.0, dt * 7.0)
	if _fut and _bent == 6:
		var e := int(_irja)
		_irja = minf(_irja + dt * 11.0, _hossz())
		if int(_irja) != e and int(_irja) % 2 == 0:
			Beall.hang("betu", -18.0, 0.7)
	if _fut and _bent == 5:
		_hang -= dt
		if _hang <= 0.0:
			_hang = 0.24
			_hangi = (_hangi + 1) % DALLAM.size()
			_szol(DALLAM[_hangi])
		for i in 13:
			_oszlop[i] = move_toward(_oszlop[i], 0.0, dt * 1.7)

# --- a képernyő ---
func _ir(r: Rajz, s: String, x: float, y: float, c := ZOLD, m := 1) -> void:
	Iras.rajzol(r, s, KEPER.position + Vector2(x, y), c, m)

# bekapcsoláskor és két lemez között: a gép címere, a két fele egymásba csúszik
func _cimer(r: Rajz) -> void:
	var x := KEPER.position.x
	var y := KEPER.position.y
	var u := clampf((_ido - 0.7) / 0.9, 0.0, 1.0)
	r.p(x + 34, y + 28, 172, 44, SAV)
	var w := Iras.szeles("KLOMP", 5)
	for fel in 2:
		var el := roundf((1.0 - u) * 70.0) * (1.0 if fel else -1.0)
		var o := Vector2(x + 120 - w / 2.0 + el, y + 33)
		var cx := 0
		for ch in "KLOMP":
			var b: Array = Betuk.betu(ch)
			for q in b[0]:
				if (int(q.y) % 2 == 0) == (fel == 0):
					var a := maxf(o.x + (cx + q.x) * 5.0, x + 34)
					var z := minf(o.x + (cx + q.x) * 5.0 + 5.0, x + 206)
					if z > a:
						r.p(a, o.y + q.y * 5.0, z - a, 5, ZOLD)
			cx += int(b[1]) + Betuk.KOZ
	if _ido > 1.9:
		_ir(r, "VIDEO RAM: 128 KBYTES", 50, 82)
	if _ido > 2.2:
		_ir(r, "USER  RAM: 128 KBYTES", 50, 93)
	if _ido > 2.7:
		_ir(r, "GEREED", 50, 116)
		if int(r.t * 2.0) % 2:
			r.p(x + 54 + Iras.szeles("GEREED"), y + 116, 5, 7, ZOLD)

func _kep_rajz(r: Rajz) -> void:
	if _ki >= 0.0:
		r.draw_rect(KEPER, Color("0f1019"))
		# a kép vonallá, aztán ponttá esik össze
		if _ki < 0.16:
			var h := 150.0 * (1.0 - _ki / 0.16) + 2.0
			r.p(112, 85.0 - h / 2.0, 240, h, Color("c4e8dc"))
		elif _ki < 0.4:
			var w := 240.0 * (1.0 - (_ki - 0.16) / 0.24) + 2.0
			r.p(232.0 - w / 2.0, 84, w, 2, Color("fffbe6"))
		elif _ki < 1.3:
			r.p(231, 84, 2, 2, Color(1.0, 0.98, 0.9, 1.3 - _ki))
		_tukorkep(r, smoothstep(1.2, 3.4, _ki))
		return
	r.draw_rect(KEPER, KEK if _bent != 2 or not _fut else Color("0d0b17"))
	if _bent < 0 or (_tolt == 0.0 and not _fut):
		_cimer(r)
		return
	if _tolt < 0.0:
		_ir(r, "KLOMP DISK", 10, 10)
		_ir(r, "LEESFOUT", 10, 38)
		return
	if not _fut:
		_ir(r, "KLOMP DISK", 10, 10)
		_ir(r, "LADEN" + ".".repeat(1 + int(r.t * 3.0) % 3), 10, 24)
		return
	match _bent:
		1:
			_ir(r, "BOODSCHAPPEN", 10, 10, Color("f6b85a"))
			for i in 5:
				var y := 32.0 + i * 18.0
				var o := KEPER.position + Vector2(14, y)
				r.p(o.x, o.y - 1, 9, 9, ZOLD)
				r.p(o.x + 1, o.y, 7, 7, KEK)
				if _pipa[i]:
					r.p(o.x + 2, o.y + 2, 5, 3, ZOLD)
				_ir(r, LISTA[i], 32, y, ZOLD if i != _pipasor else Color("f6d06a"))
		5:
			r.draw_rect(KEPER, Color("16122c"))
			for i in 13:
				var h := roundf(6.0 + float(_oszlop[i]) * 96.0)
				var c := Color.from_hsv(0.0, 0.0, 1.0)
				c = [Color("c23446"), Color("e08a2a"), Color("f6b85a"), Color("62a052"), Color("4aa4aa"), Color("4c7490"), Color("c85690")][i % 7]
				for k in int(h / 6.0):
					r.p(KEPER.position.x + 10 + i * 17, 148 - k * 6, 14, 4, c)
		6:
			var n := int(_irja)
			var y := 12.0
			for i in _sorok.size():
				var s: String = _sorok[i]
				if n <= 0 and s != "":
					break
				var sajat := s in ["BLUEM", "J"]
				_ir(r, s.substr(0, n), 10, y, Color("f6d06a") if sajat else ZOLD)
				n -= s.length()
				y += 14.0
			if _irja >= _hossz():
				var b := ""
				if _lepes == 0 and not _beszelt:
					b = "BLUEM".substr(0, _nev)
					_ir(r, b, 10, y, Color("f6b85a"))
				if int(r.t * 2.0) % 2 and _lepes < 2:
					r.p(KEPER.position.x + 11 + Iras.szeles(b), KEPER.position.y + y, 5, 7, ZOLD)

# a sötét üvegben: ő maga, háttal a szobának; arca nincs
func _tukorkep(r: Rajz, a: float) -> void:
	if a <= 0.0:
		return
	var l := roundf(sin(r.t * 1.4))
	var v := func(p: Array, c: Color) -> void:
		var q := PackedVector2Array()
		for i in range(0, p.size(), 2):
			q.append(Vector2(232 + p[i], p[i + 1] + (l if p[i + 1] < 158 else 0.0)))
		Kocka.sokszog(r, q, Color(c, a))
	# közel ül: a válla a kép alján széles, a haja a vállára hull
	v.call([-58, 160, -54, 144, -40, 134, -14, 126, 14, 126, 40, 134, 54, 144, 58, 160], Color("1d2a30"))
	v.call([-26, 152, -27, 112, -24, 84, -15, 70, -4, 65, 6, 65, 17, 71, 25, 86, 27, 114, 24, 150, 16, 158, 10, 140, -11, 142, -17, 156], Color("3a3428"))
	v.call([-7, 112, 7, 112, 9, 130, 0, 138, -9, 130], Color("3a2a2a"))
	v.call([-15, 96, -14, 82, 14, 82, 15, 96, 13, 108, 6, 119, 0, 121, -6, 119, -13, 108], Color("4e3c38"))
	v.call([-16, 98, -17, 82, -6, 70, 6, 70, 17, 82, 16, 98, 12, 84, 2, 77, -8, 86], Color("443c2c"))
	v.call([-26, 142, -27, 112, -24, 86, -15, 71, -11, 70, -20, 90, -22, 116, -21, 146], Color("5a4e34"))
	v.call([-54, 146, -40, 135, -28, 131, -28, 134, -40, 139, -52, 150], Color("33444a"))
	r.p(124, 30, 9, 5, Color(1.0, 0.86, 0.56, 0.28 * a))
	r.p(126, 35, 6, 2, Color(1.0, 0.86, 0.56, 0.16 * a))

func _uveg_rajz(r: Rajz) -> void:
	var k := Color("131624")
	for i in 5:
		var w: int = [8, 5, 3, 2, 1][i]
		for sx in [112.0, 352.0 - w]:
			r.p(sx, 10 + i, w, 1, k)
			r.p(sx, 159 - i, w, 1, k)
	if _ki < 0.0:
		for i in 37:
			r.draw_rect(Rect2(112, 13 + i * 4, 240, 1), Color(0.0, 0.0, 0.05, 0.12))
	for i in 12:
		r.p(124 + i, 46 - i * 2, 3, 2, Color(0.85, 0.92, 1.0, 0.07))

# --- az asztal: lemezek, meghajtó, kapcsoló ---
func _asztal_rajz(r: Rajz) -> void:
	for i in 7:
		var h := Vector2(_hely_x(i), 236.0 + (i * 5) % 4 - roundf(_emel[i] * 6.0))
		if i == _bent:
			if _be >= 1.0:
				continue
			# alulról tolja be: ami már a résben van, az nem látszik
			var p := h.lerp(RES + Vector2(12, 0), minf(1.0, _be * 1.6)).round()
			var be := roundf(37.0 * clampf((_be - 0.62) / 0.38, 0.0, 1.0))
			r.draw_texture_rect_region(_lemezek, Rect2(p.x, p.y, 36, 38.0 - be), Rect2(i * 36, be, 36, 38.0 - be))
			continue
		r.p(h.x + 36, h.y + 6, 2, 34, Color(0.1, 0.05, 0.05, 0.45))
		r.draw_texture_rect_region(_lemezek, Rect2(h, Vector2(36, 38)), Rect2(i * 36, 0, 36, 38))
	if _bent < 0 and _sel < 7 and _ki < 0.0:
		var s: String = CIMKE[_sel]
		if s != "?":
			var w := Iras.szeles(s) + 8
			Szocetli.rajzol(r, Rect2(clampf(_hely_x(_sel) + 18.0 - w / 2.0, 62.0, 470.0 - w), 215, w, 13), s, _emel[_sel])
	# a meghajtó lámpája és a benne lévő lemez széle
	var olvas := _tolt > 0.0 and int(r.t * 11.0) % 3 != 0
	if olvas or (_fut and int(r.t * 0.7) % 4 == 0):
		r.p(212, 193, 4, 2, Color("8ed06a"))
		r.p(211, 192, 6, 4, Color(0.5, 1.0, 0.5, 0.2))
	if _bent >= 0 and _be >= 1.0:
		r.p(225, 189, 36, 2, [Color("2f5677"), Color("4a4452"), Color("7a2652"), Color("2c6638"), Color("a8202e"), Color("e08a2a"), Color("45303e")][_bent])
	if _ki >= 0.0:
		r.p(341, 172, 5, 2, Color("1f3a28"))
	elif _sel == 7 and _bent < 0:
		var k := Color("fff4c4")
		for q in [Vector2(91, 197), Vector2(109, 197), Vector2(91, 204), Vector2(109, 204)]:
			r.p(q.x, q.y, 3, 1, k)
			r.p(q.x if q.x < 100 else q.x + 2, q.y if q.y < 200 else q.y - 2, 1, 3, k)

# itt a súgó soronként, jobbra lent, hogy a lemezek szabadon maradjanak
func _sugo_rajz() -> void:
	if _sugo_szoveg == "" or _sugo_a <= 0.0:
		return
	var s := _sugo_szoveg.split("    ", false)
	for i in s.size():
		Iras.sugosor(_sugo, s[i], 472, 255 - (s.size() - 1 - i) * 15, _sugo_a)

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if bemenet.is_valid():
		return false
	if _ki == -1.0:
		if _bent >= 0:
			_kiad()
		else:
			_sel = 7
			_dug()
	return true
