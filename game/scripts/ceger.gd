class_name Ceger
extends Node2D
# A címkép: SEA GARDEN neoncégér a határállomás tetején, vizes úton, esőben (art/cim/, tools/felirat.py).
# Egy betű csöve rossz: hol elalszik, hol visszajön. A cégér fénye a tetőn és az úton is ott van.

const KEP := preload("res://art/cim/ceger.png")
const MOTOR := preload("res://art/cim/chopper.png")
const H := 76
const HOL := Vector2(172, -5)
const BETUK := [[20, 34], [46, 58], [71, 86], [111, 126], [139, 154], [167, 181], [193, 208], [221, 233], [246, 261]]
const ROSSZ := 7      # a GARDEN E betűje

var _t := 0.0
var _ero := []
var _fel := 0.0
var _csepp := []
var _zug: AudioStreamPlayer
# alatta folyóírásos cső, mint a régi budapesti cégérek (Virág, 2026-12-29; tools/core_neon.py): halványabb, és darabonként kicsit másképp ég
const CORE := preload("res://art/cim/core.png")
const COREHOL := Vector2(256, 47)
# egy motoros árnyképe húz át a vizes úton, időnként, amíg a játékos el nem indítja a játékot (Virág, 2026-12-29; tools/chopper.py)
const ATER := 5.2      # a hang hossza; a közepén ér a kép közepére
var _mt := -4.0

func _ready() -> void:
	for i in BETUK.size():
		_ero.append(0.0)
	for i in 70:
		_csepp.append([randf_range(0, 520), randf_range(0, 270), randf_range(230, 330)])

func _process(dt: float) -> void:
	_t += dt
	if _mt < 0.0 and _mt + dt >= 0.0:
		Beall.szol(self, "chopper", -9.0)
	_mt += dt
	if _mt > ATER:
		_mt = -randf_range(11.0, 19.0)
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
	_core()
	# a kocsi járó motorja
	for i in 5:
		var q := fposmod(_t * 0.4 + i * 0.2, 1.0)
		draw_rect(Rect2(roundf(166 - q * 20.0), roundf(199 - q * q * 12.0 + sin(i * 9.0) * 1.5), 2 + int(q * 4.0), 2 + int(q * 2.0)), Color("8c90a8", 0.3 * (1.0 - q)))
	_motoros()
	for c in _csepp:
		var p := Vector2(c[0], c[1]).round()
		for k in 3:
			draw_rect(Rect2(p + Vector2(-k, k * 3), Vector2(1, 3)), Color("93a4c8", 0.34 if c[2] > 280 else 0.2))
	for i in 9:      # ahol a cseppek földet érnek
		var q := fposmod(_t * 1.5 + i * 0.37, 1.0)
		var x := fposmod(i * 131.0 + floorf(_t * 1.5 + i * 0.37) * 79.0, 480.0)
		draw_rect(Rect2(x - 1 - q * 2.0, 214 + (i * 29) % 48, 2 + q * 4.0, 1), Color("93a4c8", 0.4 * (1.0 - q)))

func _motoros() -> void:
	if _mt < 0.0:
		return
	var x := roundf(194.0 + (_mt - ATER / 2.0) * 330.0)
	if x < -260.0 or x > 560.0:
		return
	var y := 190.0 + (1.0 if int(_mt * 14.0) % 2 == 0 else 0.0)
	for i in 5:      # a lámpa fénye a vizes aszfalton: elhaló csíkok előtte
		var w := 96.0 - i * 13.0
		for k in 8:
			draw_rect(Rect2(roundf(x + 88 + i * 7 + k * w / 8.0), 246 + i * 3, ceilf(w / 8.0), 1), Color("ffe9b8", 0.5 * (1.0 - k / 8.0) * (1.0 - i * 0.14)))
	for r in [7, 5, 3]:
		draw_circle(Vector2(x + 63, y + 26), r, Color("ffe9b8", 0.16))
	for i in 6:      # tükörkép
		draw_rect(Rect2(x + 10 + (i * 5) % 9, 252 + i * 2, 66 - i * 8, 1), Color(0.03, 0.03, 0.06, 0.55 - i * 0.07))
	draw_texture(MOTOR, Vector2(x, y))
	draw_rect(Rect2(x + 61, y + 24, 3, 4), Color("fff4d0"))
	draw_rect(Rect2(x + 4, y + 38, 3, 2), Color("ff4a4a"))
	draw_rect(Rect2(x - 26, y + 38, 30, 1), Color("ff4a4a", 0.35))
	for q in [Vector2(17, 47), Vector2(76, 48)]:      # a küllők forognak
		var sz := _mt * 26.0
		for a in 3:
			var e := Vector2(cos(sz + a * 2.09), sin(sz + a * 2.09)) * 5.0
			draw_rect(Rect2((Vector2(x, y) + q + e).round(), Vector2.ONE), Color("5c607a"))
	for i in 12:      # a kerék mögött fölvert víz
		var u := fposmod(_mt * 4.0 + i * 0.173, 1.0)
		draw_rect(Rect2(roundf(x + 6 - u * (22 + i * 2)), roundf(y + 56 - sin(u * PI) * (6 + i % 4 * 3)), 2 if i % 3 == 0 else 1, 1), Color("93a4c8", 0.6 * (1.0 - u)))

func _core() -> void:
	var w := CORE.get_width()
	draw_texture_rect_region(CORE, Rect2(COREHOL, Vector2(w, 48)), Rect2(0, 0, w, 48))
	var x := 0
	for i in 3:      # három külön hajlított darab
		var sz: int = [67, 65, w - 132][i]
		var u: float = _t - 2.6 - i * 0.35
		var a: float = 0.0 if u < 0.0 else (0.75 if int(u * 18.0) % 3 == 0 else 0.1) if u < 0.6 else [0.86, 0.7, 0.92, 0.78][i] + sin(_t * (0.9 + i * 0.23) + i) * 0.06
		for s in [2, 1]:
			draw_texture_rect_region(CORE, Rect2(COREHOL + Vector2(x, 0), Vector2(sz, 48)), Rect2(x, s * 48, sz, 48), Color(1, 1, 1, a))
		for k in 7:      # az úton is ott van
			draw_rect(Rect2(COREHOL.x + x + 4 + roundf(sin(_t + k + i) * 2.0), 219 + k * 5, sz - 8 - k, 1), Color("3fc98e", a * 0.13 * (1.0 - k / 8.0)))
		x += sz
