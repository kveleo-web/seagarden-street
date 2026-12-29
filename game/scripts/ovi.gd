class_name Ovi
extends Jelenet
# Panelovi, másnap, borús reggel: alacsony födém, neoncső, műanyag játékok. Kör a szőnyegen; az óvónő a hétvégéről kérdez.
# Bluem két félből rakja össze, amit mond (Mondat). A másodiknál könnyen kiferdül. A harmadiknál megvannak
# a saját befejezései abból, amit a boltban észrevett, de a többiek beszéde kiszorítja őket.
# Ha helyre teszi, ez az 1. feloldás.

var bluem: AnimatedSprite2D
var ovono: AnimatedSprite2D
var a: AnimatedSprite2D
var b: AnimatedSprite2D
var c: AnimatedSprite2D

var _cso: Villodzas

# amit Bluem a FLIDA-ban észrevett; ezekből tudja elmagyarázni, mi történt
var szavak: Array = []
const VEG := {"w_nyitva": "v_nyitva", "w_egyforma": "v_egyforma", "w_sok_betu": "v_sokbetu",
	"w_kosar": "v_kosar", "w_eper": "v_eper", "w_virag": "v_virag", "w_csillog": "v_csillog"}
const MAGYARAZAT := ["w_nyitva", "w_egyforma", "w_sok_betu"]
const JO := ["v_nyitva", "v_egyforma", "v_sokbetu", "v_kiprobalo"]

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/ovi_panel.png"))
	var kor: Texture2D = load("res://art/fejezet1/szocreal_ovi_bent.png")
	Rajz.uj(self, -9, func(r: Rajz):
		r.draw_texture_rect_region(kor, Rect2(390, 101, 34, 32), Rect2(390, 36, 34, 32))      # papírzászlók a polc tetején
		r.draw_texture_rect_region(kor, Rect2(4, 113, 22, 32), Rect2(4, 66, 22, 32)))
	Leng.fenyek(self, load("res://art/fejezet1/ovi_panel.png"), Rect2i(52, 70, 224, 85))
	Ablak.uj(self, [Rect2(52, 121, 66, 42), Rect2(126, 121, 76, 42), Rect2(210, 121, 64, 42)], [{"mi": "sarkany", "ido": 13.0, "y": 140.0}, {"mi": "macska", "ido": 12.0, "y": 163.0}], -9, 9.0)
	hatter(load("res://art/fejezet1/ovi_eloter.png"), 1, 8)
	add_child(Hatas.uj("zapor", [Rect2(52, 121, 64, 43), Rect2(126, 121, 74, 43), Rect2(210, 121, 64, 43)], 26, [Color(0.85, 0.9, 0.97, 0.22)]))
	_cso = Villodzas.uj([Rect2(220, 90, 61, 8)], Rect2(0, 64, 480, 206))
	add_child(_cso)
	alak_feny = Color(0.86, 0.9, 0.95)   # hideg csőfény
	ovono = figura("ovono", 128, 214)
	a = figura("ovis_a", 192, 218, true)
	b = figura("ovis_b", 240, 212, true)
	bluem = figura("bluem", 446, 217, true)
	c = figura("ovis_c", 350, 213, true)
	Cselekves.ad(self, ovono, "ovono_int")
	Cselekves.ad(self, a, "ovis_a_epit")
	Cselekves.ad(self, b, "ovis_b_auto")
	Cselekves.ad(self, c, "ovis_c_ringat")
	fenyforras([[Vector2(160, 145), 230.0, Color(0.72, 0.84, 1.0, 0.6)], [Vector2(250, 95), 210.0, Color(0.9, 0.96, 1.0, 0.6)], [Vector2(455, 155), 90.0, Color(1.0, 0.86, 0.62, 0.8)]])      # hideg ablak, fénycső, világos ajtó
	legkor({"feny": Vector2(245, 165), "sugar": Vector2(260, 150), "sotet": 0.5, "por": 0.4, "por_szin": Color(0.8, 0.9, 1.0)})
	_arny = falarnyek({"szin": Color(0.05, 0.06, 0.12), "ero": 0.7, "suru": 0.8, "demon": 0.0, "fogy": Vector2(130, 206)})
	for g in [b, c]:
		_gyerek_arny.append([falarnyek({"szin": Color(0.05, 0.06, 0.12), "ero": 0.7, "suru": 0.0, "fogy": Vector2(110, 206), "demon": 0.0}), g])
	Beall.hatterhang("eso", -28.0)
	kamerat(1.0, 135.0, bluem)
	_fut()

# az óvónő árnyéka a falon: a harmadik mondatnál nő meg, amikor mindenki egyszerre beszél
var _arny: Sprite2D
var _arny_nagy := 1.25
func _process(dt: float) -> void:
	super._process(dt)
	if _arny:
		arnyek_kovet(_arny, ovono, Vector2(ovono.position.x - 34.0, 214), _arny_nagy)

	for g in _gyerek_arny:
		g[0].material.set_shader_parameter("suru", 0.85 * _gyerek_a)
		arnyek_kovet(g[0], g[1], Vector2(g[1].position.x + 22.0, 216), 1.2 + 1.1 * _gyerek_a)

# amikor a gyerekek egyszerre vádolnak, az ő árnyékuk is felnő a falra
var _gyerek_arny := []
var _gyerek_a := 0.0
func _vadolnak(be: bool) -> void:
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_gyerek_a", 1.0 if be else 0.0, 5.0 if be else 2.5)
	for i in 2:
		demon(_gyerek_arny[i][0], 5.0 + i * 3.0 if be else 0.1, -1.0 if be else 0.0, 2.0)

# Az ajtó, amin a játékos maga viszi haza (Virág, 2026-12-29: ne legyen slideshow): ahogy odaér, kinyílik, és mögötte már az otthoni konyha van.
const AJTO := Rect2(441, 135, 31, 71)
func _ajto() -> void:
	var kony: Texture2D = load("res://art/fejezet1/konyha_lampa.png")
	Rajz.uj(self, -8, func(r: Rajz):
		if not r.d.nyit and is_instance_valid(bluem) and bluem.position.x > 418.0:
			r.d.nyit = true
			Beall.hang("kattan", -10.0, 0.7)
			Beall.hatterhang("csepp", -17.0, true)
		if not r.d.nyit:
			return
		r.d.u = minf(1.0, r.d.u + r.dt / 0.3)
		var w := roundf(AJTO.size.x * smoothstep(0.0, 1.0, r.d.u))
		if w < 2.0:
			return
		# a bal szélén nyílik, a lapja a jobb félfán fordul be
		# tapéta, faburkolat, padló: a konyha falának darabja, a lámpa felől világosabb
		r.draw_texture_rect_region(kony, Rect2(AJTO.position, Vector2(w, 40)), Rect2(284, 108, w, 40))
		r.p(AJTO.position.x, AJTO.position.y + 40, w, 24, Color("6b3f28"))
		r.p(AJTO.position.x, AJTO.position.y + 40, w, 2, Color("a5683a"))
		for x in range(5, int(w), 8):
			r.p(AJTO.position.x + x, AJTO.position.y + 42, 1, 22, Color("4a2a20"))
		r.p(AJTO.position.x, AJTO.position.y + 64, w, 7, Color("5a3a44"))
		r.p(AJTO.position.x + w - 5, AJTO.position.y, 1, AJTO.size.y, Color("2b2a33"))
		r.p(AJTO.position.x + w - 4, AJTO.position.y, 4, AJTO.size.y, Color("8f8c78"))
		r.p(AJTO.position.x + w - 1, AJTO.position.y, 1, AJTO.size.y, Color("6d6b60"))
		# a konyhai lámpa fénye kiesik a padlóra
		for i in 12:
			r.p(AJTO.position.x - i * 2, 206 + i, (w - 4) + i, 1, Color(1.0, 0.72, 0.4, 0.2 * r.d.u)), {"nyit": false, "u": 0.0})

# --- kockák (Virág, 2026-12-29: „abszolút semmi játékérzésem nincs”): amíg a többiek beszélnek, Bluem tornyot rak maga elé.
# Ugyanaz a gomb rakja, ami a mondatokat tovább viszi. Magasabbra rakni lehet, de megbillen. Ha elrontja a választ, a lány
# átsétál rajta, észre sem veszi; ha helyre teszi, a kisautós fiú rárak egyet.
const TORONY := Vector2(287, 219)
const KSZIN := [["c8443c", "e8786a", "7e2632"], ["e0a83c", "f6d07a", "94642a"], ["3f6fa8", "7aa4d0", "27466e"], ["4f8a58", "84ba80", "2e5a42"]]
const LEGF := 8
var _epit := false
var _kockak: Array = []      # {p, v, szin, le: hova esik, all}
var _ledolt := false
func _kocka_uj() -> void:
	var n := _kockak.filter(func(k): return k.all).size()
	if n >= LEGF:
		_ledol(0.0)
		return
	Beall.hang("koppan", -17.0, 1.25 + n * 0.05)
	_kockak.append({"p": TORONY + Vector2(randi_range(-1, 1) if n > 0 else 0, -5 * (n + 1) - 4), "cel": TORONY.y - 5 * (n + 1), "v": Vector2.ZERO, "szin": KSZIN[_kockak.size() % 4], "all": true})
	if bluem.sprite_frames.has_animation("nyul"):
		bluem.play("nyul")

# a lány a tornyon át megy el
func _athalad() -> void:
	while is_instance_valid(c) and c.position.x > TORONY.x + 5.0:
		await get_tree().process_frame
	_ledol(-1.0)

func _ledol(ir: float) -> void:
	var volt := false
	for k in _kockak:
		if k.all:
			volt = true
			k.all = false
			k.cel = TORONY.y - 5 + randi_range(0, 7)
			k.v = Vector2(ir * randf_range(14.0, 34.0) + randf_range(-16.0, 16.0), randf_range(-46.0, -14.0))
	if volt:
		_ledolt = true
		for i in 4:
			get_tree().create_timer(0.12 + i * 0.09, false).timeout.connect(Beall.hang.bind("koppan", -13.0 - i * 2.0, randf_range(0.95, 1.4)))

func _kocka_rajz(r: Rajz) -> void:
	for k in _kockak:
		if k.all:
			k.p.y = move_toward(k.p.y, k.cel, r.dt * 40.0)
		elif k.p.y < k.cel or k.v.y < 0.0:
			k.v.y += 220.0 * r.dt
			k.p += k.v * r.dt
			k.p.x = clampf(k.p.x, 262.0, 295.0)
			if k.p.y >= k.cel:
				k.p.y = k.cel
				k.v = Vector2.ZERO
		var p: Vector2 = k.p.round()
		r.p(p.x - 3, p.y, 7, 5, Color(k.szin[0]))
		r.p(p.x - 3, p.y, 7, 1, Color(k.szin[1]))
		r.p(p.x + 3, p.y + 1, 1, 4, Color(k.szin[2]))
		r.p(p.x - 3, p.y + 4, 7, 1, Color(k.szin[2]))

func _input(e: InputEvent) -> void:
	super._input(e)      # nem nyeli el: ugyanaz a nyomás a mondatot is tovább viszi
	if _epit and not e.is_echo() and not get_viewport().is_input_handled() and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_kocka_uj()

func _rakhat(be: bool) -> void:
	_epit = be
	sugo("sug_kocka" if be and _kockak.size() < 3 else "")
	if not be:
		allj(bluem)

signal _bent
func _mondja(m: Array) -> void:
	await mond_szoveg(bluem, Mondat.szoveg(m))

func _fut() -> void:
	await var_(0.6)
	Mutatvany.ovi(self)      # amíg be nem ül a körbe, a polcnál és a játékoknál nézelődhet
	# tízórai a padon: banános vagy epres tej, egy jut
	var tej := {"van": true}
	Rajz.uj(self, -8, func(r: Rajz):
		if r.d.van:
			r.draw_texture_rect_region(Etel.LAP, Rect2(352, 182, 24, 15), Rect2(204, 84, 24, 15)), tej)
	diszlet(373, 383, func():
		elenged()
		tej.van = false
		await Etel.nyit(self, "tej")
		iranyit(bluem, 300, 452, 40), Rect2(350, 178, 28, 20), Vector2(364, 178), true)
	hely(296, 303, func(): _bent.emit(), true, true, Vector2(303, 172))
	iranyit(bluem, 300, 452, 40)
	sugo("sug_jar")
	await _bent
	elenged()
	sugo("")
	await setal(bluem, 303.5, 30)
	bluem.flip_h = true
	Rajz.uj(self, 1, _kocka_rajz)
	_rakhat(true)
	await mond(ovono, "o_1")
	await mond(a, "o_2")
	await mond(ovono, "o_3")
	# 1. mondat: mi volt a hétvégén
	var latvany: Array = ["w_kosar", "w_eper", "w_virag", "w_csillog"].filter(func(k): return k in szavak).slice(0, 2).map(func(k): return VEG[k])
	var v1: Array = ["v_or"] + latvany + ["v_eso"]
	_rakhat(false)
	var m1 := await Mondat.fut(self, bluem, [["s_ausztria", v1], ["s_bolt", v1]], 38.0, [[15.0, ovono, "o_na", -1]])
	_rakhat(true)
	await _mondja(m1)
	if not "v_or" in m1:
		await mond(ovono, "o_meg")
		await mond(bluem, "o_5")
	b.flip_h = false
	await mond(b, "o_6")
	c.flip_h = true
	await mond(a, "o_8b")
	b.flip_h = false
	a.flip_h = false
	_rakhat(false)
	# 2. mondat: a pillanat. Amit a boltban nem vett észre, az itt sincs meg.
	var sajat: Array = MAGYARAZAT.filter(func(k): return k in szavak).map(func(k): return VEG[k])
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_arny_nagy", 2.1, 9.0)
	_vadolnak(true)
	_cso.indul()   # a többiek szavai kiszorítják az övét
	var m3 := await Mondat.fut(self, bluem, [
		["s_nem", (["v_semmit"] if sajat.size() < 3 else []) + sajat, ["x_elvittuk", "x_nemszabad", "x_tolvaj"]],
		["s_anya", ["v_probal"] + (["v_kiprobalo"] if sajat.size() > 0 else []), ["x_elvitte", "x_nemtudta", "x_rosszat"]],
		["s_or", ["v_kiabalt", "v_elment"], ["x_elvitt", "x_mondta", "x_keresett"]],
	], 25.0, [
		[1.0, b, "o_z1", -1],
		[4.6, a, "o_z2", 0],
		[8.0, c, "o_z3", 1],
		[10.4, b, "o_z4", -1],
		[12.4, ovono, "o_z5", -1],
		[14.2, c, "o_z6", 2],
	])
	_cso.megall()
	_vadolnak(false)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(self, "_arny_nagy", 1.25, 2.5)
	var siker: bool = m3.size() == 2 and m3[1] in JO
	if m3.is_empty():
		await mond(bluem, "o_nem", {"auto": 1.2})
	else:
		await _mondja(m3)
	if siker:
		a.flip_h = true
		b.flip_h = true
		await mond(ovono, "o_jo3")
		await mond(b, "o_jo4")
		if not _kockak.is_empty():
			await setal(b, 272, 34)
			_kocka_uj()
			await var_(0.7)
	else:
		demon(_arny)
		await mond(ovono, "o_rossz")
	await var_(0.6)
	# szétszélednek: Bluem addig marad és piszkál bármit, ameddig akar; az ajtónál ér véget
	setal(a, 150, 30)
	setal(b, 176, 28)
	setal(c, 214, 34)
	if not siker:
		get_tree().create_timer(1.4, false).timeout.connect(_athalad)
	setal(ovono, 84, 22)
	hely(450, 460, func(): _bent.emit(), true, true, Vector2(456, 150))
	helyek[-1].fo = true
	_ajto()
	iranyit(bluem, 280, 460, 42)
	sugo("sug_jar")
	await _bent
	sugo("")
	Beall.atlep = true      # nem áll meg: a következő kockában már otthon lép ki az ajtón
	vege.emit("jo" if siker else "rossz")
