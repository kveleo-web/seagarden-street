extends Jelenet
# Otthon, este, a konyhában. Anyu mosogat. Bluem odamegy, és elmondja, mit mesélt az oviban.
# Ugyanúgy rakja össze a mondatait, mint az oviban; a harmadiknál anyu közbe-közbeszól,
# és az ő szavai is belekeverednek. Ha helyre teszi: 2. feloldás. Ha nem: anyu magyarázza el neki (3.).

var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D

var _kiirt := ""
var koszont := true      # köszönt-e reggel a sarki néninek
var csendes := false     # az oviban már sikerült elmondania: itt nincs mit helyre tenni
var szavak: Array = []   # amit Bluem a FLIDA-ban észrevett

const ROSSZ := ["w_lopni", "w_akartunk", "w_a_magyarok", "w_ilyet", "w_mit_gondolnak", "w_ovoneni", "w_tolvajok", "w_loptak"]

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/konyha_este.png"))
	add_child(Hatas.uj("eso", [Rect2(48, 90, 30, 46), Rect2(82, 90, 30, 46)], 12, [Color(0.6, 0.68, 0.85, 0.35)]))
	add_child(Hatas.uj("goz", [Rect2(168, 128, 16, 14)], 9, [Color(0.95, 0.88, 0.8, 0.25)]))
	anyu = figura("anyu", 84, 212, true)
	bluem = figura("bluem", 446, 213, true)
	tukor(480.0, 214.0, 0.0, 0.2)
	kamerat(1.0, 135.0, bluem)
	Beall.hatterhang("csepp", -8.0)
	Beall.hatterhang("eso", -22.0, true)
	hely(370, 410, _huto)
	hely(298, 340, _konyv, false, true)
	hely(244, 292, func(): await mond(bluem, "h_asztal"))
	if "w_piros" in szavak:
		hely(156, 206, func(): await mond(bluem, "h_labas"))
	hely(100, 122, _beszelget, true, true)
	_indul()

# a lámpa alatt világosabbak, a sarkokban sötétebbek
func _process(delta: float) -> void:
	super._process(delta)
	if bluem == null:
		return
	for f in [anyu, bluem]:
		f.modulate = Color(0.76, 0.78, 0.88).lerp(Color(1.0, 0.94, 0.84), 1.0 - smoothstep(30.0, 190.0, absf(f.position.x - 288.0)))
	if jatekos == null or _foglalt:
		return
	var k := "sug_jar" if bluem.position.x > 414 else ""
	for h in helyek:
		if not h.erint and not (h.egyszer and h.volt) and bluem.position.x >= h.x0 and bluem.position.x <= h.x1:
			k = "sug_megnez"
	if k != _kiirt:
		_kiirt = k
		sugo(k)

func _indul() -> void:
	await var_(0.5)
	iranyit(bluem, 104, 450, 46)

# A hűtőn a Pusztafahrt prospektusa: Bluem szívesen menne a német ismerősökkel. Anyu visszakérdez, és ennyi.
# (Virág, 2026-12-25: az „érdekelne ez téged egyáltalán?” a Pusztafahrtra vonatkozik.) Másodszorra a saját rajza.
var _volt_puszta := false
func _huto() -> void:
	sugo("")
	_kiirt = ""
	if _volt_puszta:
		await mond(bluem, "h_rajz")
		return
	_volt_puszta = true
	await _kozelrol("res://art/fejezet1/prospektus.png")
	bluem.flip_h = true
	await mond(bluem, "h_puszta1")
	await mond(anyu, "h_puszta2")
	await var_(1.1)

# A német karácsonyi szakácskönyv: csak nézi.
func _konyv() -> void:
	await _kozelrol("res://art/fejezet1/szakacskonyv.png")

func _kozelrol(kep: String) -> void:
	sugo("")
	_kiirt = ""
	var s := Sprite2D.new()
	s.texture = load(kep)
	s.position = Vector2(240, 135)
	s.modulate = Color(1, 1, 1, 0)
	s.z_index = -1
	ui.add_child(s)
	var tw := create_tween()
	tw.tween_property(s, "modulate:a", 1.0, 0.6)
	await tw.finished
	sugo("sug_tovabb")
	await var_nyomas()
	sugo("")
	var tw2 := create_tween()
	tw2.tween_property(s, "modulate:a", 0.0, 0.5)
	await tw2.finished
	s.queue_free()

func _mondja(m: Array) -> void:
	await mond_szoveg(bluem, Mondat.szoveg(m))

func _beszelget() -> void:
	elenged()
	sugo("")
	bluem.flip_h = true
	if not koszont:
		anyu.flip_h = false
		await mond(anyu, "h_neni")
		anyu.flip_h = true
		await var_(0.6)
	await mond(anyu, "h_1")
	if csendes:
		await mond(bluem, "h_semmi")
		await var_(1.4)
		vege.emit("jo")
		return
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
