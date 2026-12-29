class_name Kar
extends Node2D
# Nagyi a szendviccsel. A felkarja a teste mellett lóg, a könyökétől az alkarja előrejön, a kéz a mandzsettából folytatódik.
# Szemből két kézzel tartja, oldalról eggyel. Csak a kéz helyét kell mozgatni (hova), a könyök egy kicsit vele megy.

const ARNY := Color("30294d")
const KOZEP := Color("463e66")
const VILAGOS := Color("675d86")
const FENY := Color("9087a6")
const PIROS := Color("a8386e")
const ZOLD := Color("2f7f88")
const CSUKLO := [Vector2(24, 103), Vector2(303, 73)]      # a mandzsetták közepe a kéz rajzán
const RC := 21.0
const CELLA := Vector2(500, 236)                         # art/auto/nagyi_kinal.png: oszlop a változat, sor a méret (tools/auto_kozel.py)
const MERET := [1.0, 1.12, 1.25, 1.4, 1.56]
const SZENDVICS := Vector2(162, 70)                      # a szendvics közepe; e körül nő

var kez: Sprite2D
var konyok: Array = []                 # egy vagy két könyök, nyugalomban
var vall: Array = []                   # szemből a váll, ahonnan a ruhaujj indul
var nyugalom := Vector2.ZERO           # a kéz helye nyugalomban
var hova := Vector2.ZERO:
	set(v):
		hova = v
		_rak()
var nagy := 1.0:                       # közeledik: a szendvics nő, a teste marad
	set(v):
		nagy = v
		_rak()
var valtozat := 0:                     # 0 két kéz, 1 két kéz és megharapva, 2 egy kéz, 3 egy kéz és megharapva
	set(v):
		valtozat = v
		_rak()

func _init() -> void:
	kez = Sprite2D.new()
	kez.centered = false
	kez.region_enabled = true
	kez.texture = load("res://art/auto/nagyi_kinal.png")
	add_child(kez)
	_rak()

func _bal() -> Vector2:                # a rajz bal felső sarka
	return hova - SZENDVICS * (nagy - 1.0)

# mindig az eleve akkorára rajzolt kép látszik; két méret között, mozgás közben nyúlik egy keveset
func _rak() -> void:
	if kez == null:
		return
	var sor := 0
	for i in MERET.size():
		if absf(MERET[i] - nagy) < absf(MERET[sor] - nagy):
			sor = i
	kez.region_rect = Rect2(Vector2(valtozat, sor) * CELLA, CELLA)
	kez.scale = Vector2.ONE * (nagy / MERET[sor])
	kez.position = _bal() if kez.scale.x != 1.0 else _bal().round()
	queue_redraw()

func a_szendvicsen(p: Vector2) -> bool:
	return Rect2(_bal() + Vector2(74, 26) * nagy, Vector2(184, 122) * nagy).grow(6).has_point(p)

func beallit(k: Array, ny: Vector2, v: Array = []) -> void:
	nagy = 1.0
	vall = v
	konyok = k
	nyugalom = ny
	hova = ny

func _szar(a: Vector2, b: Vector2, ra: float, rb: float, c: Color) -> void:
	Kocka.kor(self, a.round(), ra, c)
	Kocka.kor(self, b.round(), rb, c)
	var n := (b - a).normalized().orthogonal()
	if a.distance_to(b) > 2.0:
		Kocka.sokszog(self, PackedVector2Array([a + n * ra, b + n * rb, b - n * rb, a - n * ra]), c)

func _draw() -> void:
	var rc := RC * nagy
	for i in konyok.size():
		var cs: Vector2 = _bal() + CSUKLO[i] * nagy
		var ko: Vector2 = (konyok[i] + (hova - nyugalom) * 0.15).round()
		var bal := i == 0                  # a fény balról jön
		_szar(ko + Vector2(2 if bal else -2, 1), cs + Vector2(2 if bal else -2, 1), 25.0, rc + 1.0, KOZEP if bal else Color("211c39"))
		var szin := VILAGOS if bal else ARNY
		var f := Vector2(-7, -4)
		if i < vall.size():               # felkar: a vállból a könyök felé, egy ruhaujj
			var v0: Vector2 = vall[i]
			Kocka.sokszog(self, Geometry2D.convex_hull(PackedVector2Array([v0, cs, ko])), szin)
			_szar(v0, cs, 21.0, rc, FENY if bal else KOZEP)
			_szar(v0 + Vector2(4, 5), cs + Vector2(4, 5), 19.0, rc - 3.0, szin)
		_szar(ko, cs, 25.0, rc, szin)
		_szar(ko + f, cs + f, 17.0, rc - 8.0, FENY if bal else KOZEP)
		_szar(ko + f + Vector2(5, 3), cs + f + Vector2(5, 3), 16.0, rc - 8.0, VILAGOS if bal else ARNY)
		var n := (ko - cs).normalized().orthogonal()
		for v in [[0.35, 0.5], [0.55, -0.45], [0.85, 0.2]]:
			_virag((cs.lerp(ko, v[0]) + n * 22.0 * v[1]).round())

func _virag(p: Vector2) -> void:
	draw_rect(Rect2(p + Vector2(-2, -1), Vector2(5, 3)), PIROS)
	draw_rect(Rect2(p + Vector2(-1, -2), Vector2(3, 5)), PIROS)
	draw_rect(Rect2(p, Vector2(1, 1)), Color("e6a0b8"))
	draw_rect(Rect2(p + Vector2(1, 3), Vector2(3, 1)), ZOLD)
