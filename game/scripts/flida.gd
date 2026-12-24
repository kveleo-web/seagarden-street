extends Jelenet
# FLIDA, Oberpullendorf, 1988 ősze. Gyerek Bluemet a játékos vezeti; körül lehet nézni.
# Anyu a krémes vitrinhez megy. Ha Bluem odaér, lecsavarja egy bontottnak látszó tégely tetejét, és jön az őr.
# A német mondatok halványak: Bluem nem érti őket.

var anyu: AnimatedSprite2D
var bluem: AnimatedSprite2D
const TALP := 236.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/flida_bolt.png"))
	add_child(Hatas.uj("eso", [Rect2(14, 42, 46, 190), Rect2(66, 42, 46, 190)], 26, [Color(0.82, 0.88, 0.9, 0.35), Color(0.9, 0.94, 0.96, 0.25)]))
	anyu = figura("anyu", 150, TALP)
	bluem = figura("bluem", 128, TALP)
	Beall.hatterhang("zsongas", -8.0)
	Beall.hatterhang("eso", -20.0, true)
	hely(14, 112, func(): await mond(bluem, "f_ablak"))
	hely(150, 186, func(): await mond(bluem, "f_kosar"))
	hely(250, 292, func(): await _polc(272, "f_c1", "f_polc1"))
	hely(293, 336, func(): await _polc(315, "f_c2", "f_polc2"))
	hely(337, 380, func(): await _polc(358, "f_c3", "f_polc3"))
	_indul()

func _polc(x: float, cimke: String, mondat: String) -> void:
	bluem.flip_h = false
	await mond(null, cimke, {"tabla": true, "hol": Vector2(x, 150), "auto": 1.6, "vazlat": false})
	await mond(bluem, mondat)

func _indul() -> void:
	await var_(0.6)
	iranyit(bluem, 16, 456, 34)
	sugo("sug_seta")
	await setal(anyu, 408, 26)
	anyu.flip_h = false
	await var_(1.0)
	mond(anyu, "f_a1", {"auto": 2.2})
	hely(372, 470, _krem, true, true)
	await var_(6.0)
	sugo("")

func _krem() -> void:
	elenged()
	sugo("")
	await setal(bluem, 382, 30)
	bluem.flip_h = false
	await mond(anyu, "f_a2")
	await mond(anyu, "f_a3")
	anyu.play("nyul")
	await var_(0.9)
	Beall.hang("kattan", -6.0)
	await var_(0.8)
	var orseg := figura("or", -24, TALP)
	await setal(orseg, 346, 40)
	orseg.flip_h = false
	bluem.flip_h = true
	await mond(orseg, "f_o1", {"idegen": true})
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
