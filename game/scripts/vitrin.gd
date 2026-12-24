class_name Vitrin
extends Node2D
# A krémes vitrin közelről, Bluem szemmagasságából. Hat tégely; egyik sincs teszternek jelölve.
# Kettő majdnem egyforma. Kézbe lehet venni őket (német címke, Bluem egy mondata), és egyet odaadni anyának.
# Visszaadja a kiválasztott tégely sorszámát, vagy -1-et, ha Bluem otthagyja a vitrint.

signal _vege(i)

const KOZEP := [60, 132, 204, 276, 348, 420]
const SZELES := [34, 28, 38, 30, 34, 26]
const TINTA := Color("2a2430")

var j: Jelenet
var _bg: Texture2D
var _tegely: Texture2D
var sel := 0
var _kezben := -1          # melyik van kézben (-1: egyik sem)
var _opcio := 0            # kézben: 0 = odaadom, 1 = visszateszem
var _szol := false
var _a := 0.0
var _emel := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _rect: Array = []

static func nyit(jel: Jelenet) -> int:
	var v := Vitrin.new()
	v.j = jel
	v._bg = load("res://art/fejezet1/flida_vitrin.png")
	v._tegely = load("res://art/fejezet1/flida_tegelyek.png")
	jel.ui.add_child(v)
	jel.sugo("sug_vitrin")
	var i: int = await v._vege
	jel.sugo("")
	var tw := v.create_tween()
	tw.tween_property(v, "_a", 0.0, 0.3)
	await tw.finished
	v.queue_free()
	return i

func _ready() -> void:
	z_index = 20
	var tw := create_tween()
	tw.tween_property(self, "_a", 1.0, 0.35)
	_kerdez()

func _kerdez() -> void:
	_szol = true
	await j.var_(0.5)
	await j.mond(null, "f_a2", {"hol": Vector2(240, 104)})
	await _szunet()

func _szunet() -> void:
	await get_tree().process_frame
	_szol = false

func _process(dt: float) -> void:
	for i in 6:
		var cel := 3.0 if (i == sel and _kezben < 0) else 0.0
		_emel[i] = move_toward(_emel[i], cel, dt * 20.0)
	modulate = Color(1, 1, 1, _a)
	queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if _szol or _a < 0.9:
		return
	if _kezben < 0:
		if e.is_action_pressed("balra"):
			sel = (sel + 5) % 6
		elif e.is_action_pressed("jobbra"):
			sel = (sel + 1) % 6
		elif e.is_action_pressed("ok"):
			_kezbe(sel)
		elif e.is_action_pressed("megse"):
			_vege.emit(-1)
		elif e is InputEventMouseMotion:
			for i in 6:
				if _tegely_rect(i).grow(4).has_point(e.position):
					sel = i
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for i in 6:
				if _tegely_rect(i).grow(4).has_point(e.position):
					sel = i
					_kezbe(i)
		else:
			return
		get_viewport().set_input_as_handled()
	else:
		if e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
			_opcio = 1 - _opcio
		elif e.is_action_pressed("ok"):
			_dont(_opcio)
		elif e.is_action_pressed("megse"):
			_dont(1)
		elif e is InputEventMouseMotion:
			for i in _rect.size():
				if _rect[i].grow(2).has_point(e.position):
					_opcio = i
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for i in _rect.size():
				if _rect[i].grow(2).has_point(e.position):
					_dont(i)
		else:
			return
		get_viewport().set_input_as_handled()

func _kezbe(i: int) -> void:
	_kezben = i
	_opcio = 0
	_szol = true
	Beall.hang("kattan", -20.0, 1.8)
	queue_redraw()
	await j.var_(0.25)
	await j.mond(null, "f_t%d" % i, {"hol": Vector2(240, 58)})
	await _szunet()

func _dont(o: int) -> void:
	if o == 0:
		_vege.emit(_kezben)
	else:
		Beall.hang("kattan", -22.0, 1.5)
		_kezben = -1

func _tegely_rect(i: int) -> Rect2:
	var w: int = SZELES[i]
	return Rect2(KOZEP[i] - w / 2.0 - 1, 141 + 10, w + 2, 46)

func _draw() -> void:
	if _a <= 0.0:
		return
	draw_texture(_bg, Vector2.ZERO)
	for i in 6:
		if i == _kezben:
			continue
		var src := Rect2(i * 56, 0, 56, 56)
		draw_texture_rect_region(_tegely, Rect2(KOZEP[i] - 28, 141 - _emel[i], 56, 56), src)
	if _kezben >= 0:
		# a tégely közelről: a kép közepén, nagyban, mögötte elhalványul a vitrin
		draw_rect(Rect2(0, 0, 480, 270), Color(0.08, 0.06, 0.08, 0.55))
		var src := Rect2(_kezben * 56, 0, 56, 56)
		draw_texture_rect_region(_tegely, Rect2(240 - 84, 70, 168, 168), src)
		var cim := Beall.t("f_c_t%d" % _kezben)
		var w := Iras.szeles(cim)
		draw_rect(Rect2(240 - w / 2.0 - 5, 238, w + 10, 13), Color("efe6d0"))
		Iras.rajzol(self, cim, Vector2(240 - w / 2.0, 241), TINTA)
		# két lehetőség
		_rect.clear()
		var opts := [Beall.t("v_odaad"), Beall.t("v_vissza")]
		var x := [120.0, 360.0]
		for o in 2:
			var tw := Iras.szeles(opts[o]) + 10
			var r := Rect2(x[o] - tw / 2.0, 254, tw, 13)
			_rect.append(r)
			var akt := o == _opcio
			draw_rect(r, Color("f2ecdc") if akt else Color(0.95, 0.92, 0.86, 0.35))
			if akt:
				draw_rect(r, TINTA, false, 1.0)
			Iras.rajzol(self, opts[o], r.position + Vector2(5, 3), TINTA if akt else Color("e8e2d4"))
