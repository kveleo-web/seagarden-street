class_name Feny
extends Node2D
# Ugyanaz a lámpa, ami az alakok szélét megvilágítja (Jelenet.fenyforras), puha udvart kap, és árnyékot vet (Virág, 2026-12-29).
# Az udvar alig látszik, csak összefogja a képet; az árnyék a fénytől elfelé, a néző felé dől, és minél messzebb a lámpa, annál halványabb.

const FLIP := Transform2D(Vector2(-1, 0), Vector2(0, 1), Vector2.ZERO)
# ahol a padló csak egy vonal (metszet), vagy nem is látszik, ott nincs hová esnie az árnyéknak
const METSZET := ["lakas", "lepcsohaz", "panel", "lift", "kor_lift", "kor_lakas", "haz", "hazateres", "kantin", "puszta"]
var lista: Array = []
var kulon: Array = []      # csak udvar, árnyék nélkül: [hely, sugár, szín]
var nap := Vector3.ZERO      # a nap: merre dől és mennyire lapos az árnyék fejenként egy képpontnyi magasságra, és mennyire erős; ha van, a lámpák nem vetnek árnyékot
var vet: Array = []      # csak árnyékot vet, udvara és élfénye nincs
var _t := 0.0
static var _pont: ImageTexture

func _init() -> void:
	z_index = 8
	if _pont == null:
		var k := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		k.fill(Color.WHITE)
		_pont = ImageTexture.create_from_image(k)
	material = ShaderMaterial.new()
	material.shader = preload("res://shaders/udvar.gdshader")

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _draw() -> void:
	for i in lista.size():
		var l: Array = lista[i]
		var c: Color = l[2]
		_folt(l[0], clampf(l[1] * 0.5, 40.0, 120.0), Color(c, c.a * 0.17 * (1.0 + 0.05 * sin(_t * 0.7 + i * 2.1))))
	for l in kulon:
		_folt(l[0], l[1], l[2])

func _folt(p: Vector2, r: float, c: Color) -> void:
	draw_texture_rect(_pont, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, c)

# --- egy alak árnyékai; a figura gyereke, így vele megy, halványul és tűnik el
class Vetett:
	extends Node2D
	var f: AnimatedSprite2D
	var feny: Feny
	func _init() -> void:
		z_index = -1
		material = ShaderMaterial.new()
		material.shader = preload("res://shaders/vetett.gdshader")
	func _process(_dt: float) -> void:
		queue_redraw()
	func _draw() -> void:
		if not is_instance_valid(feny) or f.sprite_frames == null:
			return
		var tex := f.sprite_frames.get_frame_texture(f.animation, f.frame)
		if tex == null:
			return
		var mag := float(f.get_meta("mag", 40.0))
		var talp := f.global_position
		var r := Rect2(f.offset - tex.get_size() / 2.0, tex.get_size())
		if feny.nap.z > 0.0:
			var n := Transform2D(Vector2(1, 0), Vector2(-feny.nap.x, -feny.nap.y), Vector2.ZERO)
			draw_set_transform_matrix(n * FLIP if f.flip_h else n)
			draw_texture_rect(tex, r, false, Color(1, 1, 1, feny.nap.z))
			draw_set_transform_matrix(Transform2D.IDENTITY)
			return
		for l in feny.lista + feny.vet:
			var c: Color = l[2]
			var d: Vector2 = talp - l[0]
			var tav := d.length()
			var a: float = c.a * (1.0 - smoothstep(l[1] * 0.3, l[1] * 1.15, tav)) * 0.5
			if a < 0.03:
				continue
			var ferde := clampf(d.x / maxf(d.y - mag * 0.5, 34.0), -1.5, 1.5)      # alacsony vagy messzi lámpa: hosszú árnyék
			var t := Transform2D(Vector2(1, 0), Vector2(-ferde, -0.3), Vector2.ZERO)
			draw_set_transform_matrix(t * FLIP if f.flip_h else t)
			draw_texture_rect(tex, r, false, Color(1, 1, 1, a))
		draw_set_transform_matrix(Transform2D.IDENTITY)
