class_name Rajz
extends Node2D
# Kis, folyamatosan újrarajzolt réteg: a rajzoló függvény megkapja magát a réteget, abban az idő (t) és a tetszőleges adatok (d).

var fn: Callable
var t := 0.0
var dt := 0.0
var d := {}

static func uj(j: Node, z: int, f: Callable, adat := {}) -> Rajz:
	var r := Rajz.new()
	r.fn = f
	r.z_index = z
	r.d = adat
	j.add_child(r)
	return r

func _process(delta: float) -> void:
	dt = delta
	t += delta
	queue_redraw()

func _draw() -> void:
	if not fn.is_valid():      # aki rajzoltatta, már nincs meg
		queue_free()
		return
	fn.call(self)

func p(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), w, h), c)

# közeli nézetben fél egységre is ülhet: ott az egy képpont
func f(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(roundf(x * 2.0) / 2.0, roundf(y * 2.0) / 2.0, w, h), c)

# szöveges kis rajz: soronként betűk, a szótár adja a színeket
func minta(sorok: Array, hol: Vector2, sz: Dictionary, tukor := false) -> void:
	for y in sorok.size():
		var s: String = sorok[y]
		for x in s.length():
			if sz.has(s[x]):
				p(hol.x + (s.length() - 1 - x if tukor else x), hol.y + y, 1, 1, sz[s[x]])
