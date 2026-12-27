class_name Derites
extends Node2D
# Az aktiválható dolgok saját fénye (Virág, 2026-12-27: „kevésbé keretszerű, inkább maguk a sprite-ok kapjanak egy enyhe
# fényt”). A shader a már kész képből dolgozik: ami a hely széléhez képest elüt, tehát maga a tárgy, az melegszik fel;
# a háttér alig. Keret, udvar nincs. A Jelzo és a Piszka képkockánként adja le, mi látszik.

static var _feher: ImageTexture
var _lista: Array = []

static func be(n: CanvasItem, ter: Rect2, ero: float) -> void:
	var d: Derites
	if n.has_meta("derites"):
		d = n.get_meta("derites")
	else:
		d = Derites.new()
		d.show_behind_parent = true
		n.set_meta("derites", d)
		n.add_child.call_deferred(d)      # rajzolás közben jön a kérés
	d._lista.append([ter, ero])

func _init() -> void:
	if _feher == null:
		var kep := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		kep.fill(Color.WHITE)
		_feher = ImageTexture.create_from_image(kep)
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/derites.gdshader")
	material = m

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	for l in _lista:
		var r: Rect2 = l[0]
		r = Rect2(r.get_center() - r.size.max(Vector2(12, 12)) / 2.0, r.size.max(Vector2(12, 12))).grow(3.0)
		r = Rect2(r.position.round(), r.size.round())
		draw_texture_rect(_feher, r, false, Color(1, 1, 1, l[1]))
	_lista.clear()
