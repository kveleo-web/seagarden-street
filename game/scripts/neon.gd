class_name Neon
extends Node2D
# Egy neoncégér fénye: lépcsős derengés a betűk körül, és hosszú, megtört csík a fényes talajon.
# A csövet magát a háttérkép rajzolja. Jelenetenként legfeljebb egy van belőle, egyenletesen világít,
# nem villog (Virág, 2026-12-25: neon mehet, akcentusként).

var tabla: Rect2          # a cégér helye
var szin: Color
var fold := Vector2(213, 256)   # a talaj felső és alsó sora
var talaj_ero := 0.3
var _ido := 0.0

static func uj(t: Rect2, sz: Color, foldero := 0.3) -> Neon:
	var n := Neon.new()
	n.tabla = t
	n.szin = sz
	n.talaj_ero = foldero
	n.z_index = 8        # a talaj tükre (7) fölött
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	n.material = m
	return n

func _process(dt: float) -> void:
	_ido += dt
	queue_redraw()

func _draw() -> void:
	# derengés: egymásba ülő, kerekített lapos foltok
	for k in [1, 3, 6, 9, 13, 17, 22, 27, 33]:
		var r := tabla.grow(k)
		var c := Color(szin, 0.026)
		var s := float(k)
		var y := r.position.y
		while y < r.end.y:
			var d := maxf(0.0, maxf(s - (y - r.position.y), s - (r.end.y - 1.0 - y)))
			var be := roundf(s - sqrt(maxf(0.0, s * s - d * d)))
			draw_rect(Rect2(r.position.x + be, y, r.size.x - 2.0 * be, 1), c)
			y += 1.0
	# a talajon: soronként más szélességű csíkok, lefelé halványulnak, lassan mozdulnak
	var sor := fold.x
	while sor < fold.y:
		var t := (sor - fold.x) / (fold.y - fold.x)
		var h := sin(sor * 1.9) * 0.5 + sin(sor * 0.7 + _ido * 0.8) * 0.5
		var w := roundf(tabla.size.x * (0.62 + 0.3 * h + 0.25 * t))
		var x := roundf(tabla.get_center().x - w / 2.0 + sin(sor * 2.3 + _ido * 0.6) * 2.0)
		if h > -0.75:
			draw_rect(Rect2(x, sor, w, 1), Color(szin, talaj_ero * (1.0 - t)))
			draw_rect(Rect2(x + roundf(w * 0.25), sor, roundf(w * 0.5), 1), Color(szin, talaj_ero * 0.7 * (1.0 - t)))
		sor += 1.0 if int(sor) % 3 else 2.0

# mennyit kap a cégér fényéből az, aki itt áll
func hat(x: float, sugar := 60.0) -> float:
	return clampf(1.0 - absf(x - tabla.get_center().x) / sugar, 0.0, 1.0)
