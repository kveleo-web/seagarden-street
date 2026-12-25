extends Jelenet
# Intermezzo: a badacsonyi halasbódé, 1987. Bluem négyéves. Nagyi kis falatokat szed ki a halból, hogy ne legyen
# benne szálka; a szemből sütő napban mindenki sötét alak, fénycsíkkal a szélén (Virág, 2026-12-25). Anyu és apu közben arról vitatkoznak, ki építsen ma homokvárat Bluemmel.
# Falatonként sűrűsödik a vita, apu árnyéka démonná nő, a falatok visszaszorítják. Ha a hal, az uborka és a hab is megvolt,
# elönti a képet a nap. Senki nem magyaráz meg semmit.

const FALAT := [Vector2(180, 145), Vector2(254, 110), Vector2(208, 92), Vector2(233, 143), Vector2(156, 106)]
const HELY := Vector2(240, 300)        # Bluem szája felé, a kép alja alatt
var bluem: AnimatedSprite2D
var halrol := false       # a liftből jön: a hal közelképével indul, vágás nélkül
var nagyi: AnimatedSprite2D
var papa: AnimatedSprite2D
var anyu: AnimatedSprite2D
var apu: AnimatedSprite2D
var _este: CanvasModulate
var _viz: Node2D
var _kozel: Node2D
var _t := 0.0
var _hal: Texture2D = load("res://art/intermezzo/hal_papiron.png")
var _falat := Vector2.ZERO
var _van := false
var _para: ShaderMaterial
var _nagyhal := -1.0      # egy óriási hal árnyéka a víz alatt; senki nem szól róla
var _ellenfeny: Array = []
const NAP_X := 168.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/intermezzo/halasbode.png"))
	_viz = Node2D.new()
	_viz.z_index = -9
	_viz.draw.connect(_viz_rajz)
	add_child(_viz)
	papa = figura("papa_nyar", 158, 210)
	nagyi = figura("nagyi_nyar", 194, 211)
	bluem = figura("bluem", 226, 213, true)
	apu = figura("apu_nyar", 296, 209)
	anyu = figura("anyu_nyar", 324, 209, true)
	for f in [papa, nagyi, bluem, apu, anyu]:
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/ellenfeny.gdshader")
		f.material = m
		_ellenfeny.append(f)
	_para = legkor({"sotet": 0.0, "kod": Vector2(126, 158), "kod_ero": 0.5, "kod_szin": Color(1.0, 0.86, 0.72)}, 316.0, -8)
	legkor({"feny": Vector2(180, 130), "sugar": Vector2(330, 200), "sotet": 0.4, "szin": Color(0.18, 0.06, 0.14)})
	_este = CanvasModulate.new()
	_este.color = Color(1.0, 0.97, 0.92)
	add_child(_este)
	_kozel = Node2D.new()
	_kozel.modulate.a = 1.0 if halrol else 0.0
	_kozel.draw.connect(_kozel_rajz)
	ui.add_child(_kozel)
	ui.move_child(_kozel, 0)
	_fut()

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	for f in _ellenfeny:
		f.material.set_shader_parameter("jobbrol", 1.0 if f.position.x < NAP_X else -1.0)
		f.material.set_shader_parameter("ero", _este.color.g)
	if _nagyhal >= 0.0:
		_nagyhal += dt * 7.0
	if _arny and apu:
		arnyek_kovet(_arny, apu, Vector2(118, 470.0 - 190.0 * _arny_a), 4.6)
		_arny.material.set_shader_parameter("demon", _arny_a)
		_arny.visible = _arny_a > 0.01
	_viz.queue_redraw()
	_kozel.queue_redraw()

# csillogás a nap útján
func _viz_rajz() -> void:
	if _nagyhal >= 0.0:
		var hx := 84.0 + _nagyhal
		var ero := smoothstep(0.0, 24.0, _nagyhal) * (1.0 - smoothstep(130.0, 160.0, _nagyhal))
		for y in 9:
			for x in 64:
				# test, a végén farok
				var fx := (x - 36.0) / 28.0
				var bent := absf(y - 4.0) < 4.2 * sqrt(maxf(0.0, 1.0 - fx * fx)) if x > 8 else absf(y - 4.0) < 1.0 + (9 - x) * 0.42 + sin(_t * 1.6) * 0.6
				if bent and (Para.BAYER[(y % 4) * 4 + x % 4] + 0.5) / 16.0 < ero * 0.95:
					_viz.draw_rect(Rect2(roundf(hx) + x, 146 + y, 1, 1), Color(0.05, 0.14, 0.24, 0.72))
	for i in 26:
		var fel := fposmod(_t * 0.35 + i * 0.381, 1.0)
		var y := 142 + (i * 7) % 42
		var x := 168.0 + sin(i * 2.4) * (8.0 + (y - 140) * 0.55)
		if fel < 0.55:
			_viz.draw_rect(Rect2(roundf(x), y, 3 + i % 5, 1), Color("ffffff" if i % 3 else "f8d88a"))

# --- az asztal: hal, kovászos uborka, sör; Bluem maga választ, bármilyen sorrendben ---
const IZ := {"hal": Vector2(214, 62), "uborka": Vector2(292, 172), "sor": Vector2(432, 92)}      # a kis nyilak helye
const TER := {"hal": Rect2(100, 58, 270, 110), "uborka": Rect2(230, 172, 120, 54), "sor": Rect2(376, 0, 104, 96)}
const SORREND := ["hal", "uborka", "sor"]
var _uborkak: Texture2D = load("res://art/intermezzo/kovaszos.png")
var _korso: Texture2D = load("res://art/intermezzo/korso_felulrol.png")
var _ettek := {"hal": 0, "uborka": 0, "sor": 0}
const VAN := {"hal": 5, "uborka": 3, "sor": 2}
var _hol := 0
var _valaszt := false
var _korso_hol := Vector2(432, 40)
signal _kostol(mit)

func _kozel_rajz() -> void:
	_kozel.draw_texture(_hal, Vector2.ZERO)
	# ahonnan már evett, ott a kinyitott rész nagyobb lesz: előbb a szélek, aztán a fehér, hogy összeérjenek
	for i in _ettek.hal:
		_folt(FALAT[i], 17.0, 11.0, Color("8a5632"))
	for i in _ettek.hal:
		_folt(FALAT[i], 15.0, 9.0, Color("fffbe6"))
		for q in 4:
			var x: float = FALAT[i].x - 9.0 + q * 6.0
			for h in 9:
				_kozel.draw_rect(Rect2(roundf(x - h * 0.3), FALAT[i].y - 4.0 + h, 1, 1), Color("a1ada6") if q % 2 else Color("d8c596"))
	_kozel.draw_texture_rect_region(_uborkak, Rect2(230, 172, 120, 60), Rect2(_ettek.uborka * 120, 0, 120, 60))
	if _van:
		_darab(_falat + Vector2(1, 2), Color("b8a172"), Color("b8a172"))
		_darab(_falat, Color("ffffff"), Color("d8c596"))
	_kozel.draw_texture_rect_region(_korso, Rect2(_korso_hol.round() - Vector2(58, 58), Vector2(130, 120)), Rect2(_ettek.sor * 130, 0, 130, 120))
	if not _valaszt:
		return
	for i in 3:
		var k: String = SORREND[i]
		if _ettek[k] >= VAN[k]:
			continue
		var p: Vector2 = IZ[k] + Vector2(0, roundf(sin(_t * 2.6 + i) * 1.4))
		var n := 6 if i == _hol else 4
		for q in n + 1:
			_kozel.draw_rect(Rect2(p + Vector2(-(n - q) - 1, q - n - 1), Vector2((n - q) * 2 + 3, 2)), Color(0.1, 0.05, 0.08, 0.8))
		for q in n:
			_kozel.draw_rect(Rect2(p + Vector2(-(n - 1 - q), q - n), Vector2((n - 1 - q) * 2 + 1, 1)), Color("f0a03c") if i == _hol else Color("f2ecdc"))

func _folt(p: Vector2, rx: float, ry: float, c: Color) -> void:
	for y in range(-int(ry), int(ry) + 1):
		var w := roundf(rx * sqrt(maxf(0.0, 1.0 - pow(y / (ry + 0.5), 2.0))) + sin(y * 2.1 + p.x) * 1.2)
		_kozel.draw_rect(Rect2(p.x - w, p.y + y, w * 2.0 + 1.0, 1), c)

func _darab(p: Vector2, c: Color, a: Color) -> void:
	for s in [[-4, -5, 9], [-3, -8, 16], [-2, -9, 19], [-1, -10, 20], [0, -9, 20], [1, -10, 19], [2, -8, 17], [3, -7, 13], [4, -4, 8]]:
		_kozel.draw_rect(Rect2(p.round() + Vector2(s[1], s[0]), Vector2(s[2], 1)), c if s[0] < 3 else a)
	for x in [-5, 0, 5]:
		_kozel.draw_rect(Rect2(p.round() + Vector2(x, -2), Vector2(1, 4)), a)

func _lep(ir: int) -> void:
	for i in 3:
		_hol = posmod(_hol + ir, 3)
		if _ettek[SORREND[_hol]] < VAN[SORREND[_hol]]:
			return

func _unhandled_input(e: InputEvent) -> void:
	if not _valaszt:
		super._unhandled_input(e)
		return
	if e is InputEventMouse:
		var rajta := -1
		for i in [2, 1, 0]:      # az uborka a hal előtt van
			if TER[SORREND[i]].has_point(e.position) and _ettek[SORREND[i]] < VAN[SORREND[i]]:
				rajta = i
				break
		if rajta < 0:
			return
		_hol = rajta
		if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			return
	elif e.is_action_pressed("balra"):
		_lep(-1)
		return
	elif e.is_action_pressed("jobbra"):
		_lep(1)
		return
	elif not e.is_action_pressed("ok"):
		return
	_valaszt = false
	get_viewport().set_input_as_handled()
	_kostol.emit(SORREND[_hol])

func _eszik(mit: String) -> void:
	match mit:
		"hal":
			# nagyi kiszed egy szálkátlan falatot, és odaadja
			_falat = FALAT[_ettek.hal]
			_ettek.hal += 1
			_van = true
			Beall.hang("betu", -8.0, 0.6)
			var tw := create_tween()
			tw.tween_property(self, "_falat", FALAT[_ettek.hal - 1] + Vector2(0, -7), 0.25)
			tw.tween_property(self, "_falat", HELY, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			await tw.finished
			_van = false
			Beall.hang("harsanas", -16.0, 0.7)
		"uborka":
			_ettek.uborka += 1
			Beall.hang("harsanas", -4.0, 1.0 + _ettek.uborka * 0.05)
			await var_(0.6)
		"sor":
			var tw := create_tween().set_trans(Tween.TRANS_SINE)
			tw.tween_property(self, "_korso_hol", Vector2(236, 218), 0.8)
			await tw.finished
			await var_(0.25)
			_ettek.sor += 1
			Beall.hang("csepp", -4.0, 1.5)
			await var_(0.6)
			var tw2 := create_tween().set_trans(Tween.TRANS_SINE)
			tw2.tween_property(self, "_korso_hol", Vector2(432, 40), 0.7)
			await tw2.finished

# apu árnyéka az asztalon: minden mondattal nagyobb és démonibb, minden falat visszaszorítja
var _arny: Sprite2D
var _arny_a := 0.0
var _arany: ColorRect
func _arny_tart(a: float, t: float) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_arny_a", a, t)

func _fut() -> void:
	Beall.hatterhang("plaza", -26.0)
	_arny = falarnyek({"szin": Color(0.12, 0.04, 0.12), "ero": 0.62, "suru": 1.02, "demon": 0.0, "fogy": Vector2(260, 420)}, 0)
	_arny.reparent(_kozel)
	_arany = ColorRect.new()
	_arany.size = Vector2(480, 270)
	_arany.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arany.material = ShaderMaterial.new()
	_arany.material.shader = load("res://shaders/arany.gdshader")
	ui.add_child(_arany)
	ui.move_child(_arany, 1)
	if halrol:
		await var_(0.5)
		create_tween().tween_property(_kozel, "modulate:a", 0.0, 1.6)
		await var_(1.6)
	await var_(1.6)
	nagyi.play("nyul")
	await var_(1.2)
	bluem.play("nyul")
	await var_(0.8)
	allj(nagyi)
	allj(bluem)
	await mond(apu, "i_v1", {"auto": 2.2})
	await mond(bluem, "i_v2", {"auto": 1.8})
	await var_(0.6)      # nem kap rögtön választ
	create_tween().tween_property(_kozel, "modulate:a", 1.0, 0.6)
	await var_(0.9)
	var n := 0
	while n < 8:
		sugo("sug_izek" if n < 3 else "")
		_valaszt = true
		var mit: String = await _kostol
		sugo("")
		_arny_tart(maxf(0.0, n * 0.1 - 0.12), 0.7)
		create_tween().tween_property(_kozel, "self_modulate", Color(1.0 + n * 0.012, 1.0 - n * 0.006, 1.0 - n * 0.03), 0.8)
		await _eszik(mit)
		n += 1
		if n <= VITA.size():
			_arny_tart(n / float(VITA.size()), 1.6)
			await mond(null, VITA[n - 1][0], {"hol": Vector2(VITA[n - 1][1], 34), "auto": 1.5})
		_lep(1)
		if n >= 6 and _ettek.values().min() > 0:
			break
	await var_(0.4)
	if _ettek.values().min() > 0:
		# a három íz összeér: az árnyék eltűnik, és egy pillanatra csak a napfény van
		_arny_tart(0.0, 1.2)
		Beall.hang("harsanas", -3.0)
		var tw := create_tween().set_trans(Tween.TRANS_SINE)
		tw.tween_method(func(v): _arany.material.set_shader_parameter("k", v), 0.0, 0.6, 2.6)
		await tw.finished
		await var_(0.7)
	_kozel.modulate.a = 0.0 if _ettek.values().min() > 0 else 1.0
	# a nagyképen most apu maga is démon, a nap előtt
	_nagyhal = 0.0
	_para.set_shader_parameter("kod_ero", 1.0)
	_este.color = Color(0.86, 0.66, 0.66)
	var dem := figura("apu_arny", 286, 210)
	dem.material = apu.material
	_ellenfeny.append(dem)
	dem.play("emberre")
	dem.frame = 0
	dem.pause()
	dem.get_child(0).visible = false
	apu.visible = false
	anyu.position.x = 338
	anyu.set_meta("hol", anyu.position)
	var tw4 := create_tween().set_parallel()
	tw4.tween_property(_kozel, "modulate:a", 0.0, 0.8)
	tw4.tween_method(func(v): _arany.material.set_shader_parameter("k", v), _arany.material.get_shader_parameter("k") if _ettek.values().min() > 0 else 0.0, 0.0, 2.2)
	await tw4.finished
	await var_(1.2)
	dem.set_meta("mag", 136)
	await mond(dem, "i_v7", {"auto": 1.4})
	dem.play("emberre")
	await dem.animation_finished
	apu.position.x = 286
	apu.set_meta("hol", apu.position)
	apu.flip_h = false
	apu.visible = true
	_ellenfeny.erase(dem)
	_figurak.erase(dem)
	dem.queue_free()
	await var_(0.5)
	bluem.flip_h = false      # a vödör és a két lapát mellett utánanéz
	await setal(apu, 402, 26)
	nagyi.play("nyul")
	await var_(1.0)
	bluem.flip_h = true       # visszafordul a halhoz
	bluem.play("nyul")
	await var_(1.0)
	allj(nagyi)
	allj(bluem)
	create_tween().tween_property(_este, "color", Color(0.5, 0.38, 0.5), 2.6)
	await var_(1.8)
	Beall.hatterhang("", 0)
	Beall.hang("ding", -4.0)
	await var_(0.8)
	vege.emit(null)

# Amiről beszélnek, érthető (Virág, 2026-12-25): apu haza akar menni a tévében a forma-1-et nézni; Bluem megkérdezi, ki épít
# vele homokvárat, és azt kapja, hogy eleget vannak a strandon úgyis. Falatonként egy mondat jön be fölülről: apué balról, anyué jobbról.
const VITA := [["i_v3", 150], ["i_v4", 150], ["i_v8", 150], ["i_v9", 300], ["i_v5", 150], ["i_v6", 300]]
