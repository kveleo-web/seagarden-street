extends Jelenet
# Intermezzo, a keret eleje: egy másik őszi hétfő, túlzsúfolt lift az irodában. Valaki dobozban rántott húst hozott.
# A gőze elér Bluemig, és a kép átmegy 1987-be (halasbode.gd). Szöveg nincs.

var bluem: AnimatedSprite2D
var _emberek: Array = []
var _mogott: Array = []
var _akna: Node2D
var _goz: Node2D
var _t := 0.0
var _emel := 0.0
var _ut := 0.0
var _meleg: CanvasModulate
var _goz_x := 0.0           # meddig ért el a gőz

func _ready() -> void:
	super._ready()
	hatter(load("res://art/intermezzo/lift.png"))
	_akna = Node2D.new()
	_akna.z_index = -5
	_akna.draw.connect(_akna_rajz)
	add_child(_akna)
	# hátsó sor, aztán az első: vállak érnek össze
	var hatul := [["kollega", 136, 203, false], ["elado", 178, 203, true], ["vevo_b", 228, 203, false], ["vevo_a", 284, 203, true], ["ovono", 334, 203, true]]
	var elol := [["vevo_a", 152, 206, false], ["neni", 194, 206, true], ["vevo_b", 264, 206, false], ["elado", 312, 206, true], ["kollega", 212, 208, false]]
	for a in hatul + elol:
		var f := figura(a[0], a[1], a[2], a[3])
		f.modulate = Color(0.62, 0.64, 0.76) if a in hatul else Color(0.88, 0.89, 0.95)
		f.set_meta("hang", -80.0)
		if a in elol:
			_emberek.append(f)
		else:
			_mogott.append(f)
	bluem = figura("felnott", 240, 208, true)
	var doboz := Node2D.new()
	doboz.draw.connect(func():
		# papírdoboz, nyitott fedéllel, sarkán zsírfolt
		doboz.draw_rect(Rect2(219, 180, 15, 7), Color("8a5632"))
		doboz.draw_rect(Rect2(219, 180, 15, 5), Color("d8c596"))
		doboz.draw_rect(Rect2(219, 180, 4, 7), Color("b8a172"))
		doboz.draw_rect(Rect2(221, 178, 11, 2), Color("e08a2a"))
		doboz.draw_rect(Rect2(223, 177, 5, 1), Color("f8b85a"))
		doboz.draw_rect(Rect2(217, 172, 2, 9), Color("ecdeb8")))
	add_child(doboz)
	legkor({"feny": Vector2(240, 130), "sugar": Vector2(190, 130), "sotet": 0.55}, 480.0, 4)
	_goz = Node2D.new()
	_goz.z_index = 5
	_goz.draw.connect(_goz_rajz)
	add_child(_goz)
	_meleg = CanvasModulate.new()
	add_child(_meleg)
	_fut()

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_ut += _emel * dt
	_akna.queue_redraw()
	_goz.queue_redraw()

func _akna_rajz() -> void:
	# az akna kapaszkodói lefelé futnak, ahogy a lift emelkedik
	for x in [[0, 112], [368, 112]]:
		_akna.draw_rect(Rect2(x[0], 0, x[1], 270), Color("0a0c14"))
		for i in 8:
			var y := fposmod(_ut + i * 44.0, 352.0) - 40.0
			_akna.draw_rect(Rect2(x[0] + 16, roundf(y), x[1] - 40, 4), Color("171927"))
			_akna.draw_rect(Rect2(x[0] + 16, roundf(y), x[1] - 40, 1), Color("22283e"))
		_akna.draw_rect(Rect2(x[0] + 44, 0, 3, 270), Color("22283e"))
	var emelet := clampi(1 + int(_ut / 176.0), 1, 6)
	Iras.rajzol(_akna, str(emelet), Vector2(347, 111), Color("f8b85a"))

func _goz_rajz() -> void:
	for i in 7:
		var f := fposmod(_t * 0.22 + i / 7.0, 1.0)
		var x := 227.0 + sin(_t * 0.8 + i * 1.9) * 4.0 + f * _goz_x
		var y := 177.0 - f * 32.0
		var w := 3.0 + f * 9.0
		for q in 5:
			var e := absf(q - 2) * 2.0
			_goz.draw_rect(Rect2(roundf(x - w / 2 + e + (i + q) % 3), roundf(y + q * 2), maxf(1.0, w - e * 2), 1), Color(1, 0.96, 0.86, 0.34 * (1.0 - f)))

func _fut() -> void:
	Beall.hatterhang("zsongas", -22.0)
	var tw := create_tween()
	tw.tween_property(self, "_emel", 100.0, 1.4)
	await var_(2.6)
	# valaki igazít magán, összébb húzódnak
	await setal(_emberek[0], 157, 14)
	await var_(0.6)
	_emberek[3].flip_h = false
	await var_(0.7)
	create_tween().tween_property(self, "_goz_x", 12.0, 2.0)
	await var_(1.8)
	Beall.hatterhang("", 0)
	create_tween().tween_property(_meleg, "color", Color(1.18, 0.96, 0.72), 3.0)
	for f in _emberek + _mogott:
		create_tween().tween_property(f, "modulate", Color(0.4, 0.32, 0.36), 3.0)
	await var_(3.0)
	Beall.hang("harsanas", -6.0)
	vege.emit(null)
