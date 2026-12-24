class_name Mondat
extends Node2D
# „Összerakod, amit mondasz.” Bluem fejében szócetlik vannak, a kép tetején. A játékos sorban
# kiválasztja őket, és a mondat a kép alján, Bluem alatt áll össze. A pont lezárja a mondatot.
# Közben a többiek beszélnek, és az ő szavaik belekeverednek: egy-egy cetlit kiszorítanak.
# Egyik szó sincs kiemelve „helyesként”. Ha lejár az idő, Bluem azt mondja, ami addig összeállt.
# Nincs számláló: az időt a többiek beszéde méri.

signal _vege

const PAPIR := Color("ece5d3")
const PAPIR_SOT := Color("cfc6b0")
const TINTA := Color("2a2430")
const ARNYEK := Color(0.05, 0.04, 0.06, 0.35)
const PONT := "."

var j: Jelenet
var bluem: Node2D
var cetlik: Array = []      # [{k: kulcs, a: alpha, cel_a: alpha, hasznalt: bool}]
var mondat: Array = []      # kulcsok
var sel := 0
var _rect: Array = []       # minden cetli téglalapja (a ponté is)
var _ido := 0.0
var _hossz := 10.0
var _esemenyek: Array = []
var _kesz := false
var _vill := 0.0

# kulcsok: Bluem saját szavai; esemenyek: [[mp, figura, buborék-kulcs, beszúrt szó-kulcs vagy ""]]
static func fut(jel: Jelenet, bl: Node2D, kulcsok: Array, hossz: float, esemenyek: Array = []) -> Array:
	var m := Mondat.new()
	m.j = jel
	m.bluem = bl
	m._hossz = hossz
	m._esemenyek = esemenyek.duplicate(true)
	for k in kulcsok:
		m.cetlik.append({"k": k, "a": 0.0, "cel_a": 1.0, "hasznalt": false})
	jel.ui.add_child(m)
	jel.bemenet = m._bem
	await m._vege
	jel.bemenet = Callable()
	var eredmeny: Array = m.mondat.duplicate()
	m.queue_free()
	return eredmeny

static func szoveg(kulcsok: Array) -> String:
	var r := PackedStringArray()
	for k in kulcsok:
		r.append(Beall.t(k))
	var s := " ".join(r)
	if s == "":
		return "…"
	return s.substr(0, 1).to_upper() + s.substr(1) + "."

# jó-e a mondat: nincs benne a „rossz” szavak közül, és legalább két saját, értelmes szó van benne
static func helyre_tette(m: Array, rossz: Array, toltelek: Array = ["w_csak", "w_es"]) -> bool:
	var jo := 0
	for k in m:
		if k in rossz:
			return false
		if not (k in toltelek):
			jo += 1
	return jo >= 2

func _ready() -> void:
	z_index = 40

func _process(dt: float) -> void:
	if _kesz:
		return
	_ido += dt
	_vill += dt
	for c in cetlik:
		c.a = move_toward(c.a, c.cel_a, dt * 3.0)
	# eltűnt cetlik kiszedése
	for i in range(cetlik.size() - 1, -1, -1):
		if cetlik[i].cel_a == 0.0 and cetlik[i].a == 0.0:
			cetlik.remove_at(i)
			sel = clampi(sel if sel <= i else sel - 1, 0, cetlik.size())
	while _esemenyek.size() > 0 and _ido >= float(_esemenyek[0][0]):
		var e: Array = _esemenyek.pop_front()
		if e[1] != null:
			j.mond(e[1], e[2], {"auto": 1.5, "idegen": false})
		if e[3] != "":
			_besuro(e[3])
	if _ido >= _hossz:
		_lezar()
	queue_redraw()

# a többiek szava kiszorít egy még nem használt cetlit
func _besuro(k: String) -> void:
	var szabad: Array = []
	for i in cetlik.size():
		if not cetlik[i].hasznalt and cetlik[i].cel_a > 0.0 and i != sel:
			szabad.append(i)
	if szabad.size() > 0 and cetlik.size() >= 7:
		var i: int = szabad[randi() % szabad.size()]
		cetlik[i].cel_a = 0.0
	cetlik.insert(randi() % (cetlik.size() + 1), {"k": k, "a": 0.0, "cel_a": 1.0, "hasznalt": false})

func _lezar() -> void:
	if _kesz:
		return
	_kesz = true
	Beall.hang("kattan", -16.0, 1.4)
	_vege.emit()

func _valaszt(i: int) -> void:
	if i == cetlik.size():
		if mondat.size() > 0:
			_lezar()
		return
	var c: Dictionary = cetlik[i]
	if c.hasznalt or c.cel_a == 0.0:
		return
	c.hasznalt = true
	mondat.append(c.k)
	Beall.hang("betu", -10.0, 1.2)
	if mondat.size() >= 6:
		_lezar()

func _visszavon() -> void:
	if mondat.is_empty():
		return
	var k: String = mondat.pop_back()
	for c in cetlik:
		if c.k == k and c.hasznalt:
			c.hasznalt = false
			break
	Beall.hang("betu", -12.0, 0.8)

func _bem(e: InputEvent) -> void:
	if _kesz:
		return
	var n := cetlik.size() + 1
	if e.is_action_pressed("balra"):
		sel = (sel - 1 + n) % n
	elif e.is_action_pressed("jobbra"):
		sel = (sel + 1) % n
	elif e.is_action_pressed("fel") or e.is_action_pressed("le"):
		# soron belül nagyjából függőlegesen lép
		if _rect.size() == n:
			var r: Rect2 = _rect[sel]
			var best := sel
			var bd := 1e9
			for i in n:
				var q: Rect2 = _rect[i]
				var dy := q.position.y - r.position.y
				if (e.is_action_pressed("fel") and dy < -2) or (e.is_action_pressed("le") and dy > 2):
					var d: float = abs(q.get_center().x - r.get_center().x) + abs(dy) * 0.5
					if d < bd:
						bd = d
						best = i
			sel = best
	elif e.is_action_pressed("ok"):
		_valaszt(sel)
	elif e.is_action_pressed("megse"):
		_visszavon()
	elif e is InputEventMouseMotion:
		for i in _rect.size():
			if _rect[i].grow(1).has_point(e.position):
				sel = i
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_RIGHT:
			_visszavon()
			return
		for i in _rect.size():
			if _rect[i].grow(1).has_point(e.position):
				sel = i
				_valaszt(i)
				return

func _draw() -> void:
	# cetlik a kép tetején, sorokba tördelve
	_rect.clear()
	var x := 14.0
	var y := 10.0
	var elemek: Array = []
	for c in cetlik:
		elemek.append([Beall.t(c.k), c])
	elemek.append([PONT, null])
	for i in elemek.size():
		var t: String = elemek[i][0]
		var w := Iras.szeles(t) + (8 if t != PONT else 10)
		if x + w > 466:
			x = 14.0
			y += 18.0
		_rect.append(Rect2(x, y, w, 13))
		x += w + 5
	for i in elemek.size():
		var r: Rect2 = _rect[i]
		var c = elemek[i][1]
		var a := 1.0 if c == null else float(c.a)
		var hasznalt: bool = c != null and c.hasznalt
		if c == null and mondat.is_empty():
			a = 0.4
		if hasznalt:
			a *= 0.35
		var fel := 2.0 if i == sel else 0.0
		var rr := Rect2(r.position + Vector2(0, -fel), r.size)
		draw_rect(Rect2(r.position + Vector2(1, 1), r.size), Color(ARNYEK, ARNYEK.a * a))
		draw_rect(rr, Color(PAPIR if i != sel else Color("f8f2e2"), a))
		draw_rect(Rect2(rr.position + Vector2(0, rr.size.y - 2), Vector2(rr.size.x, 2)), Color(PAPIR_SOT, a))
		draw_rect(rr, Color(TINTA, a), false, 1.0)
		var t: String = elemek[i][0]
		Iras.rajzol(self, t, rr.position + Vector2(4 if t != PONT else 4, 3), Color(TINTA, a))
	# súgó a cetlik alatt, halványan
	if _rect.size() > 0:
		var sy: float = _rect[_rect.size() - 1].position.y + 18
		Iras.rajzol(self, Beall.sugo("sug_mondat"), Vector2(14, sy), Color(0.95, 0.92, 0.86, 0.8), 1, Color(0.05, 0.04, 0.06, 0.6))
	# a mondat Bluem alatt
	var s := szoveg(mondat) if mondat.size() > 0 else ""
	var vill := "_" if fmod(_vill, 1.0) < 0.55 else " "
	var latszik := (s.trim_suffix(".") + " " + vill) if s != "" else vill
	var w2 := Iras.szeles(latszik) + 12
	var p: Vector2 = j.kepernyo(bluem.position)
	var bx: float = clamp(p.x - w2 / 2.0, 4.0, 476.0 - w2)
	var by: float = min(p.y + 5.0, 255.0)
	draw_rect(Rect2(bx + 1, by + 1, w2, 13), ARNYEK)
	draw_rect(Rect2(bx, by, w2, 13), Color("f2ecdc"))
	draw_rect(Rect2(bx, by, w2, 13), TINTA, false, 1.0)
	var fx: float = clamp(p.x, bx + 4, bx + w2 - 5)
	draw_rect(Rect2(fx - 1, by - 2, 3, 2), Color("f2ecdc"))
	draw_rect(Rect2(fx - 2, by - 2, 1, 2), TINTA)
	draw_rect(Rect2(fx + 2, by - 2, 1, 2), TINTA)
	draw_rect(Rect2(fx - 1, by - 3, 3, 1), TINTA)
	Iras.rajzol(self, latszik, Vector2(bx + 6, by + 3), TINTA)
