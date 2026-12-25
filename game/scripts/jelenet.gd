class_name Jelenet
extends Node2D
# Közös alap a fejezet jeleneteihez: háttér, figurák, séta, beszédbuborék, súgó, irányítás.
# Minden időzítés a játék szünetével együtt áll meg (create_timer(t, false)).

signal vege(eredmeny)

# figuralapok: [SpriteFrames, képkocka-magasság, a láb sora, a figura magassága]
const GYEREK := 48
const FELNOTT := 64
const ALAK := {
	"bluem": ["res://art/fejezet1/bluem_ovis.tres", GYEREK],
	"ovis_a": ["res://art/fejezet1/ovis_a.tres", GYEREK],
	"ovis_b": ["res://art/fejezet1/ovis_b.tres", GYEREK],
	"ovis_c": ["res://art/fejezet1/ovis_c.tres", GYEREK],
	"anyu": ["res://art/fejezet1/anyu.tres", FELNOTT],
	"ovono": ["res://art/fejezet1/ovono.tres", FELNOTT],
	"or": ["res://art/fejezet1/or.tres", FELNOTT],
	"felnott": ["res://art/fejezet1/bluem_felnott.tres", FELNOTT],
	"vevo_a": ["res://art/fejezet1/vevo_a.tres", FELNOTT],
	"neni": ["res://art/fejezet1/neni.tres", FELNOTT],
	"vevo_b": ["res://art/fejezet1/vevo_b.tres", FELNOTT],
}

var ui: CanvasLayer
var _sugo: Node2D
var _sugo_szoveg := ""
var _sugo_a := 0.0

# játékos-irányítás
var jatekos: AnimatedSprite2D
var alak_feny := Color.WHITE   # a jelenet fényéhez igazítja a figurákat (esti konyha, sötétebb pláza)
var _xmin := 0.0
var _xmax := 480.0
var _seb := 40.0
var _cel := -1.0
var _lepes_ido := 0.0
var _foglalt := false
var helyek: Array = []   # [{x0, x1, fn: Callable, erint: bool, egyszer: bool, volt: bool}]

func _ready() -> void:
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	_sugo = Node2D.new()
	_sugo.draw.connect(_sugo_rajz)
	ui.add_child(_sugo)

func var_(t: float) -> void:
	await get_tree().create_timer(t, false).timeout

func hatter(tex: Texture2D, meret := 1, z := -10) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.scale = Vector2(meret, meret)
	s.z_index = z
	add_child(s)
	return s

# fényes padló vagy nedves aszfalt a kép aljától a megadott sorig; hatar: ettől balra kint van
func tukor(szel: float, vonal := 213.0, hatar := 0.0, ero := 0.55) -> void:
	var r := ColorRect.new()
	r.position = Vector2(0, vonal)
	r.size = Vector2(szel, 270.0 - vonal)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.z_index = 7
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/tukor.gdshader")
	m.set_shader_parameter("vonal", vonal)
	m.set_shader_parameter("hatar", hatar)
	m.set_shader_parameter("ero", ero)
	r.material = m
	add_child(r)

func figura(nev: String, x: float, talp: float, balra := false) -> AnimatedSprite2D:
	var f := AnimatedSprite2D.new()
	f.sprite_frames = load(ALAK[nev][0])
	var fh: int = ALAK[nev][1]
	# a lapok talpra vannak állítva (tools/talpra.py): a legalsó festett sor felnőttnél a 60., gyereknél a 45.
	var talp_sor := 45 if fh == GYEREK else 60
	f.offset = Vector2(0, fh / 2.0 - (talp_sor + 1))
	f.position = Vector2(x, talp)
	f.flip_h = balra
	f.modulate = alak_feny
	f.set_meta("mag", 39 if fh == GYEREK else 57)
	# mindenki kicsit más ütemben lélegzik és lép, hogy ne mozogjanak egyszerre
	f.set_meta("tempo", randf_range(0.93, 1.07))
	f.speed_scale = f.get_meta("tempo")
	f.play("idle")
	f.frame = randi() % 2
	f.add_child(Arnyek.new(fh == GYEREK))
	add_child(f)
	return f

# A feje fölötti pont képernyő-koordinátában (kamerával is).
# A séta képkockái a haladás sebességéhez igazodnak, hogy a láb ne csússzon (a gyerek lépése rövidebb).
func lepes_tempo(f: Node2D, seb: float) -> float:
	var hossz := 22.0 if float(f.get_meta("mag")) < 48.0 else 27.0
	return clamp(seb / hossz, 0.85, 2.4) * float(f.get_meta("tempo", 1.0))

func fej(f: Node2D) -> Vector2:
	var v := get_viewport().get_canvas_transform() * (f.position + Vector2(0, -float(f.get_meta("mag"))))
	return v + Vector2(0, -3)

func kepernyo(v: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * v

func vilag(v: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * v

# --- kamera: közelebb, a követett figurával együtt mozog ---
var kamera: Camera2D
var kovet: Node2D
var _kam_y := 135.0
func kamerat(zoom: float, y: float, kit: Node2D, w := 480) -> void:
	kamera = Camera2D.new()
	kamera.zoom = Vector2(zoom, zoom)
	kamera.limit_left = 0
	kamera.limit_right = w
	kamera.limit_top = 0
	kamera.limit_bottom = 270
	kamera.position_smoothing_enabled = true
	kamera.position_smoothing_speed = 4.0
	_kam_y = y
	kovet = kit
	kamera.position = Vector2(kit.position.x, y)
	add_child(kamera)
	kamera.make_current()
	kamera.reset_smoothing()

func mond_szoveg(f: Node2D, szoveg: String, opt := {}) -> void:
	var b := Buborek.new()
	ui.add_child(b)
	await b.mond(szoveg, fej(f) if f else opt.get("hol", Vector2(240, 60)), opt)

func mond(f: Node2D, kulcs: String, opt := {}) -> void:
	var b := Buborek.new()
	ui.add_child(b)
	await b.mond(Beall.t(kulcs), fej(f) if f else opt.get("hol", Vector2(240, 60)), opt)

func setal(f: AnimatedSprite2D, x: float, seb := 32.0, hangos := true) -> void:
	if abs(x - f.position.x) < 1.0:
		return
	f.flip_h = x < f.position.x
	f.play("walk")
	f.speed_scale = lepes_tempo(f, seb)
	var tw := create_tween()
	var tav: float = abs(x - f.position.x)
	# hosszabb úton elindul és megáll, nem egyenletes gépi csúszás
	tw.tween_property(f, "position:x", x, tav / seb * (1.12 if tav > 40.0 else 1.0)).set_trans(Tween.TRANS_SINE if tav > 40.0 else Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN_OUT)
	var ido := 0.0
	while tw.is_running():
		await get_tree().process_frame
		ido += get_process_delta_time()
		if ido > 0.34 / f.speed_scale and hangos:
			ido = 0.0
			Beall.hang("lepes", -18.0, randf_range(0.9, 1.1))
	if is_instance_valid(f):
		f.speed_scale = float(f.get_meta("tempo", 1.0))
		f.play("idle")

# --- súgó: halvány sor a kép alján, a saját betűkkel ---
func sugo(kulcs: String) -> void:
	_sugo_szoveg = Beall.sugo(kulcs) if kulcs != "" else ""
	var tw := create_tween()
	tw.tween_method(func(a): _sugo_a = a; _sugo.queue_redraw(), _sugo_a, 1.0 if kulcs != "" else 0.0, 0.5)

func _sugo_rajz() -> void:
	if _sugo_szoveg == "" or _sugo_a <= 0.0:
		return
	var w := Betuk.szelesseg(_sugo_szoveg)
	var c := Color("e8e2d4"); c.a = 0.75 * _sugo_a
	var a := Color(0.05, 0.04, 0.06, 0.6 * _sugo_a)
	Iras.rajzol(_sugo, _sugo_szoveg, Vector2(480 - w - 8, 256), c, 1, a)

# --- játékos-irányítás ---
func iranyit(f: AnimatedSprite2D, xmin: float, xmax: float, seb := 40.0) -> void:
	jatekos = f
	_xmin = xmin
	_xmax = xmax
	_seb = seb
	_cel = -1.0

func elenged() -> void:
	if jatekos:
		jatekos.play("idle")
	jatekos = null

func _process(delta: float) -> void:
	if kamera and kovet:
		kamera.position = Vector2(round(kovet.position.x), _kam_y)
	if jatekos == null or _foglalt:
		return
	var irany := Input.get_axis("balra", "jobbra")
	if abs(irany) > 0.1:
		_cel = -1.0
	elif _cel >= 0.0:
		irany = sign(_cel - jatekos.position.x)
		if abs(_cel - jatekos.position.x) < 2.0:
			_cel = -1.0
			irany = 0.0
	if irany != 0.0:
		var x: float = clamp(jatekos.position.x + irany * _seb * delta, _xmin, _xmax)
		if x != jatekos.position.x:
			jatekos.position.x = x
			jatekos.flip_h = irany < 0
			if jatekos.animation != "walk":
				jatekos.play("walk")
			jatekos.speed_scale = lepes_tempo(jatekos, _seb)
			_lepes_ido += delta
			if _lepes_ido > 0.34 / jatekos.speed_scale:
				_lepes_ido = 0.0
				Beall.hang("lepes", -18.0, randf_range(0.9, 1.1))
		else:
			jatekos.speed_scale = float(jatekos.get_meta("tempo", 1.0))
			jatekos.play("idle")
	elif jatekos.animation != "idle" and jatekos.animation != "nyul":
		jatekos.speed_scale = float(jatekos.get_meta("tempo", 1.0))
		jatekos.play("idle")
	# érintésre induló helyek
	for h in helyek:
		if h.erint and not h.volt and jatekos.position.x >= h.x0 and jatekos.position.x <= h.x1:
			_hely(h)
			return

func _unhandled_input(e: InputEvent) -> void:
	if jatekos == null or _foglalt:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var x: float = vilag(e.position).x
		# kattintás egy helyre: odasétál és megnézi
		for h in helyek:
			if not h.erint and not (h.egyszer and h.volt) and x >= h.x0 and x <= h.x1 and abs(jatekos.position.x - x) < 30:
				_hely(h)
				return
		_cel = clamp(x, _xmin, _xmax)
		return
	if e.is_action_pressed("ok"):
		for h in helyek:
			if not h.erint and not (h.egyszer and h.volt) and jatekos.position.x >= h.x0 and jatekos.position.x <= h.x1:
				get_viewport().set_input_as_handled()
				_hely(h)
				return

func _hely(h: Dictionary) -> void:
	_foglalt = true
	h.volt = true
	jatekos.play("idle")
	await h.fn.call()
	_foglalt = false

func hely(x0: float, x1: float, fn: Callable, erint := false, egyszer := false) -> void:
	helyek.append({"x0": x0, "x1": x1, "fn": fn, "erint": erint, "egyszer": egyszer, "volt": false})

# Várakozás egy gombnyomásra (Space / A / kattintás).
signal _nyomas
var _var_nyomas := false
func var_nyomas() -> void:
	_var_nyomas = true
	await _nyomas

var bemenet := Callable()   # az időzített pillanat figyelője

func _input(e: InputEvent) -> void:
	if bemenet.is_valid():
		bemenet.call(e)
		if e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed):
			get_viewport().set_input_as_handled()
		return
	if _var_nyomas and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_var_nyomas = false
		get_viewport().set_input_as_handled()
		_nyomas.emit()
