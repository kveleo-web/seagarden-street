class_name Dupla
extends Sprite2D
# Kétszeres nagyításnál a kis rajz helyére a nagyban megrajzolt párja áll (art/dupla/, azonos néven), hogy a képpontok mérete ne keveredjen
# (Virág, 2026-12-28: „nagyításra a nagyban felépített szoba jöjjön, és ne a ditheres mixeles káosz”). A kis rajz viszi a kockát, a helyet, a tükrözést.

static var be := false
static var _van := {}
var _g: Node2D

static func parja(t: Texture2D) -> Texture2D:
	if t == null or t.resource_path == "":
		return null
	var u := t.resource_path
	if not _van.has(u):
		var f := "res://art/dupla/" + u.get_file()
		_van[u] = load(f) if u.begins_with("res://art/") and not u.begins_with("res://art/dupla/") and ResourceLoader.exists(f) else null
	return _van[u]

# a jelenet minden képkockán szól: a saját rétegei és alakjai közül mindnek legyen párja
static func rendez(j: Node, kell: bool) -> void:
	be = kell
	if not kell:
		return
	for c in j.get_children():
		if (c is Sprite2D or c is AnimatedSprite2D) and not c.has_meta("dupla"):
			c.set_meta("dupla", true)
			var d := Dupla.new()
			d._g = c
			d.use_parent_material = true
			d.scale = Vector2(0.5, 0.5)
			c.add_child(d)
			d._process(0.0)

static func rajz(r: CanvasItem, t: Texture2D, cel: Rect2, honnan: Rect2, szin := Color.WHITE) -> void:
	var p := parja(t) if be else null
	if p:
		honnan = Rect2(honnan.position * 2.0, honnan.size * 2.0)
	r.draw_texture_rect_region(p if p else t, cel, honnan, szin)

func _init() -> void:
	region_enabled = true
	process_priority = 10

func _process(_dt: float) -> void:
	var t: Texture2D
	var r: Rect2
	if be and _g is AnimatedSprite2D:
		var a := (_g as AnimatedSprite2D).sprite_frames.get_frame_texture(_g.animation, _g.frame) as AtlasTexture
		if a:
			t = parja(a.atlas)
			r = a.region
	elif be:
		t = parja(_g.texture)
		if t:
			var m := Vector2(_g.texture.get_size()) / Vector2(_g.hframes, _g.vframes)
			r = _g.region_rect if _g.region_enabled else Rect2(Vector2(_g.frame_coords) * m, m)
	visible = t != null
	_g.self_modulate.a = 0.0 if visible else 1.0
	if visible:
		texture = t
		region_rect = Rect2(r.position * 2.0, r.size * 2.0)
		centered = _g.centered
		offset = _g.offset * 2.0
		flip_h = _g.flip_h
