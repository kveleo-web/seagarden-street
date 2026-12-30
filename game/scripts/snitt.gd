class_name Snitt
extends Node2D
# Mozisabb snitt (Virág, 2026-12-29): éles vágás egy nagy, lapos, poszterszerű képre, aztán éles vágás vissza. 160x90-es rács háromszorosan (tools/snittek.py).
# Rövid, és egy gombnyomás átlépi. Amit mutat, az a jelenetben is ott van; a jelenet hangja közben megy tovább.

const NAGY := 3.0
const KEK := Color("1c2a4a")
var nev := ""
var ejjel := false
var _t := 0.0
var _kep: Texture2D
var _ki := false

static func fut(j: Jelenet, melyik: String, mp := 2.6, sotet := false) -> void:
	var s := Snitt.new()
	s.ejjel = sotet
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

# a céges logó: buborékban egy kis b
static func logo(ci: CanvasItem, x: float, y: float, alap: Color, jel: Color) -> void:
	for q in [[1, 0, 9, 1], [0, 1, 11, 8], [1, 9, 9, 1], [1, 10, 3, 1], [1, 11, 1, 1]]:
		ci.draw_rect(Rect2(x + q[0], y + q[1], q[2], q[3]), alap)
	for q in [[3, 2, 2, 6], [5, 4, 3, 1], [7, 5, 2, 2], [5, 7, 3, 1]]:
		ci.draw_rect(Rect2(x + q[0], y + q[1], q[2], q[3]), jel)

func _draw() -> void:
	match nev:
		"focista":
			Reklam.kicsi(self, _t)
		"hatulrol":
			_p(0, 0, 160, 90, KEK)
			ivek(self, Vector2(80, 40), _t, 40.0, 13.0, Rect2(0, 0, 160, 90))
			draw_texture(_kep, Vector2(30, 0))
		"konyv":
			draw_texture(_kep, Vector2.ZERO)
			Iras.rajzol(self, "Gudrun Flibs", Vector2(57, 9), Color("2a2624"))
			Iras.rajzol(self, Beall.t("sn_konyv"), Vector2(57, 18), Color("b43a2c"))
			Iras.rajzol(self, "Core Memories", Vector2(57, 27), Color("8a7450"))
		"hatul":      # az üvegiroda előtt: esik; a homlokzaton egyetlen b
			draw_texture(_kep, Vector2.ZERO)
			for i in 34:
				var y := fposmod(_t * (150.0 + i % 5 * 14.0) + i * 37.0, 100.0) - 8.0
				_p(fposmod(i * 47.0 - y * 0.12, 160.0), y, 1, 4, Color(0.82, 0.88, 0.96, 0.4))
		"magazin":      # a bécsi vásárban talált újság (szobam.gd, tools/magazin.py); a reklámban lobog a fátyol, a lapra hull a hó
			draw_texture_rect_region(_kep, Rect2(0, 0, 160, 90), Rect2(int(_t * 5.0) % 6 * 160, 0, 160, 90))
			Iras.rajzol(self, "ENGEL", Vector2(114, 42), Color("f4f0ff"))
			for i in 14:
				_p(fposmod(i * 53.0 + sin(_t * 0.8 + i) * 5.0, 160.0), fposmod(i * 31.0 + _t * (7.0 + i % 3 * 3.0), 92.0) - 2.0, 1, 1, Color(1, 1, 1, 0.8))
		"nevtabla":      # a lakás névtáblája közelről (tools/gang.py)
			draw_texture(_kep, Vector2.ZERO)
			Iras.rajzol(self, "Player One: B", Vector2(50, 45), Color("1c1820"))
			Iras.rajzol(self, "Player Two: T", Vector2(50, 57), Color("1c1820"))
		"telefon_t":      # Terrence telefonja (tools/telefon_t.py): fölül az üzenet, aztán lefelé fordítja; hátul az arcképe, mint a névtáblán
			var ford := _t > 2.6
			draw_texture_rect_region(_kep, Rect2(0, 0, 160, 90), Rect2((320 if ejjel else 0) + (160 if ford else 0), 0, 160, 90))
			if not ford:
				Iras.rajzol(self, "M.", Vector2(47, 29), Color("2a2430"))
				var so := Beall.t("te_ej" if ejjel else "te_ma").split("\n")
				for i in so.size():
					Iras.rajzol(self, so[i], Vector2(36, 39 + i * 11), Color("2a2430"))
		"teszter":
			draw_texture(_kep, Vector2.ZERO)
			var sz := Iras.szeles("TESTER")
			Iras.rajzol(self, "TESTER", Vector2(80 - sz / 2, 34), Color("a83468"))
			var u := fposmod(_t * 0.6, 1.0)      # egy fénypont végigmegy a tégelyeken
			_p(16 + int(u * 3.0) * 48, 58, 2, 5, Color(1, 1, 1, sin(fposmod(u * 3.0, 1.0) * PI)))
