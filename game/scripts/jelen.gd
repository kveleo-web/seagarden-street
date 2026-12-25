extends Jelenet
# Ma, egy őszi hétfőn, zárás felé, a plázában. Felnőtt Bluem a BOMIDO előtt (kitalált bolt).
# Ami gyerekként történt, itt cselekvésben látszik, kiírás nélkül:
# 1. nyugodtan bemegy, és kipróbálja a tesztert;
# 2. bemegy, gyorsan levesz valamit, és már jön is ki;
# 3. a bejáratnál megáll, aztán továbbmegy.

var feloldas := 1
var bluem: AnimatedSprite2D
var _cso: Villodzas
const KINT := 212.0     # a folyosón
const BENT := 204.0     # a boltban, az üveg mögött

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/plaza_este.png"))
	hatter(load("res://art/fejezet1/plaza_uveg.png"), 1, 5)
	bluem = figura("felnott", -20, KINT)
	tukor(720.0, 213.0, 0.0, 0.5)
	_cso = Villodzas.uj([Rect2(361, 62, 88, 19)], Rect2(236, 56, 344, 214), 0.16)
	add_child(_cso)
	add_child(Neon.uj(Rect2(362, 63, 86, 17), Color("ff5a48"), 0.12))
	kamerat(1.0, 135.0, bluem, 720)
	Beall.hatterhang("plaza", -6.0)
	hely(340, 480, _bejarat, false, true)
	hely(690, 720, func(): await _el(), true, true)
	_jarokelok()
	_indul()

# Kint, a folyosón Bluem az üveg előtt jár; csak ha belépett, kerül mögé.
func _process(delta: float) -> void:
	super._process(delta)
	if bluem:
		bluem.z_index = 6 if bluem.position.y > BENT + 4.0 else 4
		bluem.modulate = _feny(bluem.position.x)

# a sötét folyosón hűvösebb a fény, a bolt előtt és a kijáratnál meleg
func _feny(x: float) -> Color:
	var meleg := maxf(smoothstep(215.0, 285.0, x) * (1.0 - smoothstep(535.0, 600.0, x)), smoothstep(610.0, 680.0, x))
	return Color(0.6, 0.64, 0.86).lerp(Color(1.0, 0.95, 0.9), meleg)

# hétfő este: néha elmegy valaki a folyosón, Bluem mögött
func _jarokelok() -> void:
	var balra := true
	while true:
		await var_(randf_range(2.0, 5.0))
		var f := figura("vevo_b" if balra else "vevo_a", 740.0 if balra else -20.0, KINT - 3.0, balra)
		f.z_index = 5
		f.play("walk")
		f.speed_scale = lepes_tempo(f, 46.0)
		var tw := create_tween()
		tw.tween_method(func(x: float): f.position.x = x; f.modulate = _feny(x), f.position.x, -20.0 if balra else 740.0, 760.0 / 46.0)
		await tw.finished
		f.queue_free()
		balra = not balra

func _indul() -> void:
	await setal(bluem, 40, 40)
	iranyit(bluem, 20, 715, 56)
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
			await setal(bluem, 396, 44)
			await _be(1.4)
			await setal(bluem, 418, 30)
			bluem.flip_h = false
			await var_(0.6)
			bluem.play("nyul")
			await var_(2.6)
			bluem.play("idle")
			await var_(1.8)
			vege.emit(null)
		2:
			elenged()
			await setal(bluem, 396, 66)
			await _be(0.7)
			await setal(bluem, 418, 70)
			bluem.flip_h = false
			bluem.speed_scale = 2.0
			bluem.play("nyul")
			await var_(0.5)
			bluem.speed_scale = 1.0
			bluem.play("walk")
			var tw := create_tween()
			tw.tween_property(bluem, "position", Vector2(440, KINT), 0.8)
			await tw.finished
			await setal(bluem, 750, 84)
			vege.emit(null)
		3:
			# megáll a bejárat előtt, visszanéz, aztán megy tovább
			_cso.indul()
			await var_(1.2)
			bluem.flip_h = true
			await var_(0.9)
			bluem.flip_h = false
			await var_(0.4)
			_cso.megall()

func _be(ido: float) -> void:
	bluem.play("walk")
	var tw := create_tween()
	tw.tween_property(bluem, "position:y", BENT, ido)
	await tw.finished
	bluem.play("idle")

func _el() -> void:
	elenged()
	await setal(bluem, 750, 56)
	vege.emit(null)
