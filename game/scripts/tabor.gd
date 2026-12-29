extends Jelenet
# 3. fejezet, a tábor délutánjai (Virág, 2026-12-26). Délután minden csoport együtt van: táncosok, kézművesek, szobrászok.
# Esik, ezért a színházteremből mozi lesz: Bluem leengedi a vásznat és elsötétíti az ablakot.
# Két délután ugyanaz a film. Elsőre a többiek mondják előre a sorokat, másodszorra Bluem is velük, aztán
# elmegy a hang, és Bluem lesz az óriás hangja. A film címe nem hangzik el, a képei sajátok.
# A végén üres a vászon: kézárnyékok, aztán a balettos lány átsétál a fényen. Innen megy tovább a szóló.

const VASZON := Rect2(85, 32, 232, 130)
const LENCSE := Vector2(398, 224)
const SOROK := ["tb_a1", "tb_a2", "tb_a3"]
# ami a sor után jön: [ki mondja, mit]; -1 = az óriás, a többi a nézőtér indexe
const VALASZOK := [
	[[10, "tb_b1"], [-1, "tb_c1"], [10, "tb_d1"]],
	[[6, "tb_b2"], [-1, "tb_c2"]],
	[[6, "tb_b3"], [-1, "tb_c3"], [6, "tb_d3"], [-1, "tb_e3"], [6, "tb_f3"]]]
const PAPIR := Color("f2e6c8")

var gyorsan := false                  # próbához: rögtön a mozi
var vissza := false                   # próbához: a második délutántól
var _apro: Texture2D = load("res://art/fejezet3/tabor_apro.png")
var _asztal: Rajz
var _eso: Node2D
var _targyak: Texture2D = load("res://art/fejezet3/tabor_targyak.png")
var _jar: AnimatedSprite2D           # láthatatlan: ezt mozgatja a közös séta, Bluem rajza ezt követi
var _bl: Tancos.Alak
var _bent: Array = []                # a gyerekek a világos teremben: {n, p, i}
var _nezo: Array = []                # a nézőtéren: {n, sor, i, a}
var _szekek: Array = []
var _sotet: ColorRect
var _fedo: ColorRect
var _film: Sprite2D
var _agyag := [1, 0]
var _agyag_ugras := 0.0
var _gyongy := 0.0
var _le := 0.0                       # a vászon ennyire van lent
var _le_cel := 0.0
var _pokroc := 0.0                   # a takaró az ablakon
var _mozi := 0.0                     # 0: terem, 1: nézőtér
var _veti := 0.0                     # a gép fénye
var _kepkocka := 0
var _nap := 0
var _kar := 0.0                      # a kórus karja
var _bl_kar := 0.0
var _agyag_fel := 0.0
var _fordul := 0.0                   # összenéznek
var _kez := 0.0                      # Bluem keze a fényben
var _kez_mi := 0
var _kezek := 0.0                    # a többiek keze a végén
var _lany := -1.0
var _lany_x := 0.0
var _arny: Tancos.Alak
var _ido := 0.0
var _kep_ido := 0.0
var _kor := 0
var _valasz: Array = []
var _sel := 0
var _rect: Array = []
var _valaszt_be := 0.0
var _szamol := 0                     # az előtét száma
var _szamol_t := 0.0
var _felirat := ""                   # amit az óriás mond, a vászon alján
var _beszel := false
const FIU := 6                       # az ablaknál áll
signal _dontott(i)

func _ready() -> void:
	super._ready()
	var t: Texture2D = load("res://art/fejezet3/tabor_terem.png")
	hatter(t)
	_eso = Hatas.uj("zapor", [Rect2(428, 62, 40, 120)], 26, [Color(0.75, 0.83, 0.92, 0.34), Color(0.85, 0.9, 0.97, 0.22)])
	_eso.z_index = -9
	add_child(_eso)
	Ablak.uj(self, [Rect2(428, 62, 40, 120)], [{"mi": "roka", "ido": 9.0, "y": 178.0}, {"mi": "macska", "ido": 12.0, "y": 178.0}], -9, 3.0)
	Rajz.uj(self, -8, _pokroc_rajz)
	_sotet = ColorRect.new()
	_sotet.color = Color(0.03, 0.025, 0.08, 0.0)
	_sotet.size = Vector2(480, 270)
	_sotet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sotet.z_index = -8
	add_child(_sotet)
	Rajz.uj(self, -7, _vaszon_rajz)
	_film = Sprite2D.new()
	_film.texture = load("res://art/fejezet3/mozi_film.png")
	_film.centered = false
	_film.region_enabled = true
	_film.position = VASZON.position
	_film.z_index = -7
	_film.visible = false
	add_child(_film)
	_arny = Tancos.Alak.new(null, -6)
	_arny.modulate = Color(0.0, 0.0, 0.0, 0.0)
	add_child(_arny)
	Rajz.uj(self, -6, _kezarny_rajz)
	Rajz.uj(self, -6, _felirat_rajz)
	_asztal = Rajz.uj(self, 1, _asztal_rajz)
	Rajz.uj(self, 6, _fenysugar)
	_terem_nepe()
	_nezoter()
	_jar = figura("bluem_nagy", 336.0, 236.0, true)
	_jar.visible = false
	_bl = Tancos.Alak.new(elfeny_anyag, 3)
	_bl.set_meta("mag", 48)
	add_child(_bl)
	_fedo = ColorRect.new()
	_fedo.color = Color(0.03, 0.03, 0.05, 0.0)
	_fedo.size = Vector2(480, 270)
	_fedo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fedo.z_index = 30
	add_child(_fedo)
	var v := Node2D.new()
	v.draw.connect(_valasz_rajz.bind(v))
	v.z_index = 40
	ui.add_child(v)
	set_meta("valasz", v)
	Beall.hatterhang("eso", -14.0)
	_fut()

# --- a gyerekek ---
# csoport: 0 szobrász (agyagos köpeny), 1 kézműves (színes póló), 2 táncos (dressz)
func _gyerek(csoport: int, i: int, fiu := false) -> Dictionary:
	var a: Dictionary = Tancos.bluem([0.1, 0.22, 0.05, 0.28, 0.16][i % 5])
	a.szoknya = 0.0
	a.ujj = [1.5, 0.65, 0.0][csoport]
	a.haj = "konty" if csoport == 2 else ["copf", "bob", "rovid"][i % 3]
	a.ruha = [
		[["78716a", "9a928a", "bcb3a8"], ["57534e", "78716a", "9a928a"], ["6c8e9a", "8a989e", "b4c0c2"]],
		[["a85a1e", "e08a2a", "f6b85a"], ["2c6638", "3f7e44", "62a052"], ["286e82", "358a98", "4aa4aa"]],
		[["7a2652", "a8386e", "c85690"], ["1e1520", "45303e", "644656"], ["463e66", "675d86", "9087a6"]]][csoport][i % 3]
	a.harisnya = [["222a3e", "2e3a54", "3e4c6a"], ["9a644c", "daa07c", "e8b896"], ["a5739a", "d6929e", "f0bba8"]][csoport]
	a.hajsz = [["2c241e", "43362a", "5a4938"], ["8c7a52", "b8a172", "d8c596"], ["3a1610", "5c2018", "802c1e"], ["1e1520", "2e1f2c", "45303e"], ["6a4026", "8a5632", "a46c3e"]][(i * 2 + csoport) % 5]
	if fiu:
		a.haj = "sapka" if i % 4 == 3 else "fiu"
		a.sapkasz = [["6a1a26", "a8202e", "e0303c"], ["1f3a5a", "2f5677", "4c7490"]][i % 2]
		a.wt = [a.wt[0] * 0.96, a.wt[1] * 1.06, a.wt[2] * 1.12]
		if csoport == 1:
			a.harisnya = ["222a3e", "2e3a54", "3e4c6a"]
			a.szoknya = 0.0
	return a

func _uj_alak(x: float, y: float, z: int) -> Tancos.Alak:
	var n := Tancos.Alak.new(elfeny_anyag, z)
	n.position = Vector2(x, y)
	n.set_meta("mag", 48)
	add_child(n)
	return n

const ULES := {"t": 12.0, "hd": 14.0, "c1": 128.0, "l1": 38.0, "s1": 88.0, "c2": 122.0, "l2": 34.0, "s2": 88.0, "k1": 52.0, "a1": 86.0, "k2": 44.0, "a2": 82.0, "r": 1.0}
const TOROKULES := {"t": 10.0, "hd": 18.0, "c1": 92.0, "l1": -72.0, "s1": 60.0, "c2": 84.0, "l2": -64.0, "s2": 50.0, "k1": 40.0, "a1": 78.0, "k2": 34.0, "a2": 74.0, "r": 1.0}
const PADON := {"t": 10.0, "c1": 88.0, "l1": 4.0, "s1": 70.0, "c2": 84.0, "l2": -4.0, "s2": 66.0, "k1": 34.0, "a1": 70.0, "k2": 30.0, "a2": 66.0, "r": 1.0}
const GYUR := {"t": 9.0, "hd": 12.0, "k1": 42.0, "a1": 84.0, "k2": 36.0, "a2": 78.0, "r": 1.0}
const NYUJT := {"t": 66.0, "hd": 8.0, "c1": 88.0, "l1": 88.0, "s1": 150.0, "c2": 84.0, "l2": 86.0, "s2": 146.0, "k1": 78.0, "a1": 84.0, "k2": 74.0, "a2": 80.0, "r": 1.0}

func _terem_nepe() -> void:
	for g in [[92.0, 224.0, GYUR, 0.0, 0, 0], [160.0, 224.0, GYUR, 180.0, 0, 1], [206.0, 240.0, TOROKULES, 0.0, 1, 0], [258.0, 238.0, ULES, 180.0, 1, 1], [292.0, 214.0, NYUJT, 0.0, 2, 2], [382.0, 200.0, PADON, 180.0, 2, 0], [419.0, 214.0, {"r": 1.0}, 180.0, 1, 3]]:
		var p := Tancos._teljes(g[2])
		p.f = g[3]
		_bent.append({"n": _uj_alak(g[0], g[1], 0 if g[1] < 230.0 else 2), "p": p, "a": _gyerek(g[4], g[5], _bent.size() in [1, 3, FIU])})

func _nezoter() -> void:
	for s in 2:
		var sz := Sprite2D.new()
		sz.texture = load("res://art/fejezet3/tabor_szekek_%d.png" % s)
		sz.centered = false
		sz.z_index = -4 if s == 0 else 4
		add_child(sz)
		_szekek.append(sz)
	for i in 9:
		if i == 4:
			continue      # egy üres hely, ahonnan jobban látni
		_nezo.append({"n": _uj_alak(75.0 + 38.0 * i, 247.0, -5), "y": 247.0, "a": _gyerek([0, 2, 1, 1, 0, 2, 0, 1, 2][i], i, i in [2, 6, 7]), "i": i, "cs": [0, 2, 1, 1, 0, 2, 0, 1, 2][i]})
	for i in 7:
		_nezo.append({"n": _uj_alak(57.0 + 46.0 * i, 277.0, 3), "y": 277.0, "a": _gyerek([1, 0, 0, 2, 1, 0, 2][i], i + 2, i in [0, 1, 5]), "i": i + 9, "cs": [1, 0, 0, 2, 1, 0, 2][i]})
	_nezoter_hely()

func _nezoter_hely() -> void:
	var le := roundf((1.0 - _mozi) * 90.0)
	for n in _nezo:
		n.n.visible = _mozi > 0.0
		n.n.position.y = n.y + le
	for s in _szekek:
		s.visible = _mozi > 0.0
		s.position.y = le
		s.modulate = Color(0.72, 0.66, 0.84).lerp(Color(1.0, 0.92, 0.86), _veti * 0.6)

# --- rétegek ---
func _pokroc_rajz(r: Rajz) -> void:
	if _pokroc <= 0.0:
		return
	var h := roundf(_pokroc * 130.0)
	for x in 50:
		var u := sin(x * 0.55) + 0.5 * sin(x * 0.23 + 1.0)
		var c := Color("4a1a34") if u < -0.4 else (Color("7a2652") if u > 0.9 else Color("5c2034"))
		r.p(423 + x, 57, 1, h - (1 if u < -0.4 else 0), c)
	r.p(423, 57 + h - 5, 50, 1, Color("a8386e"))

func _vaszon_rajz(r: Rajz) -> void:
	if _le <= 0.0:
		return
	var h := roundf(_le * (VASZON.end.y + 5 - 12))
	var teli := _veti > 0.5 and not _film.visible
	var c := Color("bcb3a8").lerp(Color("5a5474"), clampf(_sotet.color.a, 0.0, 1.0))
	if teli:
		c = PAPIR.darkened(0.03 if int(_ido * 11.0) % 5 == 0 else 0.0)
	r.p(VASZON.position.x - 5, 12, VASZON.size.x + 10, h, Color("0a0c15"))
	if h > 24.0:
		r.p(VASZON.position.x, 32, VASZON.size.x, maxf(0.0, minf(h - 24.0, VASZON.size.y)), c)
	if _szamol > 0:
		var k := VASZON.get_center()
		Kocka.kor(r, k, 46.0, Color("d8c596"))
		Kocka.sokszog(r, _cikk(k, 46.0, clampf(_szamol_t / 0.62, 0.02, 1.0)), Color("b8a172"))
		Kocka.iv(r, k, 46.0, Color("43362a"), 2.0)
		Kocka.iv(r, k, 38.0, Color("43362a"), 1.0)
		r.p(VASZON.position.x, k.y, VASZON.size.x, 1, Color("43362a"))
		r.p(k.x, VASZON.position.y, 1, VASZON.size.y, Color("43362a"))
		var sz := str(_szamol)
		Iras.rajzol(r, sz, k - Vector2(Iras.szeles(sz, 5) / 2.0, 17), Color("2c241e"), 5)
	r.p(VASZON.position.x - 7, 12 + h, VASZON.size.x + 14, 3, Color("6a4026"))
	r.p(VASZON.position.x - 7, 12 + h, VASZON.size.x + 14, 1, Color("a46c3e"))
	# a színpad szélén naponta készül egy agyagfej
	if _mozi > 0.5:
		for i in _nap + 1:
			r.draw_texture_rect_region(_apro, Rect2(112 + i * 26, 175, 16, 20), _agyag_resz([1, 2, 3][_nap - i]), Color(0.62, 0.56, 0.7).lerp(Color.WHITE, _veti * 0.45))

func _cikk(k: Vector2, sugar: float, u: float) -> PackedVector2Array:
	var p := PackedVector2Array([k])
	for i in 25:
		p.append(k + Vector2.from_angle(-PI / 2.0 + TAU * u * i / 24.0) * sugar)
	return p

# filmfelirat a vászon alján
func _felirat_rajz(r: Rajz) -> void:
	if _felirat == "" or not _film.visible:
		return
	var w := Iras.szeles(_felirat)
	var x := roundf(VASZON.get_center().x - w / 2.0)
	r.p(x - 5, VASZON.end.y - 19, w + 10, 14, Color("1e1520"))
	Iras.rajzol(r, _felirat, Vector2(x, VASZON.end.y - 16), Color("f6e2a0"))

func _agyag_resz(n: int) -> Rect2:
	return Rect2(144 + (n % 2) * 16, (n / 2) * 20, 16, 20)

func _asztal_rajz(r: Rajz) -> void:
	if _mozi > 0.0:
		return
	var t := _apro
	# bakra tett deszka, rajta két készülő fej és egy vizes tál
	r.p(103, 206, 46, 1, Color("a46c3e")); r.p(103, 207, 46, 2, Color("6a4026"))
	for x in [108, 142]:
		for i in 17:
			r.p(x - i / 5, 209 + i, 2, 1, Color("4a2e1e"))
			r.p(x + i / 5, 209 + i, 2, 1, Color("4a2e1e"))
	r.draw_texture_rect_region(t, Rect2(107, 187 - roundf(_agyag_ugras * 3.0), 16, 20), _agyag_resz(_agyag[0]))
	r.draw_texture_rect_region(t, Rect2(144, 187, -16, 20), _agyag_resz(_agyag[1]))
	r.draw_texture_rect_region(t, Rect2(220, 219, 24, 20), Rect2(1, 51, 24, 20))
	r.draw_texture_rect_region(t, Rect2(228, 243, 16, 10), Rect2(28, 61, 16, 10))

func _kezarny_rajz(r: Rajz) -> void:
	if _veti < 0.5:
		return
	var t := _apro
	var sz := Color(1, 1, 1, 0.82)
	if _kez > 0.02:
		_kez_kep(r, t, _kez_mi, 252.0 + roundf(sin(_ido * 2.3) * 3.0), _kez, sz)
	if _kezek > 0.02:
		_kez_kep(r, t, 0, 96.0 + roundf(sin(_ido * 1.7) * 4.0), _kezek, sz)
		_kez_kep(r, t, 2, 150.0 + roundf(sin(_ido * 1.1 + 2.0) * 9.0), clampf(_kezek * 1.6 - 0.6, 0.0, 1.0), sz)
		_kez_kep(r, t, 1, 198.0 + roundf(sin(_ido * 2.0 + 1.0) * 3.0), clampf(_kezek * 2.2 - 1.2, 0.0, 1.0), sz)

# a kéz alulról jön be a képbe; ami a vászon alatt volna, azt nem rajzolja ki
func _kez_kep(r: Rajz, t: Texture2D, mi: int, x: float, u: float, c: Color) -> void:
	var h := roundf(48.0 * clampf(u, 0.0, 1.0))
	r.draw_texture_rect_region(t, Rect2(x, VASZON.end.y - h, 48, h), Rect2(mi * 48, 0, 48, h), c)

func _fenysugar(r: Rajz) -> void:
	if _mozi <= 0.0:
		return
	var le := roundf((1.0 - _mozi) * 90.0)
	r.draw_texture_rect_region(_targyak, Rect2(396, 200 + le, 84, 70), Rect2(396, 200, 84, 70), Color(0.62, 0.58, 0.74).lerp(Color.WHITE, _veti * 0.35))
	# két orsó
	for o in [Vector2(419, 197), Vector2(451, 199)]:
		var k: Vector2 = o + Vector2(0, le)
		Kocka.kor(r, k, 9.0, Color("131624"))
		Kocka.kor(r, k, 7.0, Color("30354c"))
		for i in 3:
			Kocka.kor(r, (k + Vector2.from_angle(_ido * 1.8 * _veti + i * TAU / 3.0) * 4.0).round(), 1.6, Color("0a0c15"))
		r.p(k.x, k.y, 1, 1, Color("7c8094"))
	if _veti <= 0.0:
		return
	var a := 0.075 * _veti * (0.86 if int(_ido * 11.0) % 5 == 0 else 1.0)
	var c := Color(1.0, 0.92, 0.72, a)
	Kocka.sokszog(r, PackedVector2Array([LENCSE + Vector2(0, -3), VASZON.position, Vector2(VASZON.position.x, VASZON.end.y), LENCSE + Vector2(0, 3)]), c)
	Kocka.sokszog(r, PackedVector2Array([LENCSE + Vector2(0, -3), VASZON.position, Vector2(VASZON.end.x, VASZON.position.y)]), Color(c, a * 0.6))
	for i in 22:      # por a fényben
		var u := fposmod(i * 0.137 + _ido * (0.008 + i % 4 * 0.003), 1.0)
		var v := fposmod(i * 0.381 + sin(_ido * 0.3 + i) * 0.05, 1.0)
		var p := LENCSE.lerp(Vector2(VASZON.position.x, lerpf(VASZON.position.y, VASZON.end.y, v)), u)
		r.p(p.x, p.y, 1, 1, Color(1.0, 0.95, 0.8, 0.34 * _veti))

# --- a történet ---
func _tw(cel: String, ertek: float, ido: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, cel, ertek, ido).set_trans(Tween.TRANS_SINE)
	await tw.finished

func _fut() -> void:
	await var_(0.8)
	if gyorsan or vissza:
		_le = 1.0
		_le_cel = 1.0
		_pokroc = 1.0
		await _atalakul()
	else:
		await _elokeszul()
	for n in range(1 if vissza else 0, 2):
		_nap = n
		await _delutan()
	await _arnyekok()
	vege.emit(null)

# Senki nem mondja meg, mi a teendő, és magától sem megy tovább (Virág, 2026-12-26: „maradjon titokzatos”, „ragadjon be”).
# A vászon és az ablak a kulcs; a kötél minden húzásra lejjebb engedi a vásznat.
func magatol() -> bool:
	return true if jatekos != null and (_le < 1.0 or _pokroc < 1.0) else super.magatol()

func _elokeszul() -> void:
	await mond(_bent[2].n, "tb_esik", {"auto": 1.3})
	hely(384, 414, _kotel, false, false, Vector2(399, 78))
	hely(424, 446, _ablakhoz, false, true, Vector2(448, 120))
	for h in helyek:      # itt senki nem árulja el, mi a dolga (Virág)
		h.fo = false
	targy(96, 160, _agyagos, Rect2(103, 184, 46, 26))
	targy(206, 252, _kosaras, Rect2(218, 214, 30, 40))
	iranyit(_jar, 70.0, 440.0, 44.0)
	sugo("sug_jar")
	while _le < 1.0 or _pokroc < 1.0:
		await get_tree().process_frame
	sugo("")
	elenged()
	await var_(0.5)
	await mond(_bent[4].n, "tb_villany", {"auto": 0.8})
	await _atalakul()

func _kotel() -> void:
	if _le_cel >= 1.0:
		return
	_le_cel = minf(1.0, _le_cel + 0.34)
	Beall.hang("kattan", -14.0, 0.6)
	create_tween().tween_property(self, "_bl_kar", 1.0, 0.18)
	await _tw("_le", _le_cel, 0.75)
	Beall.hang("dobban", -20.0, 1.5)
	await _tw("_bl_kar", 0.0, 0.22)

func _ablakhoz() -> void:
	create_tween().tween_property(self, "_bl_kar", 1.0, 0.25)
	await var_(0.25)
	Beall.hang("lepes", -10.0, 0.5)
	await _tw("_pokroc", 1.0, 0.7)
	await _tw("_bl_kar", 0.0, 0.3)

func _agyagos() -> void:
	if _agyag[0] < 3:
		_agyag[0] += 1
		_agyag_ugras = 1.0
		create_tween().tween_property(self, "_agyag_ugras", 0.0, 0.3)
		Beall.hang("lepes", -10.0, 0.6)
	await mond(_bent[0].n, ["", "", "tb_agyag1", "tb_agyag2"][_agyag[0]], {"auto": 1.3})

func _kosaras() -> void:
	Beall.hang("csippan", -20.0, 1.7)
	Mutatvany.szor(self, 3, 9, Rect2(230, 242, 12, 3), Vector2(-16, 16), Vector2(-46, -18), 130.0, 1.6, [Color("e0303c"), Color("f6b85a"), Color("62a052"), Color("c85690")], 255.0)
	await mond(_bent[3].n, "tb_kosar", {"auto": 1.3})

# a teremből nézőtér lesz: a villany elalszik, a széksorok alulról beúsznak, elindul a gép
func _atalakul() -> void:
	Beall.hang("kattan", -4.0, 0.7)
	_sotet.color.a = 0.86
	fenyforras([])
	for b in _bent:
		create_tween().tween_property(b.n, "modulate", Color(0.16, 0.14, 0.26), 0.15)
	_bl.modulate = Color(0.2, 0.18, 0.3)
	_asztal.modulate = Color(0.16, 0.14, 0.26)
	await var_(0.8)
	for i in 5:
		Beall.hang("lepes", -16.0, randf_range(0.8, 1.2))
		await var_(0.13)
	_fedo.color.a = 0.0
	await _tw_fedo(1.0, 0.35)
	for b in _bent:
		b.n.visible = false
	_bl.position = Vector2(379, 277)
	_bl.z_index = 3
	_mozi = 0.01
	create_tween().tween_property(self, "_mozi", 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	await _tw_fedo(0.0, 0.5)
	await var_(1.3)

func _tw_fedo(a: float, t: float) -> void:
	if t <= 2.0:
		await Beall.takar(_fedo, a > 0.5)
		return
	var tw := create_tween()
	tw.tween_property(_fedo, "color:a", a, t)
	await tw.finished

func _gep(be: bool) -> void:
	Beall.hang("kattan", -2.0, 1.0 if be else 0.7)
	_veti = 1.0 if be else 0.0
	_film.visible = false
	fenyforras([[Vector2(200, 110), 300.0, Color(1.0, 0.84, 0.6, 0.85)]] if be else [])
	if not be:
		return
	# előtét: visszaszámol, ahogy a régi tekercsek elején
	for i in [3, 2, 1]:
		_szamol = i
		_szamol_t = 0.0
		Beall.hang("csippan", -18.0, 0.8)
		await var_(0.62)
	_szamol = 0
	_film.visible = true

func _kep(i: int) -> void:
	_kepkocka = i

func _delutan() -> void:
	_kep(0)
	bemenet = func(_e): pass
	if _nap == 1:
		await mond(_nezo[11].n, "tb_megint", {"auto": 0.9})
		await mond(_nezo[9].n, "tb_nana", {"auto": 0.9})
		await mond(_nezo[13].n, "tb_apukam", {"auto": 0.2})
		await mond(_nezo[9].n, "tb_meg", {"auto": 0.8})
	await _gep(true)
	bemenet = _kezet
	await var_(0.8)
	if _nap == 0:
		# megtanuljuk: a gyerekek előre mondják, az óriás csak utánuk
		for i in 3:
			_kep(i)
			await var_(0.5)
			if i == 0:
				await mond(_nezo[9].n, "tb_figy", {"auto": 1.0})
			await _egyutt(SOROK[i])
			if i == 0:      # mindenki kívülről tudja, csak Bluem nem
				await _nemlatta()
			elif i == 1:    # ő is megpróbálja, de lekési
				create_tween().tween_property(self, "_bl_kar", 1.0, 0.3)
				await mond(_bl, "tb_keses", {"auto": 0.6})
				_bl_kar = 0.0
			await _valaszolnak(i)
	else:
		await mond(_nezo[9].n, "tb_mostte", {"auto": 0.8})
		await _bluem_mondja(0)
		await _valaszolnak(0)
		# elmegy a hang: az óriás tovább tátog, a gyerekek összenéznek
		_kep(1)
		_beszel = true
		await var_(0.5)
		Beall.hang("kattan", -6.0, 0.5)
		Beall.hatterhang("", 0)
		await _tw("_fordul", 1.0, 0.5)
		await mond(_nezo[11].n, "tb_hang", {"auto": 1.0})
		await mond(_nezo[9].n, "tb_helyette", {"auto": 1.2})
		await _tw("_fordul", 0.0, 0.5)
		_beszel = false
		var maradt := [2, 1]
		while not maradt.is_empty():
			_kep(maradt[0])
			# bármelyiket mondja, a terem arra felel: most az ő filmje megy
			var i: int = maradt[await _kerdez(maradt.map(func(q): return SOROK[q]))]
			maradt.erase(i)
			_kep(i)
			_beszel = true
			create_tween().tween_property(self, "_bl_kar", 1.0, 0.3)
			await mond(_bl, SOROK[i], {"auto": 0.7})
			_bl_kar = 0.0
			_beszel = false
			await _valaszolnak(i)
		await mond(_nezo[14].n, "tb_ilyen", {"auto": 1.4})
	bemenet = func(_e): pass
	_kez = 0.0
	if _nap == 0:
		await var_(0.6)
		_gep(false)
		await _tw_fedo(1.0, 0.6)
		await var_(1.0)
		_nap = 1      # a következő agyagfej már ott van, mire kivilágosodik
		await _tw_fedo(0.0, 0.6)

# a kórus kezdi, az óriás csak utánuk mondja; az ő szövege filmfelirat a vászon alján
func _egyutt(k: String, ki: Node2D = null) -> void:
	_felkar()
	await mond(ki if ki else _nezo[[9, 5, 11][_kepkocka]].n, k, {"auto": 0.25})
	await _film_mond(k)

func _film_mond(k: String) -> void:
	_felirat = Beall.t(k)
	_beszel = true
	for i in 6:
		Beall.hang("betu", -9.0, randf_range(0.4, 0.5))
		await var_(0.24)
	_beszel = false
	await var_(0.5)
	_felirat = ""

func _felkar() -> void:
	var tw := create_tween()
	tw.tween_property(self, "_kar", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(0.7)
	tw.tween_property(self, "_kar", 0.0, 0.35)

func _valaszolnak(i: int) -> void:
	_felkar()
	if i == 1:      # a szobrászok az agyagfejet emelik föl
		var tw := create_tween()
		tw.tween_property(self, "_agyag_fel", 1.0, 0.3)
		tw.tween_interval(3.0)
		tw.tween_property(self, "_agyag_fel", 0.0, 0.4)
	for v in VALASZOK[i]:
		if v[0] >= 0:
			await mond(_nezo[v[0]].n, v[1], {"auto": 0.7})
		elif _nap == 1 and i != 0:      # már nincs hang: Bluem szinkronizál
			_bl_kar = 1.0
			_beszel = true
			await mond(_bl, v[1], {"auto": 0.7})
			_beszel = false
			_bl_kar = 0.0
		elif i == 1:
			await _egyutt(v[1])
		else:
			await _film_mond(v[1])

func _nemlatta() -> void:
	await _tw("_fordul", 1.0, 0.4)
	await mond(_nezo[14].n, "tb_nemlattad", {"auto": 0.5})
	var v: int = await _kerdez(["tb_de", "tb_nem", "tb_melyik"])
	await mond(_bl, ["tb_de", "tb_nem", "tb_melyik"][v], {"auto": 0.6})
	await mond(_nezo[14].n, ["tb_de_r", "tb_nem_r", "tb_melyik_r"][v], {"auto": 0.9})
	await _tw("_fordul", 0.0, 0.4)

func _bluem_mondja(i: int) -> void:
	var rend := [2, 0, 1]      # a jó mondat ne mindig a lista elején legyen
	var v: int = rend[await _kerdez(rend.map(func(q): return SOROK[q]))]
	_bl_kar = 1.0
	if v == i:
		await _egyutt(SOROK[i], _bl)
	else:
		await mond(_bl, SOROK[v], {"auto": 0.4})
		await mond(_nezo[14].n, "tb_meg", {"auto": 0.8})
		await _egyutt(SOROK[i])
	_bl_kar = 0.0

# Bluem a gép mellett ül: ha nyomnak valamit, a keze a fénybe kerül (nincs rá súgó)
func _kezet(e: InputEvent) -> void:
	if not _valasz.is_empty():
		_valasz_bem(e)
		return
	if e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		if _kez > 0.05:
			return
		_kez_mi = (_kez_mi + 1) % 3
		var tw := create_tween()
		tw.tween_property(self, "_kez", 1.0, 0.3).set_trans(Tween.TRANS_SINE)
		tw.tween_interval(1.1)
		tw.tween_property(self, "_kez", 0.0, 0.3)

# a film lejárt, üres a vászon
func _arnyekok() -> void:
	_film.visible = false
	Beall.hang("kattan", -8.0, 1.2)
	bemenet = _kezet
	await var_(1.0)
	create_tween().tween_property(self, "_kezek", 1.0, 2.4)
	await get_tree().create_timer(7.5, false).timeout
	# valaki átmegy a fényben; a kezek lejjebb csúsznak
	_lany_x = 340.0
	_lany = 0.0
	create_tween().tween_property(self, "_kezek", 0.0, 1.6)
	create_tween().tween_property(self, "_lany_x", 206.0, 3.4).set_trans(Tween.TRANS_SINE)
	bemenet = func(_e): pass
	await var_(1.4)
	await mond(_nezo[9].n, "tb_balettos", {"auto": 1.2})
	while _lany < 13.0:
		await get_tree().process_frame
	_gep(false)
	_lany = -1.0
	await var_(1.0)

# --- választás: mit mond most a film ---
func _kerdez(k: Array) -> int:
	_valasz = k
	_sel = 0
	_valaszt_be = 0.0
	sugo("sug_mozi")
	var i: int = await _dontott
	_valasz = []
	sugo("")
	Beall.hang("kattan", -16.0, 1.4)
	return i

func _valasz_bem(e: InputEvent) -> void:
	var n := _valasz.size()
	if e.is_action_pressed("fel") or e.is_action_pressed("balra"):
		_sel = (_sel - 1 + n) % n
	elif e.is_action_pressed("le") or e.is_action_pressed("jobbra"):
		_sel = (_sel + 1) % n
	elif e.is_action_pressed("ok"):
		_dontott.emit(_sel)
	elif e is InputEventMouse:
		for i in _rect.size():
			if _rect[i].grow(2).has_point(e.position):
				_sel = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_dontott.emit(i)
					return

func _valasz_rajz(v: Node2D) -> void:
	_rect.clear()
	for i in _valasz.size():
		var t := Beall.t(_valasz[i])
		var r := Rect2(474.0 - Iras.szeles(t) - 8 - (3.0 if i == _sel else 0.0), 174.0 + i * 17.0, Iras.szeles(t) + 8, 13)
		_rect.append(r)
		Szocetli.rajzol(v, r, t, _valaszt_be, Color("fffaf0") if i == _sel else Color("ece5d3"))
		if i == _sel:
			v.draw_rect(Rect2(r.position - Vector2(5, 0), Vector2(3, 13)), Color(Color("e08a2a"), _valaszt_be))

# --- képkockák ---
func _process(dt: float) -> void:
	super._process(dt)
	_ido += dt
	_valaszt_be = move_toward(_valaszt_be, 1.0, dt * 5.0)
	get_meta("valasz").queue_redraw()
	if _lany >= 0.0:
		_lany += dt
	_film.modulate = Color(0.95, 0.94, 0.92) if int(_ido * 11.0) % 5 == 0 else Color(1.06, 1.03, 1.0)
	_szamol_t += dt
	_film.region_rect = Rect2(232 if _beszel and fposmod(_ido, 0.7) < 0.42 else 0, _kepkocka * 130, 232, 130)
	_eso.visible = _pokroc < 1.0
	_nezoter_hely()
	_kep_ido -= dt
	if _kep_ido <= 0.0:
		_kep_ido = 1.0 / 15.0
		_kor += 1
		_rajzol()

func _rajzol() -> void:
	if _mozi <= 0.0:
		for i in _bent.size():
			if (i + _kor) % 2 == 0:
				continue
			var p: Dictionary = _bent[i].p.duplicate()
			var l := sin(_ido * (1.4 + i * 0.17) + i * 2.0)
			p.hd += l * 3.0
			if i < 4:      # gyúrnak, fonnak
				p.a1 += sin(_ido * 5.0 + i) * 9.0
				p.a2 -= sin(_ido * 5.0 + i) * 7.0
			else:
				p.t += l * (6.0 if i == 4 else 1.5)
			_bent[i].n.rajz(p, _bent[i].a)
		_bl.position = Vector2(roundf(_jar.position.x), 236.0)
		_bl.rajz(_jaras(), Tancos.bluem(0.1))
		return
	for i in _nezo.size():
		if (i + _kor) % 2 == 0:
			continue
		var n: Dictionary = _nezo[i]
		var k := clampf(_kar * 1.5 - (i * 7 % 5) * 0.12, 0.0, 1.0)
		if n.cs == 0:
			k = maxf(k, _agyag_fel)
		n.n.rajz(_ulo(k, i), n.a)
	_bl.position = Vector2(379, 277.0 + roundf((1.0 - _mozi) * 90.0))
	_bl.modulate = Color(0.5, 0.45, 0.62)
	var feny := Color(0.42, 0.38, 0.54).lerp(Color(0.62, 0.55, 0.66), _veti)
	for n in _nezo:
		n.n.modulate = feny
	_bl.modulate = feny.lightened(0.1)
	_bl.rajz(_ulo(maxf(_bl_kar, minf(_kez, 1.0)), 20), Tancos.bluem(0.1))
	if _lany >= 0.0:
		_arny.position = Vector2(roundf(_lany_x), VASZON.end.y)
		_arny.modulate = Color(0.05, 0.03, 0.06, 0.86)
		_arny.rajz(Tancos.poz(Tancos.SZOLO, clampf(_lany - 0.6, 0.0, 12.4)), Tancos.TANCOSNO)
	else:
		_arny.modulate.a = 0.0

# hátulról: csak a válluk és a fejük látszik a széktámla fölött
func _ulo(k: float, i: int) -> Dictionary:
	var p := Tancos._teljes({"f": 90.0, "r": 1.0})
	var l := sin(_ido * (0.8 + (i % 5) * 0.12) + i * 1.9)
	p.x = 0.0
	p.e = maxf(0.0, l) * 0.6 + k * 2.0
	p.hd = l * 2.0
	p.k1 = lerpf(4.0, 172.0, k if i % 3 != 1 else 0.0)
	p.a1 = lerpf(8.0, 178.0, k if i % 3 != 1 else 0.0)
	p.k2 = lerpf(4.0, 172.0, k if i % 3 != 0 else 0.0)
	p.a2 = lerpf(8.0, 178.0, k if i % 3 != 0 else 0.0)
	# összenéznek: páronként egymás felé fordul a fejük
	p.hf = _fordul * (0.5 if i % 2 == 0 else -0.5)
	return p

func _jaras() -> Dictionary:
	var megy := _jar.animation == "walk"
	var w := (float(_jar.get_meta("faz")) - ALLO) * TAU
	var m := 1.0 if megy else 0.0
	var j := Tancos._teljes({"f": 180.0 if _jar.flip_h else 0.0, "r": 1.0})
	j.c1 = lerpf(2.0, sin(w) * 22.0, m)
	j.c2 = lerpf(-3.0, -sin(w) * 22.0, m)
	j.l1 = j.c1 - maxf(0.0, cos(w)) * 34.0 * m
	j.l2 = j.c2 - maxf(0.0, -cos(w)) * 34.0 * m
	j.s1 = 88.0 + j.l1 * 0.6
	j.s2 = 88.0 + j.l2 * 0.6
	j.k1 = lerpf(6.0 - sin(w) * 18.0 * m, 160.0, _bl_kar)
	j.k2 = lerpf(6.0 + sin(w) * 18.0 * m, 150.0, _bl_kar)
	j.a1 = lerpf(20.0 - sin(w) * 18.0 * m, 168.0, _bl_kar)
	j.a2 = lerpf(20.0 + sin(w) * 18.0 * m, 158.0, _bl_kar)
	return j
