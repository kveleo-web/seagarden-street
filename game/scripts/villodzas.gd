class_name Villodzas
extends Node2D
# Hibás fénycső: rövid, szabálytalan kihagyások, közben a tér is halványan elsötétül.
# Csak baljós pillanatban fut (Virág, 2026-12-25: a neon és a világítás villódzhat, ha a jelenet indokolja).
# Szemkímélő: két kihagyás közt legalább 0,45 mp telik el, és a kép csak kicsit sötétül.

var csovek: Array = []       # [Rect2], amelyek kialszanak
var kiterjedes: Rect2        # ennyit sötétít
var mennyit := 0.22
var ritka := false           # irodai cső: rövid sorozat, aztán percnyi nyugalom; csak a saját fénykúpja sötétül
var _sor := 0
var _fut := false
var _ki := 0.0               # 0: ég, 1: kihagy
var _meddig := 0.0

static func uj(cs: Array, ter: Rect2, m := 0.22) -> Villodzas:
	var v := Villodzas.new()
	v.csovek = cs
	v.kiterjedes = ter
	v.mennyit = m
	v.z_index = 7
	return v

# egy-egy hibás cső az irodában, mindegyik a maga idejében
static func iroda(hova: Node, cs: Array, z := -5) -> void:
	for c in cs:
		var v := uj([c], Rect2(), 0.3)
		v.ritka = true
		v.z_index = z
		v._sor = randi_range(1, 4)
		hova.add_child(v)
		v.indul()
		v._meddig = randf_range(0.5, 4.0)

func indul() -> void:
	_fut = true
	_meddig = 0.0

func megall() -> void:
	_fut = false
	_ki = 0.0
	queue_redraw()

func _process(dt: float) -> void:
	if not _fut:
		return
	_meddig -= dt
	if _meddig > 0.0:
		return
	if _ki > 0.0:
		_ki = 0.0
		_meddig = 0.45 if randf() < 0.45 else randf_range(0.9, 2.4)
		if ritka:
			_sor -= 1
			if _sor <= 0:
				_sor = randi_range(2, 5)
				_meddig = randf_range(2.5, 8.0)
	else:
		_ki = randf_range(0.6, 1.0)
		_meddig = randf_range(0.06, 0.16)
		if ritka:
			Beall.hang("kattan", -34.0, 2.6)
	queue_redraw()

func _draw() -> void:
	if _ki <= 0.0:
		return
	if ritka:
		for r in csovek:
			for i in 34:
				var f := i / 34.0
				var w: float = r.size.x * (1.0 + f * 1.1)
				draw_rect(Rect2(r.get_center().x - w / 2.0, r.end.y + i * 5.0, w, 5), Color(0.02, 0.03, 0.07, mennyit * _ki * (1.0 - f)))
			draw_rect(r, Color(0.1, 0.12, 0.16, 0.72 * _ki))
		return
	draw_rect(kiterjedes, Color(0.02, 0.03, 0.07, minf(0.5, mennyit * [0.4, 1.0, 1.5, 1.7][Beall.hangulat]) * _ki))
	for r in csovek:
		draw_rect(r, Color(0.1, 0.12, 0.16, 0.72 * _ki))
