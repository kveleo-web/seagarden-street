class_name Fenykeve
extends Node2D
# Az ablakon ferdén beeső fény: halvány sávok a figurák fölött, bennük lassan szálló por.
# Lapos, egész pixeles sávok; a fény erőssége lassan változik, ahogy kint a felhők mennek.

var savok: Array = []        # [bal felső x, jobb felső x]
var fent := 100.0
var lent := 240.0
var dol := 0.95              # ennyit csúszik jobbra lefelé haladva, pixelenként
var szin := Color(1.0, 0.86, 0.6)
var ero := 0.1
var _por: Array = []
var _ido := 0.0
var _rng := RandomNumberGenerator.new()

static func uj(s: Array, y0: float, y1: float, d := 0.95) -> Fenykeve:
	var f := Fenykeve.new()
	f.savok = s
	f.fent = y0
	f.lent = y1
	f.dol = d
	f.z_index = 4
	return f

func _ready() -> void:
	_rng.seed = 1988
	for i in 34:
		var s: Array = savok[_rng.randi() % savok.size()]
		_por.append({"u": _rng.randf_range(s[0], s[1]), "y": _rng.randf_range(fent, lent), "f": _rng.randf() * TAU, "v": _rng.randf_range(1.5, 4.0)})

func _process(dt: float) -> void:
	_ido += dt
	for p in _por:
		p.y += p.v * dt
		if p.y > lent:
			p.y = fent
	queue_redraw()

func _draw() -> void:
	var e := ero * (0.8 + 0.2 * sin(_ido * 0.35))
	var y := fent
	while y < lent:
		# lefelé, soronként halványul
		var k := 1.0 - floorf((y - fent) / (lent - fent) * 8.0) / 9.0
		for s in savok:
			var x := roundf(s[0] + (y - fent) * dol)
			draw_rect(Rect2(x, y, s[1] - s[0], 1), Color(szin, e * k))
		y += 1.0
	for p in _por:
		var a := 0.25 + 0.3 * sin(_ido * 0.8 + p.f)
		if a > 0.0:
			draw_rect(Rect2(roundf(p.u + (p.y - fent) * dol + sin(_ido * 0.3 + p.f) * 3.0), roundf(p.y), 1, 1), Color(1.0, 0.94, 0.78, a))
