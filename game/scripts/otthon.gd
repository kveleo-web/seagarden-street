extends Jelenet
# Otthon, este, a konyhában. Anyu mosogat. Bluem odamegy, és elmondja, mit mesélt az oviban.
# A pillanat itt is visszatér: ha anyu szavai közt megszólal, Bluem helyre teszi (2. feloldás).
# Ha nem, anyu magyarázza el neki, mintha nem értette volna (3. feloldás).

var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/otthon_konyha.png"))
	add_child(Hatas.uj("eso", [Rect2(31, 29, 46, 42), Rect2(81, 29, 45, 42)], 14, [Color(0.6, 0.68, 0.85, 0.35)]))
	add_child(Hatas.uj("goz", [Rect2(166, 96, 20, 26)], 9, [Color(0.95, 0.93, 0.88, 0.5)]))
	anyu = figura("anyu", 84, 240, true)
	bluem = figura("bluem", 470, 242, true)
	Beall.hatterhang("csepp", -6.0)
	Beall.hatterhang("eso", -24.0, true)
	hely(236, 350, func(): await mond(bluem, "h_asztal"))
	hely(110, 150, _beszelget, true, true)
	_indul()

func _indul() -> void:
	await var_(0.5)
	iranyit(bluem, 110, 466, 34)
	sugo("sug_seta")
	await var_(5.0)
	sugo("")

func _beszelget() -> void:
	elenged()
	sugo("")
	bluem.flip_h = true
	await mond(anyu, "h_1")
	await mond(bluem, "h_2")
	await mond(anyu, "h_3")
	await mond(bluem, "h_4")
	await var_(0.4)
	anyu.flip_h = false
	await mond(anyu, "h_5")
	var siker := await Idozites.fut(self, [
		["beszel", anyu, "h_z1", 0.6],
		["szunet", 1.6],
		["beszel", anyu, "h_z2", 0.5],
		["szunet", 1.1],
		["beszel", anyu, "h_z3", 0.5],
		["szunet", 0.8],
		["beszel", anyu, "h_z4", 0.8],
	], bluem, "h_nem")
	if siker:
		await mond(bluem, "h_jo1")
		await mond(bluem, "h_jo2")
		await var_(0.6)
		await mond(anyu, "h_jo3")
	else:
		await mond(anyu, "h_r1")
		await mond(anyu, "h_r2")
		await var_(0.8)
		await mond(bluem, "h_r3")
	await var_(1.2)
	vege.emit("jo" if siker else "rossz")
