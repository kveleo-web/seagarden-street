class_name HangProba
extends Node2D
# Bluem a gépén ennek a játéknak a hangjait próbálgatja (Virág, 2026-12-30: „ez megint lehet nagyon meta”). Nem magyarázza semmi: a fájlok a valódi hangok,
# a hullámformájuk is az övék (tools/autos.py). Amit megszólaltat, arra a lakás néha felel (lakas.gd, _hangra).

# hang, fájlnév, hangerő, hány másodperc
const HANGOK := [["ding", "csengo", -8.0, 2.0], ["lepes", "lepes", -4.0, 1.0], ["kattan", "ajto", -6.0, 1.0], ["eso", "eso", -10.0, 3.4],
	["cica", "macska", -8.0, 2.4], ["betu", "betu", -6.0, 0.6], ["nesz_papir", "papir", -4.0, 1.4], ["villamos", "villamos", -8.0, 4.0],
	["sz_mi_1", "huschika 3", -4.0, 2.0], ["sz_h_1", "anyu ovi", -4.0, 2.4], ["dobban", "dobban", -4.0, 1.0], ["morajlas", "?", -4.0, 4.0]]
const KERET := Rect2(68, 22, 344, 206)
const P0 := Vector2(82, 52)
const LEP := Vector2(80, 54)
var _i := 0
var _szol := -1
var _fej := 0.0
var _be := 0.0
var _zar := false
var _hang: AudioStreamPlayer
var _hull: Texture2D = load("res://art/lakas/hullam.png")
var felel := Callable()      # (név): a szoba válasza
signal kesz
static var most: HangProba
static var probalta: Array = []      # amit megszólaltatott; ezekből lesz később a lakás triphopja (lakas.gd, _belekever)

static func fut(j: Jelenet, f: Callable) -> void:
	var n := HangProba.new()
	most = n
	n.felel = f
	n.z_index = 18
	j.ui.add_child(n)
	j.bemenet = n._bem
	j.sugo("sug_hangok")
	await n.kesz
	j.bemenet = Callable()
	j.sugo("")
	most = null
	n.queue_free()

static func hely(i: int) -> Rect2:
	return Rect2(P0 + Vector2(i % 4, i / 4) * LEP, LEP - Vector2(4, 4))

func _bem(e: InputEvent) -> void:
	if _zar or _be < 0.6:
		return
	var regi := _i
	if e.is_action_pressed("vissza") or e.is_action_pressed("megse"):
		_zarul()
	elif e.is_action_pressed("jobbra"):
		_i = (_i + 1) % 12
	elif e.is_action_pressed("balra"):
		_i = (_i + 11) % 12
	elif e.is_action_pressed("le"):
		_i = (_i + 4) % 12
	elif e.is_action_pressed("fel"):
		_i = (_i + 8) % 12
	elif e.is_action_pressed("ok"):
		_szolj(_i)
	elif e is InputEventMouse:
		for i in 12:
			if hely(i).has_point(e.position):
				_i = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_szolj(i)
				return
		if e is InputEventMouseButton and e.pressed and (not KERET.has_point(e.position) or Rect2(388, 24, 22, 20).has_point(e.position)):
			_zarul()
	if regi != _i:
		Beall.hang("betu", -26.0, 1.3)

func _szolj(i: int) -> void:
	_allj()
	_szol = i
	_fej = 0.0
	var h: Array = HANGOK[i]
	var nev: String = h[0]
	if Beall.nyelv == "en" and ResourceLoader.exists("res://hang/%s_en.ogg" % nev):
		nev += "_en"
	_hang = AudioStreamPlayer.new()
	_hang.stream = Beall.hangja(nev)
	_hang.volume_db = h[2]
	add_child(_hang)
	_hang.play()
	if not h[0] in ["morajlas", "sz_h_1"]:
		probalta.erase(h)
		probalta.append(h)
		if probalta.size() > 4:
			probalta.pop_front()
	if felel.is_valid():
		felel.call(h[0])

func _allj() -> void:
	if _hang and is_instance_valid(_hang):
		var h := _hang
		var t := h.create_tween()
		t.tween_property(h, "volume_db", -50.0, 0.25)
		t.tween_callback(h.queue_free)
	_hang = null
	_szol = -1

func _zarul() -> void:
	_zar = true
	_allj()
	Beall.hang("kattan", -16.0, 0.9)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.35)
	t.tween_callback(kesz.emit)

func _process(dt: float) -> void:
	_be = move_toward(_be, 1.0, dt * 3.0)
	if _szol >= 0:
		_fej += dt / float(HANGOK[_szol][3])
		if _fej >= 1.0:
			_allj()
	if Beall.tetlen > 24.0 and not _zar:
		_zarul()
	queue_redraw()

func _t(x: float, y: float, w: float, h: float, c: String) -> void:
	draw_rect(Rect2(x, y, w, h), Color(c))

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.04, 0.03, 0.06, 0.86 * _be))
	_t(60, 14, 360, 222, "1c1a26")      # a monitor kerete
	_t(60, 14, 360, 2, "4a4660")
	_t(60, 14, 2, 222, "35324a")
	_t(210, 236, 60, 14, "1c1a26")
	_t(180, 250, 120, 6, "2a2838")
	_t(180, 250, 120, 1, "4a4660")
	draw_rect(KERET, Color("23263a"))
	_t(68, 22, 344, 22, "2f3450")
	_t(68, 43, 344, 1, "1a1c2c")
	Iras.rajzol(self, "sea garden   hang", Vector2(78, 28), Color("b8bcd8"))
	for i in 5:      # bezárja
		_t(396 + i, 30 + i, 1, 1, "e08a7a")
		_t(400 - i, 30 + i, 1, 1, "e08a7a")
	for i in 12:
		var r := hely(i)
		var ez := i == _i
		draw_rect(r, Color("353b5c") if ez else Color("2a2e48"))
		if ez:
			draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), Color("ffc46a"))
			draw_rect(Rect2(r.position + Vector2(0, r.size.y - 1), Vector2(r.size.x, 1)), Color("ffc46a"))
		var p := r.position + Vector2(10, 9)
		var f := Rect2(0, i * 16, 56, 16)
		var sz := Color("5f7fae") if i < 11 else Color("6a5a8e")
		draw_texture_rect_region(_hull, Rect2(p, f.size), f, sz)
		if _szol == i:
			var w := roundf(clampf(_fej, 0.0, 1.0) * 56.0)
			draw_texture_rect_region(_hull, Rect2(p, Vector2(w, 16)), Rect2(0, i * 16, w, 16), Color("ffd68a"))
			draw_rect(Rect2(p + Vector2(w, -2), Vector2(1, 20)), Color("fff4e0"))
		Iras.rajzol(self, HANGOK[i][1], r.position + Vector2(6, 33), Color("e6e4f0") if ez else Color("9298b8"))
