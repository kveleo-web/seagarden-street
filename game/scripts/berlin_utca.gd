extends Jelenet
# A hotel mellől a metróhoz (Virág, 2026-12-28): egyenesen rálátni a toronyra. Esik a hó, senki nem beszél.
# Ha megáll és fölnéz, elhallgat a város. Más nem történik.

const TALP := 240.0
var bluem: AnimatedSprite2D
var _pehely: Array = []
var _nyom: Array = []
var _lassu := 1.0            # a hóesés sebessége
var _varos: AudioStreamPlayer

func _ready() -> void:
	super._ready()
	hatter(load("res://art/berlin/utca.png"))
	for i in 150:
		_pehely.append({"p": Vector2(randf() * 640.0, randf() * 270.0), "r": i % 3, "f": randf() * TAU})
	Rajz.uj(self, -9, _fenyek)
	Rajz.uj(self, -1, func(r: Rajz):
		for n in _nyom:
			r.p(n.x - 2, n.y, 5, 2, Color("8494b8"))
			r.p(n.x - 1, n.y + 1, 4, 1, Color("a4b2d0")))
	bluem = figura("bluem_24_kabat", 78, 214)
	bluem.modulate.a = 0.0
	utvonal(bluem, PackedVector2Array([Vector2(0, 208), Vector2(78, 208), Vector2(130, TALP), Vector2(560, TALP), Vector2(604, 210), Vector2(640, 210)]))
	Rajz.uj(self, 6, _ho)
	fenyforras([[Vector2(77, 160), 130.0, Color(1.0, 0.78, 0.5, 0.8)], [Vector2(188, 118), 110.0, Color(1.0, 0.88, 0.62, 0.6)], [Vector2(510, 118), 110.0, Color(1.0, 0.88, 0.62, 0.6)], [Vector2(612, 190), 90.0, Color(1.0, 0.76, 0.46, 0.7)]])
	feny.kulon = [[Vector2(305, 168), 66.0, Color(1.0, 0.7, 0.38, 0.1)], [Vector2(187, 118), 34.0, Color(1.0, 0.9, 0.68, 0.2)], [Vector2(509, 118), 34.0, Color(1.0, 0.9, 0.68, 0.2)]]
	legkor({"feny": Vector2(330, 170), "sugar": Vector2(420, 200), "sotet": 0.22, "por": 0.0}, 640.0)
	kamerat(1.0, 135.0, bluem, 640)
	lepett.connect(func(f):
		if f == bluem:
			_nyom.append(Vector2(roundf(f.position.x), roundf(f.position.y) - (_nyom.size() % 2) * 2.0))
			Beall.hang("krem", -26.0, 0.7))
	_varos = Beall.hurok(self, "varos_t")
	create_tween().tween_property(_varos, "volume_db", -14.0, 1.2)
	_fut()

func _fut() -> void:
	await var_(0.5)
	await create_tween().tween_property(bluem, "modulate:a", 1.0, 0.5).finished
	targy(330, 450, _felnez, Rect2(372, 0, 44, 190), Vector2(392, 84))
	diszlet(214, 250, func(): Mutatvany.szor(self, 3, 26, Rect2(206, 140, 56, 20), Vector2(-6, 6), Vector2(4, 14), 60.0, 2.4, [Color("e4ecf4"), Color("c4cee2")], 238.0), Rect2(200, 124, 66, 80), Vector2(232, 150))
	diszlet(140, 186, _csengo, Rect2(143, 174, 44, 30), Vector2(174, 178))
	targy(270, 340, _bodes, Rect2(294, 156, 50, 44), Vector2(312, 158), true)
	diszlet(430, 486, func(): Mutatvany.szor(self, 3, 14, Rect2(438, 180, 24, 6), Vector2(-4, 4), Vector2(2, 8), 60.0, 1.6, [Color("e4ecf4"), Color("c4cee2")], 203.0); _hoveg = true, Rect2(434, 176, 48, 28), Vector2(450, 184), true)
	hely(584, 640, _metro, true, true, Vector2(612, 160))
	helyek[-1].fo = true
	iranyit(bluem, 70, 620, 44)
	sugo("sug_seta")

# a behavazott bicikli csengője: a hó alól szól, tompán
func _csengo() -> void:
	bluem.flip_h = bluem.position.x > 174.0
	bluem.play("nyul")
	await var_(0.5)
	Beall.hang("robogo_cseng", -20.0, 1.5)
	Mutatvany.szor(self, 3, 6, Rect2(172, 176, 8, 3), Vector2(-4, 4), Vector2(2, 8), 60.0, 1.2, [Color("e4ecf4")], 202.0)
	await var_(0.5)
	allj(bluem)

# Currywurst (Virág, 2026-12-29): kitesznek elé egy papírtálcát, és ott a pultnál, a hóban megeszi. Három falat; utána csak a szósz marad.
var _int_ := 0.0
var _hoveg := false
var _falat := -1      # -1: még nem kért
func _bodes() -> void:
	elenged()
	var hova := 312.0
	var ut: PackedVector2Array = bluem.get_meta("ut")
	var innen := bluem.position
	utvonal(bluem, PackedVector2Array([innen, Vector2(hova - 29.0, 209.0)] if innen.x < hova - 29.0 else [Vector2(hova - 29.0, 209.0), innen]))      # odalép a pulthoz, vagyis fölfelé is
	await setal(bluem, hova - 29.0, 44)
	bluem.flip_h = false
	await var_(0.4)
	_int_ = 1.0
	Beall.hang("koppan", -22.0, 1.4)
	await var_(1.0)
	_falat = 3
	Beall.hang("nesz_papir", -20.0, 1.2)
	await var_(0.8)
	while _falat > 0:
		bluem.play("nyul")
		await var_(0.55)
		_falat -= 1
		Beall.hang("krem", -24.0, 1.3)
		await var_(0.5)
		allj(bluem)
		await var_(1.1)
	_int_ = 1.0
	utvonal(bluem, PackedVector2Array([Vector2(hova - 29.0, 209.0), Vector2(hova + 24.0, TALP)]))      # vissza a járdára
	await setal(bluem, hova + 24.0, 44)
	utvonal(bluem, ut)
	iranyit(bluem, 70, 620, 44)

func _tal(r: Rajz) -> void:
	if _falat < 0:
		return
	var p := Vector2(301, 176)
	r.p(p.x, p.y + 3, 12, 2, Color("d8ccb8")); r.p(p.x - 1, p.y + 2, 14, 1, Color("fbf4e4")); r.p(p.x + 1, p.y + 4, 10, 1, Color("b0a494"))
	r.p(p.x + 1, p.y + 1, 10, 1, Color("a02c2c"))
	for i in _falat:
		r.p(p.x + 1 + i * 3, p.y - 1, 3, 3, Color("b45a30")); r.p(p.x + 1 + i * 3, p.y - 1, 3, 1, Color("c8402c")); r.p(p.x + 3 + i * 3, p.y + 1, 1, 1, Color("7a3420"))
	if _falat > 0:
		r.p(p.x + 2, p.y - 1, 1, 1, Color("e8b040")); r.p(p.x + 6, p.y - 1, 1, 1, Color("e8b040"))      # curry
		for i in 2:
			var u := fposmod(r.t * 0.4 + i * 0.5, 1.0)
			r.p(p.x + 4 + i * 4 + sin(r.t * 1.6 + i) * 1.5, p.y - 3 - u * 8.0, 1, 2, Color(1, 1, 1, 0.35 * sin(u * PI)))
	else:
		r.p(p.x + 8, p.y, 4, 1, Color("d8b888"))      # a favilla

func _fenyek(r: Rajz) -> void:
	_int_ = maxf(0.0, _int_ - r.dt * 0.55)
	if _int_ > 0.0:      # odabiccent
		var e := roundf(sin(minf(1.0, _int_ * 2.0) * PI))
		if e > 0.0:
			r.p(303, 162, 7, 1, Color("b8743a"))
			r.p(303, 163, 7, 3, Color("f4eee2"))
			r.p(304, 166, 5, 5, Color("cc8a68"))
	_tal(r)
	for i in 3:      # gőz a sütő fölött, a kürtőből
		var u := fposmod(r.t * 0.16 + i / 3.0, 1.0)
		Ragyogas.fenyfolt(r, Vector2(334 + sin(r.t * 0.6 + i * 2.0) * 4.0 + u * 9.0, 145 - u * 34.0), 12 + int(u * 4.0) * 4, 10 + int(u * 4.0) * 3, Color(0.86, 0.88, 0.96, 0.32 * sin(u * PI)))
	if _hoveg:
		r.p(438, 184, 24, 3, Color("6a4a3c")); r.p(438, 184, 24, 1, Color("7c5844"))
	var v := 0.5 + 0.5 * sin(r.t * 1.5)      # a csúcs piros lámpája a felhőben
	if v > 0.35:
		Ragyogas.fenyfolt(r, Vector2(392, 8), 40, 22, Color(1.0, 0.3, 0.34, 0.3 * v))
		r.p(391, 8, 2, 2, Color(1.0, 0.45, 0.45, v))
	for i in 3:      # valahol lekapcsolják, máshol föl
		if fposmod(r.t * 0.11 + i * 0.37, 1.0) < 0.55:
			r.p([334, 452, 528][i], [176, 170, 182][i], 2, 3, Color("e8b878"))
	for x in [187, 509]:
		Ragyogas.fenyfolt(r, Vector2(x, 118), 60, 50, Color(1.0, 0.86, 0.6, 0.16))

func _ho(r: Rajz) -> void:
	for h in _pehely:
		var g: float = [22.0, 34.0, 50.0][h.r]
		h.p.y += g * _lassu * r.dt
		h.p.x += (sin(r.t * 0.8 + h.f) * 7.0 - 6.0) * _lassu * r.dt
		if h.p.y > 268.0:
			h.p = Vector2(randf() * 660.0, -4.0)
		h.p.x = fposmod(h.p.x, 640.0)
		r.p(h.p.x, h.p.y, 2 if h.r == 2 else 1, 2 if h.r == 2 else 1, Color(0.95, 0.97, 1.0, [0.5, 0.75, 0.95][h.r]))

func _felnez() -> void:
	bluem.flip_h = bluem.position.x > 392.0
	allj(bluem)
	var tw := create_tween().set_parallel()
	tw.tween_property(_varos, "volume_db", -60.0, 1.4)
	tw.tween_property(self, "_lassu", 0.16, 1.8)
	await get_tree().create_timer(5.5, false).timeout
	tw = create_tween().set_parallel()
	tw.tween_property(_varos, "volume_db", -14.0, 2.0)
	tw.tween_property(self, "_lassu", 1.0, 2.0)

func _metro() -> void:
	elenged()
	sugo("")
	await setal(bluem, 614, 40)
	create_tween().tween_property(bluem, "modulate:a", 0.0, 0.6)
	await var_(1.2)
	vege.emit(null)
