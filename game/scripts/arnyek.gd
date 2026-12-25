class_name Arnyek
extends Node2D
# Halk árnyék a talp alatt, hogy a figura a padlón álljon, ne előtte lebegjen.
# Éles pixelek, egy szín, kevés átlátszóság; a figura mögött van.

var _gyerek := false

func _init(gyerek := false) -> void:
	_gyerek = gyerek
	z_index = -1
	z_as_relative = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	var w := 10 if _gyerek else 14
	var c := Color(0.06, 0.05, 0.08, 0.32)
	draw_rect(Rect2(-w / 2 + 1, -1, w, 2), c)
	draw_rect(Rect2(-w / 2 + 3, 1, w - 4, 1), Color(c, 0.2))
