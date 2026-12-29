class_name Kozeli
extends Node2D
# Közeli képek a nyaralóban: fogszabályzótok, tusfürdők, kirakó, szám alapján kifestő, és a választás (póni, fogat vagy marad).
# Mindegyik játszható egérrel, billentyűvel és karral. „megse” (Backspace, B) és a kép melletti kattintás: leteszi.

signal kesz(eredmeny)
var _nyomva := Vector2.ZERO  # hol nyomta le az egeret
const KEP := preload("res://art/fejezet2/nyaralo_targyak.png")
const LOVAS := preload("res://art/fejezet2/lovas_kepek.png")
var mod := "tok"
var mennyi := 4              # kirakó: hány darab hiányzik
var j: Jelenet
var _a := 0.0
var _t := 0.0
var _sel := 0
var _rag := false            # fut egy mozdulat
var _db := 0
var _szem: Array = []        # csillám, illat: [{p, v, c, el, cel}]

static func nyit(jel: Jelenet, m: String, db := 4) -> Variant:
	var n := Kozeli.new()
	n.j = jel
	n.mod = m
	n.mennyi = db
	jel.ui.add_child(n)
	var e = await n.kesz
	var tw := n.create_tween()
	tw.tween_property(n, "_a", 0.0, 0.28)
	await tw.finished
	n.queue_free()
	return e

func _ready() -> void:
	z_index = 5
	create_tween().tween_property(self, "_a", 1.0, 0.3)
	match mod:
		"tok":
			for i in 70:
				_szem.append({"p": Vector2(randf_range(-78, 78), randf_range(-24, 34)), "f": randf() * TAU})
		"kirako": _kirako_epit()
		"kifesto": _kifesto_epit()
	j.sugo({"tok": "sug_tok", "tus": "sug_tus", "kirako": "sug_kirako", "kifesto": "sug_kifesto", "valaszt": "sug_valaszt"}[mod])

func _vege(e = null) -> void:
	if _rag and mod != "tok":
		return
	_rag = true
	j.sugo("")
	kesz.emit(e)

func _unhandled_input(e: InputEvent) -> void:
	if _a < 0.9 or _rag:
		return
	if e is InputEventMouseMotion:
		var rajta := _eger(e.position)
		if rajta and mod == "kifesto" and Beall.eger and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):      # lenyomva végighúzva is fest
			_kifesto_ok()
		return
	if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT and mod == "kirako":
		if _fogott >= 0 and e.position.distance_to(_nyomva) > 14.0:      # húzva is lerakható
			_eger(e.position)
			_kirako_ok(true)
		return
	var ok := e.is_action_pressed("ok")
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_nyomva = e.position
		if not _eger(e.position):
			if mod != "valaszt":
				_vege()
			get_viewport().set_input_as_handled()
			return
		ok = true
	var x := int(e.is_action_pressed("jobbra")) - int(e.is_action_pressed("balra"))
	var y := int(e.is_action_pressed("le")) - int(e.is_action_pressed("fel"))
	if x != 0 or y != 0:
		_lep(x, y)
	elif ok:
		_ok()
	elif e.is_action_pressed("megse") and mod != "valaszt":
		_vege()
	else:
		return
	get_viewport().set_input_as_handled()

func _eger(p: Vector2) -> bool:
	match mod:
		"tok":
			_dol = clampf((p.x - 240.0) / 100.0, -1.0, 1.0)
			return Rect2(130, 60, 220, 160).has_point(p)
		"tus":
			for i in 3:
				if Rect2(136 + i * 76, 80, 60, 140).has_point(p):
					_sel = i
					return true
		"valaszt":
			for i in 3:
				if Rect2(16 + i * 152, 72, 144, 120).has_point(p):
					_sel = i
					return true
		"kirako":
			for i in _maradt.size():
				if _talca(i).has_point(p) and _fogott < 0:
					_sel = i
					return true
			if _fogott >= 0:      # a kézben lévő darab az egeret követi; csak üres helyre kínálja magát, a sajátja messzebbről is húzza
				_egerhol = p
				var jo := Vector2i(_fogott % 4, _fogott / 4)
				var d := 999.0
				for i in _maradt:
					var c := Vector2i(i % 4, i / 4)
					var t := p.distance_to(TABLA.position + Vector2(c) * 44.0 + Vector2(22, 22)) - (20.0 if c == jo else 0.0)
					if t < d:
						d = t
						_cel = c
				return Rect2(60, 10, 410, 250).has_point(p)
			return Rect2(110, 20, 360, 230).has_point(p)
		"kifesto":
			var q := Vector2i(((p - LAP.position) / 1.5).floor())
			if LAP.has_point(p):
				var k: int = _ter_kep[q.y * 176 + q.x]
				if k >= 0:
					_sel = k
				return true
	return false

func _lep(x: int, y: int) -> void:
	match mod:
		"tok": _dol = clampf(_dol + x * 0.35, -1.0, 1.0)
		"tus", "valaszt": _sel = posmod(_sel + x, 3)
		"kirako":
			if _fogott < 0:
				_sel = posmod(_sel + x + y, maxi(1, _maradt.size()))
			else:
				_cel = _kov_ures(_cel, Vector2(x, y))
		"kifesto":
			_kov_folt(Vector2(x, y))

func _ok() -> void:
	match mod:
		"tok": _tok_ok()
		"tus": _tus_ok()
		"valaszt":
			Beall.hang("kattan", -8.0)
			_vege(["poni", "fogat", "marad"][_sel])
		"kirako": _kirako_ok()
		"kifesto": _kifesto_ok()

func _process(dt: float) -> void:
	_t += dt
	if mod == "tus":
		for s in _szem:
			s.el += dt
			var cel: Vector2 = s.cel
			if s.el < 3.2:
				s.p = (s.p as Vector2).lerp(cel, minf(1.0, dt * 2.6)) + Vector2(sin(_t * 3.0 + s.f), cos(_t * 2.0 + s.f)) * 0.25
			else:
				s.p += Vector2(sin(_t + s.f) * 8.0, -22.0) * dt
		_szem = _szem.filter(func(s): return s.el < 5.0)
	elif mod == "kirako" and _fogott >= 0 and not _rag:
		_hol = _hol.lerp(_egerhol - Vector2(34, 38) if Beall.eger else _helye(_cel) + Vector2(4, -8), 1.0 - exp(-dt * 20.0))
	elif mod == "kifesto":
		_fest(dt)
	queue_redraw()

func _draw() -> void:
	modulate.a = _a
	draw_rect(Rect2(0, 0, 480, 270), Color(0.05, 0.035, 0.07, 0.86 if mod in ["tok", "tus", "valaszt"] else 1.0))
	match mod:
		"tok": _tok_rajz()
		"tus": _tus_rajz()
		"valaszt": _valaszt_rajz()
		"kirako": _kirako_rajz()
		"kifesto": _kifesto_rajz()

# --- fogszabályzótok: rózsaszín, csillámos; oldalra döntve végigfut rajta a fény, pattanva nyílik ---
var _dol := 0.0
var _nyitva := false
var _ugrik := 0.0
func _tok_ok() -> void:
	_db += 1
	_nyitva = not _nyitva
	Beall.hang("kattan", 0.0, 1.3 if _nyitva else 0.9)
	_ugrik = 1.0
	create_tween().tween_property(self, "_ugrik", 0.0, 0.35).set_trans(Tween.TRANS_BOUNCE)
	if _db >= 4:
		_rag = true
		await j.var_(0.9)
		_vege()

func _tok_rajz() -> void:
	var o := Vector2(136, 66 - _ugrik * 7.0).round()
	for y in 14:
		draw_rect(Rect2(o.x + 8 + absf(y - 6) * 5, 172 + y + (22 if _nyitva else 0), 192 - absf(y - 6) * 10, 1), Color(0, 0, 0, 0.3))
	if _nyitva:
		draw_texture_rect_region(KEP, Rect2(o + Vector2(0, -6), Vector2(208, 147)), Rect2(242, 0, 208, 147))
	else:
		draw_texture_rect_region(KEP, Rect2(o, Vector2(208, 126)), Rect2(0, 0, 208, 126))
	for s in _szem:      # csillám: mindegyik a maga szögénél villan
		var f := sin(s.f + _dol * 5.0 + _t * 0.35)
		if f < 0.55:
			continue
		var p: Vector2 = o + Vector2(104, 52) + (Vector2(s.p.x * 0.9, s.p.y * 0.8 - 14.0) if _nyitva else s.p)
		draw_rect(Rect2(p.round(), Vector2.ONE), Color("fffbe6"))
		if f > 0.95:
			for d in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
				draw_rect(Rect2(p.round() + d, Vector2.ONE), Color("ffb49e"))

# --- tusfürdők: a kupak pattan, az illatból alak lesz ---
const ILLAT := [["7a8c5a", "56744c", "fff0c0"], ["6cbcb8", "4aa4aa", "c8dad2"], ["fffbe6", "d8c596", "b2b2bc"]]
var _kupak := [0.0, 0.0, 0.0]
var _volt := {}
func _tus_ok() -> void:
	_rag = true
	_volt[_sel] = true
	var i := _sel
	Beall.hang("kattan", -4.0, 1.5)
	var tw := create_tween()
	tw.tween_method(func(v: float): _kupak[i] = v, 0.0, 1.0, 0.18)
	await tw.finished
	Beall.hang("eso", -20.0, 0.7)
	for n in 150:
		_szem.append({"p": Vector2(163 + i * 76, 96) + Vector2(randf_range(-6, 6), randf_range(-8, 4)), "f": randf() * TAU, "el": randf_range(-0.7, 0.0), "cel": _alak(i, n / 150.0), "c": Color(ILLAT[i].pick_random())})
	await j.var_(3.4)
	tw = create_tween()
	tw.tween_method(func(v: float): _kupak[i] = v, 1.0, 0.0, 0.25)
	await tw.finished
	Beall.hang("kattan", -12.0, 1.1)
	_rag = false
	if _volt.size() == 3:
		_vege()

# alma; hullám; a pézsma egy bő pólóé
func _alak(i: int, q: float) -> Vector2:
	var k := Vector2(163 + i * 76, 48)
	if i == 0:
		if q > 0.86:
			return k + Vector2(2 + (q - 0.86) * 60.0, -20 - (q - 0.86) * 50.0)
		var f := q / 0.86 * TAU
		var r := 19.0 - 5.0 * maxf(0.0, -sin(f)) * (1.0 - absf(cos(f)))
		return k + Vector2(cos(f) * r, sin(f) * 17.0) * (1.0 if randf() < 0.6 else randf_range(0.2, 1.0))
	if i == 1:
		var sor := int(q * 3.0)
		var x := fposmod(q * 3.0, 1.0) * 84.0 - 42.0
		return k + Vector2(x, sin(x * 0.19 + sor) * 6.0 + sor * 12.0 - 12.0)
	var f2 := [Vector2(-8, -20), Vector2(8, -20), Vector2(26, -8), Vector2(20, 2), Vector2(14, -2), Vector2(16, 26), Vector2(-16, 26), Vector2(-14, -2), Vector2(-20, 2), Vector2(-26, -8), Vector2(-8, -20)]
	var u := q * 10.0
	var n := mini(9, int(u))
	return k + (f2[n] as Vector2).lerp(f2[n + 1], u - n)

func _tus_rajz() -> void:
	draw_rect(Rect2(110, 212, 260, 5), Color("a46c3e"))
	draw_rect(Rect2(110, 217, 260, 3), Color("4a2e1e"))
	for i in 3:
		var x := 136 + i * 76
		var emel := 3.0 if i == _sel else 0.0
		draw_texture_rect_region(KEP, Rect2(x, 116 - emel, 54, 96), Rect2(i * 60, 174, 54, 96))
		draw_texture_rect_region(KEP, Rect2(x + _kupak[i] * 13.0, roundf(98 - emel - _kupak[i] * 12.0), 54, 18), Rect2(i * 60, 156, 54, 18))
		if i == _sel and not _rag:
			Jelzo.pont(self, Vector2(x + 27, 92), true, 1.0, _t)
	for s in _szem:
		if s.el > 0.0:
			var a := 1.0 - smoothstep(3.6, 5.0, float(s.el))
			draw_rect(Rect2((s.p as Vector2).round(), Vector2(1 + int(s.f > 4.0), 1)), Color(s.c, a))

# --- a választás: három kép, szöveg nélkül ---
const PONI := preload("res://art/fejezet2/poni.png")
const PUSZTA := preload("res://art/fejezet2/puszta.png")
func _valaszt_rajz() -> void:
	for i in 3:
		var r := Rect2(16 + i * 152, 74 - (4 if i == _sel else 0), 144, 116)
		draw_rect(r.grow(4), Color("fffbe6"))
		draw_rect(Rect2(r.position + Vector2(-4, r.size.y + 2), Vector2(152, 2)), Color("d8c596"))
		if i < 2:
			draw_texture_rect_region(PUSZTA, r, Rect2(260, 60, 144, 116))
		else:
			draw_texture_rect_region(LOVAS, r, Rect2(16, 8, 144, 116))
		var faz := _t * 1.35 if i == _sel else 0.25
		if i == 0:
			draw_texture_rect_region(PONI, Rect2(r.position + Vector2(17, 16), Vector2(110, 100)), Puszta.lo_kep(faz))
		elif i == 1:
			draw_texture_rect_region(PUSZTA, Rect2(r.position + Vector2(0, 48), Vector2(82, 62)), Rect2(322, 454, 82, 62))
			for w in [18, 64]:
				Puszta.kerek(self, r.position + Vector2(w, 104), 9.0, _t * (7.0 if i == _sel else 0.0))
			draw_texture_rect_region(PONI, Rect2(r.position + Vector2(66, 32), Vector2(78, 84)), Rect2(Puszta.lo_kep(faz, true).position + Vector2(30, 10), Vector2(78, 84)))
		if i != _sel:
			draw_rect(r.grow(4), Color(0.05, 0.035, 0.07, 0.42))
		else:
			Jelzo.pont(self, Vector2(r.get_center().x, r.position.y - 12), true, 1.0, _t)

# --- kirakó: három vadló a lila mezőn, 4 × 3 darab ---
const TABLA := Rect2(152, 30, 176, 132)
var _darab: Array = []       # 12 ImageTexture, 68 × 68, a szélükön fülekkel
var _maradt: Array = []      # ami még a tálcán van
var _fogott := -1
var _cel := Vector2i.ZERO
var _melle := 0
var _hol := Vector2.ZERO     # a kézben lévő darab
func _kirako_epit() -> void:
	var kep := LOVAS.get_image()
	if kep.is_compressed():
		kep.decompress()
	for i in 12:
		_darab.append(Image.create(68, 68, false, Image.FORMAT_RGBA8))
	for y in 132:
		for x in 176:
			var c := Vector2i(x / 44, y / 44)
			var g := c
			# fülek: a darabhatár közepén kis kör lóg át a szomszédba
			for h in [[Vector2i(roundi(x / 44.0), c.y), true], [Vector2i(c.x, roundi(y / 44.0)), false]]:
				var v: Vector2i = h[0]
				var fugg: bool = h[1]
				if (fugg and (v.x < 1 or v.x > 3)) or (not fugg and (v.y < 1 or v.y > 2)):
					continue
				var ir := 1 if (v.x * 3 + v.y * 5 + int(fugg)) % 2 == 0 else -1
				var m := Vector2(v.x * 44 + ir * 5, v.y * 44 + 22) if fugg else Vector2(v.x * 44 + 22, v.y * 44 + ir * 5)
				if Vector2(x + 0.5, y + 0.5).distance_to(m) < 6.6:
					var e := Vector2i(1, 0) if fugg else Vector2i(0, 1)
					g = v - e if ir > 0 else v
			var o := g * 44 - Vector2i(12, 12)
			(_darab[g.y * 4 + g.x] as Image).set_pixel(x - o.x, y - o.y, kep.get_pixel(x, y))
	for i in 12:
		var d: Image = _darab[i]
		var k: Image = d.duplicate()
		for y in 68:
			for x in 68:
				if d.get_pixel(x, y).a < 0.5:
					continue
				if y == 0 or x == 0 or d.get_pixel(x, y - 1).a < 0.5 or d.get_pixel(x - 1, y).a < 0.5:
					k.set_pixel(x, y, d.get_pixel(x, y).lightened(0.3))
				elif y == 67 or x == 67 or d.get_pixel(x, y + 1).a < 0.5 or d.get_pixel(x + 1, y).a < 0.5:
					k.set_pixel(x, y, d.get_pixel(x, y).darkened(0.35))
		_darab[i] = ImageTexture.create_from_image(k)
	_maradt = (j.get_meta("kirako_maradt", []) as Array).duplicate()      # ahol abbahagyta, onnan folytatja
	if _maradt.is_empty():
		_maradt = [6, 1, 9, 4, 7, 2].slice(0, mennyi)

func _talca(i: int) -> Rect2:
	return Rect2(240 - _maradt.size() * 36 + i * 72, 180, 68, 68)

func _helye(c: Vector2i) -> Vector2:
	return TABLA.position + Vector2(c) * 44.0 - Vector2(12, 12)

# a nyilak csak az üres helyek közt lépnek: arra a legközelebbi, amerre mutatnak
var _egerhol := Vector2(-1, -1)
func _kov_ures(c: Vector2i, ir: Vector2) -> Vector2i:
	var jo := c
	var d := 999.0
	for kor in 2:
		for i in _maradt:
			var q := Vector2i(i % 4, i / 4)
			var v := Vector2(q - c)
			if kor == 1:      # arra már nincs: körbeér
				v += ir * 4.0
			if q == c or v.dot(ir) <= 0.0:
				continue
			var t := v.dot(ir) + absf(v.cross(ir)) * 1.6
			if t < d:
				d = t
				jo = q
		if jo != c:
			break
	return jo

func _kirako_ok(huzva := false) -> void:
	if _maradt.is_empty():
		_vege("kesz")
		return
	if _fogott < 0:
		_fogott = _maradt[_sel]
		_hol = _talca(_sel).position
		_egerhol = _hol + Vector2(34, 34)
		if not Beall.eger:      # a legközelebbi üres hely fölé viszi
			var d := 999.0
			for i in _maradt:
				var t := _hol.distance_to(_helye(Vector2i(i % 4, i / 4)))
				if t < d:
					d = t
					_cel = Vector2i(i % 4, i / 4)
		Beall.hang("betu", -8.0, 0.7)
		return
	_rag = true
	if _cel.y * 4 + _cel.x != _fogott:
		_melle += 1
		if _melle >= 2:      # másodszorra magától a helyére talál
			_cel = Vector2i(_fogott % 4, _fogott / 4)
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(self, "_hol", _helye(_cel), 0.22)
	await tw.finished
	if _cel.y * 4 + _cel.x == _fogott:
		Beall.hang("kattan", -2.0, 1.2)
		_maradt.erase(_fogott)
		j.set_meta("kirako_maradt", _maradt.duplicate())
		j.set_meta("kirako_volt", true)
		_melle = 0
		_fogott = -1
		_sel = 0
		if _maradt.is_empty():
			await _szel_rajta()
			_rag = false
			_vege("kesz")
			return
	else:      # nem illik: visszacsúszik
		Beall.hang("betu", -4.0, 0.5)
		for x in [3, -3, 2, 0]:
			_hol.x += x
			await j.var_(0.05)
		tw = create_tween()
		if huzva:      # elengedte: a darab visszamegy a tálcára
			tw.tween_property(self, "_hol", _talca(_maradt.find(_fogott)).position, 0.2).set_trans(Tween.TRANS_SINE)
			await tw.finished
			_fogott = -1
		else:
			tw.tween_property(self, "_hol", _helye(_cel) + Vector2(0, 14), 0.15)
			await tw.finished
	_rag = false

# kész a kép: átfut rajta a szél, a lila mező hullámzik
var _szel := -1.0
func _szel_rajta() -> void:
	await j.var_(0.4)
	Beall.hang("eso", -14.0, 0.5)
	_szel = 0.0
	var tw := create_tween()
	tw.tween_property(self, "_szel", 1.0, 2.6)
	await tw.finished
	_szel = -1.0
	await j.var_(0.5)

func _abrosz() -> void:
	for y in 9:
		for x in 16:
			draw_rect(Rect2(x * 30, y * 30, 30, 30), Color("4aa4aa") if (x + y) % 2 else Color("d9e2d2"))
	for x in 16:
		draw_rect(Rect2(x * 30, 0, 1, 270), Color("358a98", 0.25))
	draw_rect(Rect2(0, 0, 480, 270), Color(0.42, 0.24, 0.3, 0.32))

func _kirako_rajz() -> void:
	_abrosz()
	draw_rect(Rect2(TABLA.position + Vector2(3, 4), TABLA.size), Color(0.1, 0.1, 0.2, 0.35))
	draw_rect(TABLA.grow(3), Color("b8a172"))
	draw_rect(TABLA, Color("9c8962"))
	if _szel >= 0.0:
		for y in 132:
			var e := 0.0
			if y > 64:
				e = roundf(sin(y * 0.35 - _szel * 26.0) * 2.0 * sin(_szel * PI))
			draw_texture_rect_region(LOVAS, Rect2(TABLA.position.x, TABLA.position.y + y, 176, 1), Rect2(clampf(e, 0.0, 3.0), y, 176 - 3, 1))
		return
	for i in 12:
		if i not in _maradt:
			draw_texture(_darab[i], _helye(Vector2i(i % 4, i / 4)))
	for i in _maradt.size():
		if _maradt[i] == _fogott:
			continue
		var r := _talca(i)
		var emel := Vector2(0, -3) if i == _sel and _fogott < 0 else Vector2.ZERO
		draw_texture(_darab[_maradt[i]], r.position + Vector2(2, 3), Color(0.1, 0.08, 0.18, 0.4))
		draw_texture(_darab[_maradt[i]], r.position + emel)
		if emel != Vector2.ZERO:
			Jelzo.pont(self, r.get_center() + Vector2(0, -30), true, 1.0, _t)
	if _fogott >= 0:
		var c := TABLA.position + Vector2(_cel) * 44.0
		if _cel.y * 4 + _cel.x in _maradt:
			draw_rect(Rect2(c + Vector2(1, 1), Vector2(42, 42)), Color(1, 1, 1, 0.26))
		var p := _hol
		draw_texture(_darab[_fogott], p + Vector2(4, 6), Color(0.1, 0.08, 0.18, 0.4))
		draw_texture(_darab[_fogott], p)

# --- szám alapján kifestő: gémeskút, ló; a foltokat a képből olvassa ki ---
const LAP := Rect2(108, 26, 264, 198)
var _terek: Array = []       # [{c, sz, px: PackedInt32Array, kozep, kesz}]
var _ter_kep := PackedInt32Array()
var _lap: Image
var _lap_tex: ImageTexture
var _futnak: Array = []      # amit éppen fest: [{ter, i}]
var _jel: ImageTexture       # a kijelölt szám foltjai, halványan a saját színükkel
var _jel_sz := -1
func _kifesto_epit() -> void:
	var k := LOVAS.get_image()
	if k.is_compressed():
		k.decompress()
	k = k.get_region(Rect2i(176, 0, 176, 132))
	_ter_kep.resize(176 * 132)
	_ter_kep.fill(-2)
	var szinek: Array = []
	for i in 176 * 132:
		if _ter_kep[i] != -2:
			continue
		var c := k.get_pixel(i % 176, i / 176)
		var px := PackedInt32Array([i])
		_ter_kep[i] = -1
		var n := 0
		while n < px.size():
			var q := px[n]
			n += 1
			for d in [1, -1, 176, -176]:
				var r: int = q + d
				if r < 0 or r >= 176 * 132 or (absi(d) == 1 and r / 176 != q / 176) or _ter_kep[r] != -2:
					continue
				if k.get_pixel(r % 176, r / 176).is_equal_approx(c):
					_ter_kep[r] = -1
					px.append(r)
		if px.size() < 60:
			continue
		if c not in szinek:
			szinek.append(c)
		for q in px:
			_ter_kep[q] = _terek.size()
		_terek.append({"c": c, "sz": szinek.find(c) + 1, "px": px, "kozep": Vector2.ZERO, "kesz": false})
	for i in _terek.size():      # a szám oda kerül, ahol a folt a legszélesebb
		var jo := -1
		for n in range(0, _terek[i].px.size(), 7):
			var q: int = _terek[i].px[n]
			var v := Vector2i(q % 176, q / 176)
			var m := 0
			while m < 24 and _ez(v + Vector2i(m, 0), i) and _ez(v - Vector2i(m, 0), i) and _ez(v + Vector2i(0, m), i) and _ez(v - Vector2i(0, m), i):
				m += 1
			if m > jo:
				jo = m
				_terek[i].kozep = Vector2(v)
	_lap = Image.create(176, 132, false, Image.FORMAT_RGBA8)
	for i in 176 * 132:
		var sz := _hatar(i)
		_lap.set_pixel(i % 176, i / 176, Color("8fa3b4") if sz else Color("f2ecdc"))
	for t in _terek:      # amit már kifestett, az úgy marad
		if t.sz in j.get_meta("kifesto_szamok", []):
			t.kesz = true
			for q in t.px:
				_lap.set_pixel(q % 176, q / 176, t.c)
	if _terek[_sel].kesz:
		_kov_folt(Vector2.ZERO)
	_lap_tex = ImageTexture.create_from_image(_lap)

func _ez(v: Vector2i, i: int) -> bool:
	return v.x >= 0 and v.y >= 0 and v.x < 176 and v.y < 132 and _ter_kep[v.y * 176 + v.x] == i

func _hatar(i: int) -> bool:
	return (i % 176 < 175 and _ter_kep[i + 1] != _ter_kep[i]) or (i + 176 < 176 * 132 and _ter_kep[i + 176] != _ter_kep[i])

# Egy szám egy ecsetszín: egy gombnyomásra minden azonos számú folt kifestődik (Virág, 2026-12-28: „legyen elérhetőbb”).
func _kifesto_ok() -> void:
	if _terek[_sel].kesz:
		return
	var n := 0
	for i in _terek.size():
		var t: Dictionary = _terek[i]
		if t.kesz or t.sz != _terek[_sel].sz:
			continue
		t.kesz = true
		# az ecset a folt közepéről indul, vízszintes vonásokkal
		var kp: Vector2 = t.kozep
		var px: Array = Array(t.px)
		px.sort_custom(func(a: int, b: int): return absf(a / 176 - kp.y) * 3.0 + absf(a % 176 - kp.x) * 0.35 + (a * 37 % 13) < absf(b / 176 - kp.y) * 3.0 + absf(b % 176 - kp.x) * 0.35 + (b * 37 % 13))
		t.px = PackedInt32Array(px)
		_futnak.append({"ter": i, "i": -n * 200})
		n += 1
	var kesz_sz: Array = j.get_meta("kifesto_szamok", [])
	kesz_sz.append(_terek[_sel].sz)
	j.set_meta("kifesto_szamok", kesz_sz)
	if kesz_sz.size() >= 3:      # nem kell az egészet befejezni
		j.set_meta("kifesto_volt", true)
	Beall.hang("eso", -20.0, 1.9)
	if not Beall.eger:
		_kov_folt(Vector2.ZERO)

# a legközelebbi üres folt arra, amerre a nyíl mutat; iránytalanul a legközelebbi
func _kov_folt(ir: Vector2) -> void:
	var itt: Vector2 = _terek[_sel].kozep
	for kor in 2:
		var d := 9999.0
		var jo := -1
		for i in _terek.size():
			if _terek[i].kesz or i == _sel:
				continue
			var v: Vector2 = _terek[i].kozep - itt
			if kor == 1:
				v += ir * 176.0
			if ir != Vector2.ZERO and v.dot(ir) <= 0.0:
				continue
			var t := v.length() if ir == Vector2.ZERO else v.dot(ir) + absf(v.cross(ir)) * 1.8
			if t < d:
				d = t
				jo = i
		if jo >= 0:
			_sel = jo
			return

func _jelol() -> void:
	var sz: int = 0 if _terek[_sel].kesz else _terek[_sel].sz
	if sz == _jel_sz:
		return
	_jel_sz = sz
	var k := Image.create(176, 132, false, Image.FORMAT_RGBA8)
	if sz > 0:
		for t in _terek:
			if t.sz == sz:
				for q in t.px:
					k.set_pixel(q % 176, q / 176, Color(t.c, 0.38))
	_jel = ImageTexture.create_from_image(k)

func _fest(dt: float) -> void:
	_jelol()
	if _futnak.is_empty():
		return
	for f in _futnak:
		var t: Dictionary = _terek[f.ter]
		var cel := mini(t.px.size(), int(f.i) + maxi(14, int(t.px.size() * dt * 1.9)))
		for n in range(maxi(0, f.i), cel):
			var q: int = t.px[n]
			var c: Color = t.c
			_lap.set_pixel(q % 176, q / 176, c.darkened(0.07) if (q / 176) % 5 == 0 and (q * 13 % 17) < 9 else c)
		f.i = cel
	_lap_tex.update(_lap)
	_futnak = _futnak.filter(func(f): return f.i < _terek[f.ter].px.size())
	if _futnak.is_empty() and _terek.all(func(x): return x.kesz):
		_rag = true
		await j.var_(1.4)
		_rag = false
		_vege("kesz")

func _kifesto_rajz() -> void:
	_abrosz()
	draw_rect(Rect2(LAP.position + Vector2(3, 5), LAP.size).grow(6), Color(0.1, 0.1, 0.2, 0.35))
	draw_rect(LAP.grow(6), Color("f2ecdc"))
	draw_texture_rect(_lap_tex, LAP, false)
	if _jel:
		draw_texture_rect(_jel, LAP, false)
	for i in _terek.size():
		if _terek[i].kesz:
			continue
		var s := str(_terek[i].sz)
		var p: Vector2 = LAP.position + _terek[i].kozep * 1.5 - Vector2(Iras.szeles(s) / 2.0, 4)
		Iras.rajzol(self, s, p.round(), Color("1d1922") if _terek[i].sz == _jel_sz else Color("6c7f92"))
		if i == _sel and not _rag:
			Jelzo.pont(self, p + Vector2(Iras.szeles(s) / 2.0, -6), true, 1.0, _t)
	# az ecset a soron lévő színnel
	var c: Color = _terek[_sel].c
	var e: Vector2 = LAP.position + _terek[_sel].kozep * 1.5 + Vector2(8, 6)
	if Beall.eger:
		e = get_viewport().get_mouse_position()
	elif not _futnak.is_empty():
		var f: Dictionary = _futnak[0]
		var q: int = _terek[f.ter].px[clampi(f.i, 0, _terek[f.ter].px.size() - 1)]
		e = LAP.position + Vector2(q % 176, q / 176) * 1.5
		c = _terek[f.ter].c
	_ecset = _ecset.lerp(e, 1.0 - exp(-get_process_delta_time() * 24.0))
	var v := _ecset.round()
	Kocka.sokszog(self, PackedVector2Array([v, v + Vector2(10, 5), v + Vector2(7, 9)]), c)
	Kocka.sokszog(self, PackedVector2Array([v + Vector2(10, 5), v + Vector2(17, 10), v + Vector2(13, 14), v + Vector2(7, 9)]), Color("b2b2bc"))
	Kocka.sokszog(self, PackedVector2Array([v + Vector2(17, 10), v + Vector2(62, 47), v + Vector2(59, 50), v + Vector2(13, 14)]), Color("c23446"))
var _ecset := Vector2(300, 200)

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if _a < 0.9 or _rag:
		return true
	if mod == "valaszt":
		_ok()
	else:
		_vege()
	return true
