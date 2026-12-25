extends Jelenet
# Otthon, este, a konyhában. Anyu mosogat. Bluem odamegy, és elmondja, mit mesélt az oviban.
# Ugyanúgy rakja össze a mondatait, mint az oviban; a harmadiknál anyu közbe-közbeszól,
# és az ő szavai is belekeverednek. Ha helyre teszi: 2. feloldás. Ha nem: anyu magyarázza el neki (3.).

var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D

var szavak: Array = []   # amit Bluem a FLIDA-ban észrevett

const ROSSZ := ["w_lopni", "w_akartunk", "w_a_magyarok", "w_ilyet", "w_mit_gondolnak", "w_ovoneni", "w_tolvajok", "w_loptak"]

func _ready() -> void:
	alak_feny = Color(0.84, 0.82, 0.9)
	super._ready()
	hatter(load("res://art/fejezet1/otthon_konyha.png"))
	add_child(Hatas.uj("eso", [Rect2(25, 151, 38, 34), Rect2(65, 151, 38, 34)], 10, [Color(0.6, 0.68, 0.85, 0.35)]))
	add_child(Hatas.uj("goz", [Rect2(139, 182, 16, 13)], 9, [Color(0.95, 0.93, 0.88, 0.5)]))
	anyu = figura("anyu", 84, 250, true)
	bluem = figura("bluem", 440, 252, true)
	kamerat(2.0, 204.0, bluem)
	Beall.hatterhang("csepp", -6.0)
	Beall.hatterhang("eso", -24.0, true)
	hely(236, 350, func(): await mond(bluem, "h_asztal"))
	hely(110, 150, _beszelget, true, true)
	_indul()

func _indul() -> void:
	await var_(0.5)
	iranyit(bluem, 110, 446, 42)
	sugo("sug_seta")
	await var_(5.0)
	sugo("")

func _mondja(m: Array) -> void:
	await mond_szoveg(bluem, Mondat.szoveg(m))

func _beszelget() -> void:
	elenged()
	sugo("")
	bluem.flip_h = true
	await mond(anyu, "h_1")
	var m1 := await Mondat.fut(self, bluem, ["w_elmeseltem", "w_a_boltot", "w_es", "w_odajott", "w_egy_or", "w_nem_tudom"], 14.0)
	await _mondja(m1)
	await mond(anyu, "h_3")
	var m2 := await Mondat.fut(self, bluem, ["w_hogy", "w_mi", "w_lopni", "w_akartunk", "w_a_magyarok", "w_nem_tudom"], 12.0)
	await _mondja(m2)
	await var_(0.4)
	anyu.flip_h = false
	await mond(anyu, "h_5")
	var k3: Array = ["w_rosszul", "w_nem_loptunk", "w_csak", "w_nem_tudtuk", "w_melyik"]
	k3.append_array(szavak.filter(func(k): return k in ["w_nyitva", "w_egyforma", "w_sok_betu"]))
	var m3 := await Mondat.fut(self, bluem, k3, 9.0, [
		[1.2, anyu, "h_z1", "w_ilyet"],
		[3.4, anyu, "h_z2", "w_mit_gondolnak"],
		[5.6, anyu, "h_z3", "w_ovoneni"],
		[7.6, anyu, "h_z4", ""],
	])
	var siker := Mondat.helyre_tette(m3, ROSSZ)
	if m3.is_empty():
		await mond(bluem, "h_nem", {"auto": 1.2})
	else:
		await _mondja(m3)
	if siker:
		await var_(0.6)
		await mond(anyu, "h_jo3")
	else:
		await mond(anyu, "h_r1")
		await mond(anyu, "h_r2")
		await var_(0.8)
		await mond(bluem, "h_r3")
	await var_(1.2)
	vege.emit("jo" if siker else "rossz")
