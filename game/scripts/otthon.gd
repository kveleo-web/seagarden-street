extends Jelenet
# Otthon, este, a konyhában. Anyu mosogat. Bluem odamegy, és elmondja, mit mesélt az oviban.
# Ugyanúgy két félből rakja össze a mondatait, mint az oviban; a harmadiknál anyu közbe-közbeszól,
# és az ő szavai is odaállnak a sajátjai helyére. Ha helyre teszi: 2. feloldás. Ha nem: anyu magyarázza el neki (3.).

var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D
var arnyek: Sprite2D      # anyu árnyéka a falon: akkora, amekkorának Bluem érzi
var arnyek_nagy := 1.45

var _kiirt := ""
var koszont := true      # köszönt-e reggel a sarki néninek
var csendes := false     # az oviban már sikerült elmondania: itt nincs mit helyre tenni
var szavak: Array = []   # amit Bluem a FLIDA-ban észrevett

const JO := ["v_melyik", "v_nyitva", "v_egyforma", "v_sokbetu", "v_nemtudod"]

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/konyha_lampa.png"))
	add_child(Hatas.uj("eso", [Rect2(107, 64, 9, 44)], 5, [Color(0.6, 0.68, 0.85, 0.35)]))
	add_child(Hatas.uj("goz", [Rect2(172, 112, 16, 14)], 9, [Color(0.95, 0.88, 0.8, 0.25)]))
	_falarnyek()
	anyu = figura("anyu_nagy", 124, 203, true)
	bluem = figura("bluem_nagy", 430, 230, true)
	_mosogat()
	hatter(load("res://art/fejezet1/konyha_elol.png"), 1, 8)
	kamerat(1.0, 135.0, bluem)
	Beall.hatterhang("csepp", -8.0)
	Beall.hatterhang("eso", -22.0, true)
	hely(362, 412, _huto)
	hely(298, 342, _konyv, false, true)
	hely(238, 290, _salata)
	if "w_piros" in szavak:
		hely(199, 228, func(): await mond(bluem, "h_labas"))
	hely(180, 195, _beszelget, true, true)
	_indul()

# a lámpa alatt világosabbak, a sarkokban sötétebbek
func _process(delta: float) -> void:
	super._process(delta)
	if bluem == null:
		return
	for f in [anyu, bluem]:
		f.modulate = Color(0.76, 0.78, 0.88).lerp(Color(1.0, 0.94, 0.84), 1.0 - smoothstep(30.0, 190.0, absf(f.position.x - 282.0)))
	_arnyek_kovet()
	if jatekos == null or _foglalt:
		return
	var k := "sug_jar" if bluem.position.x > 416 else ""
	for h in helyek:
		if not h.erint and not (h.egyszer and h.volt) and bluem.position.x >= h.x0 and bluem.position.x <= h.x1:
			k = "sug_megnez"
	if k != _kiirt:
		_kiirt = k
		sugo(k)

# A lámpa anyu mögött van: az árnyéka a függönyre és az oldalfalra esik.
func _falarnyek() -> void:
	arnyek = Sprite2D.new()
	arnyek.z_index = -5
	arnyek.flip_h = true
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/falarnyek.gdshader")
	arnyek.material = m
	add_child(arnyek)

func _arnyek_kovet() -> void:
	arnyek.texture = anyu.sprite_frames.get_frame_texture(anyu.animation, anyu.frame)
	arnyek.flip_h = anyu.flip_h
	arnyek.scale = Vector2.ONE * arnyek_nagy
	arnyek.offset = Vector2(0, -42)
	arnyek.position = Vector2(80, 218)

func _arnyek_no(mekkora: float, ido := 2.5) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "arnyek_nagy", mekkora, ido)

func _mosogat() -> void:
	anyu.flip_h = true
	anyu.play("mos")

func _odafordul() -> void:
	anyu.flip_h = false
	allj(anyu)

func _indul() -> void:
	await var_(0.5)
	iranyit(bluem, 184, 432, 50)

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

# Az uborkasaláta: a szeleteket el lehet tologatni a tányéron, vagy meg lehet enni.
func _salata() -> void:
	sugo("")
	_kiirt = ""
	await Uborka.nyit(self)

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
	bluem.set_meta("buborek_x", 34.0)
	if not koszont:
		_odafordul()
		await mond(anyu, "h_neni")
		_mosogat()
		await var_(0.6)
	await mond(anyu, "h_1")
	if csendes:
		await mond(bluem, "h_semmi")
		await var_(1.4)
		vege.emit("jo")
		return
	var m1 := await Mondat.fut(self, bluem, [
		["s_elmeseltem", ["v_hogyor", "v_kosarat"]],
		["s_semmi", ["v_csakbolt", "v_mindenki"]],
	], 20.0)
	await _mondja(m1)
	await mond(anyu, "h_3")
	var m2 := await Mondat.fut(self, bluem, [
		["s_hogymi", ["v_lopniakartunk", "v_nemislop"]],
		["s_hogymagy", ["v_lopni", "v_kremet_ak"]],
		["s_aztmondtak", ["v_loptunk", "v_tolvajok"]],
	], 18.0)
	await _mondja(m2)
	await var_(0.4)
	_odafordul()          # elzárja a csapot, és odafordul
	_arnyek_no(2.1)
	await mond(anyu, "h_5")
	var latta: Array = Ovi.MAGYARAZAT.filter(func(k): return k in szavak).slice(0, 2).map(func(k): return Ovi.VEG[k])
	var m3 := await Mondat.fut(self, bluem, [
		["s_rosszul", ["v_melyik", "v_beszeltek"], ["x_nemmondunk", "x_hallotta"]],
		["s_nem", ["v_melyik"] + latta, ["x_mondtam", "x_tudja"]],
		["s_teis", ["v_nemtudod", "v_entsch"], ["x_hogynem", "x_istenem"]],
	], 15.0, [
		[1.6, anyu, "h_z1", -1],
		[5.0, anyu, "h_z2", 0],
		[8.6, anyu, "h_z3", 1],
		[12.0, anyu, "h_z4", -1],
	])
	var siker: bool = m3.size() == 2 and m3[1] in JO
	if m3.is_empty():
		await mond(bluem, "h_nem", {"auto": 1.2})
	else:
		await _mondja(m3)
	if siker:
		_arnyek_no(1.2)
		await var_(0.6)
		await mond(anyu, "h_jo3")
	else:
		await mond(anyu, "h_r1")
		await mond(anyu, "h_r2")
		await var_(0.8)
		await mond(bluem, "h_r3")
	await var_(1.2)
	vege.emit("jo" if siker else "rossz")
