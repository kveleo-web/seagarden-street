class_name Kar
extends Node2D
# Nagyi a szendviccsel. A felkarja a teste mellett lóg, a könyökétől az alkarja előrejön, a kéz a mandzsettából folytatódik.
# Szemből két kézzel tartja: ott a teljes teste a közelkép, a ruhaujja és a tányért fogó keze egy réteg fölötte, állásonként megrajzolva. Oldalról eggyel. Csak a kéz helyét kell mozgatni (hova), a könyök egy kicsit vele megy.

const ARNY := Color("4c3355")
const LILA := Color("614371")
const PIROS := Color("bc5c96")
const RC := 16.0
const MERET := [0.78, 0.9, 1.04, 1.2, 1.4]               # milyen közel van; a rajz ebből választ állást, nagyítani nem kell (tools/kocsi_kozel.py)
const ELOL := Vector2(78, 146)                           # szemből: itt van a tányér, ahogy a képen elénk tartja
const KOZEP := Vector2(162, 70)                          # hova + ennyi a tányér közepe

var kez: Sprite2D
var konyok := Vector2.ZERO             # nyugalomban
var szembol := false
var nyugalom := Vector2.ZERO           # a kéz helye nyugalomban
var hova := Vector2.ZERO:
	set(v):
		hova = v
		_rak()
var nagy := 0.78:                      # közeledik
	set(v):
		nagy = v
		_rak()
var valtozat := 0:                     # páratlan: megharapva
	set(v):
		valtozat = v
		_rak()

func _init() -> void:
	kez = Sprite2D.new()
	kez.centered = false
	kez.region_enabled = true
	kez.scale = Vector2(2, 2)
	add_child(kez)
	_rak()

func _arany() -> float:
	return (nagy - MERET[0]) / (MERET[4] - MERET[0])

func _szor() -> float:                 # ennyiszer akkora a tányér, mint nyugalomban
	return 1.0 + _arany() * (0.36 if szembol else 0.765)

func _hely() -> Vector2:               # a tányér közepe
	return Vector2(240, 214.0 + maxf(0.0, hova.y - ELOL.y) - 10.0 * _arany()) if szembol else ((hova + KOZEP) * 0.5).round() * 2.0

# minden állás külön, a rácson megrajzolt kép: nem nyúlik, nem kerül kétféle képpont egymás mellé
func _rak() -> void:
	if kez == null:
		return
	var harap := valtozat % 2
	if szembol:
		# az emelés és a közelítés egy sorban van: félbehagyva is a látható állásból megy tovább
		var n := clampi(int(round(8.0 + _arany() * 15.0 - maxf(0.0, hova.y - ELOL.y) / 4.0)), 0, 23)
		kez.texture = load("res://art/auto/nagyi_szemben.png")
		kez.region_rect = Rect2(n % 6 * 240, (n / 6 + harap * 4) * 135, 240, 135)
		kez.position = Vector2.ZERO
	else:
		kez.texture = load("res://art/auto/nagyi_kinal.png")
		kez.region_rect = Rect2(harap * 200, clampi(int(round(_arany() * 9.0)), 0, 9) * 100, 200, 100)
		kez.position = _hely() - Vector2(220, 88)
	queue_redraw()

func a_szendvicsen(p: Vector2) -> bool:
	var f := Vector2(76, 36) * _szor()
	return Rect2(_hely() - f, f * 2.0).has_point(p)

func beallit(k: Vector2, ny: Vector2, elolrol := false) -> void:
	szembol = elolrol
	konyok = k
	nyugalom = ny
	nagy = MERET[0]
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

func _draw() -> void:                  # oldalról a ruhaujja, a mandzsettáig
	if szembol:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(2, 2))      # kétszeres képpont, mint nagyi közelképe
	var rc := RC * _szor()
	var cs := _hely() + Vector2(-104, 18) * _szor()      # a mandzsetta közepe
	var ko: Vector2 = konyok + (hova - nyugalom) * 0.2
	_szar(ko + Vector2(2, 4), cs + Vector2(2, 3), rc + 5.0, rc, ARNY)
	_szar(ko, cs, rc + 4.0, rc, LILA)
	var n := (ko - cs).normalized().orthogonal()
	for v in [[0.3, 0.4], [0.5, -0.4], [0.75, 0.2]]:
		_virag(cs.lerp(ko, v[0]) + n * 22.0 * v[1])

func _virag(p: Vector2) -> void:
	p = (p * 0.5).round()
	for d in [Vector2(-1, -3), Vector2(-3, -1), Vector2(1, -1), Vector2(-1, 1)]:
		draw_rect(Rect2(p + d, Vector2(2, 2)), PIROS)
