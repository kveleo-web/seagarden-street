class_name Chopper
# Az átszáguldó motoros (tools/chopper.py): a címképen és az utcán. nok: ül-e mögötte a nő (-1: nem, 0: ül, 1: mutogat, 2: nevet).
const MOTOR := preload("res://art/cim/chopper.png")
const NOVEL := preload("res://art/cim/chopper_no.png")
const ATER := 5.2      # a hang hossza; a közepén ér a kép közepére

static func rajz(ci: CanvasItem, x: float, y0: float, t: float, no := -1) -> void:
	var y := y0 + (1.0 if int(t * 14.0) % 2 == 0 else 0.0)
	for i in 5:      # a lámpa fénye a vizes aszfalton: elhaló csíkok előtte
		var w := 96.0 - i * 13.0
		for k in 8:
			ci.draw_rect(Rect2(roundf(x + 88 + i * 7 + k * w / 8.0), y0 + 56 + i * 3, ceilf(w / 8.0), 1), Color("ffe9b8", 0.5 * (1.0 - k / 8.0) * (1.0 - i * 0.14)))
	for r in [7, 5, 3]:
		Kocka.kor(ci, Vector2(x + 63, y + 26), r, Color("ffe9b8", 0.16))
	for i in 6:      # tükörkép
		ci.draw_rect(Rect2(x + 10 + (i * 5) % 9, y0 + 62 + i * 2, 66 - i * 8, 1), Color(0.03, 0.03, 0.06, 0.55 - i * 0.07))
	if no < 0:
		ci.draw_texture(MOTOR, Vector2(x, y))
	else:
		ci.draw_texture_rect_region(NOVEL, Rect2(x - 8, y - (1.0 if no == 2 and int(t * 11.0) % 2 else 0.0), 100, 60), Rect2(no * 100, 0, 100, 60))
	ci.draw_rect(Rect2(x + 61, y + 24, 3, 4), Color("fff4d0"))
	ci.draw_rect(Rect2(x + 4, y + 38, 3, 2), Color("ff4a4a"))
	ci.draw_rect(Rect2(x - 26, y + 38, 30, 1), Color("ff4a4a", 0.35))
	for q in [Vector2(17, 47), Vector2(76, 48)]:      # a küllők forognak
		var sz := t * 26.0
		for a in 3:
			var e := Vector2(cos(sz + a * 2.09), sin(sz + a * 2.09)) * 5.0
			ci.draw_rect(Rect2((Vector2(x, y) + q + e).round(), Vector2.ONE), Color("5c607a"))
	for i in 12:      # a kerék mögött fölvert víz
		var u := fposmod(t * 4.0 + i * 0.173, 1.0)
		ci.draw_rect(Rect2(roundf(x + 6 - u * (22 + i * 2)), roundf(y + 56 - sin(u * PI) * (6 + i % 4 * 3)), 2 if i % 3 == 0 else 1, 1), Color("93a4c8", 0.6 * (1.0 - u)))

# a hátul ülő nő kiabál valamit; ahogy elhúznak, halkul (tools/csalad_hang.py, motoros)
static func odaszol(hova: Node, kulcs: String) -> void:
	var nev := Beall.sorhang(kulcs)
	var p := Beall.szol(hova, nev, 0.0)
	p.create_tween().tween_property(p, "volume_db", -16.0, Beall.hossz(nev) * 0.75).set_delay(Beall.hossz(nev) * 0.25).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
