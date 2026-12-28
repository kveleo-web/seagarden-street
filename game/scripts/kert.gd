extends Jelenet
# Az ovi udvara (Virág, 2026-12-28): a gyerekek körben játszanak, és ahogy Bluem odaér, összezárul a kör. Nem mondanak semmit.
# Bejutni nem lehet. Mellette ott a homokozó, a fa, a tócsa: ha egyedül játszva a végére jut a várnak, kisüt a nap a kertben, és a kör (kor_lift.gd) megszakad.
# Az ajtón bármikor bemehet; akkor nem történt semmi. vege: örült-e.

const TALP := 212.0
const HIDEG := Color(0.66, 0.72, 0.9)
const NAPOS := Color(1.06, 0.98, 0.86)
var bluem: AnimatedSprite2D
var _gy: Array = []
var _kx := 300.0
var _zar := 0.0              # mennyire zárt a kör
var _szog := 0.0
var _nap := 0.0
var _orul := false
var _torony := 0
var _level := 0              # 1: a kezében, 2: a várban
var _repul := -1.0
var _t := 0.0
var _zapor: Node

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/ovi_kint.png"))
	Leng.fenyek(self, load("res://art/fejezet1/ovi_kint.png"), Rect2i(0, 60, 212, 140))
	_zapor = Hatas.uj("zapor", [Rect2(0, 0, 480, 210)], 60, [Color(0.72, 0.78, 0.9, 0.16), Color(0.82, 0.86, 0.95, 0.1)])
	add_child(_zapor)
	for i in 3:
		_gy.append(figura(["ovis_a", "ovis_b", "ovis_c"][i], 300, TALP - 2))
	bluem = figura("bluem", 404, TALP, true)
	bluem.z_index = 2
	tukor(480.0, 213.0, 480.0, 0.6)
	add_child(Tocsa.uj(self, [[112, 211, 46], [196, 214, 30], [330, 211, 54]]))
	fenyforras([[Vector2(425, 160), 170.0, Color(1.0, 0.88, 0.66, 0.95)], [Vector2(255, 155), 130.0, Color(1.0, 0.85, 0.6, 0.55)]])
	legkor({"feny": Vector2(420, 170), "sugar": Vector2(330, 190), "sotet": 0.4, "kod": Vector2(150, 206), "kod_ero": 0.6, "kod_szin": Color(0.55, 0.61, 0.76)})
	Rajz.uj(self, -7, _feny)
	Rajz.uj(self, -6, _var)
	if Beall.allat:
		Rajz.uj(self, 1, _kutya)
	kamerat(1.0, 135.0, bluem)
	Beall.hatterhang("eso", -20.0)
	hely(415, 480, _be, true, false, Vector2(452, 128))
	targy(76, 110, _homok, Rect2(72, 176, 44, 26), Vector2(92, 184))
	diszlet(18, 46, _fa, Rect2(0, 100, 62, 104), Vector2(33, 172))
	_indul()

func _indul() -> void:
	await var_(0.7)
	iranyit(bluem, 14, 430, 44)
	sugo("sug_jar")

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_nap = move_toward(_nap, 1.0 if _orul else 0.0, dt * 0.35)
	for f in _gy + [bluem]:
		if f:
			f.modulate = HIDEG.lerp(NAPOS, _nap * (1.0 if f == bluem else 0.45))
	if _zapor:
		_zapor.modulate.a = 1.0 - _nap
	if _gy.is_empty() or bluem == null:
		return
	# a kör: forog, amíg senki nincs a közelben; ha Bluem odaér, befelé fordulnak, és arrébb húzódnak
	var tav := absf(bluem.position.x - _kx)
	var volt := _zar
	_zar = move_toward(_zar, 1.0 if tav < 62.0 else 0.0, dt * (2.4 if tav < 62.0 else 0.7))
	if volt < 0.5 and _zar >= 0.5:
		Beall.hang("suttog", -22.0, 1.5)
	if tav < 46.0:
		var ir := signf(_kx - bluem.position.x) if tav > 1.0 else 1.0
		if (_kx > 385.0 and ir > 0.0) or (_kx < 215.0 and ir < 0.0):
			ir = 0.0
		_kx += ir * dt * 26.0
	_szog += dt * lerpf(1.1, 0.0, _zar)
	var rx := lerpf(25.0, 11.0, _zar)
	for i in 3:
		var f: AnimatedSprite2D = _gy[i]
		var a := _szog + i * TAU / 3.0
		if _zar > 0.0:      # zárt körben egymás mellett állnak
			a = lerp_angle(a, [PI, PI * 0.5, 0.0][i], _zar)
		var hova := Vector2(_kx + cos(a) * rx, TALP - 2.0 + sin(a) * 3.0)
		var d := hova - f.position
		f.position = f.position.move_toward(hova, dt * 60.0)
		if _zar > 0.6 and d.length() < 1.0:
			if f.animation != "idle":
				allj(f)
			f.flip_h = hova.x > _kx + 1.0
		else:
			if absf(d.x) > 0.1:
				f.flip_h = d.x < 0.0
			if f.animation != "walk":
				f.play("walk")
	if _sugo_kulcs == "sug_jar" and bluem.position.x < 330.0:
		sugo("")

# --- egyedül ---
func _fa() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	Beall.hang("nesz_papir", -14.0, 1.4)
	Mutatvany.szor(self, 1, 12, Rect2(14, 150, 40, 14), Vector2(-10, 12), Vector2(6, 20), 14.0, 2.6, [Color("c25e36"), Color("e08a2a"), Color("a44228")], 206.0, 2.0)
	await var_(0.7)
	if _level == 0:
		_level = 1
	allj(bluem)

func _homok() -> void:
	bluem.flip_h = bluem.position.x > 96.0
	bluem.play("nyul")
	Beall.hang("lepes", -16.0, 0.7)
	await var_(0.6)
	if _torony < 5:
		_torony += 1
		Mutatvany.szor(self, 1, 8, Rect2(90, 190, 14, 4), Vector2(-10, 10), Vector2(-26, -10), 90.0, 0.6, [Color("c8a872"), Color("a8875a")], 198.0)
	allj(bluem)
	if _torony >= 4 and _level < 2:
		if _level == 1:
			await _zaszlo()
		elif _torony >= 5:      # nem keresett levelet: hoz egyet a szél
			_repul = 0.0
			await get_tree().create_timer(1.7, false).timeout
			await _zaszlo()

func _zaszlo() -> void:
	_level = 2
	Beall.hang("csillam", -14.0)
	await var_(0.5)
	_orul = true
	helyek.clear()
	elenged()
	Beall.hatterhang("", 0)
	await get_tree().create_timer(1.5, false).timeout
	for i in 3:      # ugrál körülötte
		bluem.flip_h = not bluem.flip_h
		Beall.hang("lepes", -14.0, 1.6)
		var tw := create_tween().set_trans(Tween.TRANS_QUAD)
		tw.tween_property(bluem, "position:y", TALP - 9.0, 0.17).set_ease(Tween.EASE_OUT)
		tw.tween_property(bluem, "position:y", TALP, 0.17).set_ease(Tween.EASE_IN)
		await tw.finished
		await get_tree().create_timer(0.12, false).timeout
	Beall.hang("harmonika", -20.0)
	iranyit(bluem, 14, 236, 60)
	var t := 0.0
	while t < 9.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	elenged()
	vege.emit(true)

func _be() -> void:
	elenged()
	helyek.clear()
	sugo("")
	await setal(bluem, 426, 34)
	await var_(0.5)
	vege.emit(false)

# --- rajz ---
func _feny(r: Rajz) -> void:
	if _nap <= 0.0:
		return
	Ragyogas.fenyfolt(r, Vector2(98, 178), 240, 150, Color(1.0, 0.84, 0.52, 0.42 * _nap))
	for i in 5:      # ferde, pöttyös sugarak, a felhők közül
		for y in range(20, 204, 2):
			var x := 6.0 + i * 30.0 + (y - 20) * 0.34
			for q in range(0, 9 + i % 2 * 5, 2):
				if (Para.BAYER[(y / 2 % 4) * 4 + (int(x) + q) / 2 % 4] + 0.5) / 16.0 < _nap * (0.2 + 0.1 * sin(_t * 0.7 + i)):
					r.p(x + q, y, 2, 1, Color(1.0, 0.88, 0.62, 0.3))

func _var(r: Rajz) -> void:
	for i in mini(Beall.homok, 3):      # amit reggel, befelé menet csinált
		r.p(78 + i * 5, 195, 4, 3, Color("a8875a"))
		r.p(78 + i * 5, 195, 3, 1, Color("d2b27a"))
	var c := [Color("8a6c46"), Color("a8875a"), Color("c8a872"), Color("e2c890")]
	if _torony > 0:
		r.p(93, 194, 20, 4, c[1])
		r.p(93, 194, 20, 1, c[2])
	for q in [[1, 94, 9], [2, 107, 9], [3, 100, 15], [4, 98, 7]]:
		if _torony < q[0]:
			continue
		if q[0] == 4:      # fal és kapu
			r.p(97, 188, 12, 7, c[1])
			for i in 3:
				r.p(98 + i * 4, 186, 2, 2, c[2])
			r.p(102, 191, 3, 7, c[0])
			continue
		var x: float = q[1]
		var h: float = q[2]
		r.p(x, 195 - h, 5, h, c[1])
		r.p(x, 195 - h, 2, h, c[2])
		r.p(x + 4, 195 - h, 1, h, c[0])
		r.p(x - 1, 194 - h, 7, 2, c[2])
		r.p(x - 1, 193 - h, 2, 1, c[3])
		r.p(x + 2, 193 - h, 1, 1, c[3])
		r.p(x + 4, 193 - h, 2, 1, c[2])
	var l := Vector2(102, 172)
	if _repul >= 0.0 and _level < 2:
		_repul += r.dt
		var u := minf(1.0, _repul / 1.6)
		l = Vector2(20, 110).lerp(l, u) + Vector2(sin(u * 9.0) * 8.0 * (1.0 - u), 0)
	elif _level == 1:
		l = bluem.position + Vector2(-8 if bluem.flip_h else 5, -19)
	elif _level < 2:
		return
	if _level == 2:
		r.p(102, 172, 1, 8, c[0])
	var b := int(_t * 3.0) % 2
	r.p(l.x + 1, l.y, 5, 1, Color("e08a2a"))
	r.p(l.x + 1, l.y + 1, 7 - b, 2, Color("c25e36"))
	r.p(l.x + 1, l.y + 3, 4, 1, Color("a44228"))

# aki a határon megsimogatta, ahhoz odatelepszik egy
func _kutya(r: Rajz) -> void:
	var sz := {"a": Color("8a5a3a"), "b": Color("64402c"), "c": Color("b88a5c"), "d": Color("1d1520"), "e": Color("8a5a3a")}
	for k in sz:
		sz[k] = (sz[k] as Color) * HIDEG.lerp(NAPOS, _nap)
	var f := int(_t * (8.0 if _nap > 0.2 else 1.6)) % 2
	r.p(121, 210, 15, 1, Color(0.03, 0.02, 0.07, 0.4))
	r.minta(Mutatvany.KUTYA, Vector2(120, 195), sz, true)
	r.p(133, 208 - f * 2, 3, 1, sz.b)
