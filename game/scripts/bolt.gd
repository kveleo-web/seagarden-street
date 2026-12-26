extends Jelenet
# A BOMIDO belül, ma. Ugyanaz a helyzet, mint 1988-ban: egy tégely krém, egy biztonsági őr, egy eladó.
# Ami akkor történt, az itt csak abban látszik, mit csinál Bluem (Virág, 2026-12-23):
# 1. odamegy a teszterhez, kipróbálja, elkeni a kezén; 2. gyorsan levesz valamit, és rögtön fizet;
# 3. egyszer nyúl a krém felé, az őr mozdul, és visszahúzza a kezét.

var feloldas := 1
var bluem: AnimatedSprite2D
var orseg: AnimatedSprite2D
var elado: AnimatedSprite2D
var arnyek: Sprite2D      # az eladó árnyéka a falon
var _cso: Villodzas
var _kiirt := ""
var _kesz := false
const TALP := 212.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/bolt/bomido_bent.png"))
	elado = figura("elado", 426, 191, true)      # dobogón áll: a pult a derekáig ér
	arnyek = falarnyek({"demon": 0.0, "ero": 0.62, "suru": 0.98, "fogy": Vector2(120, 206), "szin": Color(0.13, 0.02, 0.06)})
	# a kassza az eladó előtt
	var k := Sprite2D.new()
	k.texture = load("res://art/bolt/bomido_bent.png")
	k.centered = false
	k.region_enabled = true
	k.region_rect = Rect2(396, 162, 74, 44)
	k.position = Vector2(396, 162)
	add_child(k)
	orseg = figura("or", 118, 209)
	orseg.set_meta("hang", -14.0)
	var v := figura("vevo_b", 352, 209)
	bluem = figura("felnott", 14, TALP)
	tukor(480.0, 214.0, 0.0, 0.28)
	_cso = Villodzas.uj([Rect2(211, 54, 10, 2), Rect2(265, 54, 10, 2)], Rect2(180, 62, 110, 208), 0.2)
	add_child(_cso)
	fenyforras([[Vector2(235, 120), 260.0, Color(1.0, 0.72, 0.66, 0.85)], [Vector2(425, 60), 170.0, Color(1.0, 0.9, 0.82, 0.7)]])      # a világító plakát, a pénztár lámpái
	legkor({"feny": Vector2(240, 150), "sugar": Vector2(260, 160), "sotet": 0.45, "por": 0.4, "szin": Color(0.16, 0.03, 0.08)})
	kamerat(1.0, 135.0, bluem)
	Telefon.setalva(self, 41)
	Beall.hatterhang("plaza", -12.0)
	hely(186, 288, _asztal, false, true, Vector2(237, 142))
	hely(0, 18, _ki, true, true)
	Mutatvany.bolt(self)
	_nezelodo(v)
	_indul()

func _nezelodo(v: AnimatedSprite2D) -> void:
	while not _kesz:
		await var_(randf_range(2.5, 5.0))
		await setal(v, randf_range(306, 374), 22.0, false)
		v.flip_h = randf() < 0.5

func _indul() -> void:
	await setal(bluem, 48, 40 if feloldas != 2 else 62)
	orseg.flip_h = true
	iranyit(bluem, 8, 384, 46 if feloldas != 2 else 62)

func _process(delta: float) -> void:
	super._process(delta)
	if bluem == null or orseg == null:
		return
	bluem.z_index = 1
	arnyek_kovet(arnyek, elado, Vector2(392, 205), 1.75)
	if jatekos and not _foglalt:
		# az őr utánafordul
		orseg.flip_h = bluem.position.x < orseg.position.x
		var k := "sug_megnez" if bluem.position.x >= 186 and bluem.position.x <= 288 and not _kesz else ("sug_jar" if bluem.position.x < 90 or _kesz else "")
		if k != _kiirt:
			_kiirt = k
			sugo(k)

func _asztal() -> void:
	sugo("")
	_kiirt = ""
	_kesz = true
	match feloldas:
		1:
			await setal(bluem, 218, 34)
			bluem.flip_h = false
			demon(arnyek, 1.0, -1.0)          # ahogy Bluem hallja; a nyugodt válaszra visszahúzódik
			await mond(elado, "b_elado")
			await mond(bluem, "b_1")
			create_tween().tween_property(arnyek.material, "shader_parameter/demon", 0.0, 1.0)
			bluem.play("nyul")
			await var_(1.4)
			await Krem.nyit(self)
			allj(bluem)
			await var_(0.8)
		2:
			await setal(bluem, 234, 80)
			bluem.flip_h = false
			bluem.speed_scale = 2.4
			bluem.play("nyul")
			await var_(0.5)
			await setal(bluem, 384, 84)
			demon(arnyek, 0.7, 2.0)
			await mond(elado, "b_2a")
			await mond(bluem, "b_2b")
			Beall.hang("csippan", -10.0, 0.9)
			await var_(0.5)
			await setal(bluem, 30, 88)
		3:
			await setal(bluem, 218, 26)
			bluem.flip_h = false
			await var_(0.9)
			bluem.play("nyul")
			await var_(0.55)
			bluem.pause()
			_cso.indul()
			orseg.flip_h = false
			await setal(orseg, 158, 26)
			await var_(0.6)
			allj(bluem)
			bluem.flip_h = true
			await var_(0.5)
			_cso.megall()
			demon(arnyek, 0.8, -1.0)          # itt nem húzódik vissza
			await mond(elado, "b_elado")
			bluem.flip_h = false
			await mond(bluem, "b_3")
			await setal(bluem, 30, 40)

func _ki() -> void:
	elenged()
	sugo("")
	await setal(bluem, -24, 46)
	vege.emit(null)
