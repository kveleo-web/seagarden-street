class_name Hangolo
extends Node2D
# A magnó rádiója: a mutatót kézzel kell tekerni (Virág, 2026-12-27: misztikum a rádióból). Hét adó tisztán jön (a feliratosak: adok.gd), és fölöttük egy régi hangjáték,
# amelynek minden mondata visszajön még valaki szájából: az irodában, a hívásban, otthon, anyutól (Virág, 2026-12-27: „foreshadowy”).
# A skála legszélén, ahol már nincs felirat, egy olyan beszélgetés szól, ami csak évtizedekkel később hangzik el, Bluem munkahelyén.
# Közben a falon az árnyéka felnőtté válik. Szöveg nem magyarázza; később, az irodában ugyanazokat a hangokat hallani.

signal vege
const ADOK := [[89.4, "valcer"], [94.4, "flida_radio"], [99.0, "sorozat"], [106.6, "duo"], [103.6, "harmadik"], [87.4, "ado_ido"], [91.9, "ado_sziv"], [96.7, "ado_josno"], [101.3, "ado_jatek"]]
var j: Jelenet
var _f := 91.5
var _t := 0.0
var _be := 0.0
var _zar := false
var _zaj: AudioStreamPlayer
var _p: Array = []
var _idegen := 0.0
var _ora := {}
var _jel: Node2D

func _ready() -> void:
	for a in ADOK:
		var p := AudioStreamPlayer.new()
		var n: String = a[1] + "_" + Beall.nyelv if a[1] in ["duo", "harmadik"] else a[1]
		p.stream = Beall.koros(n)
		p.volume_db = -60.0
		add_child(p)
		p.play()
		_p.append(p)
	_zaj = Beall.hurok(self, "havas")
	_zaj.volume_db = -60.0
	_jel = Node2D.new()
	_jel.set_meta("szorny", 0.0)
	j.add_child(_jel)
	j.szorny(_jel)

func _exit_tree() -> void:
	if is_instance_valid(_jel):
		_jel.queue_free()
	if "_arny" in j and is_instance_valid(j._arny):
		j._arny.modulate.a = 0.0

func _tiszta(i: int) -> float:      # mennyire van rajta a mutató
	return clampf(1.35 - absf(_f - ADOK[i][0]) / 0.75, 0.0, 1.0)

func _process(dt: float) -> void:
	_t += dt
	_be = move_toward(_be, 0.0 if _zar else 1.0, dt * 3.0)
	modulate.a = _be
	if _zar and _be <= 0.0:
		vege.emit()
		set_process(false)
	var ir := Input.get_axis("balra", "jobbra")
	if Beall.eger and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Rect2(110, 196, 260, 40).has_point(get_viewport().get_mouse_position()):
		_f = move_toward(_f, 87.0 + (get_viewport().get_mouse_position().x - 130.0) / 220.0 * 21.0, dt * 14.0)
	elif not _zar:
		_f = clampf(_f + ir * dt * 3.4, 87.0, 108.0)
	var jo := 0.0
	for i in ADOK.size():
		var u := _tiszta(i)
		if i > 4:      # a műsor elölről kezdődik, ha odateker
			_ora[i] = _ora.get(i, 0.0) + dt if u > 0.5 else 0.0
		jo = maxf(jo, u)
		_p[i].volume_db = linear_to_db(maxf(0.0005, u * u * _be)) - (7.0 if i in [3, 4] else 15.0 if i > 4 else 12.0)
		_p[i].pitch_scale = 1.0 if i != 3 else 1.0 - 0.012 * sin(_t * 1.7)      # messziről jön, kicsit úszik
	_zaj.volume_db = linear_to_db(maxf(0.0005, (1.0 - jo * 0.86) * _be)) - 17.0
	_idegen = move_toward(_idegen, _tiszta(3), dt * 0.35)
	_jel.set_meta("szorny", _idegen * 0.8)
	if "_arny" in j:      # a falon a felnőtt Bluem árnyéka megy el a poszterek előtt
		j._arny.z_index = -4
		j._arny.modulate = Color(0.08, 0.05, 0.12, _idegen * 0.55)
		var x := 236.0 - fposmod(_t * 15.0, 290.0)
		j._arny.flip_h = true
		j._arny.position = Vector2(x, 106)
		j._arny.frame = int(fposmod(x / 48.0, 1.0) * 16.0) % 16
	queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ok") or e.is_action_pressed("vissza") or e.is_action_pressed("megse") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not Rect2(100, 180, 280, 66).has_point(e.position)):
		get_viewport().set_input_as_handled()
		_zar = true

func _r(x: float, y: float, w: float, h: float, c: String, a := 1.0) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), w, h), Color(c, a))

func _draw() -> void:
	_r(98, 178, 284, 66, "14121a")
	_r(100, 180, 280, 62, "2a2634")
	_r(100, 180, 280, 2, "4a4456")
	_r(100, 239, 280, 3, "1c1924")
	for k in 2:      # hangszórók széle
		for y in 7:
			for x in 3:
				_r(106 + k * 256 + x * 5, 188 + y * 7, 3, 3, "14121a")
	var fel := Color("f6b85a").lerp(Color("94d2c8"), _idegen)
	_r(126, 196, 228, 28, "14121a")
	_r(128, 198, 224, 24, "4a3420" if _idegen < 0.5 else "1e3a40")
	for i in 43:
		var x := 130.0 + i * 220.0 / 42.0
		_r(x, 199, 1, 7 if i % 6 == 0 else 3, "f6d890" if i < 34 else "6e5a40")
	for i in [88, 92, 96, 100]:
		Iras.rajzol(self, str(i), Vector2(130.0 + (i - 87.0) / 21.0 * 220.0 - 5, 209), fel)
	var m := 130.0 + (_f - 87.0) / 21.0 * 220.0
	_r(m, 197, 2, 26, "e0483a")
	_r(m, 197, 1, 26, "ff8a6a")
	var jo := 0.0
	for i in ADOK.size():
		jo = maxf(jo, _tiszta(i))
	for i in 5:      # térerő
		_r(320 + i * 6, 236 - i, 4, 1 + i, "94d2c8" if jo * 5.0 > i + 0.5 else "4a4456")
	_r(130, 228, 14, 8, "4a4456")
	_r(130, 228, 14, 1, "6e687c")
	_r(132 + fposmod(_f * 5.0, 10.0), 229, 1, 6, "8a8498")
	for i in range(5, ADOK.size()):
		var sorok: Array = Adok.MAGNO[ADOK[i][1]]
		var k := Adok.sor(sorok, _ora.get(i, 0.0), 3.1)
		if k >= 0:
			Radio.felirat(self, Beall.t(sorok[k]), Vector2(240, 172), clampf(_tiszta(i) * 2.0 - 1.0, 0.0, 1.0))
	Iras.sugosor(self, Beall.sugo("sug_hangol"), 472, 255, _be)
