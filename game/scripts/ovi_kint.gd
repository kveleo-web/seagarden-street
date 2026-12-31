extends Jelenet
# Másnap reggel, a panelovi előtt. Szürke, szitáló eső, lakótelep a ködben. Anyu megy elöl,
# Bluem utána, el a rakétás mászóka mellett, be az egyetlen világos ajtón.
# Az úton tócsák: bele lehet lépni.
# A sarki néni ott áll az úton, és mindent lát. Ha Bluem nem köszön neki, anyu a nyaraláson is felhozza (nyaralo.gd).

const TALP := 212.0
const HIDEG := Color(0.66, 0.72, 0.9)
const MELEG := Color(1.0, 0.9, 0.78)
const AJTO := 423.0
var anyu: AnimatedSprite2D
var bluem: AnimatedSprite2D
var neni: AnimatedSprite2D
var koszont := false
var _kiirt := "sug_jar"
const NENI := 262.0
# a ködben, a házak előtt a néni óriási, alig látható alakja; ha Bluem köszön, elmúlik
var _orias: Sprite2D
var _orias_a := 0.0
var _megjegyezte := false
var _fust: Node2D
var _megy_anyu := true
var _t := 0.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/ovi_kint.png"))
	Leng.fenyek(self, load("res://art/fejezet1/ovi_kint.png"), Rect2i(0, 60, 212, 140))
	Ablak.uj(self, [Rect2(228, 54, 58, 32), Rect2(310, 54, 58, 32), Rect2(392, 54, 56, 32)], [{"mi": "macska", "ido": 13.0, "y": 86.0, "c": "0c0f1a"}], -9, 5.0)      # az emeleten, a sötét teremben
	var zaszlok: Texture2D = load("res://art/fejezet1/szocreal_ovi_kint.png")
	Leng.uj(self, zaszlok, [Rect2(168, 74, 9, 13)], "ring", 0.0)
	Leng.uj(self, zaszlok, [Rect2(220, 110, 146, 24)], "ring", 1.0, 1.6)
	Leng.uj(self, zaszlok, [Rect2(366, 98, 16, 36), Rect2(461, 98, 16, 36)], "log", 3.0, 1.9)
	add_child(Hatas.uj("zapor", [Rect2(0, 0, 480, 210)], 130, [Color(0.72, 0.78, 0.9, 0.2), Color(0.82, 0.86, 0.95, 0.13)]))
	anyu = figura("anyu", 44, TALP)
	bluem = figura("bluem", 18, TALP)
	bluem.z_index = 2
	neni = figura("neni", NENI, TALP - 2, true)
	tukor(480.0, 213.0, 480.0, 0.6)
	add_child(Tocsa.uj(self, [[112, 211, 46], [196, 214, 30], [330, 211, 54]]))
	fenyforras([[Vector2(425, 160), 170.0, Color(1.0, 0.88, 0.66, 0.95)], [Vector2(255, 155), 130.0, Color(1.0, 0.85, 0.6, 0.55)]])      # a nyitott ajtó, a terem ablakai
	_leg = legkor({"feny": Vector2(420, 170), "sugar": Vector2(330, 190), "sotet": 0.45, "kod": Vector2(150, 206), "kod_ero": 0.75, "kod_szin": Color(0.55, 0.61, 0.76)})
	_fust = Node2D.new()
	_fust.z_index = -10
	_fust.draw.connect(_fust_rajz)
	add_child(_fust)
	_orias = falarnyek({"szin": Color(0.5, 0.56, 0.72), "ero": 0.5, "suru": 0.0, "demon": 0.0, "fogy": Vector2(20, 150)}, -9)
	kamerat(1.0, 135.0, bluem)
	Beall.hatterhang("eso", -14.0)
	# semmi nem jelzi őket: köszönni is el lehet felejteni
	rejtett(NENI - 44.0, NENI + 26.0, _koszon, Rect2(NENI - 16, 148, 32, 64), true)
	rejtett(138, 168, _maszik, Rect2(136, 82, 34, 124))
	rejtett(74, 108, _homok, Rect2(74, 192, 40, 14))
	hely(AJTO - 8.0, 480, _be, true, false, Vector2(452, 128))
	helyek[-1].fo = true
	Mutatvany.ovi_kint(self)
	_indul()

func _process(delta: float) -> void:
	super._process(delta)
	for f in [anyu, bluem, neni]:
		if f:
			f.modulate = Color(HIDEG.lerp(MELEG, smoothstep(370.0, 420.0, f.position.x)), f.modulate.a)

	_t += delta
	_fust.queue_redraw()
	if neni and _orias:
		var cel := 0.0 if koszont else smoothstep(90.0, 230.0, bluem.position.x)
		_orias_a = move_toward(_orias_a, cel, delta * 0.4)
		_orias.material.set_shader_parameter("suru", 0.62 * _orias_a)
		arnyek_kovet(_orias, neni, Vector2(134, 258), 3.8)
	if neni == null or jatekos == null or _foglalt:
		return
	# a néni utánafordul
	if bluem.position.x > NENI + 14.0:
		neni.flip_h = false
		if not koszont and not _megjegyezte:
			_megjegyezte = true      # este anyu már tudni fogja
			demon(_orias, 3.0, 5.0, 4.0)
	var k := "sug_jar" if bluem.position.x < 120.0 else ""
	if k != _kiirt:
		_kiirt = k
		sugo(k)

# a gyárkémények füstje: lassan szétterülve húz a házak fölött
func _fust_rajz() -> void:
	for k in [[84, 48, 0.0], [99, 56, 2.0], [61, 64, 4.0]]:
		for y in range(k[1], -1, -1):
			var h: float = k[1] - y
			var x: float = k[0] + h * 0.55 + sin(h * 0.11 - _t * 0.5 + k[2]) * (1.0 + h * 0.09)
			var w := 1.5 + h * 0.13
			for i in range(int(-w), int(w) + 1):
				var px := int(roundf(x)) + i
				_fust.draw_rect(Rect2(px, y, 1, 1), Color(Color(0.47, 0.4, 0.5) if i < 0 else Color(0.37, 0.31, 0.42), clampf((1.05 - h / 75.0) * (1.0 - absf(i) / (w + 1.5)), 0.0, 1.0)))

# --- a rakétás mászóka ---
# A képkockát a megtett magasság adja (tools/figurak.js, maszo): a kéz és a láb a fokon marad, amíg a teste emelkedik.
const RAKETA := 153.0
const LENT := 206.0
const FENT := 151.0
var _leg: ShaderMaterial
var _anyu_ott := true      # anyu az ajtónál áll (vagy oda tart), nem Bluemet hívja
func _maszik() -> void:
	sugo("")
	_kiirt = ""
	bluem.play("walk")
	var tw := create_tween()
	tw.tween_property(bluem, "position:x", RAKETA, absf(bluem.position.x - RAKETA) / 34.0 + 0.05)
	await tw.finished
	bluem.flip_h = false
	bluem.play("maszo")
	bluem.pause()
	bluem.get_child(0).visible = false      # az árnyéka a földön maradna
	var tw2 := create_tween()
	tw2.tween_property(bluem, "position:y", LENT, 0.2)
	await tw2.finished
	sugo("sug_maszik")
	var y := LENT
	var cel := LENT - 25.0
	var fent := 0.0
	var hivta := false
	var elozo := 0
	var volt_eger := true
	while true:
		await get_tree().process_frame
		if get_tree().paused:
			continue
		var dt := minf(get_process_delta_time(), 0.05)
		var ir := Input.get_axis("fel", "le")
		var eger := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		var ki := absf(Input.get_axis("balra", "jobbra")) > 0.5
		if eger and not volt_eger:
			var v := vilag(get_viewport().get_mouse_position())
			if absf(v.x - RAKETA) > 26.0 or v.y > 208.0:
				ki = true
			else:
				cel = clampf(v.y + 24.0, FENT, LENT)
		volt_eger = eger
		if Input.is_action_just_pressed("ok") and not eger:
			cel = FENT if y > FENT + 1.0 else LENT + 1.0
		if absf(ir) > 0.3:
			cel = LENT + 1.0 if ir > 0.0 and y >= LENT else clampf(y + signf(ir) * 5.0, FENT, LENT)
		if ki:
			cel = LENT + 1.0
		y = move_toward(y, cel, 24.0 * dt)
		bluem.position.y = roundf(y)
		var ut := (LENT - y) / 10.0
		if int(floorf(ut * 2.0)) != elozo:
			elozo = int(floorf(ut * 2.0))
			Beall.hang("lepes", -24.0, 1.7)
			Beall.rezeg(0.0, 0.16, 0.05)
		_leg.set_shader_parameter("kod_ero", lerpf(0.75, 0.25, smoothstep(LENT, FENT, y)))
		if y <= FENT and cel <= FENT:
			fent += dt
			if fent > 0.5 and bluem.animation != "kinez":
				bluem.play("kinez")      # egy kézzel kapaszkodik, és kinéz a lakótelep fölött
				sugo("")
			if fent > 3.5 and not hivta and not _megy_anyu:
				hivta = true
				_anyu_hiv()
		else:
			fent = 0.0
			if bluem.animation != "maszo":
				bluem.play("maszo")
			bluem.pause()
			bluem.frame = int(fposmod(ut, 1.0) * 8.0) % 8
		if cel > LENT and y >= LENT:
			break
	sugo("")
	bluem.get_child(0).visible = true
	bluem.position.y = TALP
	bluem.set_meta("hol", bluem.position)
	allj(bluem)
	_anyu_vissza()

# anyu nem szól: visszajön érte, és nyújtja a kezét
func _anyu_hiv() -> void:
	_anyu_ott = false
	_megy_anyu = true
	await setal(anyu, 190.0, 46)
	anyu.flip_h = true
	anyu.play("nyul")
	_megy_anyu = false

func _anyu_vissza() -> void:
	if _anyu_ott:
		return
	while _megy_anyu:
		await get_tree().process_frame
	_anyu_ott = true
	_megy_anyu = true
	await var_(0.4)
	await setal(anyu, AJTO + 8.0, 42)
	anyu.flip_h = true
	_megy_anyu = false

# --- a homokozó: Bluem süteményeket formáz, és ott maradnak ---
var _sutik := 0
func _homok() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.9)
	if _sutik < 3:
		_sutik += 1
		Beall.homok = _sutik
		var s := Sprite2D.new()
		s.texture = load("res://art/fejezet1/homoksuti.png")
		s.centered = false
		s.position = Vector2(98 + _sutik * 7 - 7, 197)
		s.z_index = -8
		add_child(s)
		Beall.hang("lepes", -22.0, 0.7)
	await var_(0.4)
	allj(bluem)

func _koszon() -> void:
	koszont = true
	Beall.koszont = true
	sugo("")
	_kiirt = ""
	bluem.flip_h = bluem.position.x > NENI
	neni.flip_h = bluem.position.x < NENI
	await mond(bluem, "k_bluem")
	await mond(neni, "k_neni")

func _indul() -> void:
	await var_(0.8)
	iranyit(bluem, 14, 430, 44)
	sugo("sug_jar")
	await setal(anyu, AJTO + 8.0, 42)
	anyu.flip_h = true
	_megy_anyu = false

func _be() -> void:
	elenged()
	sugo("")
	while anyu.position.x < AJTO + 7.0:
		await get_tree().process_frame
	await var_(0.5)
	vege.emit(koszont)
