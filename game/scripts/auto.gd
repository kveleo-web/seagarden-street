extends Jelenet
# A határ kívülről: a fakó okker FranChia begördül a sorompóhoz, vár, zöldet kap, és átmegy. Bent ül az öttagú család.
# Egyenletesen gurul, zökkenő nélkül (Virág, 2026-12-25: „ne zökkenjen”). Szöveg nincs.

const MEGALL := 196.0
const FORGO := Vector2(446, 186)

var _kocsi: Sprite2D
var _elol: Node2D
var _csepp: Array = []
var _zold := false
var _sorompo := 0.0      # 0: csukva, 1: fent

func _ready() -> void:
	super._ready()
	hatter(load("res://art/auto/hatar.png"))
	_kocsi = Sprite2D.new()
	_kocsi.texture = load("res://art/auto/franchia.png")
	_kocsi.centered = false
	_kocsi.position = Vector2(-170, 156)
	_kocsi.modulate = Color(0.86, 0.84, 0.94)
	add_child(_kocsi)
	_elol = Node2D.new()
	_elol.z_index = 3
	_elol.draw.connect(_rajz)
	add_child(_elol)
	add_child(Hatas.uj("zapor", [Rect2(0, 0, 150, 210), Rect2(150, 0, 330, 88)], 130, [Color(0.7, 0.78, 0.95, 0.24), Color(0.82, 0.88, 1.0, 0.16)]))
	tukor(480.0, 217.0, 0.0, 0.5)
	Beall.hatterhang("motor", -12.0)
	Beall.hatterhang("eso", -14.0, true)
	_fut()

func _fut() -> void:
	await var_(0.6)
	var tw := create_tween()
	tw.tween_property(_kocsi, "position:x", MEGALL, 3.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	Beall.hatterhang("motor", -20.0)
	await var_(1.6)
	_zold = true
	Beall.hang("kattan", -14.0, 0.8)
	await var_(0.4)
	var tw2 := create_tween()
	tw2.tween_property(self, "_sorompo", 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	await tw2.finished
	Beall.hatterhang("motor", -11.0)
	var tw3 := create_tween()
	tw3.tween_property(_kocsi, "position:x", 520.0, 3.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await var_(2.8)
	vege.emit(null)

var _elozo := 0.0
func _process(dt: float) -> void:
	super._process(dt)
	var v := (_kocsi.position.x - _elozo) / maxf(dt, 0.001)
	_elozo = _kocsi.position.x
	if v > 20.0:
		for kerek in [28.0, 118.0]:
			if randf() < 0.7:
				_csepp.append({"p": _kocsi.position + Vector2(kerek, 58), "v": Vector2(randf_range(-46, -14), randf_range(-30, -10)), "e": randf_range(0.2, 0.45)})
	for c in _csepp:
		c.v.y += 160.0 * dt
		c.p += c.v * dt
		c.e -= dt
	_csepp = _csepp.filter(func(c): return c.e > 0.0)
	_elol.queue_redraw()

func _rajz() -> void:
	# lámpa: a pirosból zöld
	if _zold:
		_elol.draw_rect(Rect2(417, 137, 8, 8), Color("2e2230"))
		_elol.draw_rect(Rect2(419, 147, 5, 7), Color("62a052"))
		_elol.draw_rect(Rect2(418, 148, 7, 5), Color("62a052"))
		_elol.draw_rect(Rect2(420, 148, 2, 2), Color("d8e8c4"))
	# sorompó: piros-fehér kar, egész pixelekből
	_elol.draw_rect(Rect2(443, 184, 7, 32), Color("4a4e62"))
	_elol.draw_rect(Rect2(443, 184, 1, 32), Color("7c8094"))
	var a := PI - _sorompo * PI * 0.47
	var dir := Vector2(cos(a), -sin(a))
	for i in range(0, 76):
		var p := (FORGO + dir * float(i)).round()
		_elol.draw_rect(Rect2(p.x - 1, p.y - 1, 3, 3), Color("e0303c") if (i / 11) % 2 == 0 else Color("dfe9e2"))
	_elol.draw_rect(Rect2(FORGO.x - 3, FORGO.y - 3, 7, 7), Color("30354c"))
	for c in _csepp:
		_elol.draw_rect(Rect2(c.p.round(), Vector2(1, 1)), Color(0.75, 0.84, 0.95, clampf(c.e * 2.0, 0.0, 0.6)))
