extends Jelenet
# Az autó kívülről: a sárga (fakó okker) FranChia átgurul a képen esős borúban, a család bent ül.
# Az esős kép: tools/auto_esos.py (Virág, 2026-12-25); a régi naplementés: *_naplemente.png.
# A kép 240×135-ös, kétszeres nagyításban. A kocsi rugózva, néha zökkenve hajt át, a kerekek mögött fröccsen a víz.

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/auto_taj.png"), 2)
	var kocsi := hatter(load("res://art/fejezet1/auto_kocsi.png"), 2, 0)
	add_child(Hatas.uj("eso", [Rect2(0, -4, 480, 274)], 150, [Color(0.78, 0.84, 0.82, 0.35), Color(0.9, 0.94, 0.92, 0.25), Color(0.6, 0.68, 0.66, 0.4)]))
	Beall.hatterhang("motor", -10.0)
	Beall.hatterhang("eso", -14.0, true)
	_fut(kocsi)

# a fröccsenő víz a kerekek mögött
var _csepp: Array = []
var _permet: Node2D
var _kocsi: Sprite2D

func _fut(kocsi: Sprite2D) -> void:
	_kocsi = kocsi
	_permet = Node2D.new()
	_permet.z_index = 1
	_permet.draw.connect(_permet_rajz)
	add_child(_permet)
	kocsi.position.x = -330.0
	var tw := create_tween()
	tw.tween_property(kocsi, "position:x", 350.0, 5.6)
	var t := 0.0
	var zokken := 0.0
	while tw.is_running():
		await get_tree().process_frame
		var dt := get_process_delta_time()
		t += dt
		# rugózás: két lassú hullám, néha egy kátyú, ami lecseng
		if randf() < dt * 0.7:
			zokken = 2.0
		zokken = move_toward(zokken, 0.0, dt * 7.0)
		kocsi.position.y = round(sin(t * 7.1) * 0.6 + sin(t * 2.3) * 0.5 - zokken)
		for kerek in [164.0, 282.0]:
			if randf() < 0.9:
				_csepp.append({"p": Vector2(kocsi.position.x + kerek + randf_range(-6, 2), 206.0 + kocsi.position.y), "v": Vector2(randf_range(-60, -20), randf_range(-38, -12)), "e": randf_range(0.25, 0.5)})
		for c in _csepp:
			c.v.y += 160.0 * dt
			c.p += c.v * dt
			c.e -= dt
		_csepp = _csepp.filter(func(c): return c.e > 0.0)
		_permet.queue_redraw()
	vege.emit(null)

func _permet_rajz() -> void:
	for c in _csepp:
		var a: float = clamp(c.e * 2.0, 0.0, 0.6)
		_permet.draw_rect(Rect2(c.p.round(), Vector2(1, 1)), Color(0.82, 0.88, 0.86, a))
