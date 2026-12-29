class_name Akado
extends Node2D
# Elakadó mondat (Virág, 2026-12-25: „nehéz legyen összerakni, és ne legyen jó válasz”).
# Ugyanúgy két félből áll, mint a Mondat, de a cetlikről peregnek a betűk: arról gyorsabban, amelyiken éppen rajta van.
# Ha a cetli több változatból áll (a szövegben | választja el őket), nem betűk hullanak: minél tovább vár, annál hibásabb a nyelvtana.
# Ami kihullott, azt ki sem tudja mondani: a mondat azokkal a betűkkel hangzik el, amik megmaradtak.

signal _vege
var j: Jelenet
var bluem: Node2D
var hossz := 16.0
var rag := 1.0             # betű másodpercenként, cetlinként
var kozbe: Array = []      # [[mp, Callable], …]: közben beszélnek hozzá
var _lapok := [[], []]     # [{s, meg: PackedByteArray, y, v, esik}]
var _fok := 0
var _eleje := -1
var _veg := -1
var sel := 0
var _t := 0.0
var _ido := 0.0
var _be := 0.0
var _hull: Array = []
var _rect: Array = []
var _kesz := false

# Visszaadja: [melyik kezdés, melyik befejezés (-1: nincs), ami a mondatból megmaradt]
static func fut(jel: Jelenet, bl: Node2D, elejek: Array, vegek: Array, opt := {}) -> Array:
	var m := Akado.new()
	m.j = jel
	m.bluem = bl
	m.hossz = opt.get("hossz", 16.0)
	m.rag = opt.get("rag", 1.0)
	if Beall.var_all:      # akinek egyszer egyedül is sikerült (homokvár), az nyugodtabban keresi a szavakat
		m.hossz *= 1.4
		m.rag *= 0.55
	m.kozbe = opt.get("kozbe", []).duplicate()
	for q in 2:
		for k in [elejek, vegek][q]:
			var valt := Beall.t(k).split("|")
			var fok := mini(int(opt.get("hiba", 0)), valt.size() - 1)
			var s := valt[fok]
			var meg := PackedByteArray()
			meg.resize(s.length())
			meg.fill(1)
			for i in s.length():
				if randf() < float(opt.get("hianyzik", 0.0)):
					meg[i] = 0
			m._lapok[q].append({"s": s, "valt": valt, "fok": fok, "meg": meg, "y": 0.0, "v": 0.0, "esik": false, "tar": randf_range(-1.6, -0.6)})
	jel.ui.add_child(m)
	jel.bemenet = m._bem
	await m._vege
	jel.bemenet = Callable()
	var ki := [m._eleje, m._veg, m._mondat()]
	m.queue_free()
	return ki

static func _maradek(l: Dictionary) -> String:
	var r := ""
	for i in (l.s as String).length():
		r += l.s[i] if l.meg[i] or l.s[i] in " .,?!" else " "
	return r

# idegen beszéd, ahogy Bluemhez elér: szavak hiányoznak belőle
static func foszlany(s: String, mennyi: float) -> String:
	var r := ""
	for sz in s.split(" "):
		r += ("…" if randf() < mennyi else sz) + " "
	while "… …" in r:
		r = r.replace("… …", "…")
	return r.strip_edges()

func _mondat() -> String:
	if _eleje < 0:
		return "…"
	var s := _maradek(_lapok[0][_eleje])
	if _veg >= 0:
		s += " " + _maradek(_lapok[1][_veg])
	while "   " in s:
		s = s.replace("   ", "  ")
	s = s.strip_edges()
	return "…" if s.length() < 2 else s

func _process(dt: float) -> void:
	if _kesz:
		return
	_t += dt
	_ido += dt
	_be = minf(1.0, _be + dt * 4.0)
	while not kozbe.is_empty() and _ido > float(kozbe[0][0]):
		var k: Array = kozbe.pop_front()
		(k[1] as Callable).call()
	for q in 2:
		if q > _fok:
			continue
		for i in _lapok[q].size():
			var l: Dictionary = _lapok[q][i]
			if q < _fok and i != _eleje:
				continue
			if l.esik:
				l.v += 260.0 * dt
				l.y += l.v * dt
				continue
			l.tar += dt * rag * (2.1 if q == _fok and i == sel else 0.4)
			if l.tar >= 1.0:
				l.tar -= 1.0
				_kihull(q, i)
	for h in _hull:
		h.v.y += 150.0 * dt
		h.p += h.v * dt
	_hull = _hull.filter(func(h): return h.p.y < 280.0)
	if _ido > hossz:
		_zar()
	queue_redraw()

func _kihull(q: int, i: int) -> void:
	var l: Dictionary = _lapok[q][i]
	if l.valt.size() > 1:
		if l.fok < l.valt.size() - 1:
			l.fok += 1
			l.s = l.valt[l.fok]
			l.meg = PackedByteArray()
			l.meg.resize((l.s as String).length())
			l.meg.fill(1)
			Beall.hang("betu", -20.0, 0.6)
		return
	var van: Array = []
	for n in (l.s as String).length():
		if l.meg[n] and l.s[n] != " ":
			van.append(n)
	if van.size() <= 2:      # ami már csak két betű, az az egész cetlivel együtt lepereg
		if q == _fok:
			l.esik = true
			if i == sel:
				_leptet(1)
		return
	var n: int = van.pick_random()
	l.meg[n] = 0
	Beall.hang("betu", -26.0, randf_range(0.5, 0.7))
	if q == _fok and i < _rect.size():
		_hull.append({"c": l.s[n], "p": _rect[i].position + Vector2(4 + Iras.szeles((l.s as String).left(n)), 3), "v": Vector2(randf_range(-9, 9), randf_range(-18, 4))})

func _zar() -> void:
	if _kesz:
		return
	_kesz = true
	_vege.emit()

func _leptet(d: int) -> void:
	var l: Array = _lapok[_fok]
	for i in l.size():
		sel = posmod(sel + d, l.size())
		if not l[sel].esik:
			return
	_zar()      # minden cetli lehullott

func _valaszt() -> void:
	if _lapok[_fok][sel].esik:
		return
	Beall.hang("betu", -10.0, 1.1 - 0.3 * _fok)
	if _fok == 0:
		_eleje = sel
		_fok = 1
		sel = 0
		_be = 0.0
	else:
		_veg = sel
		_zar()

func _bem(e: InputEvent) -> void:
	if _kesz:
		return
	if e.is_action_pressed("fel") or e.is_action_pressed("balra"):
		_leptet(-1)
	elif e.is_action_pressed("le") or e.is_action_pressed("jobbra"):
		_leptet(1)
	elif e.is_action_pressed("ok"):
		_valaszt()
	elif e is InputEventMouse:
		for i in _rect.size():
			if _rect[i].grow(2).has_point(e.position) and not _lapok[_fok][i].esik:
				sel = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_valaszt()
				return

func _cetli(l: Dictionary, p: Vector2, kijel: bool, a: float) -> Rect2:
	var s: String = l.s
	var r := Rect2(p.round(), Vector2(Iras.szeles(s) + 8, 13))
	Szocetli.rajzol(self, r, "", a, Color("fffaf0") if kijel else Mondat.PAPIR)
	for i in s.length():
		if l.meg[i]:
			Iras.rajzol(self, s[i], r.position + Vector2(4 + Iras.szeles(s.left(i)) + (1 if i > 0 else 0), 3), Color(Mondat.TINTA, a))
	return r

func _draw() -> void:
	_rect.clear()
	var y := 8.0
	var x: float = j.valasz_x
	if _fok == 1:
		_cetli(_lapok[0][_eleje], Vector2(x, y), false, 0.8)
		y += Mondat.SOR
		x += 18.0
	for i in _lapok[_fok].size():
		var l: Dictionary = _lapok[_fok][i]
		var r := _cetli(l, Vector2(x + (3.0 if i == sel else 0.0), y + l.y), i == sel, _be)
		_rect.append(r)
		if i == sel and not l.esik:
			draw_rect(Rect2(r.position - Vector2(5, 0), Vector2(3, 13)), Color(Color("e08a2a"), _be))
		y += Mondat.SOR
	for h in _hull:
		Iras.rajzol(self, h.c, (h.p as Vector2).round(), Color("e8e2d4"))
	if _ido < 5.0:
		var su := Beall.sugo("sug_mondat")
		Iras.sugosor(self, su, minf(j.valasz_x + Iras.sugo_szeles(su) + 2.0, 472.0), y + 5, 0.9)
	# amit Bluem ebből ki tudna mondani
	var s := _mondat()
	if _fok == 0:
		s = _maradek(_lapok[0][sel]) + "…"
	else:
		s += " " + _maradek(_lapok[1][sel])
	var w := Iras.szeles(s) + 12
	var p: Vector2 = j.kepernyo(bluem.position)
	var bx := roundf(clampf(p.x - w / 2.0, 4.0, 476.0 - w))
	var by := roundf(minf(p.y + 6.0, 254.0))
	draw_rect(Rect2(bx + 1, by + 1, w, 13), Mondat.ARNYEK)
	draw_rect(Rect2(bx, by, w, 13), Color("f2ecdc"))
	Iras.rajzol(self, s, Vector2(bx + 6, by + 3), Mondat.HALVANY)
