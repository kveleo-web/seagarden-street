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
	fenyforras([[Vector2(170, 126), 170.0, Color(0.78, 0.88, 1.0, 0.6)], [Vector2(195, 54), 210.0, Color(1.0, 0.98, 0.9, 0.6)], [Vector2(435, 130), 90.0, Color(0.9, 0.6, 0.7, 0.4)]])      # ablakok, csövek, automata
	_legkor = legkor({"feny": Vector2(620, 130), "sugar": Vector2(900, 170), "sotet": 0.4, "por": 0.4}, 720.0)
	kamerat(1.0, 135.0, bluem, 720)
	var m := CanvasModulate.new()
	m.color = LENT
	add_child(m)
	_fut(m)

# Bluem mögött sorra kialszanak a mozgásérzékelős lámpák
var _legkor: ShaderMaterial
var _bal := -60.0
const CSOVEK := [75.0, 195.0, 315.0, 435.0]
func _process(dt: float) -> void:
	super._process(dt)
	if bluem == null or _legkor == null:
		return
	for x in CSOVEK:
		if bluem.position.x > x + 85.0 and _bal < x + 60.0:
			_bal = x + 60.0
			Beall.hang("kattan", -20.0, 0.6)
	_legkor.set_shader_parameter("bal", _bal)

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
