class_name Cselekves
extends Node2D
# Egy mellékszereplő saját mozdulata: ránézésre látszik, mit csinál (Virág, 2026-12-29). A képek: tools/tartasok.py, az ütem: tartas_adat.gd.
# Amíg a figura áll, ez látszik helyette; ha elindul, nyúl, vagy be = false, a rendes figura veszi át.
const W := 112
const H := 128
const TALP := Vector2(-48, -124)
var be := true
var f: AnimatedSprite2D      # állatnál nincs
var tempo := 1.0
var _kep: Texture2D
var _sor: Array
var _i := 0
var _t := 0.0

static func ad(j: Jelenet, fig: AnimatedSprite2D, nev: String) -> Cselekves:
	var c := Cselekves.new()
	c.f = fig
	c._kep = load("res://art/tartas/%s.png" % nev)
	c._sor = TartasAdat.T[nev][1]
	c._i = randi() % c._sor.size()
	c.tempo = randf_range(0.9, 1.1)
	c.material = j.elfeny_anyag
	fig.add_child(c)
	return c

# aki csak ott van a jelenetben, és nem jár sehová
static func allat(j: Jelenet, nev: String, x: float, talp: float, balra := false, z := 0) -> Cselekves:
	var c := Cselekves.new()
	c._kep = load("res://art/tartas/%s.png" % nev)
	c._sor = TartasAdat.T[nev][1]
	c.position = Vector2(x, talp)
	c.scale.x = -1.0 if balra else 1.0
	c.z_index = z
	c.modulate = j.alak_feny
	c.material = j.elfeny_anyag
	j.add_child(c)
	return c

func _process(dt: float) -> void:
	_t += dt * tempo
	if _t > float(_sor[_i][1]):
		_t = 0.0
		_i = (_i + 1) % _sor.size()
	if f:
		var latszik := be and f.animation == "idle" and not Dupla.be
		if latszik != visible:
			visible = latszik
		f.self_modulate.a = 0.0 if latszik else 1.0
		scale.x = -1.0 if f.flip_h else 1.0
	queue_redraw()

func _draw() -> void:
	draw_texture_rect_region(_kep, Rect2(TALP, Vector2(W, H)), Rect2(W * int(_sor[_i][0]), 0, W, H))
