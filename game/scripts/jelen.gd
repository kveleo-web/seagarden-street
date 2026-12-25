extends Jelenet
# Ma, egy őszi hétfőn, a plázában. Felnőtt Bluem a BOMIDO előtt (kitalált bolt).
# Ami gyerekként történt, itt cselekvésben látszik, kiírás nélkül:
# 1. nyugodtan bemegy, és kipróbálja a tesztert;
# 2. bemegy, gyorsan levesz valamit, és már jön is ki;
# 3. a bejáratnál megáll, aztán továbbmegy.

var feloldas := 1
var bluem: AnimatedSprite2D
const KINT := 258.0
const BENT := 228.0

func _ready() -> void:
	alak_feny = Color(0.82, 0.83, 0.92)
	super._ready()
	hatter(load("res://art/fejezet1/jelen_hatter.png"))
	var elo := hatter(load("res://art/fejezet1/jelen_elo.png"), 1, 5)
	bluem = figura("felnott", -20, KINT)
	Beall.hatterhang("plaza", -6.0)
	hely(200, 290, _bejarat, false, true)
	hely(466, 480, func(): await _el(), true, true)
	_indul()

# Kint, a járdán Bluem az üvegfal előtt jár; csak ha belépett az ajtón, kerül az üveg és a keret mögé.
func _process(delta: float) -> void:
	super._process(delta)
	if bluem:
		bluem.z_index = 6 if bluem.position.y > BENT + 14.0 else 4

func _indul() -> void:
	await setal(bluem, 40, 40)
	iranyit(bluem, 20, 472, 42)
	sugo("sug_seta")
	await var_(4.0)
	sugo("sug_bemegy")
	await var_(5.0)
	sugo("")

func _bejarat() -> void:
	sugo("")
	match feloldas:
		1:
			elenged()
			await setal(bluem, 236, 40)
			await _be(1.4)
			await setal(bluem, 252, 30)
			bluem.flip_h = false
			await var_(0.6)
			bluem.play("nyul")
			await var_(2.6)
			bluem.play("idle")
			await var_(1.8)
			vege.emit(null)
		2:
			elenged()
			await setal(bluem, 236, 60)
			await _be(0.7)
			await setal(bluem, 300, 70)
			bluem.flip_h = false
			bluem.speed_scale = 2.0
			bluem.play("nyul")
			await var_(0.5)
			bluem.speed_scale = 1.0
			bluem.play("walk")
			var tw := create_tween()
			tw.tween_property(bluem, "position", Vector2(250, KINT), 0.8)
			await tw.finished
			await setal(bluem, 500, 70)
			vege.emit(null)
		3:
			# megáll a bejárat előtt, visszanéz, aztán megy tovább
			await var_(1.2)
			bluem.flip_h = true
			await var_(0.9)
			bluem.flip_h = false
			await var_(0.4)

func _be(ido: float) -> void:
	bluem.play("walk")
	var tw := create_tween()
	tw.tween_property(bluem, "position:y", BENT, ido)
	await tw.finished
	bluem.play("idle")

func _el() -> void:
	elenged()
	await setal(bluem, 500, 42)
	vege.emit(null)
