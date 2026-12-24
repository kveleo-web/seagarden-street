extends Jelenet
# Ovi, másnap. Kör a szőnyegen, az óvónő a hétvégéről kérdez. Bluem elmeséli, és rosszul jön ki.
# Utána jön a pillanat: ha a gyerekek zsivajában egy szünetben megszólal, helyre teszi (1. feloldás).

var bluem: AnimatedSprite2D
var ovono: AnimatedSprite2D
var a: AnimatedSprite2D
var b: AnimatedSprite2D
var c: AnimatedSprite2D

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
	_fut()

func _fut() -> void:
	await var_(1.0)
	await mond(ovono, "o_1")
	await mond(a, "o_2")
	await mond(ovono, "o_3")
	await mond(bluem, "o_4")
	await mond(bluem, "o_5")
	b.flip_h = false
	await mond(b, "o_6")
	await mond(bluem, "o_7")
	c.flip_h = true
	await mond(c, "o_8")
	b.flip_h = false
	a.flip_h = false
	var siker := await Idozites.fut(self, [
		["beszel", b, "o_z1", 0.6],
		["szunet", 1.9],
		["beszel", a, "o_z2", 0.4],
		["beszel", c, "o_z3", 0.5],
		["szunet", 1.3],
		["beszel", b, "o_z4", 0.4],
		["beszel", ovono, "o_z5", 0.5],
		["szunet", 0.9],
		["beszel", c, "o_z6", 0.8],
	], bluem, "o_nem")
	if siker:
		await mond(bluem, "o_jo1")
		await mond(bluem, "o_jo2")
		a.flip_h = true
		b.flip_h = true
		await mond(ovono, "o_jo3")
		await mond(b, "o_jo4")
	else:
		await mond(ovono, "o_rossz")
	await var_(1.0)
	vege.emit("jo" if siker else "rossz")
