extends Jelenet
# 3. fejezet: vendégségben a fiús háznál (Virág, 2026-12-26: „Én is játszhattam”, „de persze a játékhoz béna voltam”).
# Három gyerek hátulról a tévé előtt. A kis játék (KisJatek) tényleg játszható. A nagyobbik fiú megmutatja, elrontja,
# átadja a kart. Az utolsó pályához ketten kellenek. Hazafelé a kis figura a kocsi ablakában fut tovább.

const KEPER := Vector2(160, 34)
const HELY := [Vector2(106, 166), Vector2(190, 166), Vector2(281, 166)]      # nagyobbik fiú, Bluem, kisebbik fiú
const FEJEK := [Vector2(156, 184), Vector2(240, 192), Vector2(331, 199)]
const ELRONT := ["vd_majdnem", "vd_ott", "vd_hamar", "vd_nezd", "vd_jaj"]

var gyorsan := false      # próbához: az utolsó pálya
var vissza := false       # próbához: a hazaút
var _j: KisJatek
var _gyerekek: Texture2D = load("res://art/fejezet3/fiuk_hatulrol.png")
var _dol := [0.0, 0.0, 0.0]
var _ugr := [0.0, 0.0, 0.0]
var _halalok := 0
var _ossz := 0
var _szol := false
var _add := false          # elkérik a kart
var _valasz: Array = []
var _sel := 0
var _rect: Array = []
var _be := 0.0
signal _dontott(i)
var _anyu: AnimatedSprite2D
var _fedo: ColorRect
var _ut: Node2D
# a hazaút
var _tav := 0.0
var _sebes := 58.0
var _fut_y := 0.0
var _fut_vy := 0.0
var _fut_x := 236.0
var _fut_all := false
var _hazak: Array = []

func _ready() -> void:
	super._ready()
	anyuzaj("anyu_szoba", -24.0)
	hatter(load("res://art/fejezet3/fius_szoba.png"))
	Ablak.uj(self, [Rect2(356, 37, 9, 31), Rect2(367, 37, 20, 31), Rect2(356, 70, 9, 33), Rect2(367, 70, 20, 33)], [{"mi": "macska", "ido": 12.0, "y": 103.0, "c": "0a0c15"}, {"mi": "szem", "ido": 7.0, "x": 372.0, "y": 97.0}], -9, 8.0)
	_j = KisJatek.new()
	_j.position = KEPER
	_j.z_index = -8
	add_child(_j)
	_j.meghalt.connect(_elrontotta)
	Rajz.uj(self, -7, _uveg_rajz)
	Rajz.uj(self, 5, _gyerek_rajz)
	Rajz.uj(self, -9, _arnyak_rajz)
	var v := Node2D.new()
	v.draw.connect(_valasz_rajz.bind(v))
	v.z_index = 40
	ui.add_child(v)
	set_meta("valasz", v)
	_fedo = ColorRect.new()
	_fedo.color = Color(0.03, 0.03, 0.05, 0.0)
	_fedo.size = Vector2(480, 270)
	_fedo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fedo.z_index = 45
	ui.add_child(_fedo)
	Beall.hatterhang("zsongas", -24.0)
	_menet()

func _menet() -> void:
	if vissza:
		await _hazafele()
		vege.emit(null)
		return
	_j.tolt(2 if gyorsan else 0)
	_j.megy = true
	if not gyorsan:
		# a fiú megmutatja
		_j.megy = false
		await var_(0.8)
		await _mondja(0, "vd_igy", 0.5)
		_j.bemutat = true
		_j.megy = true
		await _j.meghalt
		_j.bemutat = false
		_j.irany = 0.0
		await _mondja(0, "vd_direkt", 0.8)
		await _mondja(0, "vd_mostte", 0.6)
		await _palya()
		if _ossz == 0:
			await _mondja(2, "vd_elsore", 0.7)
			await _mondja(0, "vd_mazli", 0.8)
		else:
			await _mondja(2, "vd_atment", 0.8)
		_j.tolt(1)
		await _mondja(0, "vd_recseg", 0.7)
		await _palya()
		await _mondja(0, "vd_eddig", 0.7)
		await _mondja(2, "vd_deen", 0.5)
		await _mondja(0, "vd_nemis", 0.2)
		await _mondja(2, "vd_deis", 0.2)
		await _mondja(0, "vd_nemis", 0.2)
	_j.tolt(2)
	_j.megy = true
	await _anyu_jon()
	await _mondja(0, "vd_masik", 0.8)
	await _palya()
	_ugralnak()
	await _mondja(2, "vd_megvan", 1.0)
	await mond(_anyu, "vd_menjunk", {"auto": 1.0})
	await _mondja(2, "vd_maskor", 1.0)
	await _tw_fedo(1.0, 0.8)
	await _hazafele()
	vege.emit(null)

var _atadja := false
func _palya() -> void:
	_halalok = 0
	_j.irany = 0.0
	_j._volt_ugras = true      # a beszédet léptető gomb ne ugorjon rögtön
	_j.iranyit = true
	sugo("sug_kis")
	var allapot := {"kesz": false}
	var figy := func(): allapot.kesz = true
	_j.kesz.connect(figy, CONNECT_ONE_SHOT)
	var var_ta := 0.0
	_atadja = false
	while not allapot.kesz:
		await get_tree().process_frame
		if _atadja:
			_atadja = false
			_j.iranyit = false
			_j.irany = 0.0
			await _tw_j(1.0)
			_j.kesz.disconnect(figy)
			break
		if _halalok > 0 or _ossz > 0:
			sugo("") if _sugo_kulcs != "" and _j.x > 30.0 else null
		if _add:
			_add = false
			_j.iranyit = false
			_j.irany = 0.0
			await _mondja(0, "vd_addide", 0.4)
			var v: int = await _kerdez(["vd_megegy", "vd_tessek"])
			if v == 1:
				await _tw_j(1.0)
				await var_(0.5)
				_j.kesz.disconnect(figy)
				await _mondja(0, "vd_igykell", 0.7)
				break
			await mond_itt(1, "vd_megegy", 0.4)
			_j._volt_ugras = true
			_j.iranyit = true
		# az utolsó pályán a kisfiú ott marad a rács mögött
		if _j.palya == 2 and _j.tars_all > var_ta + 5.0 and not _szol:
			var_ta = _j.tars_all + 7.0
			_beszol(2, "vd_esen")
	_j.iranyit = false
	_j.irany = 0.0
	sugo("")
	await var_(0.4)

func _tw_j(a: float) -> void:
	var tw := create_tween()
	tw.tween_property(_j, "fekete", a, 0.35)
	await tw.finished

func _elrontotta() -> void:
	if not _j.iranyit:
		return
	_halalok += 1
	_ossz += 1
	if _halalok % 5 == 0:
		_add = true
	elif _halalok % 5 != 4:
		_beszol(0 if _ossz % 3 != 2 else 2, ELRONT[(_ossz - 1) % ELRONT.size()])

# beszól, de a játék közben megy tovább
func _beszol(ki: int, k: String) -> void:
	if _szol:
		return
	_szol = true
	await mond_itt(ki, k, 0.7)
	_szol = false

func _mondja(ki: int, k: String, tart: float) -> void:
	while _szol:
		await get_tree().process_frame
	await mond_itt(ki, k, tart)

func mond_itt(ki: int, k: String, tart: float) -> void:
	create_tween().tween_method(func(a): _ugr[ki] = sin(a * PI) * 2.0, 0.0, 1.0, 0.25)
	await mond(null, k, {"hol": FEJEK[ki], "auto": tart})

func _anyu_jon() -> void:
	_anyu = figura("anyu_nagy", 452.0, 200.0, true)
	_anyu.z_index = 2
	_anyu.modulate = Color(0.8, 0.72, 0.76, 0.0)
	create_tween().tween_property(_anyu, "modulate:a", 1.0, 0.25)
	await setal(_anyu, 411.0, 30.0)
	await mond(_anyu, "vd_indulunk", {"auto": 1.0})
	var v: int = await _kerdez(["vd_meg", "vd_megyek", "vd_csend"])
	if v == 0:
		await mond_itt(1, "vd_meg", 0.6)
	else:
		if v == 1:
			await mond_itt(1, "vd_megyek", 0.6)
		await _mondja(2, "vd_ketten", 0.9)
	await mond(_anyu, "vd_utolso", {"auto": 1.0})

func _ugralnak() -> void:
	for n in 3:
		for i in 3:
			create_tween().tween_method(func(a): _ugr[i] = sin(a * PI) * 6.0, 0.0, 1.0, 0.26 + i * 0.03)
		await var_(0.34)

func _tw_fedo(a: float, t: float) -> void:
	if t <= 2.0:
		await Beall.takar(_fedo, a > 0.5)
		return
	var tw := create_tween()
	tw.tween_property(_fedo, "color:a", a, t)
	await tw.finished

# --- választás ---
func _kerdez(k: Array) -> int:
	while _szol:
		await get_tree().process_frame
	_valasz = k
	_sel = 0
	_be = 0.0
	sugo("sug_mozi")
	var i: int = await _dontott
	_valasz = []
	sugo("")
	Beall.hang("kattan", -16.0, 1.4)
	return i

func _unhandled_input(e: InputEvent) -> void:
	super._unhandled_input(e)
	var n := _valasz.size()
	if n == 0 or _be < 0.6:
		return
	if e.is_action_pressed("fel") or e.is_action_pressed("balra"):
		_sel = (_sel - 1 + n) % n
	elif e.is_action_pressed("le") or e.is_action_pressed("jobbra"):
		_sel = (_sel + 1) % n
	elif e.is_action_pressed("ok"):
		_dontott.emit(_sel)
	elif e is InputEventMouse:
		for i in _rect.size():
			if _rect[i].grow(2).has_point(e.position):
				_sel = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_dontott.emit(i)
					return

func _valasz_rajz(v: Node2D) -> void:
	_rect.clear()
	for i in _valasz.size():
		var t := Beall.t(_valasz[i])
		var w := Iras.szeles(t) + 8
		var r := Rect2(240.0 - w / 2.0, 146.0 + i * 16.0, w, 13)
		_rect.append(r)
		Szocetli.rajzol(v, r, t, _be, Color("fffaf0") if i == _sel else Color("ece5d3"))
		if i == _sel:
			v.draw_rect(Rect2(r.position - Vector2(5, 0), Vector2(3, 13)), Color(Color("e08a2a"), _be))

func _process(dt: float) -> void:
	super._process(dt)
	_be = move_toward(_be, 1.0, dt * 4.0)
	get_meta("valasz").queue_redraw()
	# aki játszik, az vele dől; Bluem jobban, mint kellene
	var b := 0.0
	if _j.iranyit:
		b = _j.irany * 1.0
		if _j.foldon > 4:
			_ugr[1] = lerpf(_ugr[1], 4.0, minf(1.0, dt * 14.0))
		else:
			_ugr[1] = lerpf(_ugr[1], 0.0, minf(1.0, dt * 10.0))
	_dol[1] = lerpf(_dol[1], b, minf(1.0, dt * 6.0))
	_dol[0] = lerpf(_dol[0], 0.5 if _j.bemutat else (0.22 if _j.iranyit and _j.palya < 2 else 0.0), minf(1.0, dt * 3.0))
	_dol[2] = lerpf(_dol[2], _j.tars.get("nez", 0.0) * 0.5 if _j.iranyit and _j.tars.get("lep", 0.0) > 0.0 else (-0.25 if _j.iranyit else 0.0), minf(1.0, dt * 4.0))

# --- rétegek ---
func _gyerek_rajz(r: Rajz) -> void:
	if _ut:
		return
	var c := Color(0.93, 0.93, 0.98) if int(r.t * 9.0) % 7 else Color(0.88, 0.9, 0.98)
	for i in 3:
		var h: Vector2 = HELY[i]
		var lel := sin(r.t * (1.5 + i * 0.13) + i) * 0.5 + 0.5
		for s in 22:      # öt soros csíkok: a feneke marad, a feje dől
			var fent := 1.0 - s / 21.0
			var le := mini(6, 110 - (s + 1) * 5)      # átfed a következőre, így mozgás közben sincs rés
			var dx := roundf(_dol[i] * 9.0 * fent * fent)
			var dy := roundf((_ugr[i] + lel) * minf(1.0, fent * 1.6)) if s < 19 else 0.0
			r.draw_texture_rect_region(_gyerekek, Rect2(h.x + dx, h.y + s * 5 - dy, 100, 5 + le), Rect2(i * 100, s * 5, 100, 5 + le), c)

# az üveg csillanása és a sarkok gömbölyítése
func _uveg_rajz(r: Rajz) -> void:
	if _ut:
		return
	var k := Color("131624")
	for i in 4:
		var w: int = [6, 3, 2, 1][i]
		for sx in [160.0, 320.0 - w]:
			r.p(sx, 34 + i, w, 1, k)
			r.p(sx, 137 - i, w, 1, k)
	for i in 9:
		r.p(171 + i, 58 - i * 2, 2, 2, Color(0.8, 0.9, 1.0, 0.1))
		r.p(177 + i, 58 - i * 2, 1, 2, Color(0.8, 0.9, 1.0, 0.07))

# a felnőttek árnyéka a folyosó falán: beszélgetnek
func _arnyak_rajz(r: Rajz) -> void:
	if _ut:
		return
	var c := Color(0.23, 0.13, 0.09, 0.3)
	for i in 2:
		var x := (414.0 if i == 0 else 448.0) + roundf(sin(r.t * (0.5 + i * 0.2)) * 2.0)
		var y := 104.0 + i * 5.0 + roundf(sin(r.t * 1.3 + i * 2.0))
		Kocka.sokszog(r, PackedVector2Array([Vector2(x - 6, y), Vector2(x - 4, y - 8), Vector2(x + 4, y - 8), Vector2(x + 6, y), Vector2(x + 4, y + 7), Vector2(x + 9, y + 12), Vector2(x + 11, 150), Vector2(maxf(407.0, x - 12), 150), Vector2(maxf(407.0, x - 9), y + 12), Vector2(x - 4, y + 7)]), c)

# --- hazafelé ---
func _hazafele() -> void:
	_j.megy = false
	_j.visible = false
	if _anyu:
		_anyu.visible = false
	Beall.hatterhang("motor", -20.0)
	var g := RandomNumberGenerator.new()
	g.seed = 7
	var x := 0.0
	while x < 1500.0:
		var w := float(g.randi_range(23, 38) * 2)
		_hazak.append({"x": x, "w": w, "e": float(g.randi_range(120, 134)), "m": float(g.randi_range(9, 15) * 2), "a": g.randi() % 4, "k": g.randf() < 0.6})
		x += w + g.randi_range(7, 14) * 2
	_ut = Node2D.new()
	_ut.z_index = 20
	add_child(_ut)
	Rajz.uj(_ut, 0, _taj_rajz)
	var k := Sprite2D.new()
	k.texture = load("res://art/auto/oldalablak.png")
	k.centered = false
	k.modulate = Color(0.62, 0.62, 0.8)
	_ut.add_child(k)
	_fut_y = _magas(_fut_x)
	bemenet = func(_e): pass
	await _tw_fedo(0.0, 0.9)
	await get_tree().create_timer(24.0, false).timeout
	# a falu vége: megáll, integet, a kocsi elviszi mellőle az ablakot
	_fut_all = true
	await get_tree().create_timer(6.0, false).timeout
	await _tw_fedo(1.0, 1.0)

func _magas(px: float) -> float:
	var w := px + _tav
	for h in _hazak:
		if w >= h.x and w < h.x + h.w:
			var f: float = 1.0 - absf((w - h.x) / h.w * 2.0 - 1.0)
			return h.e - minf(f * h.m * 1.25, h.m)
	return 156.0

# kétszeres képpont, mint az oldalablak
func _k(r: Rajz, x: float, y: float, w: float, h: float, c: Color) -> void:
	r.draw_rect(Rect2(roundf(x / 2.0) * 2.0, roundf(y / 2.0) * 2.0, maxf(2.0, roundf(w / 2.0) * 2.0), maxf(2.0, roundf(h / 2.0) * 2.0)), c)

func _taj_rajz(r: Rajz) -> void:
	var dt := minf(r.dt, 0.05)
	_tav += _sebes * dt
	_k(r, 36, 24, 412, 176, Color("161b30"))
	# ég: nagy, lapos foltok
	for i in 5:
		var fx := fposmod(i * 131.0 - _tav * 0.03, 620.0) - 130.0
		var fy := 40.0 + (i * 23) % 48
		_k(r, fx, fy, 104, 5, Color("222a45"))
		_k(r, fx + 14, fy - 4, 58, 4, Color("222a45"))
		_k(r, fx - 22, fy + 5, 88, 4, Color("1c2239"))
	for i in 9:
		_k(r, 60 + (i * 47) % 370, 36 + (i * 31) % 52, 1, 1, Color("8594af"))
	# távoli dombok
	for i in 104:
		var x := 36.0 + i * 4
		var q := x + _tav * 0.12
		var m := roundf((sin(q * 0.013) * 9.0 + sin(q * 0.031 + 1.0) * 5.0) / 2.0) * 2.0
		_k(r, x, 122 - m, 4, 78, Color("1f2741"))
	_k(r, 36, 156, 412, 44, Color("0f1220"))
	for h in _hazak:
		var x: float = roundf((h.x - _tav) / 2.0) * 2.0
		if x > 450.0 or x + h.w < 34.0:
			continue
		# tető két képpontos lépcsőkkel, fal, ablak
		for s in int(h.w / 2.0):
			var u: float = 1.0 - absf((s * 2.0 + 1.0) / h.w * 2.0 - 1.0)
			var t: float = roundf((h.e - minf(u * h.m * 1.25, h.m)) / 2.0) * 2.0
			_k(r, x + s * 2, t, 2, 158.0 - t, Color("0f1220"))
			_k(r, x + s * 2, t, 2, 2, Color("2b3352"))
		if h.k:
			_k(r, x + h.w * 0.7, h.e - h.m - 4.0, 5, 12, Color("0f1220"))
		if h.a < 2:
			_k(r, x + h.w * 0.3, h.e + 8, 8, 10, Color("e0a04a"))
			_k(r, x + h.w * 0.3 + 3, h.e + 8, 1, 10, Color("0f1220"))
		elif h.a == 2:      # itt tévéznek
			_k(r, x + h.w * 0.4, h.e + 9, 10, 8, Color("4c7490") if int(r.t * 5.0) % 3 else Color("6cbcb8"))
	_futo(r, dt)
	# lámpák közel: elhúznak az ablak előtt
	for i in 14:
		var x := i * 170.0 + 90.0 - _tav * 1.5
		if x > 30.0 and x < 450.0:
			_k(r, x, 66, 3, 134, Color("090b14"))
			_k(r, x - 16, 66, 19, 3, Color("090b14"))
			_k(r, x - 17, 69, 9, 2, Color("ffd890"))
			for n in 7:
				_k(r, x - 18 - n * 2, 72 + n * 4, 11 + n * 4, 3, Color(1.0, 0.82, 0.5, 0.09 - n * 0.011))
	_k(r, 36, 184, 412, 16, Color("090b14"))

# a kis figura a tetőkön: magától fut, Space-re ugrik; ha nem ugrik, felmászik
func _futo(r: Rajz, dt: float) -> void:
	if _fut_all:
		_fut_x -= _sebes * dt
	var t := _magas(_fut_x + 3.0)
	_fut_vy += 330.0 * dt
	_fut_y += _fut_vy * dt
	var lent := false
	if _fut_y >= t:
		if _fut_y - t > 9.0 and _fut_vy >= 0.0:      # falnak futott: fölugrik
			_fut_vy = -sqrt(2.0 * 330.0 * (_fut_y - t + 8.0))
			_fut_y -= 1.0
		elif _fut_vy >= 0.0:
			_fut_y = t
			_fut_vy = 0.0
			lent = true
	if lent and not _fut_all and (Input.is_action_pressed("ok") or Input.is_action_pressed("fel") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		_fut_vy = -128.0
		Beall.hang("betu", -16.0, 1.8)
	var c := Color("f4e6b8")
	r.draw_set_transform(Vector2(0, 0))
	KisJatek.alak(r, _fut_x / 2.0, _fut_y / 2.0 - 6.0, 1.0, 0.0 if _fut_all else _tav / 6.0 + 0.01, not lent and not _fut_all, c)
	if _fut_all:
		r.p(floorf(_fut_x / 2.0) * 2.0 + 6.0, floorf(_fut_y / 2.0) * 2.0 - (12.0 if int(r.t * 4.0) % 2 else 10.0), 2, 4, c)

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if _j.iranyit and _valasz.is_empty():      # visszaadja a gépet
		_atadja = true
		return true
	return false
