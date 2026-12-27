extends Jelenet
# 2. fejezet: a nyaraló a Balatonnál. Ingrid, Heidi, Ute és Uwe csak németül beszélnek; kedvesek Bluemmel,
# aztán egymásnak nevetnek tovább (Virág, 2026-12-25). A holmik a főszereplők. Aztán anyu kérdése, amire nincs jó válasz.
# Eredmény: "poni", "fogat" vagy "marad".

const TALP := 238.0
const FENY := Color(0.8, 0.68, 0.72)
var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D
var ingrid: AnimatedSprite2D
var heidi: AnimatedSprite2D
var ute: AnimatedSprite2D
var uwe: AnimatedSprite2D
var gyorsan := false          # próbához: rögtön a kérdés
var _arny: Sprite2D
var _arny_nagy := 1.25
var _megvolt := {}
var _indul := false
var _m: CanvasModulate
var _sielo := -1.0
var _ful := 0.0
var _papucs := false
var _illat: Array = []       # ami már kiszabadult: [{h, c, ero}]; a szobában marad (Virág: „színes-szagos”)
var _szippant := {}          # éppen Bluem orra felé húz: {p, c, t}
var _levego: ShaderMaterial
var _pezsma: Array = []
var _lampa := 0.0            # az induló autó fényszórója a falon (0–1)

func _ready() -> void:
	super._ready()
	anyuzaj("anyu_konyha", -26.0)
	alak_feny = FENY
	hatter(NYARALO)
	Rajz.uj(self, -7, _agy_rajz)
	Ablak.uj(self, [Rect2(203, 58, 40, 114), Rect2(251, 58, 40, 114)], [{"mi": "hal", "ido": 6.0, "x": 254.0, "y": 142.0, "szunet": 8.0}, {"mi": "golya", "ido": 10.0, "y": 92.0}], -9, 6.0)
	Rajz.uj(self, -9, _to_rajz)
	Rajz.uj(self, -8, _elo_rajz)
	_arny = falarnyek({"demon": 0.0})
	_arny.modulate.a = 0.5
	anyu = figura("anyu_nyar_nagy", 112, TALP)
	ute = figura("ute", 62, TALP - 4)
	uwe = figura("uwe", 292, TALP - 6)
	ingrid = figura("ingrid", 348, TALP)
	heidi = figura("heidi", 446, TALP + 2, true)
	bluem = figura("bluem_nyar", 212, TALP + 4)
	# az asztal lába a 250. sorig ér: aki az asztalhoz megy, elé kerül, nem bele
	var elol := PackedVector2Array([Vector2(318, 0), Vector2(372, 17)])
	for f in [bluem, ingrid, heidi]:
		var y: float = TALP + 4 if f == bluem else TALP
		utvonal(f, PackedVector2Array([elol[0] + Vector2(0, y), elol[1] + Vector2(0, y)]))
	fenyforras([[Vector2(214, 112), 330.0, Color(1.0, 0.84, 0.52, 1.0)]])      # a lemenő nap a teraszajtóban
	legkor({"feny": Vector2(245, 150), "sugar": Vector2(290, 190), "sotet": 0.42, "por": 1.0, "por_szin": Color(1.0, 0.86, 0.6)}, 480.0, 7)
	_m = CanvasModulate.new()
	add_child(_m)
	Beall.hatterhang("eso", -30.0)
	valasz_x = 150.0
	hely(8, 60, _tus, false, false, Vector2(22, 90))
	hely(128, 176, _tok, false, false, Vector2(152, 160))
	hely(338, 372, _polo, false, true, Vector2(362, 80))
	targy(374, 394, _polo2, Rect2(388, 66, 36, 74), Vector2(406, 82))
	targy(438, 462, _polo3, Rect2(425, 66, 44, 78), Vector2(444, 82))
	hely(396, 422, _kirako, false, false, Vector2(414, 176))
	targy(423, 437, _kifesto, Rect2(420, 150, 60, 40), Vector2(456, 150))
	diszlet(84, 146, _torolkozo, Rect2(80, 58, 66, 84), Vector2(126, 76))
	diszlet(196, 296, _siel, Rect2(176, 110, 138, 60), Vector2(272, 136))
	diszlet(322, 337, _papucsok, Rect2(332, 203, 44, 36), Vector2(354, 202), true)
	diszlet(74, 134, _agy, Rect2(58, 146, 82, 50), Vector2(98, 166))
	# a levegő: a lányok sarka felé minden színesebb
	var l := ColorRect.new()
	l.size = Vector2(480, 270)
	l.z_index = 10
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_levego = ShaderMaterial.new()
	_levego.shader = Shader.new()
	_levego.shader.code = """shader_type canvas_item;
uniform sampler2D kep : hint_screen_texture, filter_nearest;
uniform float elet = 0.0;
void fragment() {
	vec3 c = texture(kep, SCREEN_UV).rgb;
	float s = mix(0.78, 1.0 + elet * 0.28, smoothstep(0.1, 0.75, UV.x + elet * 0.45));
	float f = dot(c, vec3(0.3, 0.59, 0.11));
	COLOR = vec4(clamp(mix(vec3(f), c, s), 0.0, 1.0), 1.0);
}"""
	l.material = _levego
	add_child(l)
	Rajz.uj(self, 2, _illat_rajz)
	Rajz.uj(self, -1, func(r: Rajz):
		for f in [ute, uwe, ingrid, heidi]:
			if f:
				Ragyogas.fenyfolt(r, f.position + Vector2(0, -42), 72, 108, Color(1.0, 0.84, 0.68, 0.17 * f.modulate.a)))
	_fut()

# --- az illatok ---
const SZAG := {
	"tus": [Vector2(34, 84), ["7a8c5a", "6cbcb8", "c8dad2"]],
	"polo": [Vector2(362, 104), ["fffbe6", "f6d6a8", "ffb49e"]],
	"polo2": [Vector2(406, 100), ["dc5660", "ffb49e", "fffbe6"]],
	"polo3": [Vector2(444, 104), ["6cbcb8", "4aa4aa", "fffbe6"]],
	"torolkozo": [Vector2(112, 96), ["fff0c0", "e08a2a", "f6d6a8"]],
	"szandal": [Vector2(347, 208), ["a46c3e", "d8c596", "e08a2a"]],
	"kirako": [Vector2(406, 168), ["8a6aa8", "b49ac8", "ffb49e"]],
	"kifesto": [Vector2(456, 150), ["c23446", "4aa4aa", "ecdeb8"]],
	"tok": [Vector2(152, 154), ["dc5660", "ffb49e", "fffbe6"]],
}

# Bluem beleszagol: az illat a tárgyról az orrához húz, aztán a saját színével ott marad a tárgy körül
func _szagol(mi: String, hajol := true) -> void:
	var a: Array = SZAG[mi]
	var kezd: Vector2 = a[0]
	if hajol:
		bluem.flip_h = kezd.x < bluem.position.x
		bluem.play("nyul")
		await var_(0.45)
	Beall.hang("eso", -17.0, 1.7)
	_szippant = {"p": kezd, "c": a[1], "t": 0.0}
	await var_(1.5)
	_szippant = {}
	allj(bluem)
	if not _illat.any(func(i): return i.mi == mi):
		var e := {"mi": mi, "h": kezd, "c": a[1], "ero": 0.0, "f": _illat.size() * 1.7}
		_illat.append(e)
		create_tween().tween_method(func(v: float): e.ero = v, 0.0, 1.0, 1.6)

func _illat_rajz(r: Rajz) -> void:
	var kozel := clampf((bluem.position.x - 90.0) / 300.0, 0.0, 1.0)
	_levego.set_shader_parameter("elet", lerpf(float(_levego.get_shader_parameter("elet") if _levego.get_shader_parameter("elet") != null else 0.0), kozel, minf(1.0, r.dt * 1.5)))
	# a jószagú vendégek körül szirmok sodródnak, mögöttük alig látszó derengés
	var sz := ["ffb49e", "f6d6a8", "fffbe6", "e8a8b4"]
	var sorsz := 0
	for f in [ute, uwe, ingrid, heidi]:
		if f:
			Ragyogas.szirmok(r, f.position + Vector2(0, -44), Vector2(26, 46), 7, sz, (0.85 + 0.15 * kozel) * f.modulate.a, sorsz * 0.27)
		sorsz += 1
	for e in _illat:      # ami már kiszabadult, az is szirom: a tárgy fölött lebeg a saját színeivel
		Ragyogas.szirmok(r, e.h, Vector2(17, 22), 4, e.c, 0.85 * float(e.ero), float(e.f))
	if not _szippant.is_empty():
		_szippant.t += r.dt
		var orr := bluem.position + Vector2(-5 if bluem.flip_h else 5, -45)
		for n in 40:
			var u: float = _szippant.t * 0.95 - n * 0.013
			if u <= 0.0 or u >= 1.0:
				continue
			var p: Vector2 = (_szippant.p as Vector2).lerp(orr, smoothstep(0.0, 1.0, u)) + Vector2(sin(u * 8.0 + n), cos(u * 7.0 + n * 1.3)) * 6.0 * (1.0 - u)
			r.p(roundf(p.x), roundf(p.y), 2, 1, Color(_szippant.c[n % 3]))

func _polo2() -> void:
	await _szagol("polo2")

func _polo3() -> void:
	await _szagol("polo3")

func _process(dt: float) -> void:
	super._process(dt)
	if anyu:
		arnyek_kovet(_arny, anyu, Vector2(anyu.position.x - 46.0, 224), _arny_nagy)
	if jatekos != null and not _foglalt:
		_kor(dt)
	for p in _pezsma:
		p.el += dt
		p.p += Vector2(sin(p.el * 2.0 + p.f) * 7.0, -15.0) * dt
	_pezsma = _pezsma.filter(func(p): return p.el < 3.2)

# Kívül a körön (Virág, 2026-12-25: a kisebbségi érzés látványban és mozgásban). Ha Bluem odaér valakihez, az ránéz,
# kedves egy pillanatig, aztán visszafordul a többiekhez. Az ő fényük meleg, Bluemé egy árnyalattal hűvösebb,
# és annál hűvösebb, minél közelebb áll hozzájuk.
var _ranezett := {}
var _huvos := 0.0
func _kor(dt: float) -> void:
	var legkozelebb := 999.0
	for f in [ute, uwe, ingrid, heidi]:
		var d := absf(bluem.position.x - f.position.x)
		legkozelebb = minf(legkozelebb, d)
		var t: float = _ranezett.get(f, 0.0)
		if d < 34.0:
			if t == 0.0:
				f.flip_h = bluem.position.x < f.position.x
			t += dt
			if t > 1.1 and t - dt <= 1.1:
				_visszafordul(f)
			_ranezett[f] = t
		elif d > 60.0 and t > 0.0:
			_ranezett[f] = 0.0
	_huvos = lerpf(_huvos, clampf(1.0 - legkozelebb / 90.0, 0.0, 1.0), minf(1.0, dt * 1.4))
	bluem.modulate = FENY.lerp(Color(0.56, 0.6, 0.82), _huvos)
	for f in [ute, uwe, ingrid, heidi]:
		f.modulate = FENY.lerp(Color(1.0, 0.82, 0.74), 0.35 + 0.5 * _huvos)

# sirály húz el a tó fölött: a hangja vele megy
func _siralyok() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(6.0, 13.0), false).timeout
		if jatekos == null:
			continue
		var p := AudioStreamPlayer2D.new()
		p.stream = load("res://hang/siraly.wav")
		p.volume_db = -13.0
		p.max_distance = 520.0
		p.panning_strength = 1.8
		p.pitch_scale = randf_range(0.92, 1.1)
		var b := randf() < 0.5
		p.position = Vector2(60 if b else 430, 60)
		add_child(p)
		p.play()
		p.create_tween().tween_property(p, "position:x", 430.0 if b else 60.0, 2.4)
		p.finished.connect(p.queue_free)

func _visszafordul(f: AnimatedSprite2D) -> void:
	f.flip_h = {ute: false, uwe: false, ingrid: false, heidi: true}[f]

func _fut() -> void:
	if gyorsan:
		await var_(1.0)
		await _indulas()
		return
	await var_(1.0)
	await mond(ingrid, "n_i1", {"idegen": true, "auto": 1.2})
	await mond(heidi, "n_h1", {"idegen": true, "auto": 1.2})
	iranyit(bluem, 14, 462, 40)
	_siralyok()
	_anyu_nemet()
	sugo("sug_seta")
	_fecsegnek()
	while not (_indul and jatekos != null and not _foglalt):
		await get_tree().process_frame
	_foglalt = true      # innentől nem kezdhet új dologba
	elenged()
	sugo("")
	await var_(1.2)
	await _indulas()

func _anyu_nemet() -> void:      # a háttérben Utéval beszélget; Bluem közben már járkálhat
	await mond(anyu, "n_g1", {"idegen": true, "auto": 1.0})
	await mond(ute, "n_g1b", {"idegen": true, "auto": 0.7})

func _volt(mit: String) -> void:
	_megvolt[mit] = true
	_indul = _megvolt.size() >= 3

# a két lány egymásnak beszél, akárhol áll Bluem
func _fecsegnek() -> void:
	for sor in [[ingrid, "n_i2"], [heidi, "n_h2"], [ingrid, "n_i3"], [heidi, "n_h3"]]:
		await var_(6.0)
		while _foglalt or ui.get_children().any(func(n): return n is Kozeli or n is Buborek):
			await var_(1.0)
			if _indul:
				return
		if _indul or jatekos == null:
			return
		sor[0].flip_h = sor[0] == heidi
		# minél messzebb áll tőlük, annál lyukasabban ér oda
		var q := clampf(absf(bluem.position.x - sor[0].position.x) / 420.0, 0.12, 0.6)
		Beall.szol(self, "sz_" + sor[1], lerpf(-6.0, -20.0, q / 0.6))
		await mond_szoveg(sor[0], Akado.foszlany(Beall.t(sor[1]), q), {"idegen": true, "auto": 1.2, "neman": true})

func _rea(f: AnimatedSprite2D, kulcs: String) -> void:
	f.flip_h = bluem.position.x < f.position.x
	await mond(f, kulcs, {"idegen": true, "auto": 1.1})

# --- a holmik ---
func _tus() -> void:
	await _rea(ute, "n_u1")
	await Kozeli.nyit(self, "tus")
	await _szagol("tus", false)
	_volt("tus")
	ute.flip_h = false
	await mond(ute, "n_u2", {"idegen": true, "auto": 0.9})      # már nem neki szól

func _tok() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.5)
	await Kozeli.nyit(self, "tok")
	allj(bluem)
	if not _megvolt.has("tok"):
		# Ingrid odajön, rámosolyog, és elteszi
		await setal(ingrid, bluem.position.x + 34, 62)
		await _rea(ingrid, "n_i4")
		ingrid.play("nyul")
		await var_(0.7)
		await setal(ingrid, 348, 62)
		ingrid.flip_h = false
		await _szagol("tok", false)
	_volt("tok")

func _polo() -> void:
	await _szagol("polo")
	await _rea(ingrid, "n_i5")
	await mond(anyu, "n_a0", {"auto": 1.2})      # Ingrid nem érti, és odaadja
	ingrid.play("nyul")
	await var_(0.6)
	bluem.sprite_frames = load(ALAK["bluem_polo"][0])
	bluem.play("idle")
	Beall.hang("eso", -14.0, 0.6)
	for i in 60:
		_pezsma.append({"p": bluem.position + Vector2(randf_range(-14, 14), randf_range(-46, -6)), "el": randf_range(-1.2, 0.0), "f": randf() * TAU, "c": Color(["fffbe6", "f6d6a8", "ffb49e"].pick_random())})
	for i in 2:      # megpördül benne
		bluem.flip_h = not bluem.flip_h
		await var_(0.28)
	allj(ingrid)
	await mond(anyu, "n_g2", {"idegen": true, "auto": 1.2})
	await _rea(heidi, "n_h4")
	await var_(0.3)
	ingrid.flip_h = false      # egymásnak nevetnek
	heidi.flip_h = true
	mond(ingrid, "n_i6", {"idegen": true, "auto": 0.7})
	await mond(heidi, "n_h5", {"idegen": true, "auto": 0.9})
	_volt("polo")

func _kirako() -> void:
	bluem.flip_h = false
	if not _megvolt.has("kirako"):
		await _szagol("kirako")      # a doboz: karton és festék
		await _rea(heidi, "n_h6")
	if await Kozeli.nyit(self, "kirako", 1 if not _megvolt.has("kirako") else 3) == "kesz":
		await mond(heidi, "n_h7", {"idegen": true, "auto": 0.9})
		_volt("kirako")

func _kifesto() -> void:
	bluem.flip_h = false
	await _szagol("kifesto")
	if await Kozeli.nyit(self, "kifesto") == "kesz":
		_volt("kifesto")

# --- apróságok ---
func _torolkozo() -> void:      # a ló füle megrándul, és ránéz
	_ful = 1.0
	Beall.hang("eso", -10.0, 2.3)
	create_tween().tween_property(self, "_ful", 0.0, 1.4)
	await _szagol("torolkozo")

func _siel() -> void:
	bluem.flip_h = false
	if _sielo < 0.0:
		_sielo = 0.0
		Beall.hang("motor", -20.0, 1.8)
	await var_(0.3)

func _papucsok() -> void:      # belebújik a nagy szandálba: csattog
	await _szagol("szandal")
	_papucs = true
	bluem.set_meta("hang", -60.0)
	lepett.connect(func(f):
		if f == bluem and _papucs:
			Beall.hang("kattan", -11.0, randf_range(0.55, 0.68)))
	Beall.hang("kattan", -8.0, 0.6)
	await var_(0.3)

const NYARALO := preload("res://art/fejezet2/nyaralo.png")
var _supped := 0.0      # mennyire süpped be az ágy Bluem alatt
var _parna := 0.0
func _agy_rajz(r: Rajz) -> void:
	for i in range(-13, 12):
		var d := roundf(_supped * (1.0 - absf(i) / 14.0))
		if d > 0.0:
			r.p(79 + i, 162, 1, d, Color("4a2e1e"))
			r.draw_texture_rect_region(NYARALO, Rect2(79 + i, 162 + d, 1, 12), Rect2(79 + i, 162, 1, 12))
	var p := roundf(_parna)
	if p > 0.0:
		r.draw_texture_rect_region(NYARALO, Rect2(62, 150, 28, 12), Rect2(92, 150, 28, 12))
		r.draw_texture_rect_region(NYARALO, Rect2(62, 162, 28, 2), Rect2(94, 162, 28, 2))
		r.draw_texture_rect_region(NYARALO, Rect2(62, 150 - p, 26, 13), Rect2(62, 150, 26, 13))

func _agy() -> void:      # leül az ágy szélére, és rugózik rajta, amíg anyu oda nem néz
	await setal(bluem, 86, 60)
	var ul := Sprite2D.new()
	ul.texture = load("res://art/haz/bluem_%s_ul.png" % ("polo" if "polo" in bluem.sprite_frames.resource_path else "nyar"))
	ul.hframes = 3
	ul.offset = Vector2(0, -43)
	ul.position = Vector2(84, 196)
	ul.modulate = bluem.modulate
	ul.material = bluem.material
	ul.z_index = -6
	add_child(ul)
	bluem.visible = false
	var tw: Tween
	for m in [0.0, 4.0, 8.0, 11.0, 13.0, 9.0]:
		ul.frame = 1 if m > 7.0 else 0
		tw = create_tween()      # berogy, és a rugó feldobja
		tw.tween_property(self, "_supped", 4.0, 0.09)
		tw.parallel().tween_property(ul, "position:y", 198.0, 0.09)
		tw.tween_callback(func(): Beall.hang("agyrugo", -9.0, randf_range(0.92, 1.1)))
		tw.tween_property(self, "_supped", 2.0 if m < 1.0 else 0.0, 0.1)
		tw.parallel().tween_property(ul, "position:y", 196.0 - m, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(self, "_parna", m * 0.5, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(ul, "position:y", 196.0, 0.17 if m > 1.0 else 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(self, "_parna", 0.0, 0.16)
		await tw.finished
	var elozo := anyu.flip_h
	anyu.flip_h = not elozo
	ul.frame = 0
	_supped = 2.0
	await var_(1.0)      # megáll, mint aki csak ott üldögél
	_supped = 0.0
	ul.queue_free()
	bluem.visible = true
	await var_(0.3)
	anyu.flip_h = elozo

# --- a tó az ablakban: vízisíző húz el a motorcsónak mögött ---
func _ki(r: Rajz, x: float, y: float, w: float, c: Color) -> void:      # csak az üvegre rajzol, a függönyre és a keretre nem
	for q in [Vector2(202, 241), Vector2(250, 287)]:
		var a := maxf(x, q.x)
		var b := minf(x + w, q.y)
		if b > a:
			r.p(a, y, roundf(b) - roundf(a), 1, c)

func _to_rajz(r: Rajz) -> void:
	for i in 22:
		var y := 130.0 + (i * 13) % 38
		if fposmod(r.t * 0.6 + i * 0.41, 1.0) < 0.45:
			_ki(r, 214.0 + sin(i * 7.7) * (6.0 + (y - 128.0) * 0.5) - 3.0, y, 4 + i % 5, Color("fffbe6"))
	if _sielo < 0.0:
		if fposmod(r.t, 17.0) > 16.95:
			_sielo = 0.0
		return
	_sielo += r.dt * 0.16
	if _sielo > 1.0:
		_sielo = -1.0
		return
	var x := lerpf(320.0, 120.0, _sielo)
	var s := Color("221e30")
	var ugrik := maxf(0.0, sin((_sielo - 0.45) * 18.0)) * 9.0 if _sielo > 0.45 and _sielo < 0.62 else 0.0
	for q in [[-2, 2, 12], [0, 3, 14], [3, 4, 9]]:      # csónak
		_ki(r, x + q[0], 142 + q[1], q[2], s)
	_ki(r, x + 5, 142, 3, s)
	_ki(r, x + 5, 140, 2, s)
	for i in 30:      # kötél
		_ki(r, x + 13 + i, 143 - (1 if i > 10 else 0) - roundf(ugrik * i / 30.0), 1, Color("6b5c8a"))
	var sx := x + 45.0
	var sy := 149.0 - roundf(ugrik)
	for q in [[1, -11, 3], [1, -10, 3], [-3, -8, 6], [1, -7, 4], [2, -6, 3], [3, -5, 3], [2, -4, 3], [1, -3, 3], [0, -2, 3], [-3, -1, 8], [-4, 0, 9]]:
		_ki(r, sx + q[0], sy + q[1], q[2], s)
	for i in 16:      # felvert víz
		var h := fposmod(r.t * 2.2 + i * 0.19, 1.0)
		if ugrik < 2.0:
			_ki(r, sx + 5 + h * 15 + i % 3, sy + 1 - sin(h * PI) * (3 + i % 5), 1 + i % 2, Color("fffbe6"))
		_ki(r, x + 12 + h * 12, 146 - sin(h * PI) * 2.0, 2, Color("c8dad2"))

func _elo_rajz(r: Rajz) -> void:
	if _ful > 0.0:      # a törölköző barna lova: fülmozdulat, pislogás, tekintet
		var e := 1.0 if fposmod(_ful * 7.0, 1.0) < 0.5 else 0.0
		r.p(110 + e, 67, 3, 4, Color("8a5632"))
		r.p(112 + e, 66, 2, 3, Color("a46c3e"))
		for x in [94, 109]:
			r.p(x, 92, 3, 3, Color("8a5632"))
			if _ful < 0.8 and _ful > 0.15:
				r.p(x + (1 if bluem.position.x > 112 else 0), 92, 2, 2, Color("1e1520"))
	if _papucs:
		var l := -1.0 if bluem.flip_h else 1.0
		r.z_index = 1
		r.p(bluem.position.x - 7 + l * 2, bluem.position.y, 15, 2, Color("d8c596"))
		r.p(bluem.position.x - 7 + l * 2, bluem.position.y + 1, 15, 1, Color("4a2e1e"))
	for p in _pezsma:
		if p.el > 0.0:
			r.p(p.p.x, p.p.y, 1, 1, Color(p.c, minf(1.0, 3.2 - p.el)))
	if _lampa > 0.0:      # a fényszóró végigsöpör a falon; a kirakó három lova árnyékként fut előtte
		var x := lerpf(-160.0, 560.0, _lampa)
		for y in range(30, 203, 2):
			var w := 150.0 + sin(y * 0.02) * 20.0
			r.p(x - w / 2.0 + (y - 110) * 0.3, y, w, 2, Color(1.0, 0.93, 0.7, 0.34))
		for i in 3:
			var k := int(r.t * 13.0 + i * 3) % 8
			var m: float = [1.5, 1.25, 0.85][i]
			r.draw_texture_rect_region(Puszta.PONI, Rect2(roundf(x - 60 - i * 62), roundf(196 - 84 * m), 110 * m, 90 * m), Rect2(k * 110 + 0, 90, 110, 90), Color(0.05, 0.03, 0.08, 0.72))

# --- indulás, és anyu kérdése ---
func _indulas() -> void:
	uwe.flip_h = false
	Beall.hang("csippan", -14.0, 2.0)      # kocsikulcs
	await mond(uwe, "n_w1", {"idegen": true, "auto": 1.4})
	mond(heidi, "n_h8", {"idegen": true, "auto": 0.6})
	setal(heidi, 318, 74)
	await setal(ingrid, 268, 74)
	uwe.flip_h = true
	setal(ute, 158, 50)
	await setal(bluem, 212, 50)
	bluem.flip_h = true
	await var_(0.3)
	ute.flip_h = true
	await mond(ute, "n_u3", {"idegen": true, "auto": 1.3})      # anyutól kérdezi
	anyu.flip_h = false
	await var_(0.9)
	await mond(anyu, "n_g3", {"idegen": true, "auto": 1.0})
	kovetkezo_arny(1.7, 2.0)
	await mond(anyu, {"csend": "n_a5c", "nem": "n_a5n"}.get(Beall.otthon, "n_a5"), {"auto": 1.3})
	await mond(anyu, "n_a1")
	Beall.hatterhang("", 0)
	await var_(0.7)
	var valasz: Array = await Akado.fut(self, bluem, ["n_e1", "n_e2", "n_e3"], ["n_v1", "n_v2", "n_v3", "n_v4"], {
		"hossz": 21.0, "rag": 0.85,
		"kozbe": [
			[4.5, func(): mond(anyu, "n_a2", {"auto": 1.0})],
			[8.5, func(): mond(uwe, "n_w2", {"idegen": true, "auto": 0.9})],
			[12.5, func(): mond(anyu, "n_a3", {"auto": 1.1})],
		]})
	await var_(0.2)
	await mond_szoveg(bluem, valasz[2], {"auto": 1.0})
	await var_(0.8)
	# bármi lett belőle, erre is van mondat
	create_tween().tween_property(_arny, "modulate:a", 0.8, 1.2)
	demon(_arny, 1.0, 2.2, 2.4)
	kovetkezo_arny(2.0, 0.9)
	await mond(anyu, ["n_r0", "n_r1", "n_r2", "n_r3", "n_r4"][int(valasz[1]) + 1])
	Tuske.ra(bluem)
	Beall.hang("csepp", -10.0, 0.4)
	kovetkezo_arny(1.25, 2.4)
	await var_(1.6)
	ute.flip_h = false
	await mond(ute, "n_u4", {"idegen": true, "auto": 1.3})
	# amit mondott, azt kapja: ha örült, választhat; ha a pénzt féltette, a fogat jut; ha mindegy volt neki, nélküle döntenek;
	# ha lemondott róla vagy nem szólt, indulnak, és utánuk kell futnia, különben marad
	var hova := "fogat"
	match int(valasz[1]):
		0: hova = await Kozeli.nyit(self, "valaszt")
		1, 2: pass
		_: hova = await _utanuk()
	if hova == "marad":
		await _marad()
	else:
		await mond(ute, "n_u5", {"idegen": true, "auto": 0.8})
		setal(heidi, 250, 60)
		setal(ingrid, 236, 60)
		await var_(0.5)
		setal(ute, 236, 52)
		setal(uwe, 246, 40)
		await setal(bluem, 228, 34)
		_m.create_tween().tween_property(_m, "color", Color(1.25, 1.05, 0.8), 0.8)
		await var_(0.6)
	vege.emit(hova)

func _utanuk() -> String:
	for f in [heidi, ingrid, ute, uwe]:
		setal(f, 246, 38)
	await var_(0.5)
	var el := {"k": false}
	var x0 := bluem.position.x
	hely(232, 246, func(): el.k = true, true, true, Vector2(240, 140))
	helyek[-1].fo = true
	iranyit(bluem, minf(x0, 150), 414, 58)
	sugo("sug_jar")
	var t := 0.0
	while t < 9.0 and not el.k:
		t += get_process_delta_time()
		for f in [heidi, ingrid, ute, uwe]:      # egyenként kimennek
			f.modulate.a = move_toward(f.modulate.a, 0.35, get_process_delta_time() * 0.07)
		await get_tree().process_frame
	elenged()
	sugo("")
	if el.k:
		for f in [heidi, ingrid, ute, uwe]:
			f.modulate.a = 1.0
	return "fogat" if el.k else "marad"

func kovetkezo_arny(mekkora: float, t: float) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_arny_nagy", mekkora, t)

# elmennek; Bluem a kirakóhoz ül, és az autó fénye végigfut a falon
func _marad() -> void:
	await mond(heidi, "n_h9", {"idegen": true, "auto": 0.8})
	for f in [uwe, ingrid, heidi, ute]:
		setal(f, 246, 54)
	setal(anyu, -40, 34)
	await var_(1.8)
	for f in [uwe, ingrid, heidi, ute]:
		create_tween().tween_property(f, "modulate:a", 0.0, 0.7)
	await var_(1.0)
	Beall.hang("kattan", -4.0, 0.5)
	Beall.hatterhang("motor", -16.0)
	create_tween().tween_property(_m, "color", Color(0.52, 0.42, 0.68), 4.0)
	await setal(bluem, 414, 34)
	bluem.flip_h = false
	await var_(0.5)
	await Kozeli.nyit(self, "kirako", 5)
	Beall.hang("motor", -8.0, 1.0)
	_lampa = 0.01
	var tw := create_tween()
	tw.tween_property(self, "_lampa", 1.0, 3.4)
	bluem.flip_h = true
	await var_(1.7)
	bluem.flip_h = false
	if tw.is_valid():
		await tw.finished
	_lampa = 0.0
	Beall.hatterhang("", 0)
	await var_(1.6)
