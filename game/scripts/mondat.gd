class_name Mondat
extends Node2D
# Bluem mondata két félből áll össze (Virág, 2026-12-25: a szavankénti rakosgatás túl kusza volt).
# Először azt választja ki a játékos, hogyan kezdi, aztán azt, hogyan fejezi be. Az egész mondat olvasható
# Bluem alatt, a még ki nem mondott fele halványan. Vissza lehet lépni az elejére.
# Közben a többiek beszélnek: amíg Bluem habozik, az ő szavaik egy-egy saját befejezés helyére állnak.
# Amelyiken éppen ott van a játékos, azt nem veszik el. Egyik sincs kiemelve „helyesként”.

signal _vege

const PAPIR := Color("ece5d3")
const MASE := Color("b9b4c0")        # a többiek szava: szürkébb papír
const TINTA := Color("2a2430")
const HALVANY := Color("8d8690")
const ARNYEK := Color(0.05, 0.04, 0.06, 0.35)
const SOR := 18.0

var j: Jelenet
var bluem: Node2D
var _elejek: Array = []     # [{k, vegek: [{k, a, uj, mase}], mase: [kulcs, …]}]
var _eleje := -1            # a kiválasztott kezdés; -1: még nincs
var sel := 0
var _rect: Array = []
var _ido := 0.0
var _hossz := 10.0
var _esemenyek: Array = []
var _kesz := false
var _lejart := false
var _be := 0.0
var _ki: Array = []
var _roptek: Array = []     # a többiek szava úton: a szájuktól a cetliig (3. kör, 2027-01-01). [{n, k, hol, u, sor}]

# elejek: [[kezdés, [befejezések], [a többiek befejezései]], …]
# esemenyek: [[mp, figura, buborék-kulcs, a többiek hányadik befejezése lép be (-1: egyik sem)], …]
# Megvárja a játékost (Virág, 2026-12-31). Visszaadja a két kulcsot; ha a hallgatást választotta, üres.
static func fut(jel: Jelenet, bl: Node2D, elejek: Array, hossz: float, esemenyek: Array = []) -> Array:
	var m := Mondat.new()
	m.j = jel
	m.bluem = bl
	m._hossz = hossz
	m._esemenyek = esemenyek.duplicate(true)
	for e in elejek:
		var vegek: Array = []
		for k in e[1]:
			vegek.append({"k": k, "a": 1.0, "uj": "", "mase": false})
		m._elejek.append({"k": e[0], "vegek": vegek, "mase": e[2] if e.size() > 2 else []})
	m._elejek.append({"k": "mn_csend", "vegek": [], "mase": []})      # hallgatni is lehet, de azt is ki kell választani
	jel.ui.add_child(m)
	jel.bemenet = m._bem
	await m._vege
	jel.bemenet = Callable()
	for c in jel.ui.get_children():      # aki közben beszélt, elhallgat: ne takarja Bluem mondatát
		if c is Buborek:
			c.visible = false
	var eredmeny: Array = m._ki
	m.queue_free()
	return eredmeny

static func szoveg(kulcsok: Array) -> String:
	if kulcsok.is_empty():
		return "…"
	var s := Beall.t(kulcsok[0])
	if kulcsok.size() == 1:
		return s.trim_suffix(",") + "…"
	return s + " " + Beall.t(kulcsok[1])

func _ready() -> void:
	z_index = 40

func _lista() -> Array:
	return _elejek if _eleje < 0 else _elejek[_eleje].vegek

func _process(dt: float) -> void:
	if _kesz:
		return
	_ido += dt * Beall.turelem()
	_be = move_toward(_be, 1.0, dt * 5.0)
	for e in _elejek:
		for v in e.vegek:
			if v.uj != "":
				v.a = move_toward(v.a, 0.0, dt * 3.0)
				if v.a == 0.0:
					v.k = v.uj
					v.uj = ""
					v.mase = true
			else:
				v.a = move_toward(v.a, 1.0, dt * 3.0)
	while _esemenyek.size() > 0 and _ido >= float(_esemenyek[0][0]):
		var e: Array = _esemenyek.pop_front()
		if e[1] != null:
			j.mond(e[1], e[2], {"auto": 1.5})
		if e[3] >= 0:
			_ropit(e[1], e[3])
	for r in _roptek:
		r.u += dt / 0.8
		if r.u >= 1.0:
			_kiszorit(r.n)
	_roptek = _roptek.filter(func(r): return r.u < 1.0)
	if _ido >= _hossz and not _lejart:      # aki sokáig habozik, annak minden szabad befejezése a többieké lesz; a választás akkor is az övé
		_lejart = true
		for n in 3:
			_kiszorit(n)
	if _ido >= _hossz and Beall.magatol_be:
		if _eleje >= 0:
			_ki = [_elejek[_eleje].k]
		_lezar()
	queue_redraw()

# a többiek szava egy-egy saját befejezés helyére áll, alulról fölfelé
func _kiszorit(n: int) -> void:
	for i in _elejek.size():
		var e: Dictionary = _elejek[i]
		if n >= e.mase.size():
			continue
		for q in range(e.vegek.size() - 1, -1, -1):
			var v: Dictionary = e.vegek[q]
			if v.mase or v.uj != "" or (i == _eleje and q == sel):
				continue
			v.uj = e.mase[n]
			break

# Látszik, kitől jön: a szó papírja elindul attól, aki mondta, és arra a sorra száll, amit Bluem épp mondana.
func _ropit(f: Node2D, n: int) -> void:
	var i := _eleje if _eleje >= 0 else mini(sel, _elejek.size() - 2)
	var m: Array = _elejek[i].mase
	if f == null or n >= m.size():
		_kiszorit(n)
		return
	Beall.hang("nesz_papir", -14.0, 1.25)
	_roptek.append({"n": n, "k": m[n], "hol": j.fej(f), "u": 0.0, "sor": i})

func _ropt_rajz() -> void:
	for r in _roptek:
		if _rect.is_empty():
			return
		var t := Beall.t(r.k)
		var w := Iras.szeles(t) + 8
		var c: Rect2 = _rect[mini(r.sor, _rect.size() - 1)] if _eleje < 0 else _rect[-1]
		var cel := c.position + Vector2(c.size.x + 4.0 if _eleje < 0 else 0.0, 0.0)
		var u := smoothstep(0.0, 1.0, r.u)
		var p: Vector2 = (r.hol - Vector2(w / 2.0, 0.0)).lerp(cel, u) - Vector2(0.0, sin(u * PI) * 14.0)
		p.x = clampf(p.x, 4.0, 476.0 - w)
		Szocetli.rajzol(self, Rect2(p.round(), Vector2(w, 13)), t, minf(1.0, r.u * 6.0), MASE)

# mennyi maradt a sajátjából egy kezdés mögött: ahogy elfogy, a kezdés papírja is szürkül
func _papirja(e: Dictionary, alap: Color) -> Color:
	if e.vegek.is_empty():
		return alap
	return alap.lerp(MASE, float(e.vegek.filter(func(v): return v.mase).size()) / e.vegek.size())

func _lezar() -> void:
	if _kesz:
		return
	_kesz = true
	Beall.hang("kattan", -16.0, 1.4)
	_vege.emit()

func _valaszt(i: int) -> void:
	if _eleje < 0 and _elejek[i].vegek.is_empty():
		_lezar()
		return
	if _eleje < 0:
		_eleje = i
		sel = 0
		_be = 0.0
		Beall.hang("betu", -10.0, 1.2)
		return
	var v: Dictionary = _elejek[_eleje].vegek[i]
	if v.uj != "":
		return
	_ki = [_elejek[_eleje].k, v.k]
	_lezar()

func _vissza() -> void:
	if _eleje < 0:
		return
	sel = _eleje
	_eleje = -1
	_be = 0.0
	Beall.hang("betu", -12.0, 0.8)

func _bem(e: InputEvent) -> void:
	if _kesz:
		return
	var n := _lista().size()
	if e.is_action_pressed("fel") or e.is_action_pressed("balra"):
		sel = (sel - 1 + n) % n
	elif e.is_action_pressed("le") or e.is_action_pressed("jobbra"):
		sel = (sel + 1) % n
	elif e.is_action_pressed("ok"):
		_valaszt(sel)
	elif e.is_action_pressed("megse"):
		_vissza()
	elif e is InputEventMouseMotion:
		for i in _rect.size():
			if _rect[i].grow(2).has_point(e.position):
				sel = i
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_RIGHT:
			_vissza()
			return
		if e.button_index != MOUSE_BUTTON_LEFT:
			return
		if _eleje >= 0 and e.position.y < 8.0 + SOR and e.position.x >= j.valasz_x - 4.0 and e.position.x < j.valasz_x + 180.0:
			_vissza()      # rákattint a kezdésre
			return
		for i in _rect.size():
			if _rect[i].grow(2).has_point(e.position):
				sel = i
				_valaszt(i)
				return

func _draw() -> void:
	_rect.clear()
	var l := _lista()
	var y: float = j.valasz_y
	var bal: float = j.valasz_x      # ahol a jelenetben szabad a fal
	var x0 := bal
	if _eleje >= 0:
		# a kiválasztott kezdés fönt marad, alatta behúzva a befejezések
		var t := Beall.t(_elejek[_eleje].k)
		Szocetli.rajzol(self, Rect2(x0, y, Iras.szeles(t) + 8, 13), t, 0.75)
		y += SOR
		x0 = bal + 18.0
	for v in l:      # a leghosszabb mondat is kiférjen jobbra
		x0 = minf(x0, 468.0 - Iras.szeles(Beall.t(v.k)) - 8.0)
	for i in l.size():
		var t := Beall.t(l[i].k) + (" …" if _eleje < 0 and not l[i].vegek.is_empty() else "")
		t = t.replace(", …", " …")
		var a: float = _be * (float(l[i].a) if _eleje >= 0 else 1.0)
		var r := Rect2(x0 + (3.0 if i == sel else 0.0), y, Iras.szeles(t) + 8, 13)
		_rect.append(r)
		Szocetli.rajzol(self, r, t, a, MASE if _eleje >= 0 and l[i].mase else (Color("fffaf0") if i == sel else PAPIR) if _eleje >= 0 else _papirja(l[i], Color("fffaf0") if i == sel else PAPIR))
		if i == sel:
			draw_rect(Rect2(r.position - Vector2(5, 0), Vector2(3, 13)), Color(Color("e08a2a"), _be))
		y += SOR
	var su := Beall.sugo("sug_mondat2" if _eleje >= 0 else "sug_mondat")
	Iras.sugosor(self, su, minf(bal + Iras.sugo_szeles(su) + 2.0, 472.0), y + 5, 0.9 * _be)
	_ropt_rajz()
	# a mondat Bluem alatt: ami megvan, sötét; ahogy folytatódna, halvány
	var biztos := Beall.t(_elejek[_eleje].k) if _eleje >= 0 else ""
	var lehet := Beall.t(l[sel].k)
	if _eleje < 0:
		lehet = lehet.trim_suffix(",").trim_suffix("…") + "…"
	else:
		biztos += " "
	var w1 := Iras.szeles(biztos) + (2 if biztos != "" else 0)
	var w := w1 + Iras.szeles(lehet) + 12
	var p: Vector2 = j.kepernyo(bluem.position)
	var bx: float = roundf(clampf(p.x - w / 2.0, 4.0, 476.0 - w))
	var by: float = roundf(minf(p.y + 6.0, 254.0))
	draw_rect(Rect2(bx + 1, by + 1, w, 13), ARNYEK)
	draw_rect(Rect2(bx, by, w, 13), Color("f2ecdc"))
	var fx: float = clampf(p.x, bx + 4, bx + w - 5)
	draw_rect(Rect2(fx - 1, by - 2, 3, 2), Color("f2ecdc"))
	Iras.rajzol(self, biztos, Vector2(bx + 6, by + 3), TINTA)
	Iras.rajzol(self, lehet, Vector2(bx + 6 + w1, by + 3), HALVANY)
