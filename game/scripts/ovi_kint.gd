extends Jelenet
# Másnap reggel, a panelovi előtt. Szürke, szitáló eső, lakótelep a ködben. Anyu megy elöl,
# Bluem utána, el a rakétás mászóka mellett, be az egyetlen világos ajtón.
# Az úton tócsák: bele lehet lépni.
# A sarki néni ott áll az úton, és mindent lát. Ha Bluem nem köszön neki, este anyu már tudja (otthon.gd).

const TALP := 212.0
const HIDEG := Color(0.66, 0.72, 0.9)
const MELEG := Color(1.0, 0.9, 0.78)
const AJTO := 423.0
var anyu: AnimatedSprite2D
var bluem: AnimatedSprite2D
var neni: AnimatedSprite2D
var koszont := false
var _kiirt := "sug_jar"
const NENI := 262.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet1/ovi_kint.png"))
	add_child(Hatas.uj("zapor", [Rect2(0, 0, 480, 210)], 130, [Color(0.72, 0.78, 0.9, 0.2), Color(0.82, 0.86, 0.95, 0.13)]))
	anyu = figura("anyu", 44, TALP)
	bluem = figura("bluem", 18, TALP)
	bluem.z_index = 2
	neni = figura("neni", NENI, TALP - 2, true)
	tukor(480.0, 213.0, 480.0, 0.6)
	add_child(Tocsa.uj(self, [[112, 211, 46], [196, 214, 30], [330, 211, 54]]))
	kamerat(1.0, 135.0, bluem)
	Beall.hatterhang("eso", -14.0)
	hely(NENI - 44.0, NENI + 26.0, _koszon, false, true)
	hely(AJTO - 8.0, 480, _be, true)
	_indul()

func _process(delta: float) -> void:
	super._process(delta)
	for f in [anyu, bluem, neni]:
		if f:
			f.modulate = Color(HIDEG.lerp(MELEG, smoothstep(370.0, 420.0, f.position.x)), f.modulate.a)

	if neni == null or jatekos == null or _foglalt:
		return
	# a néni utánafordul
	if bluem.position.x > NENI + 14.0:
		neni.flip_h = false
	var kozel: bool = not koszont and bluem.position.x >= NENI - 44.0 and bluem.position.x <= NENI + 26.0
	var k := "sug_koszon" if kozel else ("sug_jar" if bluem.position.x < 120.0 else "")
	if k != _kiirt:
		_kiirt = k
		sugo(k)

func _koszon() -> void:
	koszont = true
	sugo("")
	_kiirt = ""
	bluem.flip_h = bluem.position.x > NENI
	neni.flip_h = bluem.position.x < NENI
	await mond(bluem, "k_bluem")
	await mond(neni, "k_neni")

func _indul() -> void:
	await var_(0.8)
	iranyit(bluem, 14, 430, 44)
	sugo("sug_jar")
	await setal(anyu, AJTO + 8.0, 42)
	anyu.flip_h = true

func _be() -> void:
	elenged()
	sugo("")
	while anyu.position.x < AJTO + 7.0:
		await get_tree().process_frame
	await var_(0.5)
	vege.emit(koszont)
