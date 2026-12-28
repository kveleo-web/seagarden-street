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
	hely(584, 640, _metro, true, true, Vector2(612, 160))
	helyek[-1].fo = true
	iranyit(bluem, 70, 620, 44)
	sugo("sug_seta")

func _fenyek(r: Rajz) -> void:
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
