extends Jelenet
# Az autó kívülről: a sárga (fakó okker) FranChia átgurul a képen esős borúban, a család bent ül.
# Az esős kép: tools/auto_esos.py (Virág, 2026-12-25); a régi naplementés: *_naplemente.png.
# A kép 240×135-ös, kétszeres nagyításban. A kocsi apró zökkenőkkel halad, a motor halkan zúg.

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/auto_taj.png"), 2)
	var kocsi := hatter(load("res://art/fejezet1/auto_kocsi.png"), 2, 0)
	kocsi.position.x = -200
	add_child(Hatas.uj("eso", [Rect2(0, -4, 480, 274)], 150, [Color(0.78, 0.84, 0.82, 0.35), Color(0.9, 0.94, 0.92, 0.25), Color(0.6, 0.68, 0.66, 0.4)]))
	Beall.hatterhang("motor", -10.0)
	Beall.hatterhang("eso", -14.0, true)
	_fut(kocsi)

func _fut(kocsi: Sprite2D) -> void:
	var tw := create_tween()
	tw.tween_property(kocsi, "position:x", 150.0, 10.0)
	var t := 0.0
	while tw.is_running():
		await var_(randf_range(0.35, 0.7))
		kocsi.position.y = -2.0 if randf() < 0.3 else 0.0
	vege.emit(null)
