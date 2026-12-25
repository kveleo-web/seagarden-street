extends Jelenet
# Panelovi, másnap, borús reggel: alacsony födém, neoncső, műanyag játékok. Kör a szőnyegen; az óvónő a hétvégéről kérdez.
# Bluem a saját szavaiból rakja össze, amit mond (Mondat). A második mondatnál csak azok a szavak
# vannak a fejében, amiket hallott: így ferdül ki. A harmadiknál megvannak a saját szavai, de a
# többiek beszéde közbe-közbeszól, és kiszorítja őket. Ha helyre teszi, ez az 1. feloldás.

var bluem: AnimatedSprite2D
var ovono: AnimatedSprite2D
var a: AnimatedSprite2D
var b: AnimatedSprite2D
var c: AnimatedSprite2D

var _cso: Villodzas

# amit Bluem a FLIDA-ban észrevett; ezekből tudja elmagyarázni, mi történt
var szavak: Array = []
const MAGYARAZAT := ["w_nyitva", "w_egyforma", "w_sok_betu"]
const LATVANY := ["w_kosar", "w_eper", "w_virag", "w_csillog"]

const ROSSZ := ["w_lopni", "w_rendor", "w_nem_szabad", "w_tolvajok", "w_loptak", "w_a_magyarok", "w_akarnak"]

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/ovi_panel.png"))
	hatter(load("res://art/fejezet1/ovi_eloter.png"), 1, 8)
	add_child(Hatas.uj("zapor", [Rect2(52, 121, 64, 43), Rect2(126, 121, 74, 43), Rect2(210, 121, 64, 43)], 26, [Color(0.85, 0.9, 0.97, 0.22)]))
	_cso = Villodzas.uj([Rect2(220, 90, 61, 8)], Rect2(0, 64, 480, 206))
	add_child(_cso)
	alak_feny = Color(0.86, 0.9, 0.95)   # hideg csőfény
	ovono = figura("ovono", 128, 214)
	a = figura("ovis_a", 192, 218, true)
	b = figura("ovis_b", 240, 212, true)
	bluem = figura("bluem", 303, 217, true)
	c = figura("ovis_c", 350, 213, true)
	Beall.hatterhang("ora", -6.0)
	kamerat(1.0, 135.0, bluem)
	_fut()

func _mondja(m: Array) -> void:
	await mond_szoveg(bluem, Mondat.szoveg(m))

func _fut() -> void:
	await var_(1.0)
	await mond(ovono, "o_1")
	await mond(a, "o_2")
	await mond(ovono, "o_3")
	# 1. mondat: mi volt a hétvégén
	var k1: Array = ["w_ausztriaban", "w_voltunk", "w_egy_boltban", "w_es", "w_odajott", "w_egy_or"]
	k1.append_array(szavak.filter(func(k): return k in LATVANY))
	if k1.size() < 8:
		k1.append_array(["w_mamanal", "w_torta"])
	var m1 := await Mondat.fut(self, bluem, k1, 16.0, [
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
	# Amit a boltban nem vett észre, annak a helyén már az elején a többiek szava áll.
	var k3: Array = ["w_nem_loptunk", "w_csak", "w_anya_ki", "w_a_kremet"]
	k3.append_array(szavak.filter(func(k): return not k in LATVANY))
	var masok := ["w_lopni", "w_rendor", "w_tolvajok"]
	for i in MAGYARAZAT.size():
		if not MAGYARAZAT[i] in szavak:
			k3.append(masok[i])
	k3.shuffle()
	_cso.indul()   # a többiek szavai kiszorítják az övét
	var m3 := await Mondat.fut(self, bluem, k3, 13.0, [
		[1.0, b, "o_z1", "w_loptak"],
		[3.6, a, "o_z2", "w_rendor"],
		[5.8, c, "o_z3", "w_nem_szabad"],
		[7.8, b, "o_z4", ""],
		[9.4, ovono, "o_z5", ""],
		[11.0, c, "o_z6", "w_tolvajok"],
	])
	_cso.megall()
	# akkor sikerül, ha legalább egy saját megfigyelés is benne van
	var siker := Mondat.helyre_tette(m3, ROSSZ) and m3.any(func(k): return k in MAGYARAZAT)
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
