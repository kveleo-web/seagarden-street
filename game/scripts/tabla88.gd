class_name Tabla88
extends Node2D
# Elektromos mátrixtábla a FLIDA illatpolcán, 1988 (Virág, 2026-12-29): fehér izzók sötét lapon, dőlt név, futó sor, kevés képkocka.
# A két nő beszélgetése a szomszédokról itt parfümreklám: a hangjuk a táblából szól (hang/flida_duft.ogg, tools/flida_hang.py), az ő szavaik futnak rajta.
# Németül van, és semmi nem magyarázza. A polcon egy pont egy képpont, közelről (kozel) ugyanaz a rajz hatszoros ráccsal, kerek pontokkal.

const W := 80
const H := 45
const HOL := Vector2(353, 111)
const FOKOK := [Color("1c1b22"), Color("484750"), Color("9c9a9e"), Color("f6f1e4")]      # fehér izzók: a piros verekedett a bolt magentájával (Virág, 2026-12-29)
const ELO := 9.0      # ennyi ideig csak reklám; itt szólalnak meg (tools/flida_hang.py ugyanennyi csendet hagy)
const HOSSZ := 72.0
# mettől, mi látszik, mi fut alatta. Rendes krémreklámként indul, a szlogenek csúsznak át a két nő mondataiba, a pontok pedig egyik képből a másikba.
const RESZEK := [
	[0.0, "krem", "ZART.   REIN."],
	[5.6, "uveg", "EXTRA ZART.   EXTRA REIN.   WEISS EXTRA.   GRÜN EXTRA."],
	[21.6, "hazak", "NEU.   DIE NACHBARN."],
	[31.8, "auto", "NEU.   EIN WAGEN VOR DER TÜR."],
	[39.2, "backer", "NUR FÜNF MINUTEN TÄGLICH.   ZUM BÄCKER."],
	[47.6, "ablak", "FRISCHE LUFT FÜR IHR KIND.   GAR NIE."],
	[56.8, "nev", "SEIT ZWANZIG JAHREN."]]
const ATALAKUL := 1.5
const PEREC := ["..#####.....#####..", ".##...##...##...##.", "##.....##.##.....##", "##......###......##", "##......###......##", "##.....##.##.....##", ".##...##...##...##.", ".##..##.....##..##.", "..####.......####..", "...###.......###...", "....###########....", "......#######......"]
const DOLT := {      # 7x9-es, vastag betűk; soronként egy képponttal dőlnek
	"A": ["..###..", ".##.##.", "##...##", "##...##", "#######", "##...##", "##...##"],
	"M": ["##...##", "###.###", "#######", "##.#.##", "##...##", "##...##", "##...##"],
	"P": ["######.", "##...##", "##...##", "######.", "##.....", "##.....", "##....."],
	"H": ["##...##", "##...##", "##...##", "#######", "##...##", "##...##", "##...##"],
	"F": ["#######", "##.....", "##.....", "#####..", "##.....", "##.....", "##....."],
	"I": ["##", "##", "##", "##", "##", "##", "##"],
	"D": ["#####..", "##..##.", "##...##", "##...##", "##...##", "##..##.", "#####.."],
	"L": ["##.....", "##.....", "##.....", "##.....", "##.....", "##.....", "#######"],
	"E": ["#######", "##.....", "##.....", "#####..", "##.....", "##.....", "#######"],
	"U": ["##...##", "##...##", "##...##", "##...##", "##...##", "##...##", ".#####."],
	"R": ["######.", "##...##", "##...##", "######.", "##.##..", "##..##.", "##...##"]}

var t := 0.0
var fut := false      # szól a hang, és halad a reklám; különben a név áll a táblán
var _kep: Image
var _tex: ImageTexture
var _lep := -1

func _ready() -> void:
	position = HOL
	_kep = Image.create(W, H, false, Image.FORMAT_RGBA8)
	_rajz()
	_tex = ImageTexture.create_from_image(_kep)

func _process(dt: float) -> void:
	t += dt
	if fut and t > HOSSZ:
		fut = false
	if int(t * 12.0) != _lep:      # tizenkét állapot másodpercenként: ennyit tudott
		_lep = int(t * 12.0)
		_rajz()
		_tex.update(_kep)
		queue_redraw()

func indul() -> void:
	t = 0.0
	fut = true
	_uti = -1

func _draw() -> void:
	draw_rect(Rect2(-3, -3, W + 6, H + 6), Color("2a2730"))
	draw_rect(Rect2(-3, -3, W + 6, 1), Color("6a646c"))
	draw_rect(Rect2(-3, H + 2, W + 6, 1), Color("140e16"))
	draw_texture(_tex, Vector2.ZERO)

func kep() -> Texture2D:
	return _tex

func _p(x: float, y: float, w: float, h: float, f := 2) -> void:
	_kep.fill_rect(Rect2i(Rect2(floorf(x), floorf(y), w, h)).intersection(Rect2i(0, 0, W, H)), FOKOK[f])

func _betuk(s: String, x: float, y: int, f := 3) -> void:
	for ch in s:
		if ch == " ":
			x += Betuk.SZOKOZ + Betuk.KOZ
			continue
		var b: Array = Betuk.betu(ch)
		if x > -12 and x < W:
			for p in b[0]:
				_p(x + p.x, y + p.y, 1, 1, f)
		x += int(b[1]) + Betuk.KOZ

func _rajz() -> void:
	_kep.fill(FOKOK[0])
	if not fut:
		_nev(fposmod(t, 9.0), 10)
		return
	var i := 0
	while i < RESZEK.size() - 1 and t >= RESZEK[i + 1][0]:
		i += 1
	var u: float = t - RESZEK[i][0]
	var mp: float = (RESZEK[i + 1][0] if i < RESZEK.size() - 1 else HOSSZ) - RESZEK[i][0]
	if i > 0 and u < ATALAKUL:
		_vandorol(i, u)
	else:
		_resz(i, u, mp)
	var s: String = RESZEK[i][2]
	_p(0, 34, W, 1, 1)
	_betuk(s, floorf(W - 4 - u / mp * (Iras.szeles(s) + W * 0.55)), 38)

func _resz(i: int, u: float, mp: float) -> void:
	match RESZEK[i][1]:
		"krem": _krem(u)
		"uveg": _uveg(u)
		"hazak": _hazak(u)
		"auto": _auto(u)
		"backer": _backer(u, mp)
		"ablak": _ablak(u)
		"nev": _nev(u, 6)

# a pontok átvándorolnak az előző képből a következőbe
var _utak := []
var _uti := -1
func _pontok(i: int, u: float, mp: float) -> Array:
	_kep.fill(FOKOK[0])
	_resz(i, u, mp)
	var o := []
	for x in W:      # oszloponként, hogy a szomszédok együtt menjenek
		for y in 34:
			var f := _fok(x, y)
			if f > 0:
				o.append(Vector3(x, y, f))
	return o

func _fok(x: int, y: int) -> int:
	var c := _kep.get_pixel(x, y)
	return 0 if c.r < 0.2 else 1 if c.r < 0.45 else 2 if c.r < 0.8 else 3

func _vandorol(i: int, u: float) -> void:
	if _uti != i:
		_uti = i
		var a := _pontok(i - 1, RESZEK[i][0] - RESZEK[i - 1][0], RESZEK[i][0] - RESZEK[i - 1][0])
		var b := _pontok(i, ATALAKUL, (RESZEK[i + 1][0] if i < RESZEK.size() - 1 else HOSSZ) - RESZEK[i][0])
		_utak = []
		var n := maxi(a.size(), b.size())
		for k in n:
			_utak.append([a[k * a.size() / n], b[k * b.size() / n]])
		_kep.fill(FOKOK[0])
	for q in _utak:
		var h: float = clampf(u / ATALAKUL * 1.5 - (q[0] as Vector3).x / W * 0.5, 0.0, 1.0)
		h = h * h * (3.0 - 2.0 * h)
		var v: Vector3 = (q[0] as Vector3).lerp(q[1], h)
		_p(roundf(v.x), roundf(v.y - sin(h * PI) * 3.0), 1, 1, roundi(v.z))

# a tégely: rózsa a hasán, a teteje fölemelkedik, a krém csúcsa kilátszik; fénycsík fut végig rajta
func _krem(u: float) -> void:
	var fel := roundi(clampf(u - 1.2, 0.0, 1.0) * 7.0)
	_p(24, 9 - fel, 32, 1, 3); _p(23, 10 - fel, 34, 5, 2); _p(23, 15 - fel, 34, 1, 3)
	for k in 8:
		_p(26 + k * 4, 11 - fel, 1, 3, 1)
	if fel > 2:      # a krém habja
		_p(27, 15, 26, 1, 3); _p(31, 14, 17, 1, 3); _p(36, 13, 8, 1, 3); _p(39, 12, 3, 1, 3)
	_p(25, 16, 30, 1, 2)
	_p(22, 17, 36, 1, 3); _p(21, 18, 1, 12, 2); _p(58, 18, 1, 12, 2); _p(22, 30, 36, 1, 3); _p(22, 18, 36, 12, 1)
	for q in [[38, 19, 4, 1], [36, 20, 2, 2], [42, 20, 2, 2], [39, 21, 3, 1], [38, 22, 1, 2], [41, 22, 1, 1], [35, 22, 1, 3], [44, 22, 1, 3], [39, 24, 3, 1], [36, 25, 2, 1], [42, 25, 2, 1], [38, 26, 4, 1], [31, 25, 3, 1], [32, 26, 3, 1], [46, 25, 3, 1], [45, 26, 3, 1]]:
		_p(q[0], q[1], q[2], q[3], 3)
	var f := int(fposmod(u, 2.6) * 34.0)
	for y in 11:
		var x := 22 + f - y / 2
		if x > 21 and x < 57:
			_p(x, 18 + y, 2, 1, 2)
	_csillan(66, 8, u); _csillan(13, 14, u + 0.5); _csillan(68, 24, u + 0.9)

# a flakon: váll, nyak, csiszolt kupak; a szint benne leng
func _flakon(x: int, y: int, u: float) -> void:
	_p(x + 5, y, 8, 6, 2); _p(x + 6, y + 1, 2, 4, 3)
	_p(x + 7, y + 6, 4, 2, 1)
	_p(x + 2, y + 8, 14, 1, 2); _p(x + 1, y + 9, 16, 1, 2)
	_p(x, y + 10, 1, 14, 2); _p(x + 17, y + 10, 1, 14, 2); _p(x + 1, y + 24, 16, 1, 2)
	for i in 16:
		var f := roundi(sin(u * 2.4 + i * 0.35) * 1.4)
		_p(x + 1 + i, y + 15 + f, 1, 9 - f, 1)
		_p(x + 1 + i, y + 15 + f, 1, 1, 3)
	_p(x + 3, y + 11, 1, 11, 3)

# üvegek hullanak két ládába, külön a kupakok
func _uveg(u: float) -> void:
	_flakon(31, 4, u)
	for o in 2:
		var x := 6 + o * 54
		_p(x, 22, 1, 10); _p(x + 13, 22, 1, 10); _p(x, 32, 14, 1)
		if o == 1:
			_p(x + 1, 26, 12, 6, 1)
		var q := fposmod(u * 0.8 + o * 0.5, 1.0)
		var y := -8.0 + q * q * 32.0
		_p(x + 5, y, 2, 3, 2 + o); _p(x + 4, y + 3, 4, 6, 2 + o)
		if o == 0:
			_p(x + 5, y + 4, 2, 4, 0)
	var k := fposmod(u * 0.8 + 0.25, 1.0)      # a kupak
	_p(24, -3.0 + k * k * 36.0, 3, 2, 3)

# egyforma házak; az ajtókban mindenki integet
func _hazak(u: float) -> void:
	for h in 3:
		var x := 3 + h * 26
		for y in 7:
			_p(x + 10 - y * 1.6, 4 + y, 2 + floorf(y * 3.2), 1, 2)
		_p(x + 1, 11, 1, 20); _p(x + 20, 11, 1, 20)
		_p(x + 4, 14, 5, 5, 3 if h == 1 or int(u * 0.7) % 3 != h else 1)
		_p(x + 12, 17, 7, 14, 1)
		_p(x + 14, 19, 3, 3, 3); _p(x + 14, 23, 3, 5, 3); _p(x + 14, 28, 1, 3, 3); _p(x + 16, 28, 1, 3, 3)
		var fel := int(u * 4.0 + h) % 2 == 0
		_p(x + 17, 20 if fel else 22, 1, 3, 3); _p(x + 18, 18 if fel else 21, 1, 2, 3)
	_p(0, 31, W, 1, 2)

func _kocsi(x: float, y: int, u: float, all := false) -> void:
	_p(x + 12, y, 20, 1, 3); _p(x + 10, y + 1, 1, 2, 3); _p(x + 8, y + 3, 1, 2, 3); _p(x + 32, y + 1, 1, 2, 3); _p(x + 34, y + 3, 1, 2, 3); _p(x + 21, y + 1, 1, 5, 3)
	_p(x + 12, y + 2, 8, 3, 1); _p(x + 23, y + 2, 8, 3, 1)
	_p(x + 1, y + 6, 47, 1, 3); _p(x, y + 7, 49, 5, 2); _p(x, y + 9, 49, 1, 3)
	for k in [9, 38]:
		_p(x + k - 5, y + 9, 11, 5, 0)
		_p(x + k - 2, y + 9, 5, 1, 3); _p(x + k - 3, y + 10, 7, 4, 3); _p(x + k - 2, y + 14, 5, 1, 3)
		_p(x + k + (0 if all else [-1, 0, 1, 0][int(u * 8.0) % 4]), y + 11 + ([0, -1, 0, 1][int(u * 8.0) % 4] if not all else 0), 1, 2, 0)
	_p(x + 47, y + 7, 2, 2, 3)

func _csillan(x: int, y: int, u: float) -> void:
	var r := int(clampf(sin(u * 5.0) * 4.0, 0.0, 3.0))
	if r > 0:
		_p(x - r, y, r * 2 + 1, 1, 3); _p(x, y - r, 1, r * 2 + 1, 3)

# hosszú, fényes kocsi begördül, megáll, csillan
func _auto(u: float) -> void:
	var x := roundf(lerpf(-52.0, 15.0, 1.0 - pow(1.0 - clampf(u / 2.6, 0.0, 1.0), 3.0)))
	_p(0, 31, W, 1, 2)
	_kocsi(x, 15, u, u > 2.4)
	if u > 2.6:
		_csillan(int(x) + 31, 13, u); _csillan(int(x) + 48, 19, u + 0.8)

# a nagy kocsi és a perec közt pár centi az út
func _backer(u: float, mp: float) -> void:
	_p(0, 31, W, 1, 2)
	for y in PEREC.size():
		for x in PEREC[y].length():
			if PEREC[y][x] == "#":
				_p(58 + x, 3 + y, 1, 1, 3)
	_p(67, 0, 1, 4, 1)
	_p(57, 18, 1, 13); _p(77, 18, 1, 13); _p(57, 18, 21, 1); _p(60, 21, 14, 7, 1)
	_kocsi(roundf(lerpf(-10.0, 5.0, clampf(u / mp * 1.5, 0.0, 1.0))), 15, u, u / mp > 0.66)
	if u > 3.0:      # gyalog és biciklivel gyorsabbak
		var b := fposmod((u - 3.0) * 34.0, 130.0) - 20.0
		_p(b, 27, 4, 1, 3); _p(b - 1, 28, 1, 2, 3); _p(b + 4, 28, 1, 2, 3); _p(b, 30, 4, 1, 3)
		_p(b + 9, 27, 4, 1, 3); _p(b + 8, 28, 1, 2, 3); _p(b + 13, 28, 1, 2, 3); _p(b + 9, 30, 4, 1, 3)
		_p(b + 3, 25, 7, 1, 3); _p(b + 5, 19, 3, 6, 3); _p(b + 6, 16, 3, 3, 3); _p(b + 8, 21, 3, 1, 3)

# egy ablak, benne egy gyerek; kint levelek szállnak
func _ablak(u: float) -> void:
	_p(24, 1, 32, 29, 2); _p(26, 3, 28, 25, 0); _p(23, 30, 34, 2, 3)
	for y in 25:      # a függöny
		var f := 3 + y / 6 + roundi(sin(u * 1.2 + y * 0.3) * 0.7)
		_p(26, 3 + y, f, 1, 1); _p(54 - f, 3 + y, f, 1, 1)
	_p(37, 12, 6, 1, 3); _p(36, 13, 8, 5, 3); _p(37, 18, 6, 1, 3); _p(39, 19, 2, 2, 2)      # fej, nyak, váll
	_p(35, 21, 10, 1, 3); _p(34, 22, 12, 6, 3); _p(39, 22, 2, 6, 2)
	if int(u * 0.8) % 3 == 1:      # a tenyere az üvegen
		_p(47, 17, 3, 3, 3); _p(47, 16, 1, 1, 3); _p(49, 16, 1, 1, 3); _p(46, 20, 2, 2, 3)
	for i in 7:
		var x := fposmod(i * 29.0 + u * (15.0 + i * 2), 100.0) - 10.0
		if x > 20 and x < 57:
			continue
		var y := 4.0 + i * 4 + sin(u * 2.0 + i) * 2.0
		_p(x, y, 2, 1, 3); _p(x + 1, y + 1, 2, 1, 2)

func _nev(u: float, y0: int) -> void:
	var s := "FLIDA"      # az AMPHLEURA későbbi utazásokhoz van eltéve (Virág, 2026-12-30)
	var bx := 5
	for i in s.length():
		if u < 0.2 * i:
			break
		var d: Array = DOLT[s[i]]
		for y in 7:
			for x in d[y].length():
				if x == 3 and s[i] != "I":      # keskenyebb betű, hogy ne érjenek össze
					continue
				if d[y][x] == "#":
					_p(bx + (x if x < 3 or s[i] == "I" else x - 1) * 2 + (6 - y) / 2, y0 + y * 2, 2, 2, 3 if int(u * 6.0) - 9 != i else 2)
		bx += 7 if s[i] == "I" else 15
	if u > 1.4:
		_p(4, y0 + 17, minf(70.0, (u - 1.4) * 90.0), 1, 2)
	if fut and u > 2.2:
		for i in 16:      # leszálló permet
			_p(fposmod(i * 23.0, 74.0) + 3, y0 + 19 + fposmod(i * 5.0 + u * 6.0, 9.0), 1, 1, 1 + i % 3)

# --- közelről ---
class Kozel extends Node2D:
	var tabla: Tabla88
	var kesz := false
	var _t := 0.0
	func _process(dt: float) -> void:
		_t += dt
		if _t > 2.0 and not tabla.fut:
			kesz = true
		queue_redraw()
	func _input(e: InputEvent) -> void:
		if e.is_echo():
			return
		if e.is_action_pressed("ok") or e.is_action_pressed("megse") or (e is InputEventMouseButton and e.pressed):
			get_viewport().set_input_as_handled()
			if _t > 0.35:
				kesz = true
	func _draw() -> void:
		draw_texture_rect(tabla.kep(), Rect2(0, 0, 480, 270), false)
		var hez := Color("0f0e13")
		for x in 81:
			draw_rect(Rect2(x * 6 - 1, 0, 2, 270), hez)
		for y in 46:
			draw_rect(Rect2(0, y * 6 - 1, 480, 2), hez)
		draw_texture_rect(sarok(), Rect2(0, 0, 480, 270), true)
	static var _s: ImageTexture
	static func sarok() -> Texture2D:      # a pontok lekerekített sarka
		if _s == null:
			var k := Image.create(6, 6, false, Image.FORMAT_RGBA8)
			for p in [[1, 1], [4, 1], [1, 4], [4, 4]]:
				k.set_pixel(p[0], p[1], Color("0f0e13"))
			_s = ImageTexture.create_from_image(k)
		return _s

func kozel(j: Jelenet) -> void:
	var k := Kozel.new()
	k.tabla = self
	k.z_index = 70
	k.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	k.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	j.ui.add_child(k)
	while is_instance_valid(k) and not k.kesz:
		await j.get_tree().process_frame
	if is_instance_valid(k):
		k.queue_free()
