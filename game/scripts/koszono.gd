class_name Koszono
extends Node2D
# A demó záró képeslapja (Virág, 2026-12-28): köszönet kézírással, alatta a Huntázia Parkplacc utolsó refrénje, ahogy szól.
# A zene a szám csendes részén úszik be; a refrén 12 mp-nél robban be, a toll akkor kezdi írni.
# Ferdén fekszik az asztalon, a játékos forgatja oda-vissza. Képek: tools/koszono.py
signal vege
const ELOL = preload("res://art/cim/koszono_elol.png")
const HATUL = preload("res://art/cim/koszono_hatul.png")
const TOLL = preload("res://art/cim/koszono_toll.png")
const IDO := {1: [5.8, 11.2], 2: [12.0, 27.5], 3: [28.2, 30.5]}      # melyik részt mikor írja
var _t := 0.0
var _zene := AudioStreamPlayer.new()
var _px: Array = []      # [mikor, hely], idő szerint
var _n := 0
var _kep: Image
var _tinta: ImageTexture
var _kesz_t := 0.0
var _f := 0.0      # 0: a képes oldala, 1: a kézírásos
var _cel := 0.0
var _latta := false
var _zar := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_kep = Image.create(HATUL.get_width(), HATUL.get_height(), false, Image.FORMAT_RGBA8)
	var k := TOLL.get_image()
	var h := {1: [99999, 0], 2: [99999, 0], 3: [99999, 0]}
	var mind := []
	for y in k.get_height():
		for x in k.get_width():
			var c := k.get_pixel(x, y)
			if c.a > 0.5:
				var s := c.r8 * 256 + c.g8
				mind.append([s, c.b8, Vector2i(x, y)])
				h[c.b8] = [mini(h[c.b8][0], s), maxi(h[c.b8][1], s)]
	for q in mind:
		var i: Array = IDO[q[1]]
		_px.append([lerpf(i[0], i[1], float(q[0] - h[q[1]][0]) / maxi(1, h[q[1]][1] - h[q[1]][0])), q[2]])
	_px.sort_custom(func(a, b): return a[0] < b[0])
	_tinta = ImageTexture.create_from_image(_kep)
	_zene.stream = load("res://hang/koszono_dal.ogg")
	add_child(_zene)
	_zene.play()

func _process(dt: float) -> void:
	_t += dt
	_f = move_toward(_f, _cel, dt / 0.55)
	var volt := _n
	while _n < _px.size() and _px[_n][0] <= _t:
		_kep.set_pixelv(_px[_n][1], Color("263060"))
		_n += 1
	if _n != volt:
		_tinta.update(_kep)
	if _n == _px.size() and _latta:
		_kesz_t += dt
	queue_redraw()

func _fordit() -> void:
	if _f != _cel:
		return
	_cel = 1.0 - _cel
	_latta = true
	Beall.hang("nesz_papir", -18.0, 0.9 + 0.12 * _cel)

func _unhandled_input(e: InputEvent) -> void:
	if _zar or _t < 1.2:
		return
	var egerrel: bool = e is InputEventMouseButton and e.is_pressed() and e.button_index == MOUSE_BUTTON_LEFT
	if egerrel and _kesz_t > 0.4 and Iras.sugo_talal(Beall.sugo("sug_kplapv"), 474.0, 255.0, e.position) == KEY_SPACE:
		_tovabb()
	elif egerrel or e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		_fordit()
	elif e.is_action_pressed("ok"):
		if not _latta:
			_fordit()
		elif _kesz_t > 0.4:
			_tovabb()
		elif _kesz_t == 0.0:      # aki siet, annak rögtön ott van az egész
			_t = maxf(_t, 40.0)

func _tovabb() -> void:
	_zar = true
	create_tween().tween_property(_zene, "volume_db", -50.0, 1.4).set_ease(Tween.EASE_IN)
	vege.emit()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color("2a1c1a"))
	for i in 5:      # sötét asztallap
		draw_rect(Rect2(0, 8 + i * 58, 480, 1), Color("1c1214"))
		draw_rect(Rect2(0, 9 + i * 58, 480, 1), Color("38261f"))
		draw_rect(Rect2((i * 173 + 40) % 440, 30 + i * 58, 60, 1), Color("241817"))
		draw_rect(Rect2((i * 97 + 210) % 400, 46 + i * 58, 90, 1), Color("241817"))
	var sx := maxf(0.02, absf(cos(_f * PI)))
	var emel := sin(_f * PI)      # fordítás közben fölemeli: az árnyék távolabb esik
	draw_set_transform(Vector2(240.0 * (1.0 - sx), 0), 0.0, Vector2(sx, 1))
	draw_texture(HATUL, Vector2(4 + 5 * emel, 5 + 5 * emel).round(), Color(0.05, 0.02, 0.04, 0.55 - 0.2 * emel))
	var fel := Vector2(0, -roundf(3.0 * emel))
	draw_texture(ELOL if _f < 0.5 else HATUL, fel)
	if _f >= 0.5:
		draw_texture(_tinta, fel)
	draw_set_transform(Vector2.ZERO)
	if _t > 2.5:
		Iras.sugosor(self, Beall.sugo("sug_kplapv" if _kesz_t > 0.4 else "sug_kplap"), 474.0, 255.0, clampf(_t - 2.5, 0.0, 1.0))
