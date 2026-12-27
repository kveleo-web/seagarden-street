class_name Varazslo
extends Node2D
# A „TOVENAAR” lemez: lebegő kis varázsló három teremben (Virág emléke nyomán, 2026-12-26; a figura, a termek saját rajz).
# Az üst gőze és a szörny fogyasztja az energiát; tűzben, vízben zúgó morajlás, és elvész egy élet.
# A kapu után a gép a kettes lemezt kérné. Az nincs meg.

signal vege

const T := 6
const TERMEK := [
	["####################",
	"#..................#",
	"#..l............l...",
	"#...................",
	"#......####.........",
	"#.........#.......##",
	"#.###.....#........#",
	"#.........#........#",
	"#.S...U...#ffffffff#",
	"####################"],
	["....................",
	"....................",
	"....................",
	"....M...............",
	".......###..........",
	"###..............###",
	"#..................#",
	"#..t.....K.....t...#",
	"#........#.........#",
	"#####~~~###~~~######"],
	["####################",
	"#..................#",
	".........T.........#",
	"...................#",
	"...................#",
	"###................#",
	"#....M.............#",
	"#..................#",
	"#..U..ffffff.....D.#",
	"####################"]]
const NEV := ["DE KELDER.", "HET BOS.", "DE GROTE ZAAL."]
# fal: sötét, világos, és az alja-oldala (mélység)
const KO := [[Color("8a2a2c"), Color("b8483c"), Color("3a48a8")], [Color("2c6638"), Color("62a052"), Color("5a3a20")], [Color("6a5ca8"), Color("a094d8"), Color("3a2e6e")]]
const FIG := ["...b...", "..bb...", "..bbb..", ".bbbbb.", "..sso..", "..www..", ".rrwrr.", "rrrwrrs", ".rrrrr.", ".rrrrr."]
const SZIN := {"b": Color("4c7490"), "s": Color("f0bba8"), "o": Color("1e1520"), "w": Color("eef2ee"), "r": Color("6cbcb8")}

var terem := 0
var x := 0.0
var y := 0.0
var _vx := 0.0
var _vy := 0.0
var _be := Vector2.ZERO      # hol lépett a terembe
var ero := 1.0
var elet := 3
var kulcs := false
var _zar := -9.0             # mikor rántotta meg a zárt ajtót
var _nez := 1.0
var _halal := -1.0
var _var := 0.0              # a végén: a kettes lemezt kéri
var _vesztett := false
var _cim := true             # a lemez címképe
var _t := 0.0

func _ready() -> void:
	for r in 10:
		var o: int = TERMEK[0][r].find("S")
		if o >= 0:
			x = o * T
			y = r * T - 4.0
	_be = Vector2(x, y)

func _jel(o: int, r: int) -> String:
	if r < 0 or r > 9:
		return "#"
	return TERMEK[terem][r][clampi(o, 0, 19)]

func _utkozik(a: float, b: float) -> bool:
	for r in range(floori(b / T), floori((b + 9.9) / T) + 1):
		for o in range(floori((a + 1.0) / T), floori((a + 5.9) / T) + 1):
			if _jel(o, r) == "#":
				return true
	return false

var _morog := -9.0
func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	_t += dt
	queue_redraw()
	if _cim:
		if _t > 0.8 and (Input.is_action_just_pressed("ok") or Input.is_action_just_pressed("fel") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
			_cim = false
			Beall.hang("csippan", -14.0, 1.3)
		return
	if _vesztett or _var > 0.0:
		_var += dt
		if _var > 1.2 and (Input.is_action_just_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) or _var > 9.0:
			set_process(false)
			vege.emit()
		return
	if _halal >= 0.0:
		_halal += dt
		if _halal > 2.0:
			_halal = -1.0
			ero = 1.0
			elet -= 1
			x = _be.x; y = _be.y; _vx = 0.0; _vy = 0.0
			if elet == 0:
				_vesztett = true
				_var = 0.01
		return
	var ir := Vector2(Input.get_axis("balra", "jobbra"), -1.0 if Input.is_action_pressed("fel") or Input.is_action_pressed("ok") else 0.6 if Input.is_action_pressed("le") else 0.0)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var e := to_local(get_global_mouse_position()) / 2.0 - Vector2(x + 3.0, y + 5.0)
		ir = Vector2(signf(e.x) if absf(e.x) > 3.0 else 0.0, -1.0 if e.y < -3.0 else 0.0)
	_vx = move_toward(_vx, ir.x * 32.0, 110.0 * dt)
	_vy = move_toward(_vy, -30.0 if ir.y < 0.0 else 16.0 + ir.y * 20.0, 95.0 * dt)
	if absf(ir.x) > 0.2:
		_nez = signf(ir.x)
	if _utkozik(x + _vx * dt, y):
		_vx = 0.0
	else:
		x += _vx * dt
	if _utkozik(x, y + _vy * dt):
		_vy = 0.0
	else:
		y += _vy * dt
	if x > 116.0 and terem < 2:
		_at(1, -1.0)
	elif x < -3.0 and terem > 0:
		_at(-1, 113.0)
	x = clampf(x, -3.5, 116.5)
	var fogy := 0.0
	for r in 10:
		for o in 20:
			match _jel(o, r):
				"U":
					if absf(x + 3.0 - o * T - 6.0) < 9.0 and y + 5.0 < r * T and y > r * T - 42.0:
						fogy = 0.4
				"M":
					var m := _hol(o, r)
					if absf(x + 3.0 - m.x) < 16.0 and absf(y + 5.0 - m.y) < 14.0 and _t - _morog > 1.6:
						_morog = _t
						Beall.hang("var_szorny", -19.0, randf_range(0.9, 1.1))
					if absf(x + 3.0 - m.x) < 7.0 and absf(y + 5.0 - m.y) < 8.0:
						fogy = 0.9
				"f", "~":
					if x + 5.0 > o * T and x + 1.0 < o * T + T and y + 9.0 > r * T + 1.0:
						_elvesz()
						return
				"K":
					if not kulcs and absf(x + 3.0 - o * T - 3.0) < 7.0 and absf(y + 5.0 - r * T - 3.0) < 8.0:
						kulcs = true
						Beall.hang("var_kulcs", -14.0)
				"D":
					if kulcs and absf(x + 3.0 - o * T - 3.0) < 4.0 and y + 10.0 > r * T:
						_var = 0.01
						Beall.hang("var_kapu", -14.0)
						return
					elif not kulcs and absf(x + 3.0 - o * T - 3.0) < 7.0 and y + 10.0 > r * T:
						if _t - _zar > 1.4:      # rázza, nem nyílik
							Beall.hang("kattan", -10.0, 0.6)
							_zar = _t
	if fogy > 0.0 and int(_t * 9.0) != int((_t - dt) * 9.0):
		Beall.hang("csippan", -24.0, 0.6 + ero * 0.5)
	ero = minf(1.0, ero - fogy * dt)
	if ero <= 0.0:
		_elvesz()

func _at(d: int, ujx: float) -> void:
	terem += d
	x = ujx
	y = clampf(y, 12.0, 19.9)      # az átjáró magasságába, hogy ne falban érkezzen
	_be = Vector2(ujx + (4.0 if d > 0 else -4.0), y)

func _elvesz() -> void:
	_halal = 0.0
	Beall.hang("var_elmerul", -16.0)

func _hol(o: int, r: int) -> Vector2:
	return Vector2(o * T + 4.0 + (0.5 - 0.5 * cos(_t * 0.55)) * 84.0, r * T + 3.0 + sin(_t * 2.6) * 5.0)

func _p(a: float, b: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(floorf(a) * 2.0, floorf(b) * 2.0, w * 2.0, h * 2.0), c)

func _szoveg(s: String, b: float, c: Color) -> void:
	Iras.rajzol(self, s, Vector2(120 - Iras.szeles(s) / 2, b), c)

# tégla kék mélységgel, az erdőben gyep, a teremben sima kő
func _fal(o: int, r: int, a: float, b: float, ko: Array) -> void:
	var lent := r < 9 and _jel(o, r + 1) != "#"
	var fent := r > 0 and _jel(o, r - 1) != "#"
	_p(a, b, T, T, ko[0])
	if terem == 1:
		if fent:
			_p(a, b, T, 2, ko[1])
			for i in 3:
				_p(a + i * 2 + (o * 3 + i) % 2, b - 1 - (o + i * 2) % 2, 1, 2, ko[1])
		else:
			_p(a + (o * 5 + r) % 4, b + 2, 2, 1, Color("3f7e44"))
	elif terem == 0:
		var fel := 3 if r % 2 else 0      # eltolt téglasorok
		_p(a, b, T, 1, ko[1]); _p(a, b + 3, T, 1, ko[1])
		_p(a + fel, b, 1, 3, Color("0d0b17")); _p(a + (3 - fel), b + 3, 1, 3, Color("0d0b17"))
		_p(a, b + 2, T, 1, Color("0d0b17")); _p(a, b + 5, T, 1, Color("0d0b17"))
	else:
		_p(a, b, T, 1, ko[1])
		if (o + r) % 3 == 0:
			_p(a + 5, b, 1, T, ko[2])
	if lent:
		_p(a, b + 4, T, 2, ko[2])
	if o < 19 and _jel(o + 1, r) != "#" and terem == 0:
		_p(a + 4, b, 2, T, ko[2])

# a cím betűi kövek, láncon lógnak
func _cimkep() -> void:
	for sor in 2:
		var y := 7.0 + sor * 43.0
		for i in 15:
			var x := 1.0 + i * 8.0
			var c := Color("6cbcb8")
			if i % 2:
				_p(x, y + 1, 7, 1, c)
			else:
				_p(x + 1, y, 5, 1, c); _p(x + 1, y + 2, 5, 1, c); _p(x, y + 1, 1, 1, c); _p(x + 6, y + 1, 1, 1, c)
	var s := "TOVENAAR"
	var n := 0
	for ch in s:
		var x := 7.0 + n * 13.5
		var l := roundf(sin(_t * 1.1 + n * 0.9))      # alig leng
		for k in 3:
			_p(x + 5, 10 + k * 2, 1, 1, Color("6cbcb8"))
		for q in Betuk.betu(ch)[0]:
			_p(x + q.x * 2 + 1, 17 + l + q.y * 3 + 1, 2, 3, Color("3a48a8"))
		for q in Betuk.betu(ch)[0]:
			_p(x + q.x * 2, 16 + l + q.y * 3, 2, 3, Color("a8386e"))
			_p(x + q.x * 2, 16 + l + q.y * 3, 2, 1, Color("e07aa8"))
		n += 1
	if int(_t * 1.5) % 3 != 2:
		_szoveg("DRUK OP DE SPATIEBALK", 122, Color("eef2ee"))

func _draw() -> void:
	draw_rect(Rect2(0, 0, 240, 150), Color("0d0b17"))
	if _cim:
		_cimkep()
		return
	if _vesztett:
		_szoveg("VERLOREN", 68, Color("e0303c"))
		return
	if _var > 0.0:
		_szoveg("PLAATS SCHIJF 2", 62, Color("c4e8dc"))
		if int(_var * 2.0) % 2:
			_szoveg("...", 78, Color("c4e8dc"))
		return
	var ko: Array = KO[terem]
	if terem == 1:
		for i in 22:
			_p((i * 37) % 119, (i * 23) % 26, 1, 1, Color("8594af") if i % 3 else Color("eef2ee"))
	elif terem == 2:      # oszlopok a falnál
		for x in [22, 92]:
			_p(x, 6, 8, 48, Color("241c48")); _p(x + 1, 6, 2, 48, Color("3a2e6e")); _p(x - 2, 6, 12, 3, Color("3a2e6e")); _p(x - 2, 51, 12, 3, Color("3a2e6e"))
	for r in 10:
		for o in 20:
			var a := float(o * T)
			var b := float(r * T)
			match _jel(o, r):
				"#":
					_fal(o, r, a, b, ko)
				"l":      # fali fáklya
					var l := 1.0 if int(_t * 7.0 + o) % 3 == 0 else 0.0
					_p(a + 2, b + 5, 2, 4, Color("a8202e")); _p(a + 1, b + 4, 4, 1, Color("e0303c"))
					_p(a + 1, b + 1, 4, 3, Color("e08a2a")); _p(a + 2 + l, b - 1, 1, 2, Color("e08a2a")); _p(a + 2, b + 2, 2, 2, Color("fff4c4"))
				"t":      # fa: a törzse a földig ér
					_p(a + 2, b + 1, 2, 11, Color("8a5a30")); _p(a + 2, b + 1, 1, 11, Color("b8804a")); _p(a, b + 11, 6, 1, Color("8a5a30"))
					for k in [[-5, -2, 16, 3], [-7, -6, 19, 4], [-4, -10, 14, 4], [-1, -12, 7, 2]]:
						_p(a + k[0], b + k[1], k[2], k[3], Color("2c6638"))
						_p(a + k[0] + 2, b + k[1], k[2] - 7, 1, Color("8ed06a"))
						_p(a + k[0] + k[2] - 6, b + k[1] + 2, 3, 1, Color("62a052"))
				"~":
					var hu := 1.0 if sin(_t * 2.0 + o) > 0.0 else 0.0
					_p(a, b + hu, T, T - hu, Color("286e82"))
					_p(a + fposmod(o * 3.0 + _t * 3.0, 5.0), b + 1, 2, 1, Color("6cbcb8"))
				"f":
					for i in 3:
						var h := 3.0 + 3.0 * absf(sin(_t * (5.0 + i) + o * 1.7 + i))
						_p(a + i * 2, b + T - h, 2, h, Color("e08a2a") if i != 1 else Color("e0303c"))
						_p(a + i * 2, b + T - 2, 1, 2, Color("fff4c4"))
				"U":
					_p(a - 1, b, 14, 1, Color("78716a"))
					_p(a, b + 1, 12, 4, Color("3a3a3c"))
					_p(a + 2, b + 5, 1, 1, Color("3a3a3c")); _p(a + 9, b + 5, 1, 1, Color("3a3a3c"))
					_p(a + 1, b + 1, 10, 1, Color("62a052"))
					for i in 9:      # gőz: fölfelé ritkul
						var u := fposmod(_t * 0.35 + i * 0.111, 1.0)
						_p(a + 5.0 + sin(u * 9.0 + i * 2.0) * (2.0 + u * 5.0), b - 2.0 - u * 38.0, 2.0 if u < 0.6 else 1.0, 2.0 if u < 0.6 else 1.0, Color("62a052").lerp(Color("0d0b17"), u * 0.8))
				"M":
					var m := _hol(o, r)
					var l := 1.0 if sin(_t * 9.0) > 0.0 else 0.0
					_p(m.x - 3, m.y - 3, 6, 6, Color("a8386e")); _p(m.x - 2, m.y - 4, 4, 8, Color("a8386e"))
					_p(m.x - 7, m.y - 3 + l * 2, 4, 2, Color("7a2652")); _p(m.x + 3, m.y - 3 + l * 2, 4, 2, Color("7a2652"))
					_p(m.x - 2, m.y - 1, 1, 1, Color("fff4c4")); _p(m.x + 1, m.y - 1, 1, 1, Color("fff4c4")); _p(m.x - 1, m.y + 2, 2, 1, Color("0d0b17"))
				"K":
					if not kulcs:
						_p(a, b, 3, 3, Color("f6b85a")); _p(a + 1, b + 1, 1, 1, Color("0d0b17")); _p(a + 3, b + 1, 4, 1, Color("f6b85a")); _p(a + 5, b + 2, 1, 1, Color("f6b85a"))
				"D":
					if not kulcs and _t - _zar < 0.3:
						a += 1.0 if int(_t * 20.0) % 2 else 0.0
					_p(a - 2, b - 7, 10, 13, Color("a85a1e")); _p(a - 1, b - 6, 8, 12, Color("5a4034") if not kulcs else Color("0d0b17"))
					if not kulcs:
						_p(a + 5, b, 1, 2, Color("f6b85a"))
						if _t - _zar < 1.6:      # ami hiányzik: a kulcs üres körvonala az ajtó fölött
							var k := float(o * T)
							var sz := Color("f6b85a")
							_p(k, b - 13, 3, 1, sz); _p(k, b - 11, 3, 1, sz); _p(k, b - 12, 1, 1, sz); _p(k + 2, b - 12, 5, 1, sz); _p(k + 5, b - 11, 1, 1, sz)
				"T":      # a teremben kép lóg: amit a játékos rajzolt
					_p(a - 1, b - 9, 30, 18, Color("a85a1e"))
					_p(a, b - 8, 28, 16, Color("c4e8dc"))
					if Beall.rajz.size() == RajzProg.W * RajzProg.H:
						for ry in 32:
							for rx in 56:
								draw_rect(Rect2(a * 2.0 + rx, b * 2.0 - 16.0 + ry, 1, 1), RajzProg.SZINEK[Beall.rajz[ry * 56 + rx]])
	# alul a szöveg: hol jár, mit visz, mennyi ereje van; mellette az életek, süvegben
	var f := Color("eef2ee")
	Iras.rajzol(self, NEV[terem], Vector2(12, 122), Color("f6d06a"))
	Iras.rajzol(self, "JE DRAAGT DE SLEUTEL." if kulcs else "DE DEUR IS OP SLOT." if _t - _zar < 1.6 else "JE DRAAGT NIETS.", Vector2(12, 131), f)
	Iras.rajzol(self, "KRACHT.....%d" % ceili(maxf(ero, 0.0) * 100.0) + " %", Vector2(12, 140), f if ero > 0.3 else Color("ff6a62"))
	for i in elet:
		_p(94 + i * 8, 67, 6, 1, SZIN.b); _p(95 + i * 8, 65, 4, 2, SZIN.b); _p(96 + i * 8, 63, 2, 2, SZIN.b); _p(95 + i * 8, 66, 4, 1, Color("f6d06a"))
	if _halal < 0.0:
		var leb := sin(_t * 3.4) * 0.8
		for s in FIG.size():
			for q in 7:
				var c: String = FIG[s][q]
				if SZIN.has(c) and not (ero < 0.35 and int(_t * 7.0) % 3 == 0 and c == "r"):
					_p(x + (q if _nez > 0.0 else 6 - q), y + leb + s, 1, 1, SZIN[c])
		for i in 3:
			_p(x + 3 + sin(_t * 6.0 + i * 2.0) * 3.0, y + 11 + i * 1.5 + leb, 1, 1, Color("bdb2c4", 0.7 - i * 0.2))
	else:
		# elmerül, a terem elsötétül
		var u := minf(1.0, _halal / 1.6)
		for i in 12:
			_p(x + 3 + sin(i * 2.3 + _halal * 6.0) * (3.0 + u * 9.0), y + 6 - u * (4.0 + i * 1.6), 1, 1, Color("eef2ee").lerp(Color("4c7490"), u))
		draw_rect(Rect2(0, 0, 240, 120), Color(0.03, 0.02, 0.06, u * 0.85))
