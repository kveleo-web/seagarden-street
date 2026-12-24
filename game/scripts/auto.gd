extends Jelenet
# Az autó kívülről: a sárga (fakó okker) FranChia átgurul a képen a naplementében, a család bent ül.
# A kép 240×135-ös, kétszeres nagyításban. A kocsi apró zökkenőkkel halad, a motor halkan zúg.

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/auto_taj.png"), 2)
	var kocsi := hatter(load("res://art/fejezet1/auto_kocsi.png"), 2, 0)
	kocsi.position.x = -200
	Beall.hatterhang("motor", -10.0)
	_fut(kocsi)

func _fut(kocsi: Sprite2D) -> void:
	var tw := create_tween()
	tw.tween_property(kocsi, "position:x", 150.0, 10.0)
	var t := 0.0
	while tw.is_running():
		await var_(randf_range(0.35, 0.7))
		kocsi.position.y = -2.0 if randf() < 0.3 else 0.0
	vege.emit(null)
