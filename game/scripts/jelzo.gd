class_name Jelzo
extends Node2D
# Útmutató: éles fehér fénypont azon, amivel lehet valamit csinálni; az egér alatt, vagy ha Bluem ott áll, kinyúlnak a sugarai.
# Beszélgetés közben nem látszik.

var j: Jelenet
var _t := 0.0
var _a := 0.0

func _process(dt: float) -> void:
	_t += dt
	_a = move_toward(_a, 1.0 if j.jatekos != null and not j._foglalt else 0.0, dt * 4.0)
	queue_redraw()
	var folott: bool = _a > 0.0 and j.jatekos != null and not j._foglalt and Beall.eger and not j.hely_itt(j.vilag(get_viewport().get_mouse_position())).is_empty()
	for p in j.jelek:
		folott = folott or (Beall.eger and get_viewport().get_mouse_position().distance_to(p + Vector2(0, 14)) < 30.0)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if folott else Input.CURSOR_ARROW)

func _draw() -> void:
	if Beall.eger:
		for x in [466, 471]:      # szünet
			draw_rect(Rect2(x + 1, 8, 2, 8), Color(0.05, 0.04, 0.06, 0.6))
			draw_rect(Rect2(x, 7, 2, 8), Color(0.95, 0.92, 0.86, 0.6))
	var eg := get_viewport().get_mouse_position()
	for p in j.jelek:
		pont(self, p, Beall.eger and eg.distance_to(p + Vector2(0, 14)) < 30.0, 1.0, _t)
	if j.jatekos == null or _a <= 0.0:
		return
	var alatta := j.hely_itt(j.vilag(eg)) if Beall.eger else {}
	var itt := j.hely_kozel()
	for h in j.helyek:
		if h.ter.has_area() or ((h.egyszer or h.erint) and h.volt):
			continue
		if h.erint and h.x1 - h.x0 > 70.0 and h.jel.y == 140.0:
			continue
		var rajta: bool = is_same(h, alatta) or is_same(h, j._celhely) or is_same(h, itt)
		var a := _a
		if h.apro and not rajta:      # az apróságok messziről is látszanak, csak halványabban
			a *= 1.0 - 0.45 * smoothstep(60.0, 170.0, absf(j.jatekos.position.x - (h.x0 + h.x1) / 2.0))
		if a > 0.02:
			var z: float = j.kamera.zoom.x if j.kamera else 1.0
			var ter: Rect2 = h.klikk
			var kp := j.kepernyo(ter.get_center() if ter.has_area() else h.jel)
			aura(self, Rect2(kp - ter.size * z / 2.0, ter.size * z), rajta, a, _t)
			pont(self, j.kepernyo(h.jel).round(), rajta, a, _t)

# Meleg fényudvar a tárgy körül (Virág, 2026-12-26: „sokkal jobban látható kis aura”): a szélén a legerősebb,
# kifelé pöttyösen elfogy, befelé átlátszó, hogy a tárgy maga látsszon. Ha rajta az egér vagy Bluem ott áll, erősebb és lélegzik.
static var _udvar := {}
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const PEREM := 6
static func aura(n: CanvasItem, ter: Rect2, rajta: bool, a: float, t: float) -> void:
	if ter.size.x * ter.size.y > 6200.0 and minf(ter.size.x, ter.size.y) > 50.0:      # nagy felület köré nem kell keret: csak a fénypont kap udvart
		return
	var m := Vector2i(clampi(int(ter.size.x), 8, 96), clampi(int(ter.size.y), 8, 140))
	m = Vector2i(m.x + m.x % 2, m.y + m.y % 2)
	if not _udvar.has(m):
		if _udvar.size() > 160:
			_udvar.clear()
		_udvar[m] = _udvar_kep(m)
	var k: Texture2D = _udvar[m]
	var ero := (0.74 + 0.06 * sin(t * 3.0)) if rajta else (0.34 + 0.05 * sin(t * 1.7 + ter.position.x * 0.05))
	n.draw_texture(k, (ter.get_center() - k.get_size() / 2.0).round(), Color(1, 1, 1, ero * a))

static func _udvar_kep(m: Vector2i) -> ImageTexture:
	var w := m.x + PEREM * 2
	var h := m.y + PEREM * 2
	var kep := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	var fel := Vector2(m) / 2.0
	var sar := minf(minf(fel.x, fel.y), 9.0)      # lekerekített sarok
	for y in h:
		for x in w:
			var q := (Vector2(x + 0.5, y + 0.5) - Vector2(w, h) / 2.0).abs() - fel + Vector2(sar, sar)
			var d := q.max(Vector2.ZERO).length() + minf(maxf(q.x, q.y), 0.0) - sar
			var f := 0.0
			if d >= 0.0:
				f = pow(maxf(0.0, 1.0 - d / PEREM), 1.5)
			else:
				f = maxf(0.0, 1.0 + d / 3.0) * 0.5
			f = floorf(f * 5.0 + (BAYER[(y % 4) * 4 + x % 4] + 0.5) / 16.0) / 5.0
			if f > 0.0:
				kep.set_pixel(x, y, Color(1.0, 0.86, 0.5).lerp(Color(1.0, 0.97, 0.82), f) * Color(1, 1, 1, minf(f, 1.0) * 0.7))
	return ImageTexture.create_from_image(kep)

# Apró, éles fehér fénypont (Virág, 2026-12-25): egy képpontnyi mag, tűhegyes sugarakkal. Ha rajta az egér,
# vagy Bluem ott áll, a sugarak kinyúlnak.
static func pont(n: CanvasItem, p: Vector2, rajta: bool, a: float, t: float) -> void:
	p = p.round()
	var l := (6 if fposmod(t * 1.6, 1.0) < 0.5 else 5) if rajta else (3 if fposmod(t * 0.7 + p.x * 0.13, 1.0) < 0.16 else 2)
	var s := Color(0.04, 0.05, 0.12, 0.5 * a)
	n.draw_rect(Rect2(p - Vector2(2, 1), Vector2(5, 3)), s)      # vékony árnyék, hogy fehér papíron is látsszon
	n.draw_rect(Rect2(p - Vector2(1, 2), Vector2(3, 5)), s)
	for i in range(1, l + 1):
		var c := Color(1, 1, 1, a * (1.0 - 0.75 * float(i - 1) / l))
		for d in [Vector2(i, 0), Vector2(-i, 0), Vector2(0, i), Vector2(0, -i)]:
			n.draw_rect(Rect2(p + d, Vector2.ONE), c)
	if rajta:
		for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			n.draw_rect(Rect2(p + d, Vector2.ONE), Color(1, 1, 1, 0.7 * a))
	n.draw_rect(Rect2(p, Vector2.ONE), Color(1, 1, 1, a))
