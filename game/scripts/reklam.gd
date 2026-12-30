class_name Reklam
# A Bleibe reklámja (Virág, 2026-12-29: „erősen animált”): gratulálnak a focistának, aztán az új előfizetők tévét vagy telót nyerhetnek.
# Ugyanaz fut a nyitó snitten (160x90) és a kantin mennyezeti kijelzőjén (452x50). Csúszás, kivágás, pörgés; villogás nincs. Hangtalan.

const F := preload("res://art/snitt/focista.png")
const FK := preload("res://art/snitt/focista_kicsi.png")
const TEVE := preload("res://art/snitt/teve.png")
const TELO := preload("res://art/snitt/telo.png")
const BETU := {
	"hu": {"grat": preload("res://art/snitt/rekl_hu_grat.png"), "nev1": preload("res://art/snitt/rekl_hu_nev1.png"), "nev2": preload("res://art/snitt/rekl_hu_nev2.png"), "grat_l": preload("res://art/snitt/rekl_hu_grat_l.png"), "nev_l": preload("res://art/snitt/rekl_hu_nev_l.png"), "ny1": preload("res://art/snitt/rekl_hu_ny1.png"), "ny2": preload("res://art/snitt/rekl_hu_ny2.png")},
	"en": {"grat": preload("res://art/snitt/rekl_en_grat.png"), "nev1": preload("res://art/snitt/rekl_en_nev1.png"), "nev2": preload("res://art/snitt/rekl_en_nev2.png"), "grat_l": preload("res://art/snitt/rekl_en_grat_l.png"), "nev_l": preload("res://art/snitt/rekl_en_nev_l.png"), "ny1": preload("res://art/snitt/rekl_en_ny1.png"), "ny2": preload("res://art/snitt/rekl_en_ny2.png")}}
const KEK := Color("1c2a4a")
const SAR := Color("e8a03c")
const LABDA := ["..wwwww..", ".wwkkkww.", "wwwkkkwww", "wwwwkwwww", "kwwwwwwwk", "kkwwwwwkk", "wkwwwwwkw", ".wwwkwww.", "..wkkkw.."]

static func _b(k: String) -> Texture2D:
	return BETU["en" if Beall.nyelv == "en" else "hu"][k]

# 0-ról 1-re, a végén kicsit túlfut és visszaül
static func _be(t: float, mikor: float, hossz := 0.38) -> float:
	var u := clampf((t - mikor) / hossz, 0.0, 1.0) - 1.0
	return 1.0 + 2.2 * u * u * u + 1.2 * u * u

static func _kep(ci: CanvasItem, tx: Texture2D, x: float, y: float) -> void:
	ci.draw_texture(tx, Vector2(roundf(x), roundf(y)))

static func _labda(ci: CanvasItem, o: Vector2, fok: float) -> void:
	for y in 9:
		for x in 9:
			var c: String = LABDA[y][x]
			if c == ".":
				continue
			var p := Vector2(x - 4, y - 4)
			for i in int(fok) % 4:      # negyedfordulatokban pörög
				p = Vector2(-p.y, p.x)
			ci.draw_rect(Rect2(o.round() + p, Vector2.ONE), Color("f4ecd8") if c == "w" else Color("18264a"))

# ferde sávok, lassan vonulnak
static func _savok(ci: CanvasItem, w: int, h: int, t: float, a: Color, b: Color, szeles := 26) -> void:
	ci.draw_rect(Rect2(0, 0, w, h), a)
	for y in h:
		var x := fposmod(t * 22.0, szeles * 2.0) - szeles * 2.0 - floorf(y / 3.0)
		while x < w:
			var x0 := maxf(0.0, floorf(x))
			var x1 := minf(w, floorf(x) + szeles)
			if x1 > x0:
				ci.draw_rect(Rect2(x0, y, x1 - x0, 1), b)
			x += szeles * 2.0

static func _telo(ci: CanvasItem, x: float, y: float, t: float) -> void:      # megpördül a tengelye körül
	var u := cos(maxf(0.0, fmod(t, 2.6) - 1.4) / 1.2 * TAU)
	var w := maxi(2, int(absf(u) * 11.0) * 2)
	if u >= 0.0:
		ci.draw_texture_rect_region(TELO, Rect2(roundf(x) - w / 2, roundf(y), w, 40), Rect2(11 - w / 2, 0, w, 40))
	else:
		ci.draw_rect(Rect2(roundf(x) - w / 2, roundf(y) + 1, w, 38), Color("10131f"))
		if w > 14:
			Snitt.logo(ci, roundf(x) - 5, roundf(y) + 14, SAR, Color("10131f"))

static func _futo(ci: CanvasItem, w: int, y: float, t: float, seb: float, c: Color) -> void:      # az apró betűs rész
	var s := Beall.t("kj_apro") + "      "
	var h := Iras.szeles(s) + 4
	var x := -fmod(t * seb, h)
	while x < w:
		Iras.rajzol(ci, s, Vector2(floorf(x), y), c)
		x += h

# teljes kép: 160x90. Az első 2,6 mp a gratuláció, utána a nyeremény.
static func kicsi(ci: CanvasItem, t: float) -> void:
	if t < 2.7:
		ci.draw_rect(Rect2(0, 0, 160, 90), KEK)
		Snitt.ivek(ci, Vector2(113, 42), t * 2.4 + 1.0, 34.0, 13.0, Rect2(68, 0, 92, 90))
		_kep(ci, F, 63, -3 + 60.0 * (1.0 - _be(t, 0.0, 0.45)))
		if t > 0.45:
			Snitt.logo(ci, 107, 64, Color("18264a"), Color("f8c468"))
			Iras.rajzol(ci, "bleibe", Vector2(113 - Iras.szeles("bleibe") / 2, 78), Color("18264a"))
		if t > 1.75 and t < 1.87:      # pislog
			ci.draw_rect(Rect2(107, 30, 3, 2), Color("d8a07c"))
			ci.draw_rect(Rect2(117, 30, 3, 2), Color("b47e60"))
		_kep(ci, _b("grat"), 5 - 80.0 * (1.0 - _be(t, 0.35)), 4)
		_kep(ci, _b("nev1"), 5 - 80.0 * (1.0 - _be(t, 0.55)), 45)
		_kep(ci, _b("nev2"), 5 - 80.0 * (1.0 - _be(t, 0.7)), 62)
		var u := (t - 0.95) / 1.0      # átszáll a kép előtt, egyet pattan a fején
		if u > 0.0 and u < 1.0:
			var x := lerpf(-6.0, 111.0, u / 0.5) if u < 0.5 else lerpf(111.0, 170.0, (u - 0.5) / 0.5)
			var y := 30.0 - 26.0 * sin(u / 0.5 * PI * 0.5 + 0.2) if u < 0.5 else 5.0 - 30.0 * sin((u - 0.5) * PI)
			_labda(ci, Vector2(x, maxf(y, 5.0) if u < 0.5 else y), t * 16.0)
		return
	t -= 2.7
	_savok(ci, 160, 90, t, SAR, Color("f0b04c"))
	_kep(ci, _b("ny1"), 8 + 170.0 * (1.0 - _be(t, 0.05)), 2)
	_kep(ci, _b("ny2"), 8 + 170.0 * (1.0 - _be(t, 0.25)), 18)
	_kep(ci, TEVE, 14, 38 + 60.0 * (1.0 - _be(t, 0.3)))
	_telo(ci, 112, 39 + 60.0 * (1.0 - _be(t, 0.5)), t + 0.6)
	ci.draw_rect(Rect2(0, 80, 160, 10), KEK)
	_futo(ci, 160, 81, t, 34.0, Color("a8b8d8"))

# a mennyezeti kijelző: 452x50, 15 másodpercenként elölről
static func szeles(ci: CanvasItem, ido: float) -> void:
	var t := fmod(ido, 15.0)
	if t < 5.2:
		ci.draw_rect(Rect2(0, 0, 452, 50), KEK)
		Snitt.ivek(ci, Vector2(400, 29), t * 2.4, 24.0, 10.0, Rect2(353, 0, 99, 50))
		_kep(ci, FK, 370, 50.0 * (1.0 - _be(t, 0.0, 0.45)))
		if t > 0.45:
			Snitt.logo(ci, 395, 37, Color("18264a"), Color("f8c468"))
		_kep(ci, _b("grat_l"), 12 - 220.0 * (1.0 - _be(t, 0.2)), 8)
		_kep(ci, _b("nev_l"), 212, 18 + 40.0 * (1.0 - _be(t, 0.4)))
		var gol := Beall.t("kj_gol").split(" ", true, 1)      # előbb a szám, aztán hogy ki állja
		Iras.rajzol(ci, "%d %s" % [int(clampf((t - 0.9) / 1.4, 0.0, 1.0) * 31.0), gol[0].trim_suffix(",")] if t < 3.3 else gol[1], Vector2(219, 7), Color("a8b8d8"))
		var u := (t - 1.6) / 2.2
		if u > 0.0 and u < 1.0:      # a labda végigpattog a kijelzőn
			_labda(ci, Vector2(lerpf(-6.0, 460.0, u), 45.0 - absf(sin(u * PI * 3.0)) * 38.0), t * 14.0)
	elif t < 8.0:      # az arca közelről; mögötte vonulnak a sávok
		t -= 5.2
		_savok(ci, 452, 50, t, KEK, Color("24386a"), 40)
		ci.draw_texture_rect_region(F, Rect2(roundf(316.0 - t * 9.0), 0, 100, 50), Rect2(0, 24, 100, 50))
		Iras.rajzol(ci, Beall.t("kj_1"), Vector2(roundf(28.0 + t * 5.0), 13), Color("f4ecd8"))
		Iras.rajzol(ci, Beall.t("kj_2"), Vector2(roundf(28.0 + t * 5.0), 29), Color("f8c468"))
	elif t < 13.2:
		t -= 8.0
		_savok(ci, 452, 50, t, SAR, Color("f0b04c"), 34)
		_kep(ci, _b("ny1"), 100 + 380.0 * (1.0 - _be(t, 0.05)), 0)
		_kep(ci, _b("ny2"), 100 + 380.0 * (1.0 - _be(t, 0.25)), 18)
		ci.draw_texture(TEVE, Vector2(20, roundf(-1 + 50.0 * (1.0 - _be(t, 0.25)))))
		_telo(ci, 340, 0 + 50.0 * (1.0 - _be(t, 0.45)), t + 0.5)
		if t > 0.8:
			Snitt.logo(ci, 396, 12, Color("18264a"), Color("f8c468"))
			Iras.rajzol(ci, "bleibe", Vector2(411, 15), Color("18264a"))
		ci.draw_rect(Rect2(0, 40, 452, 10), KEK)
		_futo(ci, 452, 41, t, 40.0, Color("a8b8d8"))
	else:
		t -= 13.2
		ci.draw_rect(Rect2(0, 0, 452, 50), KEK)
		Snitt.ivek(ci, Vector2(226, 50), t * 3.0, 24.0, 44.0, Rect2(0, 0, 452, 50))
		Snitt.logo(ci, 221, 34, Color("f8b85c"), Color("18264a"))
