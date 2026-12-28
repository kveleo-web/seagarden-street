class_name Arnyek
extends Node2D
# Halk árnyék a talp alatt, hogy a figura a padlón álljon, ne előtte lebegjen.
# Éles pixelek, egy szín, kevés átlátszóság; a figura mögött van.

var _gyerek := false
var _nagy := 0      # ennyivel szélesebb a nagyobb figurák alatt

func _init(gyerek := false, nagy := 0) -> void:
	_gyerek = gyerek
	_nagy = nagy
	z_index = -1
	z_as_relative = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

var _k := false
func _process(_dt: float) -> void:
	if _k != Dupla.be:
		_k = Dupla.be
		queue_redraw()

func _draw() -> void:
	# szabálytalan, pöttyös folt: középen tömör, a széle felbomlik
	var w := (11 if _gyerek else 15) + _nagy
	var c := Color(0.06, 0.05, 0.08, 0.36)
	if Dupla.be:      # közelről lapos, tömör folt
		for q in [[0.0, 0.5, 1.5], [0.5, 0.5, 0.0], [1.0, 0.5, 0.5], [1.5, 0.5, 3.0]]:
			draw_rect(Rect2(-w / 2 + q[2] - 1.0, q[0] - 0.5, w + 2.0 - q[2] * 2.0, q[1]), c)
		return
	draw_rect(Rect2(-w / 2 + 2, -1, w - 2, 1), c)
	draw_rect(Rect2(-w / 2, 0, w + 1, 1), c)
	draw_rect(Rect2(-w / 2 + 3, 1, w - 5, 1), c)
	for x in range(-w / 2 - 3, w / 2 + 5, 2):
		draw_rect(Rect2(x, -1 if absi(x) % 4 < 2 else 1, 1, 1), c)
	for x in range(-w / 2 + 2, w / 2, 3):
		draw_rect(Rect2(x, 2, 1, 1), c)
