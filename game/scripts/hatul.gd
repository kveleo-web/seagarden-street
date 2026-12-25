extends Jelenet
# 1988 ősze, este, a határnál, a FranChia hátsó ülésén. Bluem körülnéz: akire ránéz, az világosabb lesz,
# és Space-re megszólal. A bal szélen a párás oldalablak: arra rajzolhat az ujjával. Utána elalszik.
# A család tagjai: docs/fejezetek/01-ovi-1988.md. A mondatok vázlatok.

const SOR := ["ablak", "nagyi", "apu", "anyu", "papa"]
const FEJ := {"nagyi": Vector2(30, 122), "apu": Vector2(135, 110), "anyu": Vector2(345, 108), "papa": Vector2(456, 116)}

var szel: Szelvedo       # az átcsúszásból jön; közvetlen indításnál maga hozza létre
var _tarto: Node2D
var _oldal: Node2D
var _taj: Sprite2D
var _tajx := 0.0
var _para: Para
var _szem: Node2D
var _csukva := 0.0
var _hol := -1
var _volt := {}
var _beszel := false
var _nezelodik := false
var _tav := 0.0

func _ready() -> void:
	super._ready()
	_tarto = Node2D.new()
	add_child(_tarto)
	if szel == null:
		szel = Szelvedo.new()
	elif szel.get_parent():
		szel.get_parent().remove_child(szel)
	szel.z_index = 0
	szel.modulate = Color.WHITE
	_tarto.add_child(szel)
	szel.ritmus = 2.2
	_oldalt()
	_szem = Node2D.new()
	_szem.z_index = 60
	_szem.draw.connect(func():
		var h := 135.0 * _csukva
		if h > 0.0:
			_szem.draw_rect(Rect2(0, 0, 480, h), Color(0.03, 0.03, 0.05))
			_szem.draw_rect(Rect2(0, 270 - h, 480, h), Color(0.03, 0.03, 0.05)))
	ui.add_child(_szem)
	Beall.hatterhang("motor", -20.0)
	Beall.hatterhang("eso", -16.0, true)
	_indul()

func _oldalt() -> void:
	_oldal = Node2D.new()
	_oldal.position.x = -480
	_tarto.add_child(_oldal)
	# körbeérő táj: a kivágás csúszik, a kép nem lóg át az előre néző képbe
	_taj = Sprite2D.new()
	_taj.texture = load("res://art/auto/taj.png")
	_taj.centered = false
	_taj.region_enabled = true
	_taj.region_rect = Rect2(0, 0, 480, 270)
	_taj.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_taj.modulate = Color(1.25, 1.25, 1.3)
	_oldal.add_child(_taj)
	_oldal.add_child(Hatas.uj("eso", [Rect2(44, 30, 392, 160)], 46, [Color(0.75, 0.82, 0.95, 0.4), Color(0.6, 0.7, 0.9, 0.3)]))
	_para = Para.new()
	_oldal.add_child(_para)
	var k := Sprite2D.new()
	k.texture = load("res://art/auto/oldalablak.png")
	k.centered = false
	k.modulate = Color(0.8, 0.82, 0.95)
	_oldal.add_child(k)

func _process(dt: float) -> void:
	super._process(dt)
	# a kocsisor araszol: elindul, megáll
	_tav += dt
	var v := clampf(sin(_tav * 0.55) * 26.0, 0.0, 14.0)
	_tajx = fmod(_tajx + v * dt, 480.0)
	_taj.region_rect.position.x = -floorf(_tajx)
	_szem.queue_redraw()

func _indul() -> void:
	await var_(1.0)
	_nezelodik = true
	bemenet = _nez
	sugo("sug_hatul")
	# ha a játékos csak ül, anyu magától is gyakorol
	await var_(9.0)
	if _nezelodik and not _beszel and _volt.is_empty():
		_megszolal("anyu")

func _nez(e: InputEvent) -> void:
	if not _nezelodik:
		return
	if e.is_action_pressed("balra"):
		_ranez(maxi(_hol - 1, 0) if _hol >= 0 else 2)
	elif e.is_action_pressed("jobbra"):
		_ranez(mini(_hol + 1, SOR.size() - 1) if _hol >= 0 else 3)
	elif _beszel:
		return
	elif e.is_action_pressed("ok") and _hol > 0:
		_megszolal(SOR[_hol])
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in range(1, SOR.size()):
			if Szelvedo.HELY[SOR[i]].has_point(e.position):
				if _hol == i:
					_megszolal(SOR[i])
				else:
					_ranez(i)
				return
		if e.position.x < 80:
			_ranez(0)

func _ranez(i: int) -> void:
	if i == _hol:
		return
	_hol = i
	if _beszel:
		return      # előbb végighallgatja, a tekintete utána megy tovább
	if i == 0:
		_ablakhoz()
	else:
		szel.ranez(SOR[i])

func _megszolal(ki: String) -> void:
	if _volt.has(ki) and ki in ["nagyi", "apu"]:
		return      # ők egyszer szólnak
	_beszel = true
	sugo("")
	_hol = SOR.find(ki)
	szel.ranez(ki)
	# a buborékok maguktól lépnek tovább, mert itt a bemenet a nézelődésé
	match ki:
		"anyu":
			if _volt.has("anyu"):
				await _mond("anyu", "a_anyu2", true)
			else:
				await _mond("anyu", "a_anyu1", true)
				szel.ranez("papa")
				await _mond("papa", "a_papa1")
				szel.ranez("anyu")
				await _mond("anyu", "a_anyu2", true)
		"papa":
			await _mond("papa", "a_papa1" if not _volt.has("papa") and _volt.has("anyu") else "a_papa2")
		"nagyi":
			await _mond("nagyi", "a_nagyi1")
			await mond(null, "a_bluem1", {"hol": Vector2(240, 246), "auto": 1.2})
		"apu":
			await _mond("apu", "a_apu1")
	_volt[ki] = true
	_beszel = false
	if _volt.size() >= 4:
		await var_(0.8)
		_ablakhoz()
	elif _hol == 0:
		_ablakhoz()
	else:
		szel.ranez(SOR[_hol])
		sugo("sug_hatul")

func _mond(ki: String, kulcs: String, idegen := false) -> void:
	await mond(null, kulcs, {"hol": FEJ[ki], "auto": 1.5, "idegen": idegen})

func _ablakhoz() -> void:
	if not _nezelodik:
		return
	_nezelodik = false
	bemenet = Callable()
	sugo("")
	szel.ranez("")
	var tw := create_tween()
	tw.tween_property(_tarto, "position:x", 480.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	_para.aktiv = true
	sugo("sug_para")
	while not Input.is_action_just_pressed("ok"):
		await get_tree().process_frame
	sugo("")
	_para.aktiv = false
	await _elalszik()
	vege.emit(null)

# két lassú pislogás, a harmadikra csukva marad
func _elalszik() -> void:
	for p in [[0.55, 0.9, 0.12, 0.7], [0.8, 1.1, 0.3, 0.8], [1.0, 1.5, 1.0, 0.1]]:
		var tw := create_tween()
		tw.tween_property(self, "_csukva", p[0], p[1]).set_trans(Tween.TRANS_SINE)
		tw.tween_property(self, "_csukva", p[2], p[3]).set_trans(Tween.TRANS_SINE)
		await tw.finished
