class_name Napos
extends Node2D
# Napárnyék a kutyasétán (Virág, 2026-12-30: ne váljon le és ne hullámozzon). A talpnál kezdődik, éles, és a földdel együtt áll.
# forras(): [kép, Rect2 kocka, talp, a kocka bal széle a talphoz képest, a kocka alja a föld fölött, tükrözve-e], vagy üres, ha nincs kit árnyékolni.

var forras: Callable

static func uj(j: Node2D, f: Callable, fold: Array, z := -2) -> Napos:
	var n := Napos.new()
	n.forras = f
	n.z_index = z
	n.material = ShaderMaterial.new()
	n.material.shader = preload("res://shaders/napos.gdshader")
	n.material.set_shader_parameter("fold0", fold[0])
	n.material.set_shader_parameter("fold1", fold[1])
	j.add_child(n)
	return n

# egy figura (Jelenet.figura) forrása
static func figurae(f: AnimatedSprite2D) -> Array:
	if not is_instance_valid(f) or not f.visible or f.sprite_frames == null:
		return []
	var t := f.sprite_frames.get_frame_texture(f.animation, f.frame)
	var b := f.offset - t.get_size() / 2.0
	var r := Rect2(Vector2.ZERO, t.get_size())
	if t is AtlasTexture:
		r = t.region
		t = t.atlas
	return [t, r, f.global_position, b.x, -(b.y + r.size.y), f.flip_h]

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	var q: Array = forras.call()
	if q.is_empty():
		return
	var r: Rect2 = q[1]
	var talp: Vector2 = q[2].round()
	for p in [["kep", q[0]], ["reg", Vector4(r.position.x, r.position.y, r.size.x, r.size.y)], ["talp", talp], ["bal", q[3]], ["also", q[4]], ["tukor", q[5]]]:
		material.set_shader_parameter(p[0], p[1])
	var h: float = r.size.y + absf(q[4]) + 4.0
	draw_rect(Rect2(talp.x - r.size.x - h * 0.42, talp.y - 2.0, r.size.x * 2.0 + h * 0.42, h * 0.28 + 4.0), Color.WHITE)
