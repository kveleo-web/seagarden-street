class_name Fules
extends Node2D
# Bluem kék fülhallgatója (Virág, 2026-12-27: „bűvös tárgy és biztonságos zóna”). F, kontrolleren RB, egérrel a kis ikon a telefon mellett.
# Amíg rajta van, a saját dala szól, a világ letompul, és a nyomás alig éri el. Cserébe nem hallja, amit körülötte beszélnek;
# ha valaki hozzá szól, leveszi. Jelenetről jelenetre rajta marad. Szöveg nem magyarázza.

const DAL := -9.0
var j: Jelenet
var _dal: AudioStreamPlayer
var _t := 0.0
var halkul := 0.0          # 1: a saját dala elúszik (folyoso.gd, a végén)

static func ad(jel: Jelenet) -> Fules:
	var n := Fules.new()
	n.j = jel
	n.z_index = 59
	jel.ui.add_child(n)
	Rajz.uj(jel, -1, n._derenges)
	if Beall.fulesben:
		n._ruha(true)
	return n

func _exit_tree() -> void:
	if _dal and _dal.playing:
		Beall.dalhol = _dal.get_playback_position()
	Beall.burok = 0.0

func vesz(fel: bool) -> void:
	if fel == Beall.fulesben:
		return
	Beall.fulesben = fel
	Beall.hang("nesz_dzseki1", -14.0, 1.3)
	_ruha(fel)

func _ruha(fel: bool) -> void:
	var b := j.jatekos
	if not is_instance_valid(b):
		return
	var a := b.animation
	var k := b.frame
	var megy := b.is_playing()
	b.sprite_frames = load(Jelenet.ALAK["bluem_f%d" % Beall.fules if fel else "felnott"][0])
	b.animation = a
	b.frame = k
	if megy:
		b.play(a)

func _process(dt: float) -> void:
	_t += dt
	var be := Beall.fulesben
	if be and _dal == null:
		_dal = AudioStreamPlayer.new()
		_dal.stream = load("res://hang/parkplacc.ogg")
		_dal.bus = &"Fej"
		_dal.volume_db = -60.0
		_dal.finished.connect(_dal.play)
		add_child(_dal)
		_dal.play(Beall.dalhol)
	Beall.burok = move_toward(Beall.burok, 1.0 if be else 0.0, dt * (0.9 if be else 2.2))
	if _dal:
		_dal.volume_db = lerpf(-60.0, DAL, sqrt(Beall.burok) * (1.0 - halkul))
		if Beall.burok <= 0.0 and _dal.playing:
			Beall.dalhol = _dal.get_playback_position()
			_dal.queue_free()
			_dal = null
	queue_redraw()

func _szabad() -> bool:
	return j.jatekos != null and not j._foglalt

func _hely() -> Rect2:
	return Rect2(418 if Beall.eger else 396, 0, 22 if Beall.eger else 34, 24)

func _unhandled_input(e: InputEvent) -> void:
	if not _szabad():
		return
	if e.is_action_pressed("fules"):
		get_viewport().set_input_as_handled()
		vesz(not Beall.fulesben)

func _input(e: InputEvent) -> void:
	if _szabad() and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _hely().has_point(e.position):
		get_viewport().set_input_as_handled()
		vesz(not Beall.fulesben)

func _draw() -> void:
	if not _szabad():
		return
	var h := _hely()
	var a := 1.0 if Beall.fulesben or (Beall.eger and h.has_point(get_viewport().get_mouse_position())) else 0.6
	draw_rect(Rect2(h.position + Vector2(2, 2), Vector2(h.size.x - 4, 18)), Color(0.05, 0.04, 0.08, 0.5))
	var c := Color(preload("res://scripts/utca.gd").SZIN[Beall.fules], a)
	var x := h.end.x - 17.0
	draw_rect(Rect2(x + 3, 5, 6, 1), c)
	draw_rect(Rect2(x + 2, 6, 1, 1), c)
	draw_rect(Rect2(x + 9, 6, 1, 1), c)
	draw_rect(Rect2(x + 1, 7, 1, 4), c)
	draw_rect(Rect2(x + 10, 7, 1, 4), c)
	draw_rect(Rect2(x, 10, 3, 6), c)
	draw_rect(Rect2(x + 9, 10, 3, 6), c)
	if not Beall.eger:
		Iras.rajzol(self, "RB" if Beall.pad else "F", Vector2(h.position.x + (4 if Beall.pad else 7), 7), Color(0.95, 0.92, 0.86, a))

# halvány, saját meleg körülötte; a dal lüktetésére lélegzik
func _derenges(r: Rajz) -> void:
	if Beall.burok <= 0.0 or not is_instance_valid(j.jatekos):
		return
	Ragyogas.fenyfolt(r, j.jatekos.position + Vector2(0, -30), 120, 120, Color(0.62, 0.78, 1.0, (0.14 + 0.03 * sin(_t * 2.1)) * Beall.burok))
