class_name Tuske
extends Node2D
# A tüske: ugyanaz az éles fehér pont, ami máskor azt mutatja, hová lehet nyúlni. Anyu kérdése után Bluem mellkasán marad,
# a pusztán és a jelenben is. Semmi nem magyarázza (Virág, 2026-12-25: „tüske marad”).

static var van := false
var _t := 0.0

static func ide(f: Node2D, hol: Vector2) -> void:
	van = true
	var t := Tuske.new()
	t.position = hol
	t.z_index = 1
	f.add_child(t)

# figurára: a mellkas magassága
static func ra(f: AnimatedSprite2D) -> void:
	ide(f, Vector2(0, -float(f.get_meta("mag")) * 0.66))

func _process(dt: float) -> void:
	_t += dt
	if get_parent() is AnimatedSprite2D:
		position.x = -2.0 if get_parent().flip_h else 2.0
	queue_redraw()

func _draw() -> void:
	var szur := fposmod(_t, 3.4) < 0.22
	Jelzo.pont(self, Vector2.ZERO, szur, 1.0, _t * 0.3)
