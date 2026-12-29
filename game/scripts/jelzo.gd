class_name Jelzo
extends Node2D
# Útmutató: maga a tárgy kap enyhe fényt (derites.gd). Fénypont csak akkor van rajta, ha épp ott az egér vagy Bluem, vagy ha a játékos
# egy ideje nem csinál semmit (Virág bírálói, 2026-12-29: egyszerre túl sok csillag volt szétszórva a képen).
# A meleg fényű, nagyobb pont viszi tovább a történetet, a kis fehér csak megpiszkálható apróság (Virág, 2026-12-27: érthető játékmenet).
# Beszélgetés közben nem látszik.

var j: Jelenet
var _t := 0.0
var _a := 0.0
var _all := 0.0      # mióta nem történt semmi: aki elakad, annak a továbbvivő pont hívogatóbb, és a kép széle jelzi, merre van

func _process(dt: float) -> void:
	_t += dt
	j._sugo_lep(dt)
	_a = move_toward(_a, 1.0 if j.jatekos != null and not j._foglalt else 0.0, dt * 4.0)
	_all = _all + dt if j.jatekos != null and not j._foglalt else 0.0
	queue_redraw()
	var folott: bool = _a > 0.0 and j.jatekos != null and not j._foglalt and Beall.eger and not j.hely_itt(j.vilag(get_viewport().get_mouse_position())).get("rejtett", j.hely_itt(j.vilag(get_viewport().get_mouse_position())).is_empty())
	for p in j.jelek:
		folott = folott or (Beall.eger and get_viewport().get_mouse_position().distance_to(p + Vector2(0, 14)) < 30.0)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if folott else Input.CURSOR_ARROW)

func _draw() -> void:
	if Beall.eger:
		for x in [466, 471]:      # szünet
			draw_rect(Rect2(x + 1, 8, 2, 8), Color(0.05, 0.04, 0.06, 0.6))
			draw_rect(Rect2(x, 7, 2, 8), Color(0.95, 0.92, 0.86, 0.6))
	var eg := get_viewport().get_mouse_position()
	for p in j.jelek:
		pont(self, p, Beall.eger and eg.distance_to(p + Vector2(0, 14)) < 30.0, 1.0, _t)
	if j.jatekos == null or _a <= 0.0:
		return
	var alatta := j.hely_itt(j.vilag(eg)) if Beall.eger else {}
	var itt := j.hely_kozel()
	var szele := [false, false]
	for h in j.helyek:
		if h.ter.has_area() or h.has("rejtett") or ((h.egyszer or h.erint) and h.volt):
			continue
		if h.erint and h.x1 - h.x0 > 70.0 and h.jel.y == 140.0:
			continue
		var rajta: bool = is_same(h, alatta) or is_same(h, j._celhely) or is_same(h, itt)
		var a := _a
		if h.apro and not rajta:      # az apróságok messziről is látszanak, csak halványabban
			a *= 1.0 - (0.45 if h.fo else 0.7) * smoothstep(60.0, 170.0, absf(j.jatekos.position.x - (h.x0 + h.x1) / 2.0))
		if a > 0.02:
			var z: float = j.get_viewport().get_canvas_transform().x.x
			var ter: Rect2 = h.klikk
			var kp := j.kepernyo(ter.get_center() if ter.has_area() else h.jel)
			aura(self, Rect2(kp - ter.size * z / 2.0, ter.size * z), rajta, a, _t)
			var hol := j.kepernyo(h.jel).round()
			if h.fo and _all > 2.5 and (hol.x < 4.0 or hol.x > 476.0):
				szele[0 if hol.x < 4.0 else 1] = true
			var rala := _rajta_all(hol)      # Bluem arcára, hajára, kezére nem kerül jel; ott a tárgy fénye elég
			var m := latszik(rajta, h.fo, _all)
			if m > 0.0 and not rala:
				pont(self, hol, rajta, a * m, _t, h.fo)
			if h.has("mit") and h.fo and _all > 7.0:
				nyil(self, Vector2(hol.x, j.kepernyo(j.jatekos.position).y - 62.0 * z) if rala else hol, _t, _a)
			if h.has("mit") and (is_same(h, alatta) if Beall.eger else is_same(h, itt)):
				cimke(self, hol - Vector2(0, 22 if h.fo else 12), h.mit.call() if h.mit is Callable else h.mit)
	for i in 2:
		if szele[i] and j.kamera:      # merre tovább: apró fények futnak előtte a járdán
			var ut := []
			for k in 9:
				ut.append(j.kepernyo(j.jatekos.position + Vector2((18.0 + k * 12.0) * (-1.0 if i == 0 else 1.0), 2.0)))
			futofeny(self, ut, _t, minf(1.0, _all - 2.5) * _a)
		if szele[i]:
			var x := (6.0 if i == 0 else 473.0) + roundf(sin(_t * 2.6) * 1.4) * (-1.0 if i == 0 else 1.0)
			var c := Color("ffd27a", minf(1.0, (_all - 2.5) * 0.8) * 0.9 * _a)
			for k in 4:
				for e in [-1, 1]:
					var p := Vector2(x + (k if i == 0 else -k), 150 + e * k)
					draw_rect(Rect2(p + Vector2(0, 1), Vector2(2, 1)), Color(0.04, 0.05, 0.12, c.a * 0.7))
					draw_rect(Rect2(p, Vector2(2, 1)), c)

# egymás után fölvillanó apró fények egy útvonalon: az irányt a futásuk mutatja
static func futofeny(n: CanvasItem, ut: Array, t: float, a := 1.0) -> void:
	for i in ut.size():
		var u := fposmod(t * 0.75 - i * 0.11, 1.0)
		var e := a * (1.0 - 0.55 * i / 9.0) * (0.22 + 0.78 * pow(maxf(0.0, 1.0 - u * 1.7), 1.5))
		var p: Vector2 = ut[i].round()
		n.draw_rect(Rect2(p + Vector2(-1, 1), Vector2(4, 1)), Color(0.04, 0.05, 0.12, 0.5 * e))
		n.draw_rect(Rect2(p, Vector2(2, 1)), Color("ffd27a", e))
		n.draw_rect(Rect2(p + Vector2(-1, 0), Vector2(4, 1)), Color("ffd27a", e * 0.35))

# lefelé mutató meleg nyíl afölött, ami továbbvisz
static func nyil(n: CanvasItem, p: Vector2, t: float, a := 1.0) -> void:
	var q := (p + Vector2(0, -9 - roundf(1.5 + 1.5 * sin(t * 3.4)))).round()
	for i in 4:
		n.draw_rect(Rect2(q + Vector2(-4 + i, i), Vector2(9 - 2 * i, 2)), Color(0.05, 0.04, 0.08, 0.8 * a))
	for i in 4:
		n.draw_rect(Rect2(q + Vector2(-3 + i, i), Vector2(7 - 2 * i, 1)), Color("ffd27a", a))

# mit fog csinálni, mielőtt megnyomja: [gomb] ige. Az első kettőnél, utána csak annak, aki tanácstalanul áll fölötte (Virág, 2026-12-27: „túl szájbarágós”)
static func cimke(n: CanvasItem, p: Vector2, mit: String) -> void:
	if Beall.cimkek >= 2 and Beall.tetlen < 6.0 and not mit.begins_with("tel_"):      # a telefon csak addig kérdés, amíg világít
		return
	var s := "%s: %s" % [Beall.sugo("do_gomb"), Sz.T["do_" + mit][0]]
	var w := Iras.sugo_szeles(s)
	Iras.sugosor(n, s, clampf(p.x + w / 2.0, w + 8.0, 472.0), maxf(8.0, p.y - 10.0), 1.0)

# A tárgy maga kap enyhe meleg fényt (derites.gd); ha rajta az egér, vagy Bluem ott áll, erősebbet, és az lélegzik.
static func aura(n: CanvasItem, ter: Rect2, rajta: bool, a: float, t: float) -> void:
	var ero := (0.8 + 0.08 * sin(t * 3.0)) if rajta else (0.38 + 0.06 * sin(t * 1.7 + ter.position.x * 0.05))
	Derites.be(n, ter, ero * a)

func _rajta_all(p: Vector2) -> bool:
	var z: float = j.get_viewport().get_canvas_transform().x.x
	var b := j.kepernyo(j.jatekos.position)
	return Rect2(b - Vector2(12, 58) * z, Vector2(24, 60) * z).has_point(p)

# Egyféle jel van: a fénypont, és csak azon, amin az egér van, vagy ahol Bluem áll (önkritika, 2026-12-29).
# Aki elakad, annak egyetlen nyíl mutatja, mi visz tovább.
static func latszik(rajta: bool, _fo: bool, _mp: float) -> float:
	return 1.0 if rajta else 0.0

# Apró, éles fehér fénypont (Virág, 2026-12-25): egy képpontnyi mag, tűhegyes sugarakkal. Ha rajta az egér,
# vagy Bluem ott áll, a sugarak kinyúlnak.
static func pont(n: CanvasItem, p: Vector2, rajta: bool, a: float, t: float, fo := false) -> void:
	p = p.round()
	var l := (6 if fposmod(t * 1.6, 1.0) < 0.5 else 5) if rajta else (3 if fposmod(t * 0.7 + p.x * 0.13, 1.0) < 0.16 else 2) + (1 if fo else 0)
	var sz := Color("ffd27a") if fo else Color.WHITE
	var s := Color(0.04, 0.05, 0.12, 0.5 * a)
	n.draw_rect(Rect2(p - Vector2(2, 1), Vector2(5, 3)), s)      # vékony árnyék, hogy fehér papíron is látsszon
	n.draw_rect(Rect2(p - Vector2(1, 2), Vector2(3, 5)), s)
	for i in range(1, l + 1):
		var c := Color(sz, a * (1.0 - 0.75 * float(i - 1) / l))
		for d in [Vector2(i, 0), Vector2(-i, 0), Vector2(0, i), Vector2(0, -i)]:
			n.draw_rect(Rect2(p + d, Vector2.ONE), c)
	if rajta or fo:
		for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			n.draw_rect(Rect2(p + d, Vector2.ONE), Color(sz, 0.7 * a))
	n.draw_rect(Rect2(p, Vector2.ONE), Color(1, 1, 1, a))
