class_name Hatas
extends Node2D
# Halk háttérmozgások: eső az ablaküvegen, hulló levelek az ablak mögött, gőz a lábas fölött.
# Csak a megadott téglalapokon belül rajzol, egész pixeleken (nincs elmosás, nincs villogás).

var fajta := "eso"           # eso | zapor | level | goz
var teruletek: Array = []    # [Rect2, ...]
var szinek: Array = [Color(0.85, 0.9, 0.95, 0.35)]
var db := 30
var _r: Array = []
var _rng := RandomNumberGenerator.new()

static func uj(f: String, ter: Array, darab := 30, sz: Array = []) -> Hatas:
	var h := Hatas.new()
	h.fajta = f
	h.teruletek = ter
	h.db = darab
	if not sz.is_empty():
		h.szinek = sz
	return h

func _ready() -> void:
	_rng.seed = 1988
	for i in db:
		_r.append(_uj_reszecske(true))

func _uj_reszecske(eleje := false) -> Dictionary:
	var t: Rect2 = teruletek[_rng.randi() % teruletek.size()]
	var d := {"t": t, "x": _rng.randf_range(t.position.x, t.end.x), "c": szinek[_rng.randi() % szinek.size()], "f": _rng.randf() * TAU}
	match fajta:
		"eso":
			d.y = _rng.randf_range(t.position.y, t.end.y) if eleje else t.position.y - 3
			d.v = _rng.randf_range(90, 140)
		"zapor":
			d.y = _rng.randf_range(t.position.y, t.end.y) if eleje else t.position.y - 12
			d.v = _rng.randf_range(230, 330)
		"level":
			d.y = _rng.randf_range(t.position.y, t.end.y) if eleje else t.position.y
			d.v = _rng.randf_range(6, 11)
		"goz":
			d.y = t.end.y - (_rng.randf() * t.size.y if eleje else 0.0)
			d.v = _rng.randf_range(5, 9)
	return d

var _ido := 0.0
func _process(dt: float) -> void:
	_ido += dt
	# széllökések: az eső ferdesége lassan hullámzik
	var szel := 0.08 + 0.07 * sin(_ido * 0.6) + 0.03 * sin(_ido * 1.7)
	for i in _r.size():
		var d: Dictionary = _r[i]
		d.f += dt * 1.4
		match fajta:
			"eso", "zapor":
				d.y += d.v * dt
				d.x += d.v * dt * szel
				if d.y > d.t.end.y:
					_r[i] = _uj_reszecske()
			"level":
				d.y += d.v * dt
				if d.y > d.t.end.y:
					_r[i] = _uj_reszecske()
			"goz":
				d.y -= d.v * dt
				if d.y < d.t.position.y:
					_r[i] = _uj_reszecske()
	queue_redraw()

func _draw() -> void:
	for d in _r:
		var t: Rect2 = d.t
		match fajta:
			"eso":
				var x := roundf(d.x)
				if x < t.end.x:
					draw_rect(Rect2(x, roundf(d.y), 1, 3), d.c)
			"zapor":
				# hosszú, ferde csíkok, három egymás alá tolt darabból
				for s in 3:
					var x := roundf(d.x) + s
					var y := roundf(d.y) + s * 4
					if x < t.end.x and y >= t.position.y and y + 4 <= t.end.y:
						draw_rect(Rect2(x, y, 1, 4), d.c)
			"level":
				var x := roundf(d.x + sin(d.f) * 4.0)
				if x > t.position.x and x < t.end.x:
					draw_rect(Rect2(x, roundf(d.y), 2 if sin(d.f * 2.0) > 0.0 else 1, 1), d.c)
			"goz":
				var k: float = (d.y - t.position.y) / t.size.y
				var c: Color = d.c
				c.a *= k
				draw_rect(Rect2(roundf(d.x + sin(d.f) * 2.0), roundf(d.y), 1, 1), c)
