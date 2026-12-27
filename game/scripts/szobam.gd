class_name Szobam
extends Jelenet
# Bluem szobája az emeleten (Virág, 2026-12-26): bezárkózva titkos gondolatok, de a többiek azt szeretik, ha nyitva az ajtó.
# Csukott ajtónál a gondolat megnő a falon; nyitottnál nem jön. Mindig benyit valaki, és nyitva hagyja. Bluem előbb hallja a
# lépteket, és látja a lábakat az ajtó alatt: ha időben abbahagyja, nem kérdeznek semmit. Szöveg nem magyarázza.

const TALP := 122.0
const LAP := [2, 4, 3]                 # napló: a város; magnó: az utca; ablak: a tengerkert
const HONNAN := [Vector2(46, 92), Vector2(154, 76), Vector2(108, 50)]
const HOL := [46.0, 152.0, 108.0]
const JON := [9.5, 8.0, 7.0, 6.5]      # ennyivel a becsukás után érkeznek
const KIK := [["anyu", "szob_v1"], ["papa_nyar", "szob_v2"], ["apu_nyar", "szob_v3"], ["anyu", "szob_v4"], ["nagyi_nyar", "szob_v5"]]

var ejjel := false                     # próbához: az estétől
var _bl: AnimatedSprite2D
var _tex: Texture2D = load("res://art/haz/szobam.png")
var _alom: Sprite2D
var _arny: AnimatedSprite2D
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
var _fedo: ColorRect
var _ej: ColorRect
var _eleg := false
signal _elbujt

func _ready() -> void:
	super._ready()
	for d in [[0, -10], [1, -4]]:
		var s := hatter(_tex, 1, d[1])
		s.region_enabled = true
		s.region_rect = Rect2(d[0] * 240, 0, 240, 135)
	_alom = hatter(_tex, 1, -9)
	_alom.region_enabled = true
	_alom.region_rect = Rect2(480, 0, 240, 108)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/gondolat.gdshader")
	_alom.material = m
	Rajz.uj(self, -8, _alom_rajz)
	_arny = AnimatedSprite2D.new()     # az árnyéka, amilyennek képzeli
	_arny.sprite_frames = load(ALAK.felnott[0])
	_arny.animation = "walk"
	_arny.scale = Vector2(1.5, 1.5)
	_arny.offset = Vector2(0, -29)
	_arny.modulate = Color(0.0, 0.0, 0.0, 0.0)
	_arny.z_index = -7
	add_child(_arny)
	Rajz.uj(self, -6, _ajto_rajz)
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
	var tw := create_tween()
	tw.tween_property(_fedo, "color:a", 1.0 if be else 0.0, t)
	await tw.finished

func _menet() -> void:
	if not ejjel:
		targy(196, 226, _ajtonal, Rect2(194, 32, 36, 78), Vector2(200, 72))
		helyek[-1].fo = true
		targy(28, 64, _ir.bind(0), Rect2(8, 74, 76, 44), Vector2(46, 94))
		targy(92, 124, _ir.bind(2), Rect2(86, 20, 44, 52), Vector2(108, 34))
		targy(138, 170, _ir.bind(1), Rect2(140, 64, 44, 24), Vector2(154, 68))
		for h in helyek:
			h.fo = true
		await _sotet(false, 1.0)
		await setal(_bl, 176, 34)
		iranyit(_bl, 20, 222, 44)
		sugo("sug_szobam")
		get_tree().create_timer(75.0, false).timeout.connect(func(): _eleg = true)      # akkor is este lesz, ha csak az ajtót csukogatja (Virág, 2026-12-27: „ne ejtsen foglyul”)
		while not _eleg or _latogat or _gond >= 0:
			await get_tree().process_frame
		while _latogat or _gond >= 0:
			await get_tree().process_frame
		elenged()
		sugo("")
		await _sotet(true, 1.2)
	# este: az ajtó nyitva, a folyosóról besüt a fény
	helyek.clear()
	_ajtocel = 0.0
	_ajto = 0.0
	_ej.color.a = 0.66
	_lampa = 1.0
	_bl.position = Vector2(150, TALP)
	targy(28, 70, func(): _elbujt.emit(), Rect2(8, 74, 76, 44), Vector2(46, 94))
	helyek[-1].fo = true
	get_tree().create_timer(40.0, false).timeout.connect(func(): if not _paplan: _elbujt.emit())
	await _sotet(false, 1.2)
	await _szol("anyu", "szob_ej", 1.6)
	iranyit(_bl, 20, 222, 40)
	sugo("sug_szobam")
	await _elbujt
	elenged()
	sugo("")
	_bl.visible = false
	_paplan = true
	Beall.hang("lepes", -18.0, 0.7)
	await var_(1.2)
	for i in 2:
		await _kis_alom(i, 2.4)
		if i == 1:      # valaki elmegy az ajtó előtt, megáll, továbbmegy
			var a := figura("anyu", 236, 107, true)
			a.z_index = -9
			a.modulate = Color(0.12, 0.1, 0.2)
			await setal(a, 211, 24)
			await get_tree().create_timer(1.8, false).timeout
			await setal(a, 184, 24)
			a.queue_free()
			await var_(1.0)
	await _sotet(true, 1.6)
	Beall.hatterhang("", 0, true)
	await _becs()
	await _tini()
	vege.emit(true)

func _kis_alom(i: int, t: float) -> void:
	_alom.region_rect.position.x = LAP[i] * 240
	_alom.material.set_shader_parameter("innen", Vector2(54, 84))
	_gond = -1
	var tw := create_tween()
	tw.tween_method(func(v): _alom.material.set_shader_parameter("be", v), 0.0, 0.36, 1.2)
	tw.tween_interval(t)
	tw.tween_method(func(v): _alom.material.set_shader_parameter("be", v), 0.36, 0.0, 0.25)
	_lampa = 2.0
	await tw.finished
	_lampa = 1.0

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
	_abba()
	_ajtocel = 0.0
	_ajto = 0.6
	Beall.hang("kattan", -10.0, 0.7)
	_vendeg = figura(k[0], 211, 107, true)
	_vendeg.z_index = -9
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
	if _kesz_.max() or _hanyadik >= 3:      # egy végiggondolt gondolat elég, és nélküle is este lesz
		_eleg = true

func _mondja(f: Node2D, kulcs: String) -> void:
	await mond(f, kulcs, {"auto": 1.2})

func _szol(_ki: String, kulcs: String, auto: float) -> void:
	await mond(null, kulcs, {"hol": Vector2(422, 80), "auto": auto})

# --- a gondolatok ---
func _ir(i: int) -> void:
	if _latogat:
		return
	_gond = i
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

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_ajto = move_toward(_ajto, _ajtocel, dt * 3.2)
	if _becsben:
		_k.position.x = lerpf(_k.position.x, clampf(_bl.position.x, 120.0, 360.0), minf(1.0, dt * 3.0))
	if _resz_tini:
		return
	if _paplan or ejjel or _ej.color.a > 0.0:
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
					_kesz_[i] = true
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
				r.p(x + k * 19, 80, 18, 8, Color("f6b85a") * Color(1, 1, 1, a))
				for q in 4:
					r.p(x + k * 19 + 2 + q * 4, 81, 3, 3, Color("fff0b8") * Color(1, 1, 1, a))
		3:      # buborékok
			for i in 9:
				var y := 100.0 - fposmod(_t * (9.0 + i) + i * 23.0, 100.0)
				r.p(18 + i * 25 + sin(_t + i) * 3.0, y, 2, 2, Color(0.78, 0.95, 0.9, a * 0.8))

func _ajto_rajz(r: Rajz) -> void:
	# a tok és a folyosó a gondolat elé kerül; a látogató e mögött áll
	if _vendeg == null:
		r.draw_texture_rect_region(_tex, Rect2(192, 30, 38, 78), Rect2(192, 30, 38, 78))
	else:
		r.draw_texture_rect_region(_tex, Rect2(192, 30, 4, 78), Rect2(192, 30, 4, 78))
		r.draw_texture_rect_region(_tex, Rect2(226, 30, 4, 78), Rect2(226, 30, 4, 78))
		r.draw_texture_rect_region(_tex, Rect2(192, 30, 38, 4), Rect2(192, 30, 38, 4))
	var w := roundf(lerpf(4.0, 30.0, _ajto))
	var x := 226.0 - w      # jobbra nyílik
	r.p(x, 34, w, 73, Color("ece6da"))
	r.p(x, 34, 1, 73, Color("c8c0b4"))
	if w > 12:
		for y in [40, 74]:
			r.p(x + 4, y, w - 8, 26, Color("d4ccc0"))
			r.p(x + 5, y + 1, w - 9, 25, Color("e2dace"))
	r.p(x + 2, 70, 2, 3, Color("c8a05a"))
	if _ajto > 0.95:      # fény az ajtó alatt, és aki épp odaért
		r.p(196, 106, 30, 2, Color("f6d890"))
		var hatra: float = JON[mini(_hanyadik, JON.size() - 1)] - _csukva
		if hatra < 2.2:
			var lx: float = lerpf(207.0, 192.0, clampf((hatra - 0.6) / 1.6, 0.0, 1.0))
			for q in [0, 7]:
				if lx + q >= 196:
					r.p(lx + q, 106, 5, 2, Color("3a2420"))

func _elol_rajz(r: Rajz) -> void:
	if _becsben:
		return
	if _alma:
		r.p(166, 80, 5, 4, Color("c23446"))
		r.p(167, 79, 3, 1, Color("c23446"))
		r.p(168, 78, 1, 1, Color("4a2e1e"))
		r.p(167, 80, 1, 1, Color("f0a0a0"))
	if _ul_ and _gond == 0:      # a füzet az ölében
		r.p(54, 100, 10, 2, Color("fffbe8"))
		r.p(54, 102, 10, 1, Color("a8386e"))
		r.p(60 + sin(_t * 9.0) * 2.0, 97, 1, 4, Color("26406a"))
	if _paplan:
		for d in [[30, 92, 42, 14], [35, 88, 32, 5], [41, 85, 20, 4]]:
			r.p(d[0], d[1], d[2], d[3], Color("c23446"))
		r.p(41, 85, 20, 1, Color("dc5868"))
		r.p(35, 88, 6, 1, Color("dc5868"))
		for x in [38, 52, 62]:
			r.p(x, 95, 5, 5, Color("f6eeb0"))

func _feny_rajz(r: Rajz) -> void:
	if _becsben or _lampa <= 0.0:
		return
	r.draw_colored_polygon(PackedVector2Array([Vector2(196, 107), Vector2(226, 107), Vector2(206, 135), Vector2(128, 135)]), Color(1.0, 0.86, 0.5, 0.2))
	r.draw_texture_rect_region(_tex, Rect2(196, 34, 26, 73), Rect2(196, 34, 26, 73), Color(1, 1, 1, 0.0 if _paplan and _van_valaki() else 0.75))
	if _lampa > 1.5:      # zseblámpa a paplan alatt
		var f := 0.9 + 0.1 * sin(_t * 5.0)
		for d in [[36, 91, 30, 13, 0.3], [40, 88, 22, 14, 0.35], [45, 90, 12, 10, 0.4]]:
			r.p(d[0], d[1], d[2], d[3], Color(1.0, 0.78, 0.4, d[4] * f))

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
	var jarok := []
	for i in 6:
		jarok.append([30.0 + i * 84, (6.0 + i % 3 * 2) * (1.0 if i % 2 else -1.0), ["3a2f52", "4a2f46", "2f3a56"][i % 3]])
	Rajz.uj(g, 1, func(r: Rajz):
		for q in jarok:      # járókelők, párban és egyedül: csak a foltjuk
			q[0] = fposmod(q[0] + q[1] * r.dt + 20.0, 520.0) - 20.0
			var c := Color(q[2])
			var l := 1.0 if fposmod(r.t * 2.2 + q[0], 1.0) < 0.5 else 0.0
			var x := roundf(q[0])
			r.p(x - 2, 88, 5, 5, c)
			r.p(x - 3, 93, 7, 11, c)
			r.p(x - 4, 97, 9, 7, c)
			r.p(x - 3 + l, 104, 2, 5, c)
			r.p(x + 2 - l, 104, 2, 5, c)
			r.p(x - 2 + (4 if q[1] > 0 else 0), 88, 1, 15, Color("f6b85a", 0.7))
		for i in 34:      # égők a fán: lent halványan, a csillag után alulról fölfelé kigyúlnak
			var y := 88.0 - i * 2.1
			var k := 3.0 + fposmod(y - 22.0, 17.0) * 0.5 + (y - 22.0) * 0.23
			var x := 270.0 + sin(i * 2.4) * k
			var be: bool = _csillag == 2 and _fut_ > i / 34.0
			var c: Color = [Color("ffdc8a"), Color("f0a8c4"), Color("94d2c8"), Color("ff9a5a")][i % 4]
			if be:
				Ragyogas.fenyfolt(r, Vector2(x, y), 14, 14, Color(c, 0.28 + 0.1 * sin(r.t * 2.0 + i)))
			r.p(x, y, 2, 2, c if be else Color(c, 0.35))
		if _csillag == 2:
			Ragyogas.fenyfolt(r, Vector2(270, 60), 190, 170, Color(1.0, 0.8, 0.45, 0.3 * _fut_)))
	Rajz.uj(g, 6, func(r: Rajz):
		var a := 0.42 + 0.08 * sin(r.t * 1.6)
		Ragyogas.fenyfolt(r, _csh, 46, 46, Color(1.0, 0.78, 0.4, a))
		if _csillag == 1:      # körbeveszi, amerre megy
			Ragyogas.fenyfolt(r, _bl.position - Vector2(0, 22), 84, 92, Color(1.0, 0.76, 0.42, a * 0.7))
			for i in 4:
				Ragyogas.csillan(r, _bl.position + Vector2(cos(r.t * 1.1 + i * 1.57) * 20.0, -24 + sin(r.t * 1.1 + i * 1.57) * 17.0), fposmod(r.t * 0.6 + i * 0.25, 1.0), Color("fff0c0"), 2)
		for q in [[0, -4, 1, 9], [-1, -2, 3, 5], [-4, -1, 9, 2], [-3, 1, 7, 1], [-3, 2, 2, 2], [2, 2, 2, 2]]:
			r.p(_csh.x + q[0], _csh.y + q[1], q[2], q[3], Color("e0a05a"))
		r.p(_csh.x - 1, _csh.y - 1, 2, 2, Color("fffbef"))
		for i in 60:      # hó
			var m := 1.0 + i % 3 * 0.5
			r.p(fposmod(i * 47.3 + sin(r.t * 0.7 + i) * 8.0, 480.0), fposmod(i * 31.7 + r.t * 9.0 * m, 138.0) - 3.0, 2 if i % 9 == 0 else 1, 2 if i % 9 == 0 else 1, Color(1, 1, 1, 0.5 + 0.15 * (i % 3))))
	_becsben = true
	helyek.clear()
	_bl.visible = true
	_bl.z_index = 25
	_bl.position = Vector2(24, 126)
	_bl.flip_h = false
	_k.position.x = 120.0
	var z := Beall.zene(self, "stille", -12.0, true)
	await _sotet(false, 1.8)
	await setal(_bl, 54, 30)
	iranyit(_bl, 16, 440, 42)
	sugo("sug_szobam")
	targy(92, 130, func():
		if _csillag == 0:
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
	get_tree().create_timer(45.0, false).timeout.connect(func(): _reggel.emit())
	_fara()
	await _reggel
	_fut_ = maxf(_fut_, 0.01)
	elenged()
	sugo("")
	await _sotet(true, 1.6)
	z.queue_free()
	_becsben = false
	g.queue_free()

func _fara() -> void:
	while _becsben and _csillag < 2:
		await get_tree().process_frame
		if _csillag == 1:
			var cel := _bl.position + Vector2(0, -58.0 + sin(_t * 2.0) * 2.0)
			_csh = _csh.lerp(cel, 0.08)
			if _bl.position.x > 226.0 and _bl.position.x < 320.0:
				var h := _csh
				for i in 90:
					_csh = h.lerp(CSUCS, smoothstep(0.0, 1.0, i / 89.0)) + Vector2(sin(i * 0.07) * 14.0 * (1.0 - i / 89.0), 0)
					await get_tree().process_frame
				_csillag = 2
				Beall.hang("ding", -12.0, 1.3)
				await create_tween().tween_property(self, "_fut_", 1.0, 3.2).finished
				await var_(3.2)
				_reggel.emit()

# --- reggel: tizennégy éves. Minden más lett, és semmi sem menő (Virág, 2026-12-27). ---
var _resz_tini := false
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
	_bl.z_index = 2
	await _sotet(false, 1.4)
	await setal(_bl, 84, 30)
	iranyit(_bl, 20, 222, 42)
	sugo("sug_szobam")
	targy(196, 226, func(): _reggel.emit(), Rect2(194, 32, 36, 78), Vector2(200, 72))
	helyek[-1].fo = true
	targy(52, 84, _puszi, Rect2(50, 61, 29, 33), Vector2(64, 66))
	targy(138, 172, _hangol, Rect2(140, 64, 44, 24), Vector2(154, 68))
	helyek[-1].fo = true
	targy(94, 122, _tukorhoz, Rect2(86, 20, 44, 52), Vector2(108, 34))
	helyek[-1].fo = true
	targy(174, 194, _tancol, Rect2(139, 14, 48, 47), Vector2(164, 18))
	helyek[-1].fo = true
	await _reggel
	elenged()
	sugo("")
	_ajtocel = 0.0
	Beall.hang("kattan", -10.0, 0.7)
	await var_(0.5)
	await setal(_bl, 214, 40)
	await _sotet(true, 1.0)

# a szőke az ágy fölött: körülnéz, odahajol, és persze benyitnak
var _volt_puszi := false
func _puszi() -> void:
	_bl.flip_h = false
	await var_(0.4)
	_bl.flip_h = true
	await var_(0.5)
	_bl.play("nyul")
	await var_(0.8)
	if _volt_puszi:
		allj(_bl)
		return
	_volt_puszi = true
	_ajtocel = 0.0
	Beall.hang("kattan", -8.0, 0.8)
	_vendeg = figura("anyu", 211, 107, true)
	_vendeg.z_index = -9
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

func _tukorhoz() -> void:
	sugo("")
	_tukor_ = TiniTukor.new()
	ui.add_child(_tukor_)
	_jz.visible = false
	await _tukor_.vege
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
			r.draw_texture_rect_region(poszter, Rect2(141 + roundf(e.x), 20 + maxf(0.0, roundf(e.y)), 44, 33 - absf(roundf(e.y))), Rect2(141, 20 - minf(0.0, roundf(e.y)), 44, 33 - absf(roundf(e.y))))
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
		_vendeg = figura("anyu", 211, 107, true)
		_vendeg.z_index = -9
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
