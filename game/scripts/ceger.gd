class_name Ceger
extends Node2D
# A címkép: SEA GARDEN neoncégér a határállomás tetején, vizes úton, esőben (art/cim/, tools/felirat.py).
# Egy betű csöve rossz: hol elalszik, hol visszajön. A cégér fénye a tetőn és az úton is ott van.

const KEP := preload("res://art/cim/ceger.png")
const H := 76
const HOL := Vector2(172, -5)
const BETUK := [[20, 34], [46, 58], [71, 86], [111, 126], [139, 154], [167, 181], [193, 208], [221, 233], [246, 261]]
const ROSSZ := 7      # a GARDEN E betűje

var _t := 0.0
var _ero := []
var _fel := 0.0
var _csepp := []
var _zug: AudioStreamPlayer

func _ready() -> void:
	for i in BETUK.size():
		_ero.append(0.0)
	for i in 70:
		_csepp.append([randf_range(0, 520), randf_range(0, 270), randf_range(230, 330)])

func _process(dt: float) -> void:
	_t += dt
	for i in BETUK.size():
		var cel := 1.0 if _t > 0.9 + 0.16 * ((i * 5) % 9) else 0.0      # nem sorban gyulladnak
		var u := _t - (0.9 + 0.16 * ((i * 5) % 9))
		if u > 0.0 and u < 0.35:
			cel = 1.0 if int(u * 22.0) % 2 == 0 else 0.15
		if i == ROSSZ and u > 1.5:
			var p := fposmod(u, 9.0)      # hosszan ég, aztán megrándul és elalszik
			cel = 1.0 if p < 5.0 else (1.0 if int(p * 17.0) % 3 == 0 else 0.1) if p < 5.7 else 0.0 if p < 8.4 else (0.7 if int(p * 19.0) % 2 == 0 else 0.0)
		_ero[i] = move_toward(_ero[i], cel, dt * 14.0)
	for c in _csepp:
		c[1] += c[2] * dt
		c[0] -= c[2] * dt * 0.22
		if c[1] > 262.0:
			c[1] = -8.0
			c[0] = randf_range(0, 540)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 237, 100, 7), Color("161927"))      # a menü alatt nincs felezővonal
	# állvány: két vízszintes sín, lábak a tetőn
	var vas := Color("34374c")
	for y in [32, 47]:
		draw_rect(Rect2(HOL.x + 14, y, KEP.get_width() - 28, 1), vas)
	for i in 7:
		var x := HOL.x + 26 + i * 37
		draw_rect(Rect2(x, 24, 1, 47), vas)
		draw_rect(Rect2(x - 3, 69, 7, 1), vas)
	var ossz := 0.0
	for i in BETUK.size():
		var a: float = _ero[i]
		ossz += a / BETUK.size()
		var x0: int = 0 if i == 0 else (BETUK[i - 1][1] + BETUK[i][0]) / 2
		var w: int = (KEP.get_width() if i == BETUK.size() - 1 else (BETUK[i][1] + BETUK[i + 1][0]) / 2) - x0
		var bx: int = BETUK[i][0] - 2
		var bw: int = BETUK[i][1] - BETUK[i][0] + 6
		draw_texture_rect_region(KEP, Rect2(HOL + Vector2(x0, 0), Vector2(w, H)), Rect2(x0, 2 * H, w, H), Color(1, 1, 1, a))
		draw_texture_rect_region(KEP, Rect2(HOL + Vector2(bx, 0), Vector2(bw, H)), Rect2(bx, 0, bw, H))
		draw_texture_rect_region(KEP, Rect2(HOL + Vector2(bx, 0), Vector2(bw, H)), Rect2(bx, H, bw, H), Color(1, 1, 1, a))
		# az úton: betűnként egy-egy szétfolyó, hullámzó fénycsík
		var k: float = HOL.x + (BETUK[i][0] + BETUK[i][1]) / 2.0
		for s in 12:
			var y := 216 + s * 4
			var h := 3.0 + 7.0 * absf(sin(s * 2.3 + i * 1.7 + _t * 0.7)) * (1.0 - s / 18.0)
			var e := roundf(sin(_t * 1.1 + s * 0.9 + i) * 1.6)
			draw_rect(Rect2(roundf(k - h) + e, y, roundf(h * 2.0), 1), Color("e0405e", a * 0.34 * (1.0 - s / 15.0)))
	draw_rect(Rect2(HOL.x + 6, 70, KEP.get_width() - 14, 1), Color("e0405e", 0.55 * ossz))      # a tető éle
	for x in range(int(HOL.x) + 2, 478, 2):
		draw_rect(Rect2(x, 71 + (x / 2) % 2, 1, 1), Color("e0405e", 0.4 * ossz))
	# a kocsi járó motorja
	for i in 5:
		var q := fposmod(_t * 0.4 + i * 0.2, 1.0)
		draw_rect(Rect2(roundf(166 - q * 20.0), roundf(199 - q * q * 12.0 + sin(i * 9.0) * 1.5), 2 + int(q * 4.0), 2 + int(q * 2.0)), Color("8c90a8", 0.3 * (1.0 - q)))
	for c in _csepp:
		var p := Vector2(c[0], c[1]).round()
		for k in 3:
			draw_rect(Rect2(p + Vector2(-k, k * 3), Vector2(1, 3)), Color("93a4c8", 0.34 if c[2] > 280 else 0.2))
	for i in 9:      # ahol a cseppek földet érnek
		var q := fposmod(_t * 1.5 + i * 0.37, 1.0)
		var x := fposmod(i * 131.0 + floorf(_t * 1.5 + i * 0.37) * 79.0, 480.0)
		draw_rect(Rect2(x - 1 - q * 2.0, 214 + (i * 29) % 48, 2 + q * 4.0, 1), Color("93a4c8", 0.4 * (1.0 - q)))
