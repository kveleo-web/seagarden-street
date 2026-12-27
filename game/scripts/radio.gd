class_name Radio
extends Node2D
# Régi rádió: be- és kikapcsolható. A vízállásjelentés szól (tools/vizallas_hang.py), a felirat a hanggal együtt vált.

const SOROK := ["r_1", "r_2", "r_3", "r_4", "r_5", "r_6", "r_7", "r_8"]
const KEZD := [1.4, 3.5, 5.64, 10.12, 13.78, 17.02, 21.34, 25.34]      # mikor kezdődik a sor a felvételen (mp)
const VEGE := 28.6

var be := false
var skala := Rect2()        # a világító skála
var hol := Vector2.ZERO     # a szöveg alsó közepe
var ero := -12.0
var _hang: AudioStreamPlayer
var _i := -1
var _t := 0.0

func _ready() -> void:
	_hang = AudioStreamPlayer.new()
	add_child(_hang)
	var s: AudioStreamWAV = load("res://hang/vizallas.wav")
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = int(s.get_length() * s.mix_rate)
	_hang.stream = s

func kapcsol() -> void:
	Beall.hang("kattan", -10.0, 1.3)
	be = not be
	if be:
		_i = -1
		_t = 0.0
		_hang.volume_db = -40.0
		_hang.play()
		create_tween().tween_property(_hang, "volume_db", ero, 0.8)
	else:
		_hang.stop()
	queue_redraw()

func _process(dt: float) -> void:
	if not be:
		return
	_t = fmod(_t + dt, _hang.stream.get_length())      # saját óra: a böngészőben a hang helye nem kérdezhető le megbízhatóan
	_i = -1
	if _t < VEGE:
		for k in KEZD.size():
			if _t >= KEZD[k]:
				_i = k
	queue_redraw()

func _draw() -> void:
	if not be:
		return
	draw_rect(skala, Color(0.75, 1.0, 0.6, 0.3))
	if _i < 0:
		return
	var s := Beall.t(SOROK[_i])
	var w := Iras.szeles(s)
	var x := clampf(hol.x - w / 2.0, 8.0, 472.0 - w)
	draw_rect(Rect2(x - 5, hol.y - 14, w + 10, 14), Color(0.05, 0.05, 0.09, 0.82))
	Iras.rajzol(self, s, Vector2(x, hol.y - 11), Color("d9e2a4"), 1)
