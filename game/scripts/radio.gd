class_name Radio
extends Node2D
# Régi rádió: be- és kikapcsolható. A bemondó hangja csak mormolás, a szöveg fölötte fut.

const SOROK := ["r_1", "r_2", "r_3", "r_4", "r_5", "r_6", "r_7", "r_8"]

var be := false
var skala := Rect2()        # a világító skála
var hol := Vector2.ZERO     # a szöveg alsó közepe
var ero := -13.0
var _hang: AudioStreamPlayer
var _i := -1
var _t := 0.0

func _ready() -> void:
	_hang = AudioStreamPlayer.new()
	add_child(_hang)
	var s: AudioStreamWAV = load("res://hang/radio.wav")
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = int(s.get_length() * s.mix_rate)
	_hang.stream = s

func kapcsol() -> void:
	Beall.hang("kattan", -10.0, 1.3)
	be = not be
	if be:
		_i = -1
		_t = 0.9          # előbb csak a skála gyullad ki
		_hang.volume_db = -40.0
		_hang.play()
		create_tween().tween_property(_hang, "volume_db", ero, 0.8)
	else:
		_hang.stop()
	queue_redraw()

func _process(dt: float) -> void:
	if not be:
		return
	_t -= dt
	if _t <= 0.0:
		_i = (_i + 1) % SOROK.size()
		_t = 1.9 + Beall.t(SOROK[_i]).length() * 0.055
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
