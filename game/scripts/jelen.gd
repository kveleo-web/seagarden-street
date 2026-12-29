extends Jelenet
# Ma, egy őszi hétfőn, zárás felé, a plázában. Felnőtt Bluem a BOMIDO előtt (kitalált bolt).
# Ami gyerekként történt, itt cselekvésben látszik, kiírás nélkül:
# 1. nyugodtan bemegy; 2. gyorsan megy be; 3. a bejáratnál megáll, visszanéz, és csak azután mehet be, ha akar.
# A bolt belül: bolt.gd. El is lehet menni mellette. Visszaadja, hogy bement-e.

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
	fenyforras([[Vector2(405, 140), 260.0, Color(1.0, 0.72, 0.62, 0.95)], [Vector2(198, 122), 90.0, Color(1.0, 0.78, 0.46, 0.7)], [Vector2(680, 140), 150.0, Color(1.0, 0.58, 0.5, 0.8)]])      # a BOMIDO kirakata, állólámpa, naplemente az ajtóban
	legkor({"feny": Vector2(405, 150), "sugar": Vector2(330, 170), "sotet": 0.6, "por": 0.4}, 720.0)
	kamerat(1.0, 135.0, bluem, 720)
	Telefon.setalva(self, 41)
	Beall.hatterhang("plaza", -6.0)
	if feloldas == 3:
		hely(330, 480, _megtorpan, true, true)
	hely(340, 470, _bejarat, false, false, Vector2(405, 84))
	hely(690, 720, func(): await _el(), true, true)
	Cselekves.allat(self, "zsiraf", 512, KINT - 4.0, true, 5).modulate = _feny(512.0)      # a kirakatot nézi, fölülről
	Cselekves.allat(self, "galamb", 636, KINT - 2.0, true, 5).modulate = _feny(636.0)
	Mutatvany.plaza(self)
	_jarokelok()
	_indul()

# Kint, a folyosón Bluem az üveg előtt jár; csak ha belépett, kerül mögé.
func _process(delta: float) -> void:
	super._process(delta)
	_sugok()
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
		f.set_meta("hang", -80.0)
		var tw := create_tween()
		tw.tween_method(func(x: float): f.position.x = x; f.modulate = _feny(x), f.position.x, -20.0 if balra else 740.0, 760.0 / 46.0)
		await tw.finished
		f.queue_free()
		balra = not balra

func _indul() -> void:
	await setal(bluem, 40, 40)
	iranyit(bluem, 20, 715, 50)
	sugo("sug_seta")

var _kiirt := ""
func _sugok() -> void:
	if jatekos == null or _foglalt:
		return
	var k := "sug_bemegy" if bluem.position.x >= 340 and bluem.position.x <= 470 else ("sug_jar" if bluem.position.x < 120 else "")
	if k != _kiirt:
		_kiirt = k
		sugo(k)

# megáll a bejárat előtt, visszanéz
func _megtorpan() -> void:
	sugo("")
	_kiirt = ""
	_cso.indul()
	await var_(1.2)
	bluem.flip_h = true
	await var_(0.9)
	bluem.flip_h = false
	await var_(0.4)
	_cso.megall()

func _bejarat() -> void:
	sugo("")
	elenged()
	await setal(bluem, 396, 44 if feloldas != 2 else 66)
	await _be(1.4 if feloldas != 2 else 0.7)
	vege.emit(true)

func _be(ido: float) -> void:
	bluem.play("walk")
	var tw := create_tween()
	tw.tween_property(bluem, "position:y", BENT, ido)
	await tw.finished
	allj(bluem)

func _el() -> void:
	elenged()
	await setal(bluem, 750, 50)
	vege.emit(false)
