class_name KisJatek
extends Node2D
# A fiúk gépén futó, kitalált kis játék (Virág, 2026-12-26: a fiús házaknál volt kezdetleges videojáték, és ő is játszhatott).
# 80×52-es képernyő, 2 képpontos pontokkal, öt színnel. Hatvanad másodperces, rögzített lépés: a pályák bejárhatóságát
# a tools/kispalya.py ugyanezekkel a számokkal ellenőrzi.
# Jelek: # fal, ^ tüske, L beszakadó kő, P le-föl járó kő, S kezdés, T a társ kezdése, E kapu, G rács, a b taposókő (a rácsot nyitja).

signal kesz
signal meghalt

const PALYAK := [
	["####################",
	"#..................#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#................E.#",
	"#.............######",
	"#.........###......#",
	"#..................#",
	"#.S.....##.........#",
	"#####^^#####^^^#####",
	"####################"],
	["####################",
	"#..................#",
	"#..................#",
	"#.S................#",
	"####LL.LL.####.....#",
	"#............P.....#",
	"#..................#",
	"#..................#",
	"#..................#",
	"#.........E........#",
	"####^^^^^^##########",
	"####################",
	"####################"],
	["####################",
	"########...........#",
	"########...........#",
	"########...........#",
	"########...........#",
	"#.......G..........#",
	"#.......G.......b..#",
	"#.......G.......##.#",
	"#.......G....##....#",
	"#.......G..........#",
	"#.ST.a..G..#......E#",
	"####################",
	"####################"]]
const T := 4
const SEB := 24.0
const UGRAS := -52.0
const SULY := 150.0
const DT := 1.0 / 60.0
const SZ := {"hat": Color("16122c"), "fal": Color("3f5f9a"), "falf": Color("7fa4d8"), "bluem": Color("f4e6b8"), "tars": Color("7ad0a0"), "tuz": Color("e0503c"), "ajto": Color("f0a83c")}

var palya := 0
var megy := false                 # fut-e a világ
var iranyit := false              # Bluem kezében van-e a gép
var bemutat := false              # a fiú játszik: szalad, ugrik, a második gödörnél elrontja
var x := 0.0
var y := 0.0
var vy := 0.0
var foldon := 0                   # ennyi képkockája állt utoljára a földön (0 = most is)
var nez := 1.0
var lep := 0.0
var irany := 0.0
var _ugrik := 0                   # az elhasználatlan ugrógomb kora
var _volt_ugras := false
var _halal := -1.0
var _kesz := false
var tars := {}                    # {x, y, vy, foldon, nez, lep}; üres, ha egyedül megy
var tars_all := 0.0               # ennyi ideje vár a rácsnál
var _kovek := {}                  # beszakadó kövek: hely -> mióta áll rajta valaki
var _racs := 0.0                  # 0 csukva, 1 nyitva
var _t := 0.0
var _maradek := 0.0
var fekete := 1.0                 # képváltás

func tolt(i: int) -> void:
	palya = i
	_kesz = false
	_halal = -1.0
	_kovek = {}
	_racs = 0.0
	tars = {}
	tars_all = 0.0
	vy = 0.0
	for r in 13:
		for o in 20:
			var c: String = PALYAK[i][r][o]
			if c == "S":
				x = o * T; y = r * T - 2.0; nez = 1.0
			elif c == "T":
				tars = {"x": float(o * T + 3), "y": r * T - 2.0, "vy": 0.0, "foldon": 0, "nez": 1.0, "lep": 0.0}
			elif c == "L":
				_kovek[Vector2i(o, r)] = 0.0
	fekete = 1.0
	create_tween().tween_property(self, "fekete", 0.0, 0.35)
	queue_redraw()

func _jel(o: int, r: int) -> String:
	if o < 0 or o > 19 or r < 0 or r > 12:
		return "#"
	return PALYAK[palya][r][o]

func _tomor(o: int, r: int) -> bool:
	match _jel(o, r):
		"#": return true
		"L": return _kovek[Vector2i(o, r)] < 0.42
		"G": return _racs < 0.7
	return false

func _utkozik(px: float, py: float) -> bool:
	for r in range(floori(py / T), floori((py + 5.99) / T) + 1):
		for o in range(floori(px / T), floori((px + 2.99) / T) + 1):
			if _tomor(o, r):
				return true
	return false

func _process(dt: float) -> void:
	if not megy:
		return
	_t += dt
	if iranyit:
		_bemenet()
	_maradek = minf(_maradek + dt, 0.1)
	while _maradek >= DT:
		_maradek -= DT
		_lepes()
	queue_redraw()

func _bemenet() -> void:
	irany = signf(Input.get_axis("balra", "jobbra")) if absf(Input.get_axis("balra", "jobbra")) > 0.3 else 0.0
	var ugras := Input.is_action_pressed("ok") or Input.is_action_pressed("fel")
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		# egérrel: arra megy, ahol a mutató van; ha a mutató fölötte van, ugrik
		var e := to_local(get_global_mouse_position()) / 2.0
		irany = signf(e.x - x - 1.5) if absf(e.x - x - 1.5) > 2.0 else 0.0
		ugras = ugras or e.y < y - 3.0
	if ugras and not _volt_ugras:
		_ugrik = 7
	_volt_ugras = ugras

func _lepes() -> void:
	for k in _kovek:
		if _kovek[k] > 0.0:
			_kovek[k] += DT
	if _halal >= 0.0:
		_halal += DT
		if _halal > 0.9:
			tolt(palya)
			meghalt.emit()
		return
	if _kesz:
		return
	if bemutat:
		irany = 1.0
		if foldon == 0 and x < 40.0 and (_jel(floori((x + 5.0) / T), 11) == "^" and x < 26.0 or _utkozik(x + 1.0, y)):
			_ugrik = 2
	var f := {"x": x, "y": y, "vy": vy, "foldon": foldon, "nez": nez, "lep": lep}
	_test(f, irany, _ugrik > 0)
	if _ugrik > 0:
		_ugrik = 0 if f.vy < -40.0 else _ugrik - 1
	x = f.x; y = f.y; vy = f.vy; foldon = f.foldon; nez = f.nez; lep = f.lep
	if not tars.is_empty():
		_tars_lep()
	# rács: valamelyik taposókövön áll-e valaki; aki alatta van, arra nem zárul rá
	var nyit := _tapos(x, y) or (not tars.is_empty() and _tapos(tars.x, tars.y))
	for q in [x, tars.get("x", -9.0)]:
		if q > 29.0 and q < 36.0:
			nyit = nyit or _racs > 0.7
	_racs = move_toward(_racs, 1.0 if nyit else 0.0, DT * 3.0)
	if _veszely(x, y):
		_halal = 0.0
		Beall.hang("dobban", -12.0, 1.6)
		return
	if _kapunal(x, y) and (tars.is_empty() or _kapunal(tars.x, tars.y)):
		_kesz = true
		Beall.hang("ding", -12.0, 1.3)
		kesz.emit()

func _test(f: Dictionary, ir: float, ugras: bool) -> void:
	if ir != 0.0:
		f.nez = ir
		var nx: float = f.x + ir * SEB * DT
		if not _utkozik(nx, f.y):
			f.x = nx
			f.lep += SEB * DT
		else:      # pontosan a falig
			f.x = roundf(f.x)
	else:
		f.lep = 0.0
	if ugras and f.foldon < 5:
		f.vy = UGRAS
		f.foldon = 9
		Beall.hang("betu", -14.0, 1.8)
	f.vy = minf(f.vy + SULY * DT, 90.0)
	var ny: float = f.y + f.vy * DT
	if not _utkozik(f.x, ny):
		f.y = ny
		f.foldon = mini(f.foldon + 1, 9)
	else:
		if f.vy > 0.0:
			f.y = floorf((ny + 5.99) / T) * T - 6.0
			f.foldon = 0
			for o in range(floori(f.x / T), floori((f.x + 2.99) / T) + 1):
				var k := Vector2i(o, floori((f.y + 6.5) / T))
				if _kovek.has(k) and _kovek[k] == 0.0:
					_kovek[k] = DT
					Beall.hang("kattan", -20.0, 0.8)
		else:
			f.y = ceilf(ny / T) * T
		f.vy = 0.0

# a kisebbik fiú figurája: odaáll az első taposókőre, aztán a rácsnál vár, míg át nem engedik
func _tars_lep() -> void:
	var cel := 21.0
	if x > 36.0:
		cel = 73.0 if _racs > 0.7 or tars.x > 35.0 else 28.0
	var ir: float = signf(cel - tars.x) if absf(cel - tars.x) > 0.6 else 0.0
	_test(tars, ir, ir != 0.0 and tars.foldon == 0 and tars.x > 36.0 and _utkozik(tars.x + ir, tars.y))
	tars_all = tars_all + DT if cel == 28.0 and ir == 0.0 else 0.0

func _tapos(px: float, py: float) -> bool:
	return _jel(floori((px + 1.5) / T), floori((py + 5.0) / T)) in ["a", "b"]

func _kapunal(px: float, py: float) -> bool:
	return _jel(floori((px + 1.5) / T), floori((py + 5.0) / T)) == "E"

func _ko(r0: int) -> float:
	return r0 * T + 5.5 + 5.5 * sin(_ko_t() * TAU / 2.4)

func _ko_t() -> float:
	return _t

func _veszely(px: float, py: float) -> bool:
	for r in range(floori(py / T), floori((py + 5.9) / T) + 1):
		for o in range(floori((px + 0.5) / T), floori((px + 2.5) / T) + 1):
			if _jel(o, r) == "^" and py + 6.0 > r * T + 1.5:
				return true
	for r in 13:
		for o in 20:
			if _jel(o, r) == "P" and px + 2.5 > o * T and px + 0.5 < o * T + T and py + 5.5 > _ko(r) and py + 0.5 < _ko(r) + T:
				return true
	return false

# --- rajz ---
func _p(px: float, py: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(floorf(px) * 2.0, floorf(py) * 2.0, w * 2.0, h * 2.0), c)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 160, 104), SZ.hat)
	for r in 13:
		for o in 20:
			var a := o * T
			var b := r * T
			match _jel(o, r):
				"#":
					_p(a, b, T, T, SZ.fal)
					if _jel(o, r - 1) != "#":
						_p(a, b, T, 1, SZ.falf)
					elif (o * 7 + r * 5) % 11 < 2:      # itt-ott egy tégla
						_p(a + 1, b + 1, 2, 1, SZ.hat.lerp(SZ.fal, 0.45))
				"^":
					_p(a, b + 3, 4, 1, SZ.tuz)
					_p(a, b + 2, 1, 1, SZ.tuz)
					_p(a + 2, b + 2, 1, 1, SZ.tuz)
				"L":
					var m: float = _kovek[Vector2i(o, r)]
					if m < 0.42:
						_p(a, b + (int(m * 30.0) % 2 if m > 0.0 else 0), 4, 2, SZ.falf)
					elif m < 1.2:
						_p(a, b + (m - 0.42) * 50.0, 4, 2, SZ.fal)
				"P":
					_p(a, b, 1, _ko(r) - b, SZ.fal)
					_p(a + 3, b, 1, _ko(r) - b, SZ.fal)
					_p(a, _ko(r), 4, 4, SZ.tuz)
				"E":
					_p(a - 1, b - 4, 6, 8, SZ.ajto)
					_p(a, b - 3, 4, 7, SZ.hat if not _kesz else SZ.bluem)
				"G":
					var le := (1.0 - _racs) * 24.0 - (r - 5) * T
					if le > 0.0:
						_p(a, b, 1, minf(le, 4.0), SZ.ajto)
						_p(a + 2, b, 1, minf(le, 4.0), SZ.ajto)
				"a", "b":
					var le2: bool = (floori((x + 1.5) / T) == o and floori((y + 5.0) / T) == r) or (not tars.is_empty() and floori((tars.x + 1.5) / T) == o and floori((tars.y + 5.0) / T) == r)
					_p(a, b + 3, 4, 1, SZ.falf if le2 else SZ.ajto)
	if not _kesz:
		if not tars.is_empty():
			alak(self, tars.x, tars.y, tars.nez, tars.lep, tars.foldon > 2, SZ.tars)
		if _halal < 0.0:
			alak(self, x, y, nez, lep, foldon > 2, SZ.bluem)
		else:
			for i in 7:
				var s := float((i * 5) % 7) - 3.0
				_p(x + 1.0 + s * _halal * 9.0, y + 3.0 - (14.0 + i * 3.0) * _halal + 40.0 * _halal * _halal, 1, 1, SZ.bluem)
	if fekete > 0.0:
		draw_rect(Rect2(0, 0, 160, 104.0 * fekete), Color("0a0a14"))
	# képsorok és egy lassan lefutó világosabb csík
	for i in 26:
		draw_rect(Rect2(0, i * 4 + 3, 160, 1), Color(0.0, 0.0, 0.05, 0.16))
	draw_rect(Rect2(0, fposmod(_t * 17.0, 130.0) - 13.0, 160, 13), Color(0.7, 0.85, 1.0, 0.04))

# 3×6 pontos figura; a kocsi ablakában is ő fut tovább
static func alak(n: Node2D, px: float, py: float, ir: float, lepes: float, legben: bool, c: Color, k := 2.0) -> void:
	var a := floorf(px)
	var b := floorf(py)
	var r := func(u: float, v: float, w: float, h: float) -> void:
		n.draw_rect(Rect2((a + (u if ir > 0.0 else 3.0 - u - w)) * k, (b + v) * k, w * k, h * k), c)
	r.call(1, 0, 2, 2)
	r.call(1, 2, 1, 2)
	if legben:
		r.call(0, 1, 1, 1); r.call(2, 2, 1, 1); r.call(0, 4, 1, 1); r.call(2, 4, 1, 2)
	elif lepes > 0.0 and int(lepes / 3.0) % 2 == 0:
		r.call(0, 2, 1, 1); r.call(2, 3, 1, 1); r.call(0, 4, 1, 2); r.call(2, 4, 1, 2)
	else:
		r.call(0, 2, 1, 2); r.call(1, 4, 1, 2)
