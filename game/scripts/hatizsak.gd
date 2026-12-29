class_name Hatizsak
extends Node2D
# Bluem hátizsákja; a félig nyitott cipzárból kilóg egy régi könyv (Virág, 2026-12-29). Magyarázat nincs hozzá.
# A figura mögé rajzolódik, és lépésenként vele emelkedik. A könyv közelről: snitt.gd.

var f: AnimatedSprite2D
var k := 1.0              # a kis figura mércéjéhez képest
var _tetok := {}

static func ad(fig: AnimatedSprite2D, nagy := 1.0) -> Hatizsak:
	var h := Hatizsak.new()
	h.f = fig
	h.k = nagy
	h.show_behind_parent = true
	fig.add_child(h)
	fig.frame_changed.connect(h.queue_redraw)
	fig.animation_changed.connect(h.queue_redraw)
	return h

func _process(_dt: float) -> void:
	scale.x = -1.0 if f.flip_h else 1.0

func _emel() -> float:      # ennyivel van most följebb a feje, mint állva
	var kulcs := "%s%d" % [f.animation, f.frame]
	if not _tetok.has(kulcs):
		var t := f.sprite_frames.get_frame_texture(f.animation, f.frame)
		var a := f.sprite_frames.get_frame_texture("idle", 0)
		_tetok[kulcs] = float(a.get_image().get_used_rect().position.y - t.get_image().get_used_rect().position.y)
	return _tetok[kulcs]

func _draw() -> void:
	rajz(self, Vector2(-4.0 * k, -41.0 * k - _emel()), k)

# hol: a pakk jobb felső sarka (a háta mellett)
static func rajz(ci: CanvasItem, hol: Vector2, m := 1.0) -> void:
	var p := func(x: float, y: float, w: float, h: float, c: String):
		var a := (hol + Vector2(x, y) * m).round()
		var b := (hol + Vector2(x + w, y + h) * m).round()
		ci.draw_rect(Rect2(a, (b - a).max(Vector2.ONE)), Color(c))
	# könyv
	p.call(-9, -7, 7, 9, "e6d6ae")
	p.call(-9, -7, 1, 9, "b43a2c")
	p.call(-3, -6, 1, 8, "b89c68")
	p.call(-6, -4, 2, 2, "b43a2c")
	p.call(-7, -2, 3, 1, "2c3c6c")
	# hátizsák
	p.call(-9, 0, 9, 1, "4c5a4a")
	p.call(-10, 1, 11, 15, "4c5a4a")
	p.call(-10, 1, 2, 14, "36423a")
	p.call(-9, 16, 9, 1, "36423a")
	p.call(-8, 0, 7, 1, "222a28")
	p.call(-8, 8, 8, 6, "5a6a56")
	p.call(-8, 8, 8, 1, "74846a")
