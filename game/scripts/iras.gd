class_name Iras
extends RefCounted
# Szöveg rajzolása a saját pixelbetűkkel bármelyik CanvasItem _draw()-jából.

# s: egy sor; pos: bal felső sarok (a nagybetű teteje); visszaadja a szélességet.
static func rajzol(ci: CanvasItem, s: String, pos: Vector2, szin: Color, meret := 1, arnyek := Color(0, 0, 0, 0), max_betu := -1) -> int:
	var x := 0
	var n := 0
	for ch in s:
		if max_betu >= 0 and n >= max_betu:
			break
		n += 1
		if ch == " ":
			x += (Betuk.SZOKOZ + Betuk.KOZ) * meret
			continue
		var b: Array = Betuk.betu(ch)
		if arnyek.a > 0.0:
			for p in b[0]:
				ci.draw_rect(Rect2(pos.x + x + p.x * meret + meret, pos.y + p.y * meret + meret, meret, meret), arnyek)
		for p in b[0]:
			ci.draw_rect(Rect2(pos.x + x + p.x * meret, pos.y + p.y * meret, meret, meret), szin)
		x += (int(b[1]) + Betuk.KOZ) * meret
	return x

static func szeles(s: String, meret := 1) -> int:
	return Betuk.szelesseg(s) * meret

# Súgósor: a gombok kupakként, a tennivaló mellettük (Virág, 2026-12-27: érthetőbb játékmenet). Jobbra zárva.
const NYILAK := {"Balra": 0, "jobbra": 1, "Jobbra": 1, "Fel": 2, "Föl": 2, "le": 3, "Left": 0, "right": 1, "Right": 1, "Up": 2, "down": 3, "Below": 3, "Lent": 3}
const KUPAK := ["Space", "RT", "LT", "Backspace", "A", "B", "Z", "LB", "Kar", "Stick", "Görgő", "Itt", "tart", "mozgat", "Kattints", "Kattintás", "Mellé", "A meghajtó"]
const KEPKUPAK := {"Kattints": "eger", "Kattintás": "eger", "Mellé": "melle", "A meghajtó": "lemez", "Görgő": "gorgo", "Kar": "kar"}
static func _kup(k) -> int:      # egy kupak szélessége
	return 9 if k is int else 0 if k == "Itt" else 9 if k in ["tart", "mozgat"] else 17 if KEPKUPAK.has(k) else szeles(k) + 6
static func _gombok(s: String) -> Array:      # [gombok, felirat]; ha nem gomb, üres és az egész sor
	var i := s.find(": ")
	if i < 0:
		return [[], s]
	var o := []
	for g in s.left(i).split(", "):
		if g in ["nyilak", "Nyilak", "arrows", "Arrows"]:
			o.append_array([0, 1, 2, 3])
		elif g in ["Tartsd", "Húzd"]:      # az egér lenyomva, illetve húzva
			o.append_array(["Kattints", "tart" if g == "Tartsd" else "mozgat"])
		elif g == "WASD":
			continue
		elif NYILAK.has(g):
			o.append(NYILAK[g])
		elif g in KUPAK:
			o.append(g)
		else:
			return [[], s]
	return [o, s.substr(i + 2)]

# melyik gombra kattintott: a billentyű, amit helyettesít (0, ha egyikre sem)
static func sugo_talal(s: String, jobb: float, y: float, p: Vector2) -> int:
	var x := jobb - sugo_szeles(s)
	for r in s.split("    ", false):
		var h := sugo_szeles(r)
		var g: Array = _gombok(r)[0]
		if not g.is_empty() and Rect2(x - 5, y - 6, h + 10, 20).has_point(p):
			return {"Space": KEY_SPACE, "A": KEY_SPACE, "Backspace": KEY_BACKSPACE, "B": KEY_BACKSPACE, "Z": KEY_Z, "LB": KEY_Z, "Görgő": KEY_Z, "Wheel": KEY_Z}.get(g[0], 0)
		x += h + 12
	return 0

static func sugo_szeles(s: String) -> int:
	var w := 0
	for r in s.split("    ", false):
		var g := _gombok(r)
		for k in g[0]:
			w += _kup(k) + 2
		w += (3 if not g[0].is_empty() else 0) + _szo(g[1]) + 12
	return w - 12

static func _szo(t: String) -> int:
	var w := -4
	for d in t.split(" / "):
		w += Ikonok.szel(Ikonok.nev(d)) + 4 if Ikonok.nev(d) != "" else szeles(d) + 4
	return w

static func sugosor(ci: CanvasItem, s: String, jobb: float, y: float, a: float) -> void:
	var x := jobb - sugo_szeles(s)
	var c := Color(0.91, 0.886, 0.83, 0.95 * a)
	var ar := Color(0.05, 0.04, 0.06, 0.8 * a)
	for r in s.split("    ", false):
		var g := _gombok(r)
		if not g[0].is_empty():      # az egész egy gomb: sötét lap, világos felső él (Virág, 2026-12-27)
			var h := sugo_szeles(r)
			ci.draw_rect(Rect2(x - 5, y - 6, h + 10, 20), Color(0.05, 0.04, 0.06, 0.85 * a))
			ci.draw_rect(Rect2(x - 4, y - 5, h + 8, 17), Color(0.2, 0.17, 0.24, 0.95 * a))
			ci.draw_rect(Rect2(x - 4, y - 5, h + 8, 1), Color(0.42, 0.37, 0.46, 0.95 * a))
			ci.draw_rect(Rect2(x - 4, y + 12, h + 8, 1), Color(0.11, 0.09, 0.14, 0.95 * a))
		for k in g[0]:
			var w := _kup(k)
			if k is String and k in ["Itt", "tart", "mozgat"]:      # „itt”: maga a lap a gomb; „tart”: nyomva kell tartani
				if k != "Itt":
					Ikonok.rajzol(ci, k, Vector2(x - 1, y), c, ar)
				x += w + 2
				continue
			ci.draw_rect(Rect2(x - 1, y - 3, w + 2, 14), ar)
			ci.draw_rect(Rect2(x + 1, y + 9, w - 2, 1), Color(0.55, 0.52, 0.5, 0.95 * a))      # a kupak alja
			ci.draw_rect(Rect2(x, y - 1, w, 9), c)
			ci.draw_rect(Rect2(x + 1, y - 2, w - 2, 11), c)
			var t := Color(0.09, 0.08, 0.13, a)
			if k is int:
				for i in 3:
					var v: Vector2 = [Vector2(3 + i, 3), Vector2(5 - i, 3), Vector2(4, 2 + i), Vector2(4, 4 - i)][k]
					var m: Vector2 = [Vector2(0, i), Vector2(0, i), Vector2(i, 0), Vector2(i, 0)][k]
					ci.draw_rect(Rect2(Vector2(x, y) + v - m, Vector2.ONE + m * 2.0), t)
			elif KEPKUPAK.has(k):
				Ikonok.rajzol(ci, KEPKUPAK[k], Vector2(x + 3, y), t, Color(0, 0, 0, 0))
			else:
				rajzol(ci, k, Vector2(x + 3, y), t)
			x += w + 2
		if not g[0].is_empty():
			x += 3
		if not g[0].is_empty() and Ikonok.nev(g[1].get_slice(" / ", 0)) != "":
			var ix := x
			for d in g[1].split(" / "):
				Ikonok.rajzol(ci, Ikonok.nev(d), Vector2(ix, y), c, ar)
				ix += Ikonok.szel(Ikonok.nev(d)) + 4
		else:
			for d in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:      # vékony sötét perem: homokon, füvön is olvasható
				rajzol(ci, g[1], Vector2(x, y) + d, ar)
			rajzol(ci, g[1], Vector2(x, y), c, 1, ar)
		x += _szo(g[1]) + 12
