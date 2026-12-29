class_name RajzProg
extends Node2D
# A „tekenen” lemez: kezdetleges rajzprogram, 56×32 nagy pont, nyolc szín. A nyilak a kurzort viszik, a Space húzza a vonalat;
# a vászon alatt a színek vannak. Egérrel közvetlenül lehet rajzolni.

# A kész rajz képként, bekeretezve; fele akkorában is megmaradnak a vonalai (hazateres.gd, lakas.gd).
static var _keptar := {}
static func falra(r: CanvasItem, p: Vector2, fel := false) -> void:
	if Beall.rajz.size() != W * H:
		return
	var o := 2 if fel else 1
	var k := [o, hash(Beall.rajz)]
	if not _keptar.has(k):
		var im := Image.create(W / o, H / o, false, Image.FORMAT_RGBA8)
		var hat: int = Beall.rajz[0]
		for y in H / o:
			for x in W / o:
				var c: int = Beall.rajz[y * o * W + x * o]
				for q in o * o:
					var d: int = Beall.rajz[(y * o + q / o) * W + x * o + q % o]
					if d != hat:
						c = d
				im.set_pixel(x, y, SZINEK[c])
		_keptar[k] = ImageTexture.create_from_image(im)
	var m := Vector2(W / o, H / o)
	r.draw_rect(Rect2(p + Vector2(1, 1), m + Vector2(4, 4)), Color(0.03, 0.03, 0.06, 0.4))
	r.draw_rect(Rect2(p, m + Vector2(4, 4)), Color("6e4a30"))
	r.draw_rect(Rect2(p, Vector2(m.x + 4, 1)), Color("9a6a42"))
	r.draw_texture(_keptar[k], p + Vector2(2, 2))

const W := 56
const H := 32
const SZINEK := [Color("16122c"), Color("eef2ee"), Color("e0303c"), Color("f6b85a"), Color("62a052"), Color("4aa4aa"), Color("4c7490"), Color("c85690"), Color("a46c3e")]
const HOL := Vector2(8, 4)

var kep := PackedByteArray()
var szin := 1
var cx := 28
var cy := 16
var _t := 0.0
var _ism := 0.0
var _regi := Vector2i(-1, -1)
var huzott := 0
var cim := "TEKENEN"

func _ready() -> void:
	if kep.is_empty():
		kep.resize(W * H)

# valaki más rajza: ház, nap, kutya, egy kicsi alak, és egy nagy, aminek csak a lába van kész
func voor_papa() -> void:
	kep.resize(W * H)
	kep.fill(0)
	var t := func(x: int, y: int, w: int, h: int, c: int) -> void:
		for b in h:
			for a in w:
				kep[(y + b) * W + x + a] = c
	t.call(0, 27, 56, 5, 4)
	t.call(6, 16, 15, 11, 3); t.call(11, 21, 4, 6, 8); t.call(16, 18, 3, 3, 5); t.call(8, 18, 2, 3, 5)
	for i in 8:
		t.call(5 + i, 15 - i, 17 - i * 2, 1, 2)
	t.call(46, 3, 6, 6, 3); t.call(48, 1, 2, 1, 3); t.call(48, 10, 2, 1, 3); t.call(44, 5, 1, 2, 3); t.call(53, 5, 1, 2, 3)
	t.call(29, 19, 3, 3, 1); t.call(28, 22, 5, 3, 7); t.call(29, 25, 1, 2, 7); t.call(31, 25, 1, 2, 7); t.call(33, 22, 3, 1, 1)
	t.call(38, 19, 2, 8, 6); t.call(42, 19, 2, 8, 6); t.call(38, 16, 6, 3, 6); t.call(37, 26, 3, 1, 8); t.call(42, 26, 3, 1, 8)
	t.call(23, 24, 4, 1, 8); t.call(23, 25, 1, 2, 8); t.call(26, 25, 1, 2, 8); t.call(26, 22, 2, 2, 8)

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()
	var e := to_local(get_global_mouse_position())
	if Beall.eger:
		var c := Vector2i(floori((e.x - HOL.x) / 4.0), floori((e.y - HOL.y) / 4.0))
		if c.x >= 0 and c.x < W and c.y >= 0 and c.y < H:
			cx = c.x; cy = c.y
			if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				_vonal(c)
			else:
				_regi = Vector2i(-1, -1)
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and e.y >= 134 and e.y < 148 and e.x >= 8 and e.x < 8 + 9 * 18:
			szin = floori((e.x - 8.0) / 18.0)
		return
	var ir := Vector2i(int(Input.is_action_pressed("jobbra")) - int(Input.is_action_pressed("balra")), int(Input.is_action_pressed("le")) - int(Input.is_action_pressed("fel")))
	var ok := Input.is_action_pressed("ok")
	if ir == Vector2i.ZERO:
		_ism = 0.0
	else:
		_ism -= dt
		if _ism <= 0.0:
			_ism = (0.22 if Input.is_action_just_pressed("jobbra") or Input.is_action_just_pressed("balra") or Input.is_action_just_pressed("le") or Input.is_action_just_pressed("fel") else 0.045) if cy < H else 0.17
			if cy >= H:      # a színek sorában
				if ir.y < 0:
					cy = H - 1
				elif ir.x != 0:
					szin = posmod(szin + ir.x, 9)
					Beall.hang("betu", -20.0, 0.9 + szin * 0.08)
			else:
				cx = clampi(cx + ir.x, 0, W - 1)
				cy = clampi(cy + ir.y, 0, H)
	if ok and cy < H:
		_vonal(Vector2i(cx, cy))
	else:
		_regi = Vector2i(-1, -1)

func _vonal(c: Vector2i) -> void:
	if _regi == c:
		return
	var a := _regi if _regi.x >= 0 else c
	var n := maxi(1, maxi(absi(c.x - a.x), absi(c.y - a.y)))
	for i in n + 1:
		var q := Vector2i((Vector2(a).lerp(Vector2(c), float(i) / n)).round())
		kep[q.y * W + q.x] = szin
	_regi = c
	huzott += 1
	Beall.hang("betu", -26.0, 0.7 + szin * 0.06)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 240, 150), Color("2b2d41"))
	draw_rect(Rect2(HOL, Vector2(W * 4, H * 4)), SZINEK[0])
	for y in H:
		for x in W:
			var c: int = kep[y * W + x]
			if c:
				draw_rect(Rect2(HOL.x + x * 4, HOL.y + y * 4, 4, 4), SZINEK[c])
	for i in 9:
		var r := Rect2(9 + i * 18, 136, 14, 9)
		if i == szin:
			draw_rect(r.grow(2), Color("fff4c4"))
		draw_rect(r, SZINEK[i])
	Iras.rajzol(self, cim, Vector2(184, 137), Color("8594af"))
	var h := HOL + Vector2(cx, minf(cy, H - 1)) * 4.0
	if cy < H and int(_t * 3.0) % 3 != 2:
		var k := Color("fff4c4") if szin != 1 else Color("6cbcb8")
		draw_rect(Rect2(h.x - 1, h.y - 1, 6, 1), k); draw_rect(Rect2(h.x - 1, h.y + 4, 6, 1), k)
		draw_rect(Rect2(h.x - 1, h.y, 1, 4), k); draw_rect(Rect2(h.x + 4, h.y, 1, 4), k)
	elif cy >= H and int(_t * 3.0) % 3 != 2:
		draw_rect(Rect2(9 + szin * 18, 147, 14, 1), Color("fff4c4"))
