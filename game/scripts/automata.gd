class_name Automata
extends Node2D
# A folyosói automata közelről: elnyelte a pénzt, és az incidens számával adja vissza, amit elvett (Virág, 2026-12-28).
# A hibajegy ketté van tépve: az eleje a gépen, a vége a hirdetőtáblán. A számpárok az otthoni gépen, más sorrendben, megint kellenek.
var sz := Szamok.new()
var t := 0.0
var _esik := -1.0
var _be := 0.0
var _jo := false
signal kesz
const P := Vector2(166, 134)

func _init() -> void:
	sz.kulcs = Szamok.INCIDENS

static func fut(j: Jelenet) -> bool:
	var n := Automata.new()
	n.z_index = 60
	j.ui.add_child(n)
	j.bemenet = n._bem
	await n.kesz
	j.bemenet = Callable()
	var jo := n._jo
	n.queue_free()
	return jo

func _bem(e: InputEvent) -> void:
	if _esik >= 0.0 or t < 0.3:
		return
	if e.is_action_pressed("megse") or e.is_action_pressed("vissza"):
		kesz.emit()
	elif sz.be(e, P) == "jo":
		_jo = true
		_esik = 0.0
		Beall.hang("csippan", -8.0)
		await get_tree().create_timer(0.9, false).timeout
		Beall.hang("dobban", -8.0, 1.3)
		await get_tree().create_timer(1.3, false).timeout
		kesz.emit()

func _process(dt: float) -> void:
	t += dt
	_be = move_toward(_be, 1.0, dt * 5.0)
	sz.rossz = move_toward(sz.rossz, 0.0, dt)
	if _esik >= 0.0:
		_esik += dt
	modulate.a = _be
	queue_redraw()

static func jegy(r: CanvasItem, p: Vector2, eleje: bool) -> void:      # a kettétépett matrica egyik fele
	for y in 34:
		var f := roundf(sin(y * 0.9) * 2.0 + sin(y * 0.37) * 2.0)
		var x := p.x if eleje else p.x + 4.0 + f
		var w := 66.0 + f if eleje else 62.0 - f
		r.draw_rect(Rect2(x, p.y + y, w, 1), Color("f2e4bc") if y < 24 else Color("e2d0a2"))
		r.draw_rect(Rect2(x + (w - 1 if eleje else 0.0), p.y + y, 1, 1), Color("fffaf0"))
	if eleje:
		r.draw_rect(Rect2(p, Vector2(4, 34)), Color("c23446"))
		Iras.rajzol(r, Beall.t("am_jegy"), p + Vector2(9, 5), Color("7a3a34"))
		Iras.rajzol(r, "07 84", p + Vector2(32, 19), Color("26202c"))
	else:
		Iras.rajzol(r, "19 06", p + Vector2(11, 19), Color("26202c"))
		Iras.rajzol(r, Beall.t("am_auto"), p + Vector2(12, 5), Color("7a3a34"))

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.03, 0.02, 0.05, 0.8))
	draw_rect(Rect2(110, 14, 260, 246), Color("15131c"))
	draw_rect(Rect2(112, 16, 256, 244), Color("2a2634"))
	draw_rect(Rect2(112, 16, 256, 2), Color("4a4458"))
	# kirakat: rudak, két sor közt az egyik beszorulva
	draw_rect(Rect2(124, 26, 232, 74), Color("0e1018"))
	draw_rect(Rect2(124, 26, 232, 3), Color("3a4a5e"))
	for s in 2:
		var y := 58 + s * 36
		for i in 7:
			var x := 134 + i * 31
			var b: Array = [["c23446", "e8707a"], ["d89a3e", "f6c878"], ["3e6cae", "94bcd8"], ["4c8444", "8ab070"], ["7a4a86", "b088bc"]][(i * 2 + s) % 5]
			if s == 0 and i == 3:      # ez az övé: előrebillenve
				if _esik < 0.0:
					draw_set_transform(Vector2(x + 9, y - 4), 0.35)
					draw_rect(Rect2(-9, -20, 18, 22), Color(b[0])); draw_rect(Rect2(-9, -20, 18, 3), Color(b[1])); draw_rect(Rect2(-6, -13, 12, 5), Color("f8f5ea"))
					draw_set_transform(Vector2.ZERO)
				continue
			draw_rect(Rect2(x, y - 22, 18, 22), Color(b[0])); draw_rect(Rect2(x, y - 22, 18, 3), Color(b[1])); draw_rect(Rect2(x + 3, y - 15, 12, 5), Color("f8f5ea"))
			draw_rect(Rect2(x + 16, y - 19, 2, 19), Color(b[0]).darkened(0.3))
		draw_rect(Rect2(124, y, 232, 3), Color("4a4458"))
	for q in 3:
		draw_rect(Rect2(316 + q * 6, 28 + q * 2, 2, 66), Color(0.7, 0.85, 1.0, 0.08))
	# kijelző
	draw_rect(Rect2(124, 108, 232, 48), Color("0b1512"))
	draw_rect(Rect2(124, 108, 232, 1), Color("050908"))
	var c := Color("f0785a") if sz.rossz > 0.0 and int(t * 8.0) % 2 == 0 else Color("9fe0a8")
	Iras.rajzol(self, Beall.t("am_kesz" if _jo else "am_ker"), Vector2(132, 113), c)
	sz.rajz(self, P, t, Color("9fe0a8"), Color("12241c"), Color("24523a"))
	jegy(self, Vector2(130, 164), true)
	Iras.rajzol(self, Beall.t("am_matr"), Vector2(212, 168), Color("8a8296"))
	Iras.rajzol(self, Beall.t("am_matr2"), Vector2(212, 180), Color("8a8296"))
	Iras.rajzol(self, Beall.t("am_kartya"), Vector2(212, 193), Color("c89a4e"))
	# kiadó
	draw_rect(Rect2(150, 206, 180, 44), Color("15131c")); draw_rect(Rect2(152, 208, 176, 40), Color("0a0a10"))
	if _esik >= 0.0:
		var y := 28.0 + 420.0 * _esik * _esik
		if y < 78.0:
			draw_rect(Rect2(227, minf(y, 78.0), 18, 22), Color("d89a3e"))
		elif _esik > 0.9:
			draw_rect(Rect2(222, 224, 34, 18), Color("d89a3e")); draw_rect(Rect2(222, 224, 34, 3), Color("f6c878")); draw_rect(Rect2(230, 230, 18, 6), Color("f8f5ea"))
	draw_rect(Rect2(152, 208, 176, 12), Color(0.5, 0.55, 0.7, 0.16))
	Iras.sugosor(self, Beall.sugo("sug_szam"), 472, 255, 1.0)

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): otthagyja.
func magatol() -> bool:
	if _esik < 0.0:
		kesz.emit()
	return true
