class_name Kar
extends Node2D
# Nagyi karja a szendviccsel: a válltól a könyökön át a csuklóig egyben van, a kéz a mandzsettából jön ki.
# Csak a kéz helyét kell mozgatni (hova); a könyök egy kicsit vele megy, a váll a testén marad.

const ALSO := Color("30294d")
const KOZEP := Color("463e66")
const FENY := Color("675d86")
const PIROS := Color("a8386e")
const ZOLD := Color("2f7f88")
const CSUKLO := Vector2(166, 116)      # itt ér véget a mandzsetta a kéz rajzán
const SZEL := [Vector2(175, 97), Vector2(157, 135)]

var kez: Sprite2D
var tukrozve := false
var vall := Vector2(333, 196)
var konyok := Vector2(376, 280)        # nyugalomban
var nyugalom := Vector2(150, 200)      # a kéz helye nyugalomban
var vastag := 1.0
var hova := Vector2.ZERO:
	set(v):
		hova = v
		if kez:
			kez.position = v.round()
		queue_redraw()

func _init(kep: Texture2D) -> void:
	kez = Sprite2D.new()
	kez.centered = false
	kez.texture = kep
	add_child(kez)

func beallit(tukor: bool, v: Vector2, k: Vector2, ny: Vector2, vast := 1.0) -> void:
	tukrozve = tukor
	kez.flip_h = tukor
	vall = v
	konyok = k
	nyugalom = ny
	vastag = vast
	hova = ny

func _pont(p: Vector2) -> Vector2:
	return hova.round() + (Vector2(200.0 - p.x, p.y) if tukrozve else p)

# négyszög, akkor is érvényes, ha a kar mozgás közben egészen összecsukódik
func _negy(p: PackedVector2Array, c: Color) -> void:
	var h := Geometry2D.convex_hull(p)
	if h.size() < 4:
		return
	h.remove_at(h.size() - 1)
	var t := 0.0
	for i in h.size():
		t += h[i].cross(h[(i + 1) % h.size()])
	if absf(t) > 2.0:
		draw_colored_polygon(h, c)

func _szar(a: Vector2, b: Vector2, ra: float, rb: float, c: Color, el := Vector2.ZERO) -> void:
	var n := (b - a).normalized().orthogonal()
	a += el
	b += el
	_negy(PackedVector2Array([a + n * ra, b + n * rb, b - n * rb, a - n * ra]), c)

func _draw() -> void:
	var cs := _pont(CSUKLO)
	var sz := [_pont(SZEL[0]), _pont(SZEL[1])]
	var ko := (konyok + (hova - nyugalom) * 0.22).round()
	var rk := 27.0 * vastag
	# alap, azon belül a kar teste, a felső szélén egy fénycsík
	draw_circle(vall, 25.0 * vastag, ALSO)
	_szar(vall, ko, 25.0 * vastag, rk, ALSO)
	draw_circle(ko, rk, ALSO)
	var n := (ko - cs).normalized().orthogonal()
	if n.y > 0.0:
		n = -n                             # n fölfelé mutat
	_negy(PackedVector2Array([sz[0], ko + n * rk, ko - n * rk, sz[1]]), ALSO)
	var f0: Vector2 = sz[0]
	var f1: Vector2 = sz[0].lerp(sz[1], 0.62)
	_negy(PackedVector2Array([f0, ko + n * (rk - 1.0), ko - n * rk * 0.2, f1]), KOZEP)
	draw_circle(ko + n * rk * 0.38, rk * 0.6, KOZEP)
	_negy(PackedVector2Array([f0, ko + n * (rk - 1.0), ko + n * (rk - 2.5), sz[0].lerp(sz[1], 0.16)]), FENY)
	# a kardigán virágai a karral együtt mozognak
	for v in [[0.22, 0.35], [0.45, -0.15], [0.62, 0.45], [0.82, 0.05], [0.95, -0.5]]:
		var fel: Vector2 = sz[0].lerp(sz[1], 0.5).lerp(ko, v[0]) + n * lerpf(19.0, rk, v[0]) * v[1]
		_virag(fel.round())

func _virag(p: Vector2) -> void:
	draw_rect(Rect2(p + Vector2(-2, -1), Vector2(5, 3)), PIROS)
	draw_rect(Rect2(p + Vector2(-1, -2), Vector2(3, 5)), PIROS)
	draw_rect(Rect2(p, Vector2(1, 1)), Color("e6a0b8"))
	draw_rect(Rect2(p + Vector2(1, 3), Vector2(3, 1)), ZOLD)
