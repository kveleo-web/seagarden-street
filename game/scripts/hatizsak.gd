class_name Hatizsak
extends Node2D
# Bluem fekete hátizsákja; a félig nyitott cipzárból kilóg egy régi könyv meg egy banán (Virág, 2026-12-29). Magyarázat nincs hozzá.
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
	# banán, neszeszer
	p.call(-2, -3, 1, 4, "e8bc3c")
	p.call(-1, -1, 1, 2, "b88824")
	# hátizsák
	p.call(-9, 0, 9, 1, "23222c")
	p.call(-10, 1, 11, 15, "23222c")
	p.call(-10, 1, 2, 14, "16151d")
	p.call(-9, 16, 9, 1, "16151d")
	p.call(-8, 0, 7, 1, "0c0c12")
	p.call(-8, 8, 8, 6, "2f2e3a")
	p.call(-8, 8, 8, 1, "4a4858")

# a földön, a széknek dőlve (kantin.gd)
static func fold(ci: CanvasItem, o: Vector2) -> void:
	for q in [
		[12, -7, 11, 13, "e6d6ae"], [12, -7, 2, 13, "b43a2c"], [23, -6, 1, 12, "b89c68"], [17, -3, 4, 4, "b43a2c"], [16, 2, 5, 2, "2c3c6c"],      # könyv
		[7, -3, 2, 7, "e8bc3c"], [8, 1, 3, 4, "e8bc3c"], [7, -4, 1, 1, "5a4424"],      # banán
		[7, 3, 17, 1, "3c3a48"], [5, 4, 21, 1, "23222c"], [4, 5, 23, 2, "23222c"], [3, 7, 25, 6, "23222c"], [2, 13, 27, 12, "23222c"], [1, 25, 29, 5, "23222c"], [2, 30, 27, 1, "16151d"],
		[25, 7, 3, 6, "16151d"], [25, 13, 4, 12, "16151d"], [25, 25, 5, 5, "16151d"], [4, 6, 1, 8, "4a4858"], [3, 13, 1, 12, "4a4858"],
		[6, 5, 18, 1, "0c0c12"], [24, 5, 1, 4, "b8a878"],
		[6, 16, 18, 10, "2f2e3a"], [7, 26, 16, 1, "2f2e3a"], [6, 16, 18, 1, "4a4858"],
		[0, 11, 1, 6, "3c3a48"], [-1, 16, 1, 9, "3c3a48"], [0, 25, 1, 4, "3c3a48"]]:      # a vállpántja
		ci.draw_rect(Rect2(o + Vector2(q[0], q[1]), Vector2(q[2], q[3])), Color(q[4]))
