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
# a ködben, a házak előtt a néni óriási, alig látható alakja; ha Bluem köszön, elmúlik
var _orias: Sprite2D
var _orias_a := 0.0
var _megjegyezte := false
var _fust: Node2D
var _t := 0.0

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
	legkor({"feny": Vector2(420, 170), "sugar": Vector2(330, 190), "sotet": 0.45, "kod": Vector2(150, 206), "kod_ero": 0.75, "kod_szin": Color(0.55, 0.61, 0.76)})
	_fust = Node2D.new()
	_fust.z_index = -10
	_fust.draw.connect(_fust_rajz)
	add_child(_fust)
	_orias = falarnyek({"szin": Color(0.5, 0.56, 0.72), "ero": 0.5, "suru": 0.0, "demon": 0.0, "fogy": Vector2(20, 150)}, -9)
	kamerat(1.0, 135.0, bluem)
	Beall.hatterhang("eso", -14.0)
	hely(NENI - 44.0, NENI + 26.0, _koszon, false, true, Vector2(NENI, 148))
	hely(AJTO - 8.0, 480, _be, true, false, Vector2(452, 128))
	_indul()

func _process(delta: float) -> void:
	super._process(delta)
	for f in [anyu, bluem, neni]:
		if f:
			f.modulate = Color(HIDEG.lerp(MELEG, smoothstep(370.0, 420.0, f.position.x)), f.modulate.a)

	_t += delta
	_fust.queue_redraw()
	if neni and _orias:
		var cel := 0.0 if koszont else smoothstep(90.0, 230.0, bluem.position.x)
		_orias_a = move_toward(_orias_a, cel, delta * 0.4)
		_orias.material.set_shader_parameter("suru", 0.62 * _orias_a)
		arnyek_kovet(_orias, neni, Vector2(134, 258), 3.8)
	if neni == null or jatekos == null or _foglalt:
		return
	# a néni utánafordul
	if bluem.position.x > NENI + 14.0:
		neni.flip_h = false
		if not koszont and not _megjegyezte:
			_megjegyezte = true      # este anyu már tudni fogja
			demon(_orias, 3.0, 5.0, 4.0)
	var kozel: bool = not koszont and bluem.position.x >= NENI - 44.0 and bluem.position.x <= NENI + 26.0
	var k := "sug_koszon" if kozel else ("sug_jar" if bluem.position.x < 120.0 else "")
	if k != _kiirt:
		_kiirt = k
		sugo(k)

# a gyárkémények füstje: lassan, pöttyösen szétterülve húz a házak fölött
func _fust_rajz() -> void:
	for k in [[84, 48, 0.0], [99, 56, 2.0], [61, 64, 4.0]]:
		for y in range(k[1], -1, -1):
			var h: float = k[1] - y
			var x: float = k[0] + h * 0.55 + sin(h * 0.11 - _t * 0.5 + k[2]) * (1.0 + h * 0.09)
			var w := 1.5 + h * 0.13
			for i in range(int(-w), int(w) + 1):
				var px := int(roundf(x)) + i
				if (Para.BAYER[(y % 4) * 4 + posmod(px, 4)] + 0.5) / 16.0 < (1.05 - h / 75.0) * (1.0 - absf(i) / (w + 1.5)):
					_fust.draw_rect(Rect2(px, y, 1, 1), Color(0.47, 0.4, 0.5) if i < 0 else Color(0.37, 0.31, 0.42))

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
