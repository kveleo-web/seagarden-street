class_name Nyel
extends Node2D
# Lenyelt mondat (Virág, 2026-12-27): Bluemben feljön, amit mondana, betűnként. A hátralévő része halványan már látszik.
# A mondat a nyelve hegyéig jön, és ott vár (Virág, 2026-12-31: semmi nem megy tovább magától). Egy rövid nyomás kimondja; nyomva tartva a betűk visszacsúsznak,
# amíg el nem fogynak. Kontrolleren a ravasz nyeli: annyira, amennyire húzza, és a mondat a kézben remeg, amíg a szájában van.
# Amit lenyel, attól a következő makacsabb. Mérce, pontszám nincs.

signal _kesz(lenyelte)
var j: Jelenet
var f: Node2D
var hol := Vector2.ZERO
var _sz := ""
var _p := 0.12
var _tartott := 0.0
var _a := 0.0
var _tart := false
var _veg := 0        # 1 lenyelte, 2 kimondta
var _y := 0.0
var _nehez := 0      # ugyanaz a mozdulat egyre nehezebb: 0 az ebédlőben, 1 a hívásban, 2 anyunál, ahol már hiába tartja

# igaz, ha lenyelte; ha kimondta, a mondat végét is megvárja
static func fut(jel: Jelenet, fig: Node2D, kulcs: String, _hossz := 6.0, pont := Vector2.ZERO, nehez := 0) -> bool:
	var n := Nyel.new()
	n.j = jel
	n.f = fig
	n.hol = pont
	n._nehez = nehez
	n._sz = Beall.t(kulcs)
	n._y = fig.position.y
	jel.ui.add_child(n)
	jel.sugo("")
	var le: bool = await n._kesz
	fig.position.y = n._y
	n.queue_free()
	if le:
		Beall.nyelt += 1
	else:
		await jel.mond_szoveg(null, n._sz, {"hol": n._pont(), "auto": 1.0})
	return le

func _pont() -> Vector2:
	return hol if hol != Vector2.ZERO else j.fej(f)

const HEGY := 0.72
var _elt := 0.0
var _ki := false
var _nyomta := 0.0
var _rez := 0.0
func _input(e: InputEvent) -> void:
	if _veg == 0 and (e.is_action("ok") or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)):
		if e.is_pressed() and not _tart and not e.is_echo():
			Beall.hang("nesz_sohaj", -14.0, 1.5)
		if e.is_pressed():
			if not _tart:
				_nyomta = _elt
		elif _tart and _elt > 0.5 and _elt - _nyomta < 0.26 and _nehez < 2:
			_ki = true
		_tart = e.is_pressed()
		get_viewport().set_input_as_handled()

func _process(dt: float) -> void:
	if _veg:
		_a -= dt * 3.0
		if _a <= 0.0:
			_kesz.emit(_veg == 1)
			set_process(false)
		queue_redraw()
		return
	_a = minf(1.0, _a + dt * 4.0)
	var makacs := mini(Beall.nyelt, 9)
	_elt += dt
	var huz := maxf(1.0 if _tart else 0.0, Beall.ravasz())
	if _ki:
		_p += dt * 1.6
	elif huz > 0.0 and _nehez == 2:      # anyunál hiába tartja
		_p += dt * 0.09
	elif huz > 0.0 and (Beall.ravasz() > 0.0 or _elt - _nyomta > 0.2):
		_tartott += dt
		_p = maxf(0.0, _p - dt * huz * [0.6, 0.3][mini(_nehez, 1)] / (1.0 + makacs * 0.07))
	elif Beall.magatol_be:
		_p += dt * 0.19 * (1.0 + makacs * 0.07)
	else:
		_p = move_toward(_p, HEGY + 0.02 * sin(_elt * 2.2), dt * 0.19 * (1.0 + makacs * 0.07) if _p < HEGY else dt * 0.05)
	_rez -= dt
	if _rez <= 0.0 and _p > 0.05:
		_rez = 0.16
		Beall.rezeg(_p * 0.35, _p * _p * 0.4 * (1.0 + makacs * 0.05), 0.18)
	f.position.y = _y - roundf(clampf(_p, 0.0, 1.0) * 1.4)      # a mellkasa emelkedik vele
	if _p >= 1.0:
		_veg = 2
		_a = 0.3
	elif huz > 0.0 and _p <= 0.0 and _tartott > 0.6:
		_veg = 1
		Beall.hang("csepp", -8.0, 0.55)
	queue_redraw()

func _draw() -> void:
	var p := _pont()
	var teljes := Panelbetu.szeles(_sz)
	var x := roundf(clampf(p.x - teljes / 2.0 - 12, 4, 452 - teljes))
	var y := roundf(maxf(4.0, p.y - 58.0))
	var n := int(ceil(clampf(_p, 0.0, 1.0) * _sz.length()))
	Buborek.lap(self, Rect2(x, y, teljes + 24, 27), clampf(p.x - x, 12.0, teljes + 12.0), 0.86 * _a, 2.0)
	Panelbetu.rajzol(self, _sz, Vector2(x + 12, y + 9), Color(1.0, 0.95, 0.85, 0.24 * _a))
	if n > 0:
		Panelbetu.rajzol(self, _sz, Vector2(x + 12, y + 9), Color(1.0, 0.95, 0.85, _a), n)
	if _veg == 0:      # a két mozdulat a mondat alatt; amíg tartja, benyomva
		var s := Beall.sugo("sug_mondki") + "    " + Beall.sugo("sug_nyel") if _nehez < 2 else Beall.sugo("sug_nyel")
		var w := Iras.sugo_szeles(s)
		Iras.sugosor(self, s, clampf(p.x + w / 2.0, w + 8.0, 472.0), y + 42 + (1 if _tart else 0), _a * (0.7 if _tart else 1.0))
