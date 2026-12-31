class_name Jelek
extends Node2D
# Bluem rossz érzése (Virág, 2026-12-28): amit a robogós fiúnál tanult, később bárhol visszajöhet.
# A távolból robogó közeledik, a fénye végigsöpör a helyen, és a közelben pár dolog fölcsillan, mintha jelentene valamit. Lassít, mintha megállna.
# Aztán továbbmegy. A csillanások mögött nincs semmi, megnézni sem lehet őket. Szöveg nem magyarázza, és nem állít meg semmit.

const HOSSZ := 8.0
static var _utoljara := -100000

var j: Jelenet
var _t := -1.0
var _var := 0.0
var _hang: AudioStreamPlayer
var _tomeg: Node2D
var _hol: Array = []

# egyszer, valamikor magától, ha már Bluemé az irányítás
static func elore(jel: Jelenet) -> void:
	if Beall.katyu:      # látta, miért lassított: a semmiből nem jön rá, csak ha tényleg történik valami félreérthető
		return
	var n := _uj(jel)
	n._var = randf_range(28.0, 60.0)

# most: egy félreérthető apróságnál (egy villanó telefon, egy név)
static func most(jel: Jelenet) -> void:
	if not Beall.robogo or Time.get_ticks_msec() - _utoljara < 70000:
		return
	_uj(jel)._indul()

static func _uj(jel: Jelenet) -> Jelek:
	var n := Jelek.new()
	n.j = jel
	n.z_index = 5
	n._tomeg = Node2D.new()
	n._tomeg.set_meta("szorny", 0.0)
	n.add_child(n._tomeg)
	jel.add_child(n)
	return n

func _indul() -> void:
	_utoljara = Time.get_ticks_msec()
	_t = 0.0
	j.szorny(_tomeg)
	_hang = Beall.hurok(self, "robogo")
	_hang.volume_db = -60.0
	var bal := _bal()
	var b: Node2D = j.jatekos if is_instance_valid(j.jatekos) else j.get("_bl")      # a házban _bl a neve
	var koz: float = b.position.x if b else bal + 240.0
	var talp: float = b.position.y if b else 210.0
	for i in 4:
		_hol.append(Vector2(clampf(koz + [-74.0, 58.0, -36.0, 96.0][i] + randf_range(-12, 12), bal + 10.0, bal + 470.0), talp - [46.0, 62.0, 84.0, 30.0][i] + randf_range(-8, 8)))

func _bal() -> float:
	var k := get_viewport().get_camera_2d()
	return k.get_screen_center_position().x - 240.0 / k.zoom.x if k else 0.0

func _process(dt: float) -> void:
	if _t < 0.0:
		if (j.jatekos != null or j.get("_szabad") == true) and not j._foglalt:
			_var -= dt
			if _var <= 0.0:
				if Time.get_ticks_msec() - _utoljara < 70000:
					queue_free()
				else:
					_indul()
		return
	_t += dt
	# közelít, lassít, a legközelebbi ponton egy pillanatra majdnem megáll, aztán elhúz
	var kozel := smoothstep(0.0, 3.4, _t) * (1.0 - smoothstep(5.0, HOSSZ, _t))
	_hang.volume_db = lerpf(-52.0, -21.0, sqrt(kozel))
	_hang.pitch_scale = lerpf(1.25, 0.62, smoothstep(1.4, 3.6, _t)) + 0.75 * smoothstep(4.4, 6.2, _t)
	_tomeg.set_meta("szorny", 0.95 * kozel)
	if _t > HOSSZ:
		_tomeg.set_meta("szorny", 0.0)
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	if _t < 0.0:
		return
	var bal := _bal()
	# a lámpa fénye: lassan odaér Bluemig, megáll rajta, aztán elfut
	var u := 0.52 * smoothstep(0.6, 3.6, _t) + 0.62 * smoothstep(4.6, 6.6, _t)
	var a := 0.32 * smoothstep(0.6, 1.8, _t) * (1.0 - smoothstep(5.8, 6.8, _t))
	var y: float = _hol[0].y + 20.0
	draw_texture(Ragyogas.folt(150, 120), Vector2(bal - 90.0 + u * 480.0, y - 70.0).round(), Color(1.0, 0.9, 0.66, a))
	for i in _hol.size():
		var v := (_t - 1.9 - i * 0.55) / 2.0
		if v > 0.0 and v < 1.0:
			Ragyogas.csillan(self, _hol[i], v, Color(1.0, 0.93, 0.74, sin(v * PI)), 5)
