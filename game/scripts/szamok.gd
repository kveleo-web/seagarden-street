class_name Szamok
extends RefCounted
# Nyolc számjegy beírása. A folyosói automata incidensszáma (automata.gd) számpárokban összekeverve ugyanaz,
# mint apu jelszava (pc.gd). A sorrendet a nyomok adják ki: 88-ban négyéves, Ikrek (Virág, 2026-12-28).
# Számbillentyű, vagy nyilakkal: oldalra lép, fel-le pörget. Egérrel a számjegy felső felén nő, az alsón csökken.
const SZULINAP := [1, 9, 8, 4, 0, 6, 0, 7]      # Bluemé a játékban, kitalált dátum
const INCIDENS := [0, 7, 8, 4, 1, 9, 0, 6]
var kulcs: Array = SZULINAP
const KOZ := 13
var d := [-1, -1, -1, -1, -1, -1, -1, -1]
var sel := 0
var rossz := 0.0

# a számjegyek közti hézag: apu gépén 4-2-2 (dátum, de senki nem mondja), az automatán párok
func hol(i: int) -> float:
	var g := i / 2 if kulcs == INCIDENS else int(i > 3) + int(i > 5)
	return i * KOZ + g * 4.0

# "jo", "rossz" vagy ""; p: az első számjegy bal felső sarka a képernyőn
func be(e: InputEvent, p: Vector2) -> String:
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode
		var n := k - KEY_0 if k >= KEY_0 and k <= KEY_9 else k - KEY_KP_0 if k >= KEY_KP_0 and k <= KEY_KP_9 else -1
		if n >= 0:
			d[sel] = n
			sel = mini(sel + 1, 7)
			_hang()
			return ""
	if e.is_action_pressed("jobbra") or e.is_action_pressed("balra"):
		sel = posmod(sel + (1 if e.is_action_pressed("jobbra") else -1), 8)
		_hang()
	elif e.is_action_pressed("fel") or e.is_action_pressed("le"):
		_porget(1 if e.is_action_pressed("fel") else -1)
	elif e.is_action_pressed("ok"):
		return _kesz()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in 8:
			if Rect2(p + Vector2(hol(i) - 2, -9), Vector2(KOZ, 27)).has_point(e.position):
				sel = i
				_porget(1 if e.position.y < p.y + 4 else -1)
				return ""
		if Rect2(p + Vector2(hol(8) + 2, -5), Vector2(24, 18)).has_point(e.position):
			return _kesz()
	return ""

func _porget(m: int) -> void:
	d[sel] = (0 if m > 0 else 9) if d[sel] < 0 else posmod(d[sel] + m, 10)
	_hang()

func _hang() -> void:
	Beall.hang("betu", -10.0, 1.0 + sel * 0.02)

func _kesz() -> String:
	if -1 in d:
		sel = d.find(-1)
		_hang()
		return ""
	if d == kulcs:
		return "jo"
	Beall.hang("ding", -18.0, 0.5)
	rossz = 1.0
	return "rossz"

func rajz(r: CanvasItem, p: Vector2, t: float, betu: Color, alap: Color, kiem: Color) -> void:
	for i in 8:
		var o := p + Vector2(hol(i), 0)
		r.draw_rect(Rect2(o - Vector2(2, 2), Vector2(11, 12)), kiem if i == sel else alap)
		Iras.rajzol(r, str(d[i]) if d[i] >= 0 else "-", o + Vector2(1, 0), betu)
		if i == sel:
			for q in 3:      # kis nyilak: pörgethető
				r.draw_rect(Rect2(o + Vector2(3 - q, -6 + q), Vector2(1 + q * 2, 1)), betu)
				r.draw_rect(Rect2(o + Vector2(3 - q, 14 - q), Vector2(1 + q * 2, 1)), betu)
	var g := p + Vector2(hol(8) + 3, -3)
	r.draw_rect(Rect2(g, Vector2(20, 14)), kiem if not -1 in d else alap)
	Iras.rajzol(r, "OK", g + Vector2(4, 3), betu)
