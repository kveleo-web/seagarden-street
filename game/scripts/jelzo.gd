class_name Jelzo
extends Node2D
# Útmutató: kis nyíl lebeg afölött, amivel lehet valamit csinálni; az egér alatt kigyúl. Ha Bluem ott áll,
# a feje fölött ott a gomb (Space vagy A). Beszélgetés közben egyik sem látszik.

var j: Jelenet
var _t := 0.0
var _a := 0.0

func _process(dt: float) -> void:
	_t += dt
	_a = move_toward(_a, 1.0 if j.jatekos != null and not j._foglalt else 0.0, dt * 4.0)
	queue_redraw()
	var folott: bool = _a > 0.0 and j.jatekos != null and not j._foglalt and Beall.eger and not j.hely_itt(j.vilag(get_viewport().get_mouse_position())).is_empty()
	for p in j.jelek:
		folott = folott or (Beall.eger and get_viewport().get_mouse_position().distance_to(p + Vector2(0, 14)) < 30.0)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if folott else Input.CURSOR_ARROW)

func _draw() -> void:
	if Beall.eger:
		for x in [466, 471]:      # szünet
			draw_rect(Rect2(x + 1, 8, 2, 8), Color(0.05, 0.04, 0.06, 0.6))
			draw_rect(Rect2(x, 7, 2, 8), Color(0.95, 0.92, 0.86, 0.6))
	var eg := get_viewport().get_mouse_position()
	for p in j.jelek:
		_nyil(p, Beall.eger and eg.distance_to(p + Vector2(0, 14)) < 30.0, 1.0)
	if j.jatekos == null or _a <= 0.0:
		return
	var itt := false
	var alatta := j.hely_itt(j.vilag(eg)) if Beall.eger else {}
	for h in j.helyek:
		if h.ter.has_area() or ((h.egyszer or h.erint) and h.volt):
			continue
		var bent: bool = j.jatekos.position.x >= h.x0 and j.jatekos.position.x <= h.x1
		if bent and not h.erint:
			itt = true
			continue
		if h.erint and h.x1 - h.x0 > 70.0 and h.jel.y == 140.0:
			continue
		var rajta: bool = is_same(h, alatta) or is_same(h, j._celhely)
		_nyil(j.kepernyo(h.jel).round(), rajta, _a)
		if rajta:      # a padlón is látszik, hova megy
			var p := j.kepernyo(Vector2(clampf((h.x0 + h.x1) / 2.0, j._xmin, j._xmax), j.jatekos.position.y + 6.0)).round()
			draw_rect(Rect2(p - Vector2(7, 0), Vector2(15, 1)), Color(1.0, 0.86, 0.58, 0.7 * _a))
			draw_rect(Rect2(p - Vector2(5, 1), Vector2(11, 3)), Color(1.0, 0.86, 0.58, 0.4 * _a))
	if itt:
		if Beall.eger:
			var e := (j.fej(j.jatekos) + Vector2(-4, -16)).round()      # egér, bal gombja kitöltve
			draw_rect(Rect2(e + Vector2(1, 0), Vector2(7, 12)), Color(0.95, 0.925, 0.86, _a))
			draw_rect(Rect2(e + Vector2(0, 1), Vector2(9, 10)), Color(0.95, 0.925, 0.86, _a))
			draw_rect(Rect2(e + Vector2(1, 1), Vector2(3, 4)), Color(0.88, 0.54, 0.16, _a))
			draw_rect(Rect2(e + Vector2(4, 1), Vector2(1, 4)), Color(0.16, 0.14, 0.19, _a))
			return
		var s := "A" if Beall.pad else "Space"
		var w := Iras.szeles(s) + 8
		var p := (j.fej(j.jatekos) + Vector2(-w / 2.0, -15)).round()
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(w, 12)), Color(0.05, 0.04, 0.06, 0.45 * _a))
		draw_rect(Rect2(p, Vector2(w, 12)), Color(0.95, 0.925, 0.86, _a))
		draw_rect(Rect2(p + Vector2(roundf(w / 2.0) - 1, 12), Vector2(3, 1)), Color(0.95, 0.925, 0.86, _a))
		Iras.rajzol(self, s, p + Vector2(4, 2), Color(0.16, 0.14, 0.19, _a))

# lefelé mutató kis nyíl; az egér alatt nagyobb és narancs
func _nyil(p: Vector2, rajta: bool, a: float) -> void:
	p.y += roundf(sin(_t * 2.6 + p.x * 0.05) * 1.4)
	var n := 5 if rajta else 4
	var c := Color("f0a03c") if rajta else Color("f2ecdc")
	c.a = a * (1.0 if rajta else 0.85)
	for i in n + 1:      # sötét szegély, hogy világos falon is látsszon
		draw_rect(Rect2(p + Vector2(-(n - i) - 1, i - n - 1), Vector2((n - i) * 2 + 3, 2)), Color(0.05, 0.04, 0.08, 0.75 * a))
	for i in n:
		draw_rect(Rect2(p + Vector2(-(n - 1 - i), i - n), Vector2((n - 1 - i) * 2 + 1, 1)), c)
