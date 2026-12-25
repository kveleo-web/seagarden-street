class_name Targy
extends Node2D
# Egy darab a háttérképből, ami megmozdul: a kivágott rész külön rajzolódik, a helyét a kép egy másik darabja takarja.
# Leng (soronként tolva, egész képpontokkal), elmozdul, remeg. Amíg nem nyúlnak hozzá, nem rajzol semmit.

var _tex: Texture2D
var _hatter: Texture2D
var hely := Vector2.ZERO
var meret := Vector2.ZERO
var foltok: Array = []        # [[Rect2 honnan, Vector2 hova], …]
var elt := Vector2.ZERO
var leng := 0.0               # képpont az alján
var alul_all := false         # alul van rögzítve (váza), nem fölül (lámpa)
var aktiv := false
var _amp := 0.0
var _seb := 5.0
var _t := 0.0

static func uj(j: Node2D, kep: String, r: Rect2, folt: Array, korvonal := PackedVector2Array(), z := -9) -> Targy:
	var n := Targy.new()
	n._hatter = load(kep)
	n.hely = r.position
	n.meret = r.size
	n.foltok = folt
	n.z_index = z
	var k := n._hatter.get_image()
	if k.is_compressed():
		k.decompress()
	k.convert(Image.FORMAT_RGBA8)
	var v := k.get_region(Rect2i(r))
	if not korvonal.is_empty():
		for y in v.get_height():
			for x in v.get_width():
				if not Geometry2D.is_point_in_polygon(r.position + Vector2(x + 0.5, y + 0.5), korvonal):
					v.set_pixel(x, y, Color(0, 0, 0, 0))
	n._tex = ImageTexture.create_from_image(v)
	j.add_child(n)
	return n

func lok(amp: float, seb := 5.0) -> void:
	aktiv = true
	_amp = amp
	_seb = seb
	_t = 0.0

func _process(dt: float) -> void:
	if not aktiv:
		return
	_t += dt
	_amp = move_toward(_amp, 0.0, dt * (0.25 + _amp * 0.35))
	leng = sin(_t * _seb) * _amp
	queue_redraw()

func _draw() -> void:
	if not aktiv:
		return
	for f in foltok:
		draw_texture_rect_region(_hatter, Rect2(f[1], f[0].size), f[0])
	for y in int(meret.y):
		var k := (y + 1.0) / meret.y
		if alul_all:
			k = 1.0 - k
		draw_texture_rect_region(_tex, Rect2((hely + elt).round() + Vector2(roundf(leng * k), y), Vector2(meret.x, 1)), Rect2(0, y, meret.x, 1))
