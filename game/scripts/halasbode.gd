extends Jelenet
# Intermezzo: a badacsonyi halasbódé, 1987. Bluem négyéves. Nagyi kis falatokat szed ki a halból, hogy ne legyen
# benne szálka; a szemből sütő napban mindenki sötét alak, fénycsíkkal a szélén (Virág, 2026-12-25). Anyu és apu közben arról vitatkoznak, ki építsen ma homokvárat Bluemmel.
# Falatonként sűrűsödik a vita, apu árnyéka démonná nő, a falatok visszaszorítják. Ha a hal, az uborka és a hab is megvolt,
# elönti a képet a nap. Senki nem magyaráz meg semmit.

const FALAT := [Vector2(172, 136), Vector2(262, 116), Vector2(206, 92), Vector2(226, 146), Vector2(136, 106)]
const HARAP := Vector2(35, 23)      # egy falat fele: jól láthatóan hiányzik
const HELY := Vector2(240, 300)        # Bluem szája felé, a kép alja alatt
var bluem: AnimatedSprite2D
var csak_homok := false    # próbához: rögtön a homokvár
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
	var bode: Texture2D = load("res://art/intermezzo/halasbode.png")
	hatter(bode)
	Leng.uj(self, bode, [Rect2(203, 174, 30, 23), Rect2(263, 151, 45, 22)], "log", 2.6, 1.3)      # törölköző, háló
	Leng.uj(self, bode, [Rect2(50, 131, 28, 23), Rect2(81, 145, 11, 12), Rect2(100, 143, 9, 13), Rect2(91, 141, 8, 8)], "ring", 1.0, 1.2)      # vitorlás, fürdőzők, labda
	Leng.uj(self, bode, [Rect2(0, 69, 73, 6)], "lobog", 1.0, 1.8)
	Rajz.uj(self, -8, func(r: Rajz): r.draw_texture_rect_region(Etel.LAP, Rect2(110, 158, 8, 13), Rect2(231, 84, 8, 13)))
	_viz = Node2D.new()
	_viz.z_index = -9
	_viz.draw.connect(_viz_rajz)
	add_child(_viz)
	papa = figura("papa_strand", 158, 210)
	nagyi = figura("nagyi_strand", 194, 211)
	bluem = figura("bluem_strand", 226, 213, true)
	apu = figura("apu_strand", 296, 209)
	anyu = figura("anyu_strand", 324, 209, true)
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
	_harapas_kepek()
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
	_papa_figyel(dt)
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
				if bent:
					_viz.draw_rect(Rect2(roundf(hx) + x, 146 + y, 1, 1), Color(0.05, 0.14, 0.24, 0.72 * ero))
	for i in 26:
		var fel := fposmod(_t * 0.35 + i * 0.381, 1.0)
		var y := 142 + (i * 7) % 42
		var x := 168.0 + sin(i * 2.4) * (8.0 + (y - 140) * 0.55)
		if fel < 0.55:
			_viz.draw_rect(Rect2(roundf(x), y, 3 + i % 5, 1), Color("ffffff" if i % 3 else "f8d88a"))

# --- az asztal: hal, kovászos uborka, sör; Bluem maga választ, bármilyen sorrendben ---
const IZ := {"szorp": Vector2(36, 176), "hal": Vector2(331, 119), "uborka": Vector2(276, 187), "sor": Vector2(432, 92)}      # a kis nyilak helye
const TER := {"szorp": Rect2(0, 178, 74, 92), "hal": Rect2(100, 58, 270, 110), "uborka": Rect2(230, 172, 120, 54), "sor": Rect2(376, 0, 104, 96)}
const SORREND := ["szorp", "hal", "uborka", "sor"]      # a málnaszörp Bluemé
var _uborkak: Texture2D = load("res://art/intermezzo/kovaszos.png")
var _korso: Texture2D = load("res://art/intermezzo/korso_felulrol.png")
var _ettek := {"szorp": 0, "hal": 0, "uborka": 0, "sor": 0}
const VAN := {"szorp": 2, "hal": 5, "uborka": 3, "sor": 3}
var _hol := 1
var _szorp_hol := Vector2(36, 218)
func _mind() -> bool:      # a hal, az uborka és a sör is megvolt
	return mini(_ettek.hal, mini(_ettek.uborka, _ettek.sor)) > 0
# A sör tiltott: papa rajta tartja a szemét, az árnyéka ott van a korsón. Csak akkor lehet belekortyolni, amikor elfordul,
# és le kell tenni, mielőtt visszanéz. Ha rajtakapja, elhúzza a korsót.
var _papa_a := 1.0         # 1 a korsót nézi, 0 elfordult
var _papa_t := 0.0
var _papa_ido := 2.4
var _elhuzva := 0.0
var _iszik := false
# Amíg nem a korsót nézi, szájharmonikázik (Virág: nagypapa a szájharmonikát szerette): a gróf keringőjét, ami később otthon a tévéből szól (Virág, 2026-12-28). Ha visszanéz, elhallgat.
var _harm: AudioStreamPlayer
var _parton := false
var _t_radio := 0.0
var _jatszik := false         # a végén, alkonyatkor magától játszik
var _radio: AudioStreamPlayer      # a bódé rádiója: tools/halas_zene.py; ha papa rákezd a szájharmonikára, lehalkul
func _harmonikazik(dt: float) -> void:
	if _harm == null:
		_harm = Beall.hurok(self, "harmonika")
	var szol := _jatszik or ((_valaszt or _iszik) and _papa_a < 0.5 and _elhuzva <= 0.0)
	_harm.volume_db = move_toward(_harm.volume_db, -9.0 if szol else -60.0, dt * (110.0 if szol else 190.0))
	if _radio and _t_radio > 1.3:
		_radio.volume_db = move_toward(_radio.volume_db, -60.0 if _jatszik else -31.0 if szol else -25.0 if _parton else -16.0, dt * 16.0)
	_t_radio += dt
	_harm.stream_paused = not szol and _harm.volume_db <= -59.0      # onnan folytatja, ahol abbahagyta

func _papa_figyel(dt: float) -> void:
	_harmonikazik(dt)
	if _elhuzva > 0.0:
		_elhuzva -= dt
		if _elhuzva <= 0.0:
			create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_korso_hol", Vector2(432, 40), 0.6)
	if not (_valaszt or _iszik):
		return
	_papa_t += dt
	var nez := _papa_t < _papa_ido
	_papa_a = move_toward(_papa_a, 1.0 if nez else 0.0, dt * 4.5)
	if _papa_t > _papa_ido + 1.9 - _ettek.sor * 0.25:
		_papa_t = 0.0
		_papa_ido = randf_range(1.7, 3.2)

func _szajhoz() -> void:
	var kk: SpriteFrames = papa.sprite_frames.duplicate()
	kk.add_animation("jatszik")
	kk.set_animation_speed("jatszik", 2.17)      # ütemre csúszik a szája előtt
	for i in 2:
		var at := AtlasTexture.new()
		at.atlas = load("res://art/fejezet1/papa_harmonika.png")
		at.region = Rect2(i * 64, 0, 64, 64)
		kk.add_frame("jatszik", at)
	papa.sprite_frames = kk
	papa.play("jatszik")

# a szájharmonika a korsó mellett az asztalon; ha játszani kezd, elveszi
func _harmonika_rajz() -> void:
	var o := Vector2(roundf(420.0 + 74.0 * (1.0 - _papa_a)), 158)
	if o.x > 480.0:
		return
	for i in 46:      # enyhén ferdén fekszik
		var x := o.x + i
		var y := o.y - floorf(i / 9.0)
		_kozel.draw_rect(Rect2(x + 1, y + 13, 1, 4), Color("3a2018", 0.55))
		var sz := i < 2 or i > 43
		_kozel.draw_rect(Rect2(x, y, 1, 14), Color("2a2430"))
		if i == 0 or i == 45:
			continue
		_kozel.draw_rect(Rect2(x, y + 1, 1, 4), Color("8a94a8") if sz else Color("ccd4da"))
		_kozel.draw_rect(Rect2(x, y + 1, 1, 1), Color("f8f5ea"))
		_kozel.draw_rect(Rect2(x, y + 5, 1, 4), Color("7a3a34"))
		if i % 4 in [1, 2] and i > 3 and i < 42:
			_kozel.draw_rect(Rect2(x, y + 6, 1, 2), Color("2a1a1c"))
		_kozel.draw_rect(Rect2(x, y + 9, 1, 4), Color("5a6078") if sz else Color("a8b0bc"))
		if i > 9 and i < 36 and i % 3:
			_kozel.draw_rect(Rect2(x, y + 11, 1, 1), Color("8a94a8"))

func _papa_rajz() -> void:
	if _papa_a <= 0.02:
		return
	# kalapos fej és váll árnyéka jobbról, a korsó fölött; elfordulva kicsúszik a képből
	var o := Vector2(roundf(446.0 + 70.0 * (1.0 - _papa_a)), 62)
	var c := Color(0.12, 0.04, 0.12, 0.5)
	for y in range(-58, 208):
		var w := 0.0
		if y < -30:
			w = 25.0 - maxf(0.0, -48.0 - y) * 1.2
		elif y < -24:
			w = 45.0 - absf(y + 27.0) * 2.0
		elif y < 14:
			w = 23.0 * sqrt(maxf(0.0, 1.0 - pow((y + 8.0) / 24.0, 2.0))) + 4.0
		else:
			w = minf(66.0, 15.0 + (y - 14) * 2.6)
		var x0 := roundf(o.x - w)
		if x0 < 480.0:
			_kozel.draw_rect(Rect2(x0, o.y + y, minf(480.0 - x0, w * 2.0), 1), c)

func _rajtakap() -> void:
	Beall.hang("kattan", -5.0, 0.55)
	_elhuzva = 2.2
	create_tween().set_trans(Tween.TRANS_BACK).tween_property(self, "_korso_hol", Vector2(520, -70), 0.35)
var _valaszt := false
var _korso_hol := Vector2(432, 40)
signal _kostol(mit)

func _kozel_rajz() -> void:
	_kozel.draw_texture(_hal, Vector2.ZERO)
	for i in _ettek.hal:
		_kozel.draw_texture(_harapasok[i], FALAT[i] - HARAP - Vector2(4, 4))
	_kozel.draw_texture_rect_region(_uborkak, Rect2(230, 172, 120, 60), Rect2(_ettek.uborka * 120, 0, 120, 60))
	if _van:
		_darab(_falat + Vector2(1, 2), Color("b8a172"), Color("b8a172"))
		_darab(_falat, Color("ffffff"), Color("d8c596"))
	_kozel.draw_texture_rect_region(Etel.LAP, Rect2((_szorp_hol - Vector2(32, 32)).round(), Vector2(64, 64)), Rect2(192 if _ettek.szorp < 2 else 256, 0, 64, 64))
	_korso_rajz()
	_harmonika_rajz()
	_papa_rajz()
	if not _valaszt:
		return
	for i in SORREND.size():
		var k: String = SORREND[i]
		if _ettek[k] >= VAN[k]:
			continue
		Jelzo.pont(_kozel, IZ[k], i == _hol, 1.0, _t)

# Egy falat helye: fogazott szélű, kimaradt darab. Csak a halra fest, a papírra nem lóg át; alatta a gerinc és a szálkák.
var _harapasok: Array = []
func _harapas_kepek() -> void:
	var kep := _hal.get_image()
	if kep.is_compressed():
		kep.decompress()
	for f in FALAT:
		var w := int(HARAP.x) * 2 + 9
		var h := int(HARAP.y) * 2 + 9
		var ki := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for y in h:
			for x in w:
				var p := Vector2i(f) + Vector2i(x, y) - Vector2i(HARAP) - Vector2i(4, 4)
				var c := kep.get_pixelv(p)
				var d := Vector2(p - Vector2i(f)) / HARAP
				var z := fposmod(sin(floorf(p.x / 2.0) * 127.1 + floorf(p.y / 2.0) * 311.7) * 43758.5, 1.0)
				var e := d.length() / (1.0 - 0.13 * (1.0 - absf(sin(d.angle() * 4.0 + 0.6))) + 0.08 * (z - 0.5))
				var hal := c.r - c.b > 0.25 or (c.r > 0.9 and p.x > 148 and p.x < 262 and p.y > 92 and p.y < 145)
				if not hal or e > 1.1:
					continue
				if e > 1.0:      # nincs körvonal: a bunda letörik, itt-ott morzsa
					if z < 0.3 and c.r - c.b > 0.25:
						ki.set_pixel(x, y, Color("f6b85a"))
					continue
				var t := Color("fffbe6") if e < 0.78 else Color("fff4c4") if e < 0.92 else Color("ecdeb8") if d.y > 0.0 else Color("d8c596")
				var gy := 119 + int((p.x - 210) * 0.02)
				if absi(p.y - gy) < 1 or p.y == gy + 1:
					t = Color("b8a172")
				elif posmod(p.x + int(absf(p.y - gy) * 0.35), 9) == 0 and absi(p.y - gy) < 24:
					t = Color("a1ada6")
				ki.set_pixel(x, y, t)
		_harapasok.append(ImageTexture.create_from_image(ki))

func _darab(p: Vector2, c: Color, a: Color) -> void:
	for y in range(-15, 16):
		var w := roundf(26.0 * sqrt(1.0 - pow(y / 15.5, 2.0)) + sin(y * 1.3) * 2.0)
		_kozel.draw_rect(Rect2(roundf(p.x) - w, roundf(p.y) + y, w * 2 + 1, 1), a if y > 9 else c)
		if a != c and y < -7:      # a tetején ropogós bőr
			_kozel.draw_rect(Rect2(roundf(p.x) - w, roundf(p.y) + y, w * 2 + 1, 1), Color("e08a2a") if y > -12 else Color("a85a1e"))
	if a != c:
		for x in [-14, -5, 5, 14]:
			_kozel.draw_rect(Rect2(p.round() + Vector2(x, -5), Vector2(1, 12)), a)

# A korsó: a pohár fala a rajzról való, benne a sör szintje kortyonként süllyed; a habot a szájánál issza le.
var _szint := 0.0          # 0 tele, 1 majdnem üres
var _loty := 0.0
func _korso_rajz() -> void:
	var o := _korso_hol.round()
	_kozel.draw_texture_rect_region(_korso, Rect2(o - Vector2(58, 58), Vector2(130, 120)), Rect2(0, 0, 130, 120))
	if _szint <= 0.0:
		return
	var r := 41.0 - 13.0 * _szint
	var k := o + Vector2(0, roundf(5.0 * _szint))
	for y in range(-41, 42):      # belülről a fal
		var w := roundf(sqrt(1681.0 - y * y))
		_kozel.draw_rect(Rect2(o.x - w, o.y + y, w * 2 + 1, 1), Color("7a9c9a") if y > -20 else Color("5e8080"))
		_kozel.draw_rect(Rect2(o.x + w * 0.55, o.y + y, w * 0.2, 1), Color("aec6c0"))
	for y in range(-int(r), int(r) + 1):
		var w := roundf(sqrt(r * r - y * y))
		_kozel.draw_rect(Rect2(k.x - w, k.y + y, w * 2 + 1, 1), Color("e08a2a"))
		_kozel.draw_rect(Rect2(k.x - w, k.y + y, w * 0.5, 1), Color("a85a1e"))
	# a maradék hab a túlsó oldalon
	var hr := r - 3.0
	var szaj := k + Vector2(0, r * 1.05)
	var sr := 14.0 + 40.0 * _szint + _loty * 5.0
	for y in range(-int(hr), int(hr) + 1):
		var w := roundf(sqrt(hr * hr - y * y) + sin(y * 0.9) * 1.4)
		var tav := sr * sr - pow(k.y + y - szaj.y, 2.0)
		var ki := roundf(sqrt(tav)) if tav > 0.0 else -1.0
		if ki < 0.0:
			_kozel.draw_rect(Rect2(k.x - w, k.y + y, w * 2 + 1, 1), Color("fffbe6"))
		elif ki < w:
			for ir in [-1, 1]:
				_kozel.draw_rect(Rect2(k.x - w if ir < 0 else k.x + ki, k.y + y, w - ki, 1), Color("ecdeb8") if ir < 0 else Color("fffbe6"))

func _lep(ir: int) -> void:
	for i in SORREND.size():
		_hol = posmod(_hol + ir, SORREND.size())
		if _ettek[SORREND[_hol]] < VAN[SORREND[_hol]]:
			return

func _unhandled_input(e: InputEvent) -> void:
	if not _valaszt:
		super._unhandled_input(e)
		return
	if e is InputEventMouse:
		var rajta := -1
		for i in [3, 2, 1, 0]:      # az uborka a hal előtt van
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

func _eszik(mit: String) -> bool:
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
			Beall.hang("hal", -5.0, randf_range(0.95, 1.05))      # ropog a bunda, rág
			await var_(0.6)
		"szorp":
			var tw := create_tween().set_trans(Tween.TRANS_SINE)
			tw.tween_property(self, "_szorp_hol", Vector2(210, 244), 0.35)
			await tw.finished
			for i in 3:
				Beall.hang("csepp", -5.0, 0.8 + i * 0.07)
				if i == 1:
					_ettek.szorp += 1
				await var_(0.26)
			var tw2 := create_tween().set_trans(Tween.TRANS_SINE)
			tw2.tween_property(self, "_szorp_hol", Vector2(36, 218), 0.4)
			await tw2.finished
		"uborka":
			_ettek.uborka += 1
			Beall.hang("uborka", -3.0, 0.96 + _ettek.uborka * 0.04)
			await var_(0.6)
		"sor":
			var tw := create_tween().set_trans(Tween.TRANS_SINE)
			if _papa_a > 0.35 or _elhuzva > 0.0:
				tw.tween_property(self, "_korso_hol", _korso_hol + Vector2(-12, 10), 0.12)
				await tw.finished
				_rajtakap()
				await mond(null, "i_s%d" % (1 + _tilt % 3), {"hol": Vector2(330 if _tilt % 3 == 1 else 120, 214), "auto": 1.1})
				_tilt += 1
				return false
			_iszik = true
			tw.tween_property(self, "_korso_hol", Vector2(236, 218), 0.3)
			await tw.finished
			_ettek.sor += 1
			for i in 3:      # legfeljebb három korty, amíg nyomva tartja; mindegyiknél látszik, hogy fogy
				if i > 0 and (_papa_a > 0.5 or not (Input.is_action_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))):
					break
				Beall.hang("sor", -5.0, 1.0 - i * 0.05)
				var k := create_tween().set_trans(Tween.TRANS_SINE)
				k.tween_property(self, "_loty", 1.0, 0.14)
				k.parallel().tween_property(self, "_korso_hol", Vector2(236, 224), 0.14)
				k.parallel().tween_property(self, "_szint", _szint + 0.11, 0.3)
				k.tween_property(self, "_loty", 0.0, 0.2)
				k.parallel().tween_property(self, "_korso_hol", Vector2(236, 218), 0.2)
				await k.finished
			_iszik = false
			if _papa_a > 0.5:      # visszanézett, és még a szájánál volt
				_rajtakap()
				await var_(0.5)
			else:
				var tw2 := create_tween().set_trans(Tween.TRANS_SINE)
				tw2.tween_property(self, "_korso_hol", Vector2(432, 40), 0.35)
				await tw2.finished
	return true

var _tilt := 0

# apu árnyéka az asztalon: minden mondattal nagyobb és démonibb, minden falat visszaszorítja
var _arny: Sprite2D
var _arny_a := 0.0
var _arany: ColorRect
func _arny_tart(a: float, t: float) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_arny_a", a, t)

func _fut() -> void:
	if csak_homok:
		await var_(0.5)
		await Homokvar.nyit(self)
	_feny_be().vet = [[Vector2(166, 92), 620.0, Color(1.0, 0.84, 0.6, 1.0)]]      # a nap a víz fölött: mindenkinek tőle elfelé, felénk esik az árnyéka
	Beall.hatterhang("plaza", -26.0)
	_radio = Beall.zene(self, "halas", -16.0, true)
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
	while n < 10:
		sugo("sug_sor" if _tilt > 0 and _ettek.sor == 0 else "sug_izek" if n < 3 else "")
		_valaszt = true
		var mit: String = await _kostol
		sugo("")
		_arny_tart(maxf(0.0, n * 0.1 - 0.12), 0.7)
		create_tween().tween_property(_kozel, "self_modulate", Color(1.0 + n * 0.012, 1.0 - n * 0.006, 1.0 - n * 0.03), 0.8)
		if not await _eszik(mit):
			continue
		for sor in KOMMENT[mit].get(_ettek[mit], []):
			await mond(null, sor[0], {"hol": Vector2(sor[1], 214), "auto": 1.5})
		n += 1
		if n <= VITA.size():
			_arny_tart(n / float(VITA.size()), 1.6)
			await mond(null, VITA[n - 1][0], {"hol": Vector2(VITA[n - 1][1], 34), "auto": 1.5})
		_lep(1)
		if n >= 6 and _mind():
			break
	await var_(0.4)
	if _mind():
		# a három íz összeér: az árnyék eltűnik, és egy pillanatra csak a napfény van
		_arny_tart(0.0, 1.2)
		Beall.hang("harsanas", -3.0)
		var tw := create_tween().set_trans(Tween.TRANS_SINE)
		tw.tween_method(func(v): _arany.material.set_shader_parameter("k", v), 0.0, 0.6, 2.6)
		await tw.finished
		await var_(0.7)
	_kozel.modulate.a = 0.0 if _mind() else 1.0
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
	tw4.tween_method(func(v): _arany.material.set_shader_parameter("k", v), _arany.material.get_shader_parameter("k") if _mind() else 0.0, 0.0, 2.2)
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
	_parton = true
	await Homokvar.nyit(self)      # a két lapát ott maradt
	_parton = false
	nagyi.play("nyul")
	await var_(1.0)
	bluem.flip_h = true       # visszafordul a halhoz
	bluem.play("nyul")
	await var_(1.0)
	allj(nagyi)
	allj(bluem)
	create_tween().tween_property(_este, "color", Color(0.5, 0.38, 0.5), 4.6)
	_harm.stream_paused = false
	_harm.seek(0.0)
	_jatszik = true
	_szajhoz()
	await get_tree().create_timer(5.9, false).timeout      # két sor a dalból; a harmadikat a lift csengése vágja el
	Beall.hatterhang("", 0)
	_harm.stop()
	_radio.stop()
	Beall.hang("ding", -4.0)
	await var_(0.8)
	vege.emit(null)

# Amiről beszélnek, érthető (Virág, 2026-12-25): apu haza akar menni a tévében a forma-1-et nézni; Bluem megkérdezi, ki épít
# vele homokvárat, és azt kapja, hogy eleget vannak a strandon úgyis. Falatonként egy mondat jön be fölülről: apué balról, anyué jobbról.
# papa és nagyi az asztal innenső oldalán, alul szólnak bele
const KOMMENT := {
	"hal": {1: [["i_n1", 330]]},
	"uborka": {},
	"szorp": {},
	"sor": {1: [["i_p1", 120], ["i_n2", 330]], 2: [["i_p2", 120]], 3: [["i_n3", 330]]},
}
const VITA := [["i_v3", 150], ["i_v4", 150], ["i_v8", 150], ["i_v9", 300], ["i_v5", 150], ["i_v6", 300]]
