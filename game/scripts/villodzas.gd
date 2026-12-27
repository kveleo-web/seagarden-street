class_name Villodzas
extends Node2D
# Hibás fénycső: rövid, szabálytalan kihagyások, közben a tér is halványan elsötétül.
# Csak baljós pillanatban fut (Virág, 2026-12-25: a neon és a világítás villódzhat, ha a jelenet indokolja).
# Szemkímélő: két kihagyás közt legalább 0,45 mp telik el, és a kép csak kicsit sötétül.

var csovek: Array = []       # [Rect2], amelyek kialszanak
var kiterjedes: Rect2        # ennyit sötétít
var mennyit := 0.22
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
	else:
		_ki = randf_range(0.6, 1.0)
		_meddig = randf_range(0.06, 0.16)
	queue_redraw()

func _draw() -> void:
	if _ki <= 0.0:
		return
	draw_rect(kiterjedes, Color(0.02, 0.03, 0.07, minf(0.5, mennyit * [0.4, 1.0, 1.5, 1.7][Beall.hangulat]) * _ki))
	for r in csovek:
		draw_rect(r, Color(0.1, 0.12, 0.16, 0.72 * _ki))
