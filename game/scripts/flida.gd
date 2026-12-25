extends Jelenet
# FLIDA, Oberpullendorf, 1988 ősze. Gyerekszemmagasság: a kamera közel van, és Bluemmel megy.
# Vásárlók járnak a sorok közt, az ajtónál áll az őr. Anyu a krémes vitrinhez megy, és keresi a tesztert.
# A vitrinnél Bluem kézbe veheti a tégelyeket; egyiken sincs jelölve, melyik a kipróbálós.
# Amelyiket odaadja, azt csavarja le anyu, és jön az őr. A német mondatok halványak: Bluem nem érti őket.

var anyu: AnimatedSprite2D
var bluem: AnimatedSprite2D
var orseg: AnimatedSprite2D
const TALP := 250.0
var _el := true

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/flida_bolt.png"))
	add_child(Hatas.uj("eso", [Rect2(14, 42, 46, 190), Rect2(66, 42, 46, 190)], 26, [Color(0.82, 0.88, 0.9, 0.35), Color(0.9, 0.94, 0.96, 0.25)]))
	orseg = figura("or", 44, TALP)
	var va := figura("vevo_a", 230, TALP - 2)
	var vb := figura("vevo_b", 330, TALP + 1, true)
	anyu = figura("anyu", 150, TALP)
	bluem = figura("bluem", 128, TALP)
	bluem.z_index = 2
	kamerat(2.0, 204.0, bluem)
	Beall.hatterhang("zsongas", -8.0)
	Beall.hatterhang("eso", -20.0, true)
	hely(14, 112, func(): await mond(bluem, "f_ablak"))
	hely(150, 186, func(): await mond(bluem, "f_kosar"))
	hely(250, 292, func(): await _polc(272, "f_c1", "f_polc1"))
	hely(293, 336, func(): await _polc(315, "f_c2", "f_polc2"))
	hely(337, 380, func(): await _polc(358, "f_c3", "f_polc3"))
	hely(381, 470, _vitrin)
	_vasarlo(va, 196, 300)
	_vasarlo(vb, 262, 372)
	_or_all()
	_indul()

# a vásárlók lassan járnak a polcok közt, meg-megállnak
func _vasarlo(f: AnimatedSprite2D, a: float, b: float) -> void:
	await var_(randf_range(0.5, 2.0))
	while _el and is_instance_valid(f):
		await setal(f, randf_range(a, b), 18.0, false)
		if not _el:
			return
		f.flip_h = randf() < 0.5
		await var_(randf_range(2.0, 4.5))

# az őr az ajtónál áll, néha körbenéz
func _or_all() -> void:
	while _el and is_instance_valid(orseg) and orseg.position.x < 60:
		await var_(randf_range(2.5, 5.0))
		if _el and orseg.position.x < 60:
			orseg.flip_h = not orseg.flip_h

func _polc(x: float, cimke: String, mondat: String) -> void:
	bluem.flip_h = false
	await mond(null, cimke, {"tabla": true, "hol": kepernyo(Vector2(x, 176)), "auto": 1.6, "vazlat": false})
	await mond(bluem, mondat)

func _indul() -> void:
	await var_(0.6)
	iranyit(bluem, 16, 456, 42)
	sugo("sug_seta")
	await setal(anyu, 412, 26)
	anyu.flip_h = false
	await var_(1.0)
	mond(anyu, "f_a1", {"auto": 2.2})
	await var_(6.0)
	sugo("")
	await var_(14.0)
	if jatekos and bluem.position.x < 330:
		mond(anyu, "f_hivas", {"auto": 1.8})

func _vitrin() -> void:
	elenged()
	sugo("")
	await setal(bluem, 396, 30)
	bluem.flip_h = false
	var i: int = await Vitrin.nyit(self)
	if i < 0:
		iranyit(bluem, 16, 456, 42)
		return
	await _krem(i)

func _krem(i: int) -> void:
	helyek.clear()
	await var_(0.3)
	anyu.flip_h = true
	await mond(anyu, "f_a3" if i == 0 else ("f_a3c" if i == 4 else "f_a3b"))
	anyu.flip_h = false
	anyu.play("nyul")
	await var_(0.9)
	Beall.hang("kattan", -6.0)
	await var_(0.8)
	_el = false
	kovet = orseg
	await setal(orseg, 352, 40)
	orseg.flip_h = false
	bluem.flip_h = true
	await mond(orseg, "f_o1", {"idegen": true})
	kovet = bluem
	anyu.play("idle")
	anyu.flip_h = true
	await mond(anyu, "f_a4", {"idegen": true})
	await mond(orseg, "f_o2", {"idegen": true})
	bluem.flip_h = false
	await mond(anyu, "f_a5", {"idegen": true})
	bluem.flip_h = true
	await mond(orseg, "f_o3", {"idegen": true})
	await var_(1.6)
	vege.emit(null)
