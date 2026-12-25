class_name Jelzo
extends Node2D
# Halk útmutató: a padlón egy-egy kis fénypont mutatja, hol lehet valamit csinálni, és ha Bluem ott áll,
# a feje fölött ott a gomb (Space vagy A). Beszélgetés közben egyik sem látszik.

var j: Jelenet
var _t := 0.0
var _a := 0.0

func _process(dt: float) -> void:
	_t += dt
	_a = move_toward(_a, 1.0 if j.jatekos != null and not j._foglalt else 0.0, dt * 4.0)
	queue_redraw()

func _draw() -> void:
	if j.jatekos == null or _a <= 0.0:
		return
	var itt := false
	for h in j.helyek:
		if (h.egyszer or h.erint) and h.volt:
			continue
		if h.erint and h.x1 - h.x0 > 70.0:
			continue
		var bent: bool = j.jatekos.position.x >= h.x0 and j.jatekos.position.x <= h.x1
		if bent and not h.erint:
			itt = true
			continue
		var x := clampf((h.x0 + h.x1) / 2.0, j._xmin, j._xmax)
		var p := j.kepernyo(Vector2(x, j.jatekos.position.y + 7.0)).round()
		var a := _a * (0.55 + 0.25 * sin(_t * 1.6 + x))
		draw_rect(Rect2(p - Vector2(2, 0), Vector2(5, 1)), Color(1.0, 0.86, 0.58, a))
		draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Color(1.0, 0.86, 0.58, a * 0.6))
	if itt:
		var s := "A" if Beall.pad else "Space"
		var w := Iras.szeles(s) + 8
		var p := (j.fej(j.jatekos) + Vector2(-w / 2.0, -15)).round()
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(w, 12)), Color(0.05, 0.04, 0.06, 0.45 * _a))
		draw_rect(Rect2(p, Vector2(w, 12)), Color(0.95, 0.925, 0.86, _a))
		draw_rect(Rect2(p + Vector2(roundf(w / 2.0) - 1, 12), Vector2(3, 1)), Color(0.95, 0.925, 0.86, _a))
		Iras.rajzol(self, s, p + Vector2(4, 2), Color(0.16, 0.14, 0.19, _a))
