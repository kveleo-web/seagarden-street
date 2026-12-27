extends Jelenet
# Intermezzo, a keret vége: a lift ajtaja kinyílt, Bluem lába magától viszi a saját folyosóján.
# A játékos nem irányít. A kép még a halasbódé fényében van; a belépőkártya csippanása hozza vissza a jelenbe.

const LENT := Color(1.12, 0.82, 0.62)
var bluem: AnimatedSprite2D

func _ready() -> void:
	super._ready()
	hatter(load("res://art/intermezzo/folyoso.png"))
	Villodzas.iroda(self, [Rect2(45, 52, 62, 4), Rect2(285, 52, 62, 4)])
	Leng.fenyek(self, load("res://art/intermezzo/folyoso.png"), Rect2i(140, 95, 136, 66))
	Ablak.uj(self, [Rect2(217, 96, 29, 64), Rect2(253, 96, 24, 64)], [{"mi": "lufi", "ido": 11.0, "x": 226.0}], -9, 1.5)
	add_child(Hatas.uj("zapor", [Rect2(140, 95, 60, 66), Rect2(216, 95, 60, 66)], 16, [Color(0.75, 0.83, 0.92, 0.32), Color(0.85, 0.9, 0.97, 0.22)]))
	_tukrok()
	Rajz.uj(self, 0, _nyomok)
	bluem = figura("felnott", 57, 209)
	illatos(bluem)
	lepett.connect(func(f):
		if f == bluem and not _itt:
			_labnyom.append(roundf(bluem.position.x)))
	tukor(720.0, 214.0, 0.0, 0.2)
	fenyforras([[Vector2(170, 126), 170.0, Color(0.78, 0.88, 1.0, 0.6)], [Vector2(195, 54), 210.0, Color(1.0, 0.98, 0.9, 0.6)], [Vector2(435, 130), 90.0, Color(0.9, 0.6, 0.7, 0.4)]])      # ablakok, csövek, automata
	_legkor = legkor({"feny": Vector2(620, 130), "sugar": Vector2(900, 170), "sotet": 0.4, "por": 0.4}, 720.0)
	kamerat(1.0, 135.0, bluem, 720)
	Csocso.uj(self, func(): return bluem.position.x > 400.0)
	var m := CanvasModulate.new()
	m.color = LENT
	add_child(m)
	_fut(m)

# Az ablaküvegben a kislány megy vele egy ütemben, és Bluem homokos lábnyomot hagy. A csippanásnál mindkettő eltűnik.
var _itt := false
var _labnyom: Array = []
var _kicsik: Array = []
func _tukrok() -> void:
	for x in [141, 177, 217, 253]:
		var c := Control.new()
		c.position = Vector2(x, 96)
		c.size = Vector2(29 if x in [141, 217] else 24, 64)
		c.clip_contents = true
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		var k := AnimatedSprite2D.new()
		k.sprite_frames = load(ALAK["bluem"][0])
		k.modulate = Color(0.75, 0.95, 1.0, 0.62)
		k.offset = Vector2(0, GYEREK / 2.0 - 46)
		k.position.y = 71
		k.play("walk")
		k.pause()
		c.add_child(k)
		_kicsik.append(k)

func _nyomok(r: Rajz) -> void:
	for i in _labnyom.size():
		var x: float = _labnyom[i]
		var y := 209.0 + (i % 2) * 2.0
		r.p(x - 3, y, 5, 1, Color("ecdeb8"))
		r.p(x + 3, y, 1, 1, Color("d8c596"))
		r.p(x - 5 + (i * 5) % 9, y + 2, 1, 1, Color("d8c596"))

# Bluem mögött sorra kialszanak a mozgásérzékelős lámpák
var _legkor: ShaderMaterial
var _bal := -60.0
const CSOVEK := [75.0, 195.0, 315.0, 435.0]
func _process(dt: float) -> void:
	super._process(dt)
	if bluem == null or _legkor == null:
		return
	for k in _kicsik:
		k.visible = not _itt
		k.position.x = bluem.position.x + 25.0 - k.get_parent().position.x      # fél lépéssel előtte
		if bluem.animation == "walk":
			k.frame = bluem.frame
		elif k.animation == "walk":
			k.frame = 4
	for x in CSOVEK:
		if bluem.position.x > x + 85.0 and _bal < x + 60.0:
			_bal = x + 60.0
			Beall.hang("kattan", -20.0, 0.6)
	_legkor.set_shader_parameter("bal", _bal)

# Végigmegy, és közben szembe jönnek (Virág, 2026-12-27: időzítés). Ha jókor néz a telefonjára, elmennek mellette; ha későn, köszönni kell;
# ha túl korán, azt is szóvá teszik. Akinek a liftben Kati felől kérdezett, az csak odabiccent.
var _tel := false
var _telt := 0.0
func _vegig() -> void:
	fuleles(bluem)
	tergi("eso", Vector2(200, 130), -13.0, 420.0)
	tergi("iroda_moraj", Vector2(640, 140), -8.0, 460.0)
	tergi("zsongas", Vector2(560, 60), -16.0, 240.0)
	Rajz.uj(self, 2, func(r: Rajz):
		if _tel:
			var p := bluem.position + Vector2(-9 if bluem.flip_h else 6, -31)
			Ragyogas.fenyfolt(r, p + Vector2(1, 2), 22, 22, Color(0.7, 0.85, 1.0, 0.45))
			r.p(p.x, p.y, 3, 5, Color("d8ecf8")))
	iranyit(bluem, 40, 536, 40)
	sugo("sug_foly")
	for i in 2:
		_szembe(["vevo_a", "kollega"][i], 640.0 + i * 260.0, i)
	while bluem.position.x < 528.0:
		var dt := get_process_delta_time()
		var nyom := Input.is_action_pressed("ok") or (Beall.eger and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and absf(vilag(get_viewport().get_mouse_position()).x - bluem.position.x) < 16.0)
		if nyom and not _tel and not _foglalt:
			_tel = true
			_telt = 0.0
			_foglalt = true
			bluem.play("nyul")
			bluem.frame = 1
			bluem.pause()
			Beall.hang("ertesites", -26.0, 1.4)
		elif _tel and not nyom:
			_tel = false
			_foglalt = false
			allj(bluem)
		if _tel:
			_telt += dt
		await get_tree().process_frame
	_tel = false
	elenged()
	sugo("")

func _szembe(ki: String, x: float, i: int) -> void:
	var f := figura(ki, x, 212, true)
	f.set_meta("hang", -16.0)
	f.play("walk")
	var kesz_ := false
	while is_instance_valid(f) and f.position.x > -30.0 and not _itt:
		var dt := get_process_delta_time()
		f.position.x -= 34.0 * dt
		var tav := f.position.x - bluem.position.x
		if not kesz_ and tav < 34.0 and tav > -10.0:
			kesz_ = true
			var bicc: bool = i == 0 and Beall.kati == 2
			if bicc:      # ő az: biccent, és megy tovább
				f.position.y += 1.0
				await var_(0.25)
				f.position.y -= 1.0
			elif not (_tel and _telt < 2.6):
				var kor := _tel
				if not _tel:
					_foglalt = true
				allj(f)
				if not _tel:
					allj(bluem)
				await mond(f, "fo_2" if kor else "fo_1", {"auto": 1.0, "vazlat": false})
				if not kor:
					await mond(bluem, "fo_1v", {"auto": 0.8, "vazlat": false})
					await var_(0.5)
					if not _tel:
						_foglalt = false
				f.play("walk")
		await get_tree().process_frame
	if is_instance_valid(f):
		var tw := create_tween()
		tw.tween_property(f, "modulate:a", 0.0, 0.4)

func _fut(m: CanvasModulate) -> void:
	Beall.hatterhang("eso", -24.0)
	await var_(0.8)
	await _vegig()
	await var_(0.3)
	bluem.play("nyul")
	await var_(0.8)
	Beall.hang("csippan", -4.0)
	m.color = Color.WHITE
	_itt = true
	_labnyom.clear()
	Beall.hatterhang("zsongas", -18.0, true)
	await var_(0.7)
	await Beall.foszlany(self, "folyoso", -5.0)      # mögötte beszélnek, ő meg ott áll a kártyával
	await var_(0.5)
	allj(bluem)
	await var_(0.9)
	vege.emit(null)
