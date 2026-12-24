extends Jelenet
# Ovi, másnap. Kör a szőnyegen, az óvónő a hétvégéről kérdez.
# Bluem a saját szavaiból rakja össze, amit mond (Mondat). A második mondatnál csak azok a szavak
# vannak a fejében, amiket hallott: így ferdül ki. A harmadiknál megvannak a saját szavai, de a
# többiek beszéde közbe-közbeszól, és kiszorítja őket. Ha helyre teszi, ez az 1. feloldás.

var bluem: AnimatedSprite2D
var ovono: AnimatedSprite2D
var a: AnimatedSprite2D
var b: AnimatedSprite2D
var c: AnimatedSprite2D

const ROSSZ := ["w_lopni", "w_rendor", "w_nem_szabad", "w_tolvajok", "w_loptak", "w_a_magyarok", "w_akarnak"]

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/ovi_terem.png"))
	add_child(Hatas.uj("level", [Rect2(32, 76, 40, 60), Rect2(84, 76, 40, 60), Rect2(154, 76, 40, 60), Rect2(206, 76, 40, 60)], 7, [Color("9c8962"), Color("86775a"), Color("b09c70")]))
	ovono = figura("ovono", 118, 248)
	a = figura("ovis_a", 196, 250, true)
	b = figura("ovis_b", 236, 246, true)
	bluem = figura("bluem", 282, 250, true)
	c = figura("ovis_c", 324, 247, true)
	Beall.hatterhang("ora", -6.0)
	# közel a körhöz: az óvónőtől a szélső gyerekig fér a képbe
	var kozep := Node2D.new()
	kozep.position = Vector2(222, 0)
	add_child(kozep)
	kamerat(2.0, 200.0, kozep)
	_fut()

func _mondja(m: Array) -> void:
	await mond_szoveg(bluem, Mondat.szoveg(m))

func _fut() -> void:
	await var_(1.0)
	await mond(ovono, "o_1")
	await mond(a, "o_2")
	await mond(ovono, "o_3")
	# 1. mondat: mi volt a hétvégén
	var m1 := await Mondat.fut(self, bluem, ["w_ausztriaban", "w_voltunk", "w_egy_boltban", "w_es", "w_odajott", "w_egy_or", "w_mamanal", "w_torta"], 16.0, [
		[11.0, ovono, "o_na", ""],
	])
	await _mondja(m1)
	b.flip_h = false
	await mond(b, "o_6")
	# 2. mondat: miért. Csak a hallott szavak vannak meg.
	var m2 := await Mondat.fut(self, bluem, ["w_mert", "w_a_magyarok", "w_lopni", "w_akarnak", "w_anya", "w_krem", "w_nem_tudom"], 12.0, [
		[8.0, b, "o_na2", ""],
	])
	await _mondja(m2)
	c.flip_h = true
	if "w_lopni" in m2:
		await mond(c, "o_8")
	else:
		await mond(a, "o_8b")
	b.flip_h = false
	a.flip_h = false
	# 3. mondat: a pillanat. A saját szavai megvannak, a többieké egyre sűrűbben jön.
	var m3 := await Mondat.fut(self, bluem, ["w_nem_loptunk", "w_csak", "w_anya_ki", "w_a_kremet", "w_nem_lehetett", "w_melyik"], 9.5, [
		[1.0, b, "o_z1", "w_loptak"],
		[2.9, a, "o_z2", "w_rendor"],
		[4.5, c, "o_z3", "w_nem_szabad"],
		[5.9, b, "o_z4", ""],
		[7.0, ovono, "o_z5", ""],
		[8.0, c, "o_z6", "w_tolvajok"],
	])
	var siker := Mondat.helyre_tette(m3, ROSSZ)
	if m3.is_empty():
		await mond(bluem, "o_nem", {"auto": 1.2})
	else:
		await _mondja(m3)
	if siker:
		a.flip_h = true
		b.flip_h = true
		await mond(ovono, "o_jo3")
		await mond(b, "o_jo4")
	else:
		await mond(ovono, "o_rossz")
	await var_(1.0)
	vege.emit("jo" if siker else "rossz")
