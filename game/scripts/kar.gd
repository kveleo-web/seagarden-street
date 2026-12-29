class_name Kar
extends Node2D
# Nagyi a szendviccsel. A felkarja a teste mellett lóg, a könyökétől az alkarja előrejön, a kéz a mandzsettából folytatódik.
# Szemből két kézzel tartja, oldalról eggyel. Csak a kéz helyét kell mozgatni (hova), a könyök egy kicsit vele megy.

const ARNY := Color("5d4b6e")
const KOZEP := Color("5d4b6e")
const VILAGOS := Color("735e7f")
const FENY := Color("84708f")
const PIROS := Color("b85a8e")
const CSUKLO := [Vector2(32, 126), Vector2(292, 126)]      # a mandzsetták közepe a kéz rajzán
const RC := 20.0
const CELLA := Vector2(500, 236)                         # art/auto/nagyi_kinal.png: oszlop a változat, sor a méret (tools/auto_kozel.py)
const MERET := [0.78, 0.9, 1.04, 1.2, 1.4]
const SZENDVICS := Vector2(162, 70)                      # a szendvics közepe; e körül nő

var kez: Sprite2D
var konyok: Array = []                 # egy vagy két könyök, nyugalomban
var vall: Array = []                   # szemből a váll, ahonnan a ruhaujj indul
var nyugalom := Vector2.ZERO           # a kéz helye nyugalomban
var hova := Vector2.ZERO:
	set(v):
		hova = v
		_rak()
var nagy := 0.78:                       # közeledik: a szendvics nő, a teste marad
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
	return Rect2(_bal() + Vector2(70, 40) * nagy, Vector2(184, 72) * nagy).grow(6).has_point(p)

func beallit(k: Array, ny: Vector2, v: Array = []) -> void:
	nagy = MERET[0]
	vall = v
	konyok = k
	nyugalom = ny
	hova = ny

func _szar(a: Vector2, b: Vector2, ra: float, rb: float, c: Color) -> void:
	a = (a * 0.5).round()
	b = (b * 0.5).round()
	ra *= 0.5
	rb *= 0.5
	Kocka.kor(self, a.round(), ra, c)
	Kocka.kor(self, b.round(), rb, c)
	var n := (b - a).normalized().orthogonal()
	if a.distance_to(b) > 2.0:
		Kocka.sokszog(self, PackedVector2Array([a + n * ra, b + n * rb, b - n * rb, a - n * ra]), c)

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))      # kétszeres képpont, mint nagyi közelképe
	var rc := RC * nagy
	for i in konyok.size():
		var cs: Vector2 = _bal() + CSUKLO[i] * nagy
		var ko: Vector2 = konyok[i] + (hova - nyugalom) * 0.2
		var bal := i == 0                  # a fény balról jön
		var szin := VILAGOS if bal else ARNY
		var sotet := ARNY if bal else Color("4a3b5a")
		if i < vall.size():               # felkar: a törzs saját színével a vállból indul, a belső oldalán hajtás választja el
			var v0: Vector2 = vall[i]
			var be := Vector2(5 if bal else -5, 2)
			_szar(v0 + be + Vector2(0, 14), ko + be, 19.0, 21.0, sotet)
			_szar(v0, ko, 22.0, 21.0, szin)
			# alkar: a könyökből felénk jön, ezért rövid; alul árnyékos
			_szar(ko + Vector2(0, 4), cs + Vector2(0, 4), 20.0, rc, sotet)
			_szar(ko, cs, 18.0, rc - 1.0, szin)
			_virag(v0.lerp(ko, 0.3) + Vector2(-6 if bal else 6, 0))
			_virag(v0.lerp(ko, 0.8) + Vector2(4 if bal else -4, 0))
			continue
		_szar(ko + Vector2(2, 3), cs + Vector2(2, 3), rc + 5.0, rc, sotet)
		_szar(ko, cs, rc + 3.0, rc - 1.0, szin)
		_szar(ko + Vector2(-6, -5), cs + Vector2(-5, -5), rc - 6.0, rc - 9.0, FENY)
		_szar(ko + Vector2(-2, -1), cs + Vector2(-1, -1), rc - 5.0, rc - 8.0, szin)
		var n := (ko - cs).normalized().orthogonal()
		for v in [[0.3, 0.4], [0.5, -0.4], [0.75, 0.2]]:
			_virag(cs.lerp(ko, v[0]) + n * 22.0 * v[1])

func _virag(p: Vector2) -> void:
	p = (p * 0.5).round()
	for d in [Vector2(-1, -3), Vector2(-3, -1), Vector2(1, -1), Vector2(-1, 1)]:
		draw_rect(Rect2(p + d, Vector2(2, 2)), PIROS)
