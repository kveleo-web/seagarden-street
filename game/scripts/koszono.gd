class_name Koszono
extends Node2D
# A demó záró képeslapja (Virág, 2026-12-28): köszönet kézírással, alatta a Huntázia Parkplacc első refrénje, ahogy szól.
# A zene a refrén előtt úszik be, és megy tovább a számmal; a toll az énekkel együtt ír (IDO, a szavak idejéből).
# Utána lefut Virág saját mondata arról, hogy a játék AI-jal készült, végül fölötte a kilépő: vissza a főcímhez, vagy újra a képeslap.
# Ferdén fekszik az asztalon, a játékos forgatja oda-vissza. Képek: tools/koszono.py
signal vege
var folytathato := false      # a demó határán innen egyenesen tovább lehet menni
var tovabb := false      # ezt választotta
const ELOL = preload("res://art/cim/koszono_elol.png")
const HATUL = preload("res://art/cim/koszono_hatul.png")
const TOLL = preload("res://art/cim/koszono_toll.png")
const INNEN := 61.0      # itt lép be a számba; a refrén 72,1-nél kezdődik
const IDO := [      # [a sor első tollvonása (tools/koszono.py írja ki), mettől, meddig, hossza]
	[0, 4.0, 5.0, 168.0], [168, 5.2, 7.9, 521.0], [689, 8.1, 10.4, 482.0],
	[1171, 11.1, 12.7, 470.0], [1641, 12.7, 14.6, 322.0], [1963, 14.8, 16.1, 521.0], [2484, 16.4, 18.0, 456.0], [2940, 18.1, 19.3, 485.0], [3425, 19.4, 24.0, 454.0], [3879, 26.4, 27.7, 311.0],
	[4190, 35.4, 36.4, 250.0], [4440, 39.5, 40.4, 265.0]]
const LAPSEB := 21.0
var _t := 0.0
var _zene := AudioStreamPlayer.new()
var _px: Array = []      # [mikor, hely], idő szerint
var _n := 0
var _kep: Image
var _tinta: ImageTexture
var _kesz_t := 0.0
var _f := 0.0      # 0: a képes oldala, 1: a kézírásos
var _cel := 0.0
var _latta := false
var _zar := false
var _kell := 0.0      # eddigre van kint a refrén; onnantól lehet továbbmenni
var _mod := 0      # 0 képeslap, 1 fut a nyilatkozat, 2 kilépő
var _fedo := 0.0
var _gorget := 0.0
var _gomb := 0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_kep = Image.create(HATUL.get_width(), HATUL.get_height(), false, Image.FORMAT_RGBA8)
	var k := TOLL.get_image()
	var mind := []
	for y in k.get_height():
		for x in k.get_width():
			var c := k.get_pixel(x, y)
			if c.a > 0.5:
				var s := c.r8 * 256 + c.g8
				mind.append([s, c.b8, Vector2i(x, y)])
	for q in mind:
		var i := 0
		while i < IDO.size() - 1 and IDO[i + 1][0] <= q[0]:
			i += 1
		var z: Array = IDO[i]      # [toll sorszáma, kezdet, vég, a sor hossza]
		_px.append([lerpf(z[1], z[2], float(q[0] - z[0]) / z[3]), q[2]])
		if q[1] == 2:
			_kell = maxf(_kell, _px[-1][0])
	_px.sort_custom(func(a, b): return a[0] < b[0])
	_tinta = ImageTexture.create_from_image(_kep)
	_zene.stream = load("res://hang/parkplacc.ogg")
	_zene.volume_db = -36.0
	add_child(_zene)
	_zene.play(INNEN)
	create_tween().tween_property(_zene, "volume_db", -3.0, 6.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _process(dt: float) -> void:
	_t += dt
	_f = move_toward(_f, _cel, dt / 0.55)
	var volt := _n
	while _n < _px.size() and _px[_n][0] <= _t:
		_kep.set_pixelv(_px[_n][1], Color("263060"))
		_n += 1
	if _n != volt:
		_tinta.update(_kep)
	if _t >= _kell and _latta:
		_kesz_t += dt
	_fedo = move_toward(_fedo, 0.0 if _mod == 0 else 1.0, dt / 0.8)
	if _mod == 1 and _fedo >= 1.0:
		_gorget += dt * LAPSEB * (6.0 if Input.is_action_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else 1.0)
		if _gorget > 290.0 + _sorok().size() * 17.0:
			_mod = 2
			_gomb = 0
	queue_redraw()

func _fordit() -> void:
	if _f != _cel:
		return
	_cel = 1.0 - _cel
	_latta = true
	Beall.hang("nesz_papir", -18.0, 0.9 + 0.12 * _cel)

func _unhandled_input(e: InputEvent) -> void:
	var kat := e as InputEventMouseButton
	var egerrel: bool = kat != null and kat.pressed and kat.button_index == MOUSE_BUTTON_LEFT
	if _zar or _t < 1.2 or _mod == 1:
		return
	if _mod == 2:
		if e is InputEventMouse:
			for i in _gombok().size():
				if _gombhely(i).grow(4).has_point(e.position):
					_gomb = i
					if egerrel:
						_valaszt()
		elif e.is_action_pressed("balra") or e.is_action_pressed("jobbra") or e.is_action_pressed("fel") or e.is_action_pressed("le"):
			_gomb = posmod(_gomb + (-1 if e.is_action_pressed("balra") or e.is_action_pressed("fel") else 1), _gombok().size())
			Beall.hang("kattan", -20.0)
		elif e.is_action_pressed("ok"):
			_valaszt()
		return
	if egerrel and _kesz_t > 0.4 and Iras.sugo_talal(Beall.sugo("sug_kplapv"), 474.0, 255.0, e.position) == KEY_SPACE:
		_tovabb()
	elif egerrel or e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		_fordit()
	elif e.is_action_pressed("ok"):
		if not _latta:
			_fordit()
		elif _kesz_t > 0.4:
			_tovabb()
		else:      # aki siet, annak rögtön ott van az egész
			_t = maxf(_t, 60.0)

func _tovabb() -> void:
	_gomb = 0
	_mod = 2 if _gorget > 0.0 else 1      # a nyilatkozat egyszer fut le
	create_tween().tween_property(_zene, "volume_db", -10.0, 1.5)

func _valaszt() -> void:
	Beall.hang("kattan", -14.0)
	var mit: String = _gombok()[_gomb]
	if mit == "ko_lap":
		_mod = 0
		create_tween().tween_property(_zene, "volume_db", -3.0, 1.5)
		return
	_zar = true
	tovabb = mit == "ko_tov"
	create_tween().tween_property(_zene, "volume_db", -50.0, 1.1).set_ease(Tween.EASE_IN)
	vege.emit()

func _sorok() -> PackedStringArray:
	return Beall.t("ko_ai").split("|")

func _gombhely(i: int) -> Rect2:
	var x := 0
	var hol := []
	for k in _gombok():
		var w: int = Iras.szeles(Beall.t(k)) + 24
		hol.append(Rect2(x, 206, w, 22))
		x += w + 14
	var r: Rect2 = hol[i]
	r.position.x += 240 - (x - 14) / 2
	return r

func _gombok() -> Array:
	return ["ko_tov", "ko_lap", "ko_fo"] if folytathato else ["ko_fo", "ko_lap"]

func _fedolap() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.05, 0.035, 0.06, 0.95 * _fedo))
	if _mod == 1:
		var s := _sorok()
		for i in s.size():
			var y := roundf(282.0 + i * 17.0 - _gorget)
			if s[i] != "" and y > -14.0 and y < 280.0:
				var a := clampf(minf(y - 6.0, 256.0 - y) / 34.0, 0.0, 1.0)
				Iras.rajzol(self, s[i], Vector2(240 - Iras.szeles(s[i]) / 2, y), Color(0.925, 0.87, 0.74, a))
	elif _mod == 2:
		if Beall.rajz.size() == RajzProg.W * RajzProg.H:      # amit a játékos az otthoni gépen rajzolt
			draw_rect(Rect2(182, 16, 116, 68), Color("38333f"))
			for y in RajzProg.H:
				for x in RajzProg.W:
					draw_rect(Rect2(184 + x * 2, 18 + y * 2, 2, 2), RajzProg.SZINEK[Beall.rajz[y * RajzProg.W + x]])
		draw_texture_rect_region(Ceger.KEP, Rect2(240 - Ceger.KEP.get_width() / 2, 74, Ceger.KEP.get_width(), Ceger.H), Rect2(0, Ceger.H, Ceger.KEP.get_width(), Ceger.H))
		var v := Beall.t("vege2" if folytathato else "vege1")
		Iras.rajzol(self, v, Vector2(240 - Iras.szeles(v) / 2, 158), Color("a8a090"))
		for i in _gombok().size():
			var r := _gombhely(i)
			var be := i == _gomb
			draw_rect(r.grow(1), Color("0d0a10"))
			draw_rect(r, Color("5a4a5e") if be else Color("332b3c"))
			draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), Color("8a7a90") if be else Color("4c4256"))
			Iras.rajzol(self, Beall.t(_gombok()[i]), r.position + Vector2(12, 7), Color("fff0d0") if be else Color("a8a090"))

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color("2a1c1a"))
	for i in 5:      # sötét asztallap
		draw_rect(Rect2(0, 8 + i * 58, 480, 1), Color("1c1214"))
		draw_rect(Rect2(0, 9 + i * 58, 480, 1), Color("38261f"))
		draw_rect(Rect2((i * 173 + 40) % 440, 30 + i * 58, 60, 1), Color("241817"))
		draw_rect(Rect2((i * 97 + 210) % 400, 46 + i * 58, 90, 1), Color("241817"))
	var sx := maxf(0.02, absf(cos(_f * PI)))
	var emel := sin(_f * PI)      # fordítás közben fölemeli: az árnyék távolabb esik
	draw_set_transform(Vector2(240.0 * (1.0 - sx), 0), 0.0, Vector2(sx, 1))
	draw_texture(HATUL, Vector2(4 + 5 * emel, 5 + 5 * emel).round(), Color(0.05, 0.02, 0.04, 0.55 - 0.2 * emel))
	var fel := Vector2(0, -roundf(3.0 * emel))
	draw_texture(ELOL if _f < 0.5 else HATUL, fel)
	if _f >= 0.5:
		draw_texture(_tinta, fel)
	draw_set_transform(Vector2.ZERO)
	if _fedo > 0.0:
		_fedolap()
	elif _t > 2.5:
		Iras.sugosor(self, Beall.sugo("sug_kplapv" if _kesz_t > 0.4 else "sug_kplap"), 474.0, 255.0, clampf(_t - 2.5, 0.0, 1.0))
