extends Jelenet
# A határ kívülről: a fakó okker FranChia a sorompónál áll. Bent csak szürke profilok látszanak.
# A sötétből egy szarvas, túl nagy alak jön a kocsi felé, lépésenként kialszik előtte a fény. A hátsó ablaknál, a lámpa
# alatt összehúzódik: egy fáradt határőr. Bevilágít, kettőt koppint a tetőre, és visszamegy (Virág, 2026-12-25: „démonból emberré váló”).
# A kocsi egyenletesen gurul, zökkenő nélkül (Virág, 2026-12-25: „ne zökkenjen”). Szöveg nincs, magyarázat sincs.

const MEGALL := 196.0
const FORGO := Vector2(446, 186)

var _kocsi: Sprite2D
var _cso: Villodzas
var _or: AnimatedSprite2D
var _arny: AnimatedSprite2D
var _legkor: ShaderMaterial
var _nyalab := 0.0        # a zseblámpa ereje
var _irany := 0.0         # merre néz a fénye
var _elol: Node2D
var _csepp: Array = []
var _zold := false
var _sorompo := 0.0      # 0: csukva, 1: fent

func _ready() -> void:
	super._ready()
	hatter(load("res://art/auto/hatar.png"))
	Ablak.hataror(self)
	_kocsi = Sprite2D.new()
	_kocsi.texture = load("res://art/auto/franchia.png")
	_kocsi.centered = false
	_kocsi.position = Vector2(MEGALL, 156)
	_kocsi.modulate = Color(0.86, 0.84, 0.94)
	add_child(_kocsi)
	_arny = figura("or_arny", -40, 217)
	_arny.set_meta("hang", -8.0)
	_or = figura("or", 184, 216)
	_or.visible = false
	_cso = Villodzas.uj([Rect2(231, 88, 26, 2), Rect2(285, 88, 26, 2)], Rect2(158, 86, 322, 120), 0.3)
	add_child(_cso)
	_elol = Node2D.new()
	_elol.z_index = 3
	_elol.draw.connect(_rajz)
	add_child(_elol)
	add_child(Hatas.uj("zapor", [Rect2(0, 0, 150, 210), Rect2(150, 0, 330, 88)], 130, [Color(0.7, 0.78, 0.95, 0.24), Color(0.82, 0.88, 1.0, 0.16)]))
	fenyforras([[Vector2(80, 98), 150.0, Color(1.0, 0.93, 0.74, 0.75)], [Vector2(240, 90), 170.0, Color(0.7, 0.88, 1.0, 0.7)], [Vector2(362, 145), 110.0, Color(1.0, 0.86, 0.55, 0.8)]])      # utcalámpa, tető alatti csövek, az őrbódé ablaka
	_legkor = legkor({"feny": Vector2(330, 150), "sugar": Vector2(280, 170), "sotet": 0.5, "kod": Vector2(160, 210), "kod_ero": 0.7, "kod_szin": Color(0.42, 0.48, 0.66)})
	tukor(480.0, 217.0, 0.0, 0.5)
	_apro()
	Beall.hatterhang("motor", -12.0)
	Beall.hatterhang("eso", -14.0, true)
	_fut()

func _fut() -> void:
	_elozo = _kocsi.position.x
	Beall.hatterhang("", 0)
	await var_(0.9)
	_cso.indul()
	lepett.connect(_lepes)
	create_tween().tween_method(_sotetul, 0.5, 0.82, 3.6)
	await setal(_arny, 180.0, 60.0)
	await var_(0.5)
	# a lámpa alatt emberré húzódik össze
	Beall.hang("ding", -26.0, 0.4)
	create_tween().tween_method(_sotetul, 0.82, 0.5, 1.3)
	_arny.speed_scale = 1.0
	_arny.play("emberre")
	await _arny.animation_finished
	_or.position.x = _arny.position.x
	_or.visible = true
	_or.modulate = Color(0.12, 0.13, 0.2)
	_arny.visible = false
	_cso.megall()
	create_tween().tween_property(_or, "modulate", Color(0.86, 0.86, 0.96), 0.5)
	await var_(0.6)
	# bevilágít: a fény végigmegy a hátsó ülésen
	Beall.hang("kattan", -12.0, 1.1)
	_or.play("nyul")
	await var_(0.35)
	_nyalab = 1.0
	_irany = -0.16
	var tf := create_tween().set_trans(Tween.TRANS_SINE)
	tf.tween_property(self, "_irany", 0.02, 0.9)
	tf.tween_interval(0.3)
	tf.tween_property(self, "_irany", -0.2, 0.7)
	await tf.finished
	await var_(0.25)
	_nyalab = 0.0
	Beall.hang("kattan", -12.0, 1.0)
	await var_(0.3)
	# kettőt koppint a kocsira: mehetnek
	for k in 2:
		_or.frame = 3
		await var_(0.1)
		_or.frame = 5
		Beall.hang("lepes", -4.0, 1.5)
		_kocsi.position.y = 157
		await var_(0.07)
		_kocsi.position.y = 156
		await var_(0.12)
	await var_(0.3)
	_or.set_meta("hang", -14.0)
	await setal(_or, 408.0, 46.0)
	var tw := create_tween()
	tw.tween_property(_or, "modulate:a", 0.0, 0.3)
	await var_(0.7)
	Beall.hatterhang("motor", -20.0)
	_zold = true
	Beall.hang("kattan", -14.0, 0.8)
	await var_(0.4)
	var tw2 := create_tween()
	tw2.tween_property(self, "_sorompo", 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	await tw2.finished
	Beall.hatterhang("motor", -11.0)
	var kerek := Beall.hurok(self, "kerek")      # a jelenettel együtt elhallgat, nem lóg át a boltba
	var tk := create_tween()
	tk.tween_property(kerek, "volume_db", -14.0, 0.6)
	tk.tween_property(kerek, "volume_db", -60.0, 1.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	var tw3 := create_tween()
	tw3.tween_property(_kocsi, "position:x", 520.0, 3.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await var_(2.8)
	vege.emit(null)

func _sotetul(v: float) -> void:
	_legkor.set_shader_parameter("sotet", v)

# az árnyalak lépései alatt felfröccsen a víz, és megremeg a kocsi
func _lepes(f: Node) -> void:
	if f != _arny:
		return
	for i in 7:
		_csepp.append({"p": _arny.position + Vector2(randf_range(-6, 30), -1), "v": Vector2(randf_range(-40, 40), randf_range(-46, -16)), "e": randf_range(0.25, 0.5)})
	if _arny.position.x > 90.0:
		_kocsi.position.y = 157
		await var_(0.08)
		_kocsi.position.y = 156

# apróságok, amíg várnak: tábla, tócsák, és szempár a fák között
func _apro() -> void:
	var p := Piszka.uj(self)
	var kep := "res://art/auto/hatar.png"
	var tabla := Targy.uj(self, kep, Rect2(92, 138, 34, 21), [[Rect2(126, 138, 33, 21), Vector2(92, 138)]], PackedVector2Array(), -9)
	p.be(Rect2(92, 138, 34, 20), func():
		tabla.lok(3.0, 7.0)
		Beall.hang("kattan", -8.0, 0.4), 2.5)
	for x in [26, 246]:
		p.be(Rect2(x, 221 if x < 100 else 235, 54, 10), func():
			Beall.hang("csepp", -4.0, 0.7)
			Mutatvany.szor(self, 4, 34, Rect2(x + 10, 226 if x < 100 else 238, 34, 3), Vector2(-40, 40), Vector2(-80, -24), 220.0, 0.8, [Color("7c8fae"), Color("b2c0d8")]), 1.0)
	p.be(Rect2(90, 172, 40, 14), func():      # a szempár a fák között
		Beall.hang("eso", -8.0, 2.0)
		var r := Rajz.uj(self, -8, func(r: Rajz):
			var x := 112.0 - r.t * 46.0
			var y := 199.0 - maxf(0.0, sin(minf(r.t * 4.0, PI))) * 15.0
			r.minta(Mutatvany.CICA[int(r.t * 9.0) % Mutatvany.CICA.size()], Vector2(roundf(x), roundf(y)), {"a": Color("07080f")}, true))
		get_tree().create_timer(4.6, false).timeout.connect(func(): if is_instance_valid(r): r.queue_free()), 9.0)

var _elozo := 0.0
func _process(dt: float) -> void:
	super._process(dt)
	var v := (_kocsi.position.x - _elozo) / maxf(dt, 0.001)
	_elozo = _kocsi.position.x
	if v > 20.0:
		for kerek in [30.0, 120.0]:
			if randf() < 0.7:
				_csepp.append({"p": _kocsi.position + Vector2(kerek, 58), "v": Vector2(randf_range(-46, -14), randf_range(-30, -10)), "e": randf_range(0.2, 0.45)})
	for c in _csepp:
		c.v.y += 160.0 * dt
		c.p += c.v * dt
		c.e -= dt
	_csepp = _csepp.filter(func(c): return c.e > 0.0)
	_elol.queue_redraw()

func _rajz() -> void:
	if _nyalab > 0.0:
		var k := _or.position + Vector2(15, -33)
		var u := Vector2(cos(_irany), sin(_irany))
		var n := u.orthogonal()
		for r in [[112.0, 20.0, 0.2], [92.0, 12.0, 0.24]]:
			_elol.draw_colored_polygon(PackedVector2Array([k + n, k + u * r[0] + n * r[1], k + u * r[0] - n * r[1], k - n]), Color(1.0, 0.93, 0.7, r[2]))
		_elol.draw_rect(Rect2(k.round() - Vector2(1, 1), Vector2(3, 2)), Color("fff3cf"))
	# lámpa: a pirosból zöld
	if _zold:
		_elol.draw_rect(Rect2(418, 136, 8, 8), Color("2e2230"))
		_elol.draw_rect(Rect2(418, 148, 8, 8), Color("62a052"))
		_elol.draw_rect(Rect2(419, 149, 3, 3), Color("d8e8c4"))
	# sorompó: piros-fehér kar, egész pixelekből
	_elol.draw_rect(Rect2(443, 184, 7, 32), Color("4a4e62"))
	_elol.draw_rect(Rect2(443, 184, 1, 32), Color("7c8094"))
	var a := PI - _sorompo * PI * 0.47
	var dir := Vector2(cos(a), -sin(a))
	for i in range(0, 76):
		var p := (FORGO + dir * float(i)).round()
		_elol.draw_rect(Rect2(p.x - 1, p.y - 1, 3, 3), Color("e0303c") if (i / 11) % 2 == 0 else Color("dfe9e2"))
	_elol.draw_rect(Rect2(FORGO.x - 3, FORGO.y - 3, 7, 7), Color("30354c"))
	for c in _csepp:
		_elol.draw_rect(Rect2(c.p.round(), Vector2(1, 1)), Color(0.75, 0.84, 0.95, clampf(c.e * 2.0, 0.0, 0.6)))
