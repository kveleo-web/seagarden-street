extends Jelenet
# Intermezzo, a keret vége: a lift ajtaja kinyílt, Bluem lába magától viszi a saját folyosóján.
# A játékos nem irányít. A kép még a halasbódé fényében van; a belépőkártya csippanása hozza vissza a jelenbe.

const LENT := Color(1.12, 0.82, 0.62)
var bluem: AnimatedSprite2D

func _ready() -> void:
	super._ready()
	hatter(load("res://art/intermezzo/folyoso.png"))
	add_child(Hatas.uj("zapor", [Rect2(140, 95, 60, 66), Rect2(216, 95, 60, 66)], 16, [Color(0.75, 0.83, 0.92, 0.32), Color(0.85, 0.9, 0.97, 0.22)]))
	bluem = figura("felnott", 57, 209)
	tukor(720.0, 214.0, 0.0, 0.2)
	kamerat(1.0, 135.0, bluem, 720)
	var m := CanvasModulate.new()
	m.color = LENT
	add_child(m)
	_fut(m)

func _fut(m: CanvasModulate) -> void:
	Beall.hatterhang("eso", -24.0)
	await var_(0.8)
	await setal(bluem, 530, 46)
	await var_(0.3)
	bluem.play("nyul")
	await var_(0.8)
	Beall.hang("csippan", -4.0)
	m.color = Color.WHITE
	Beall.hatterhang("zsongas", -18.0, true)
	await var_(2.4)
	allj(bluem)
	await var_(0.9)
	vege.emit(null)
