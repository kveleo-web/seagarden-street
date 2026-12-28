class_name Szo
extends Node2D
# Hallott szavak (Virág, 2026-12-28: „a hallott szó legyen a tárgyad”). Bluem zsebében papírfecnik: amit olvasott vagy meghallott.
# Kiválasztja, kinek mondja; vagy lenyeli, és a fecni visszacsúszik a zsebébe. Hogy mi jó, azt semmi nem jelzi. A hatását a haz.gd rajzolja.

const PAPIR := {"karl": "2f2d3c", "hollo": "e9dcc0", "teesz": "c9c6cc", "greti": "e3cdd2", "jo": "e9dcc0"}      # kabátbélés, képeslap, foszlány, foszlány
var zseb: Array = []         # [{k: szó, p: hol van most, be: 0–1}]
var _sel := 0
var _nyitva := false
var _fej := Vector2.ZERO     # e fölé emeli
var _rect: Array = []
var _t := 0.0
signal _kesz(k: String)

func van(k: String) -> bool:
	return zseb.any(func(z): return z.k == k)

func ad(k: String, honnan: Vector2) -> void:
	zseb.append({"k": k, "p": honnan, "be": 0.0})
	Beall.hang("nesz_papir", -15.0, 1.25)

func el(k: String) -> void:
	zseb = zseb.filter(func(z): return z.k != k)

# a kimondott szó, vagy üres, ha lenyelte
func valaszt(fej: Vector2) -> String:
	_fej = fej
	_sel = zseb.size() - 1
	_nyitva = true
	Beall.hang("nesz_papir", -18.0, 1.1)
	var k: String = await _kesz
	_nyitva = false
	return k

func _unhandled_input(e: InputEvent) -> void:
	if not _nyitva or _t < 0.3:
		return
	var n := zseb.size()
	var katt: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
		_sel = posmod(_sel + (1 if e.is_action_pressed("jobbra") else -1), n)
		Beall.hang("nesz_papir", -22.0, 1.5)
	elif e.is_action_pressed("ok"):
		_kesz.emit(zseb[_sel].k)
	elif e.is_action_pressed("vissza") or e.is_action_pressed("megse"):
		_kesz.emit("")
	elif katt:
		var k := ""
		for i in _rect.size():
			if _rect[i].grow(4).has_point(e.position):
				k = zseb[i].k
		_kesz.emit(k)
	elif e is InputEventMouseMotion:
		for i in _rect.size():
			if _rect[i].grow(4).has_point(e.position):
				_sel = i
	else:
		return
	get_viewport().set_input_as_handled()

func _process(dt: float) -> void:
	_t = _t + dt if _nyitva else 0.0
	var sz := 0.0
	for z in zseb:
		sz += _szel(z.k) + 5.0
	var x := clampf(_fej.x - sz / 2.0, 6.0, maxf(6.0, 474.0 - sz)) if _nyitva else 8.0
	_rect.clear()
	for i in zseb.size():
		var z: Dictionary = zseb[i]
		var cel := Vector2(x, clampf(_fej.y - 24.0, 30.0, 220.0) - (4.0 if i == _sel else 0.0)) if _nyitva else Vector2(x, 256.0 + (i % 2) * 2.0)
		z.be = minf(1.0, z.be + dt * 1.1)
		if z.be > 0.45:      # előbb egy pillanatig ott marad, ahol találta
			z.p = z.p.lerp(cel, minf(1.0, dt * 7.0))
			if z.p.distance_to(cel) < 0.6:
				z.p = cel
		x += _szel(z.k) + 5.0
		_rect.append(Rect2(z.p, Vector2(_szel(z.k), 15)))
	queue_redraw()

func _szel(k: String) -> float:
	return Iras.szeles(Beall.t("szo_" + k)) + 11.0

func _draw() -> void:
	for i in zseb.size():
		fecni(self, zseb[i].k, zseb[i].p.round(), minf(1.0, zseb[i].be * 4.0), not _nyitva or i == _sel)

static func fecni(n: CanvasItem, k: String, p: Vector2, a: float, eles := true) -> void:
	var w := Iras.szeles(Beall.t("szo_" + k)) + 11.0
	var c := Color(PAPIR[k])
	if not eles:
		c = c.darkened(0.38)
	c.a = a
	n.draw_rect(Rect2(p + Vector2(2, 2), Vector2(w, 14)), Color(0.04, 0.03, 0.07, 0.4 * a))
	n.draw_rect(Rect2(p, Vector2(w, 14)), c)
	n.draw_rect(Rect2(p, Vector2(w, 1)), Color(c.lightened(0.25), a))
	n.draw_rect(Rect2(p + Vector2(0, 13), Vector2(w, 1)), Color(c.darkened(0.2), a))
	if k == "karl":      # bevarrott névcímke: a két végén öltések
		for y in [2, 5, 8, 11]:
			for x in [2.0, w - 3.0]:
				n.draw_rect(Rect2(p + Vector2(x, y), Vector2(1, 2)), Color(0.75, 0.7, 0.62, a))
	elif k == "hollo":      # a képeslap sarka, bélyeggel
		n.draw_rect(Rect2(p + Vector2(w - 5, 2), Vector2(4, 5)), Color(0.66, 0.24, 0.3, a))
		n.draw_rect(Rect2(p + Vector2(w - 4, 3), Vector2(2, 2)), Color(0.9, 0.8, 0.68, a))
	else:      # tépett szél: a papír alá, szabálytalanul
		var fog := [2, 1, 1, 3, 2, 0, 1, 2, 2, 1, 3, 1]
		for x in int(w):
			var h: int = fog[(x / 2 + k.length()) % 12]
			if h > 0:
				n.draw_rect(Rect2(p + Vector2(x, 14), Vector2(1, h)), c)
	Iras.rajzol(n, Beall.t("szo_" + k), p + Vector2(5, 2), Color("d8cdb8", a) if k == "karl" else Color("2a2430", a))
