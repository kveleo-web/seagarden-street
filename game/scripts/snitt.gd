class_name Snitt
extends Node2D
# Mozisabb snitt (Virág, 2026-12-29): éles vágás egy nagy, lapos, poszterszerű képre, aztán éles vágás vissza. 160x90-es rács háromszorosan (tools/snittek.py).
# Rövid, és egy gombnyomás átlépi. Amit mutat, az a jelenetben is ott van; a jelenet hangja közben megy tovább.

const NAGY := 3.0
const KEK := Color("1c2a4a")
var nev := ""
var _t := 0.0
var _kep: Texture2D
var _ki := false

static func fut(j: Jelenet, melyik: String, mp := 2.6) -> void:
	var s := Snitt.new()
	s.nev = melyik
	s._kep = load("res://art/snitt/%s.png" % melyik)
	s.z_index = 70
	s.scale = Vector2(NAGY, NAGY)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	j.ui.add_child(s)
	while is_instance_valid(s) and s._t < mp and not s._ki:
		await j.get_tree().process_frame
	if is_instance_valid(s):
		s.queue_free()

func _process(dt: float) -> void:
	_t += dt
	queue_redraw()

func _input(e: InputEvent) -> void:
	if e.is_echo() or not (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		return
	get_viewport().set_input_as_handled()
	if _t > 0.35:
		_ki = true

func _p(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), w, h), c)

# a térerő ívei a feje mögül
static func ivek(ci: CanvasItem, o: Vector2, t: float, r0: float, lep: float, hatar: Rect2) -> void:
	for i in 5:
		var el := fposmod(t * 1.6, 6.0) > i + 0.4
		var r := r0 + i * lep
		var c := Color("e8a03c") if el else Color("2c3f6c")
		for y in range(int(maxf(hatar.position.y, o.y - r - 2)), int(minf(hatar.end.y, o.y + 1))):
			var kul := sqrt(maxf(0.0, r * r - pow(y - o.y, 2)))
			var bel := sqrt(maxf(0.0, pow(r - lep * 0.42, 2) - pow(y - o.y, 2)))
			for a in [[-kul, kul - bel], [bel, kul - bel]]:
				var x0 := maxf(hatar.position.x, roundf(o.x + a[0]))
				var x1 := minf(hatar.end.x, roundf(o.x + a[0] + a[1]))
				if x1 > x0:
					ci.draw_rect(Rect2(x0, y, x1 - x0, 1), c)

func _draw() -> void:
	match nev:
		"focista":
			_p(0, 0, 160, 90, KEK)
			ivek(self, Vector2(113, 42), _t + 1.0, 34.0, 13.0, Rect2(0, 0, 160, 90))
			draw_texture(_kep, Vector2(63, -3))
			if _t > 1.15 and _t < 1.27:      # pislog
				_p(107, 30, 3, 2, Color("d8a07c"))
				_p(117, 30, 3, 2, Color("b47e60"))
			_p(0, 60, 62, 30, KEK)
			Iras.rajzol(self, Beall.t("sn_grat"), Vector2(6, 63), Color("f4ecd8"))
			Iras.rajzol(self, Beall.t("sn_nev"), Vector2(6, 76), Color("f8c468"))
		"hatulrol":
			_p(0, 0, 160, 90, KEK)
			ivek(self, Vector2(80, 40), _t, 40.0, 13.0, Rect2(0, 0, 160, 90))
			draw_texture(_kep, Vector2(30, 0))
		"konyv":
			draw_texture(_kep, Vector2.ZERO)
			Iras.rajzol(self, "gudrun flibs", Vector2(58, 11), Color("2a2624"))
			Iras.rajzol(self, Beall.t("sn_konyv"), Vector2(58, 21), Color("b43a2c"))
		"teszter":
			draw_texture(_kep, Vector2.ZERO)
			var sz := Iras.szeles("TESTER")
			Iras.rajzol(self, "TESTER", Vector2(80 - sz / 2, 34), Color("a83468"))
			var u := fposmod(_t * 0.6, 1.0)      # egy fénypont végigmegy a tégelyeken
			_p(16 + int(u * 3.0) * 48, 58, 2, 5, Color(1, 1, 1, sin(fposmod(u * 3.0, 1.0) * PI)))
