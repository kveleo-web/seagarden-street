class_name Szocetli
extends Node2D
# A szavak, amiket Bluem a boltban megszerzett: papírcetlik a kép tetején.
# Ugyanilyen cetlikből rakja össze az oviban és otthon, amit mond (Mondat).
# Nincs számláló: csak az látszik, ami megvan.

const PAPIR := Color("ece5d3")
const PAPIR_SOT := Color("cfc6b0")
const TINTA := Color("2a2430")
const ARNYEK := Color(0.05, 0.04, 0.06, 0.35)

var szavak: Array = []
var _hol: Dictionary = {}    # kulcs -> hol tart éppen (Vector2)

func _ready() -> void:
	z_index = 30

static func rajzol(ci: CanvasItem, r: Rect2, szoveg: String, a := 1.0, papir := PAPIR) -> void:
	ci.draw_rect(Rect2(r.position + Vector2(1, 1), r.size), Color(ARNYEK, ARNYEK.a * a))
	ci.draw_rect(r, Color(papir, a))
	ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y - 2), Vector2(r.size.x, 2)), Color(PAPIR_SOT, a))
	Iras.rajzol(ci, szoveg, r.position + Vector2(4, 3), Color(TINTA, a))

func _helye(k: String) -> Vector2:
	var x := 14.0
	var y := 8.0
	for s in szavak:
		var w := Iras.szeles(Beall.t(s)) + 8
		if x + w > 466:
			x = 14.0
			y += 17.0
		if s == k:
			return Vector2(x, y)
		x += w + 5
	return Vector2(x, y)

# honnan: képernyő-koordináta, ahol Bluem észrevette
func ad(k: String, honnan: Vector2) -> void:
	if k == "" or k in szavak:
		return
	szavak.append(k)
	var ide := _helye(k)
	_hol[k] = honnan
	Beall.hang("betu", -8.0, 1.1)
	var tw := create_tween()
	tw.tween_interval(0.35)
	tw.tween_method(func(v: Vector2): _hol[k] = v, honnan, ide, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	for k in szavak:
		var t := Beall.t(k)
		rajzol(self, Rect2((_hol[k] as Vector2).round(), Vector2(Iras.szeles(t) + 8, 13)), t)
