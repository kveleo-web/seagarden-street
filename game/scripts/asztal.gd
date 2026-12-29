extends Jelenet
# Hétfő a Bleibénél: nincs többé saját asztal (Virág, 2026-12-26: a jelenkori hétfőket szabadon lehet kitalálni).
# Bluem az anyutól kapott szatyorral érkezik. Minden széknek van gazdája: kabát, növény. Bluem asztalához nem jár szék.
# A szatyorból kiültetett baba viszont mindent megkap: széket, bögrét, köszöntést. Bluem a szatyron ül mellette.

const TALP := 238.0
const D_X := 658.0

var babaval := false         # próbához: a baba már az asztalon
var vissza := false          # próbához: a felmérőtől
var bluem: AnimatedSprite2D
var _apro: Texture2D = load("res://art/fejezet3/iroda_apro.png")
var _kacat: Texture2D = load("res://art/haz/haz_kacat.png")
var _babatex: Texture2D = load("res://art/haz/haz_babak.png")
var _kollega: Sprite2D
var _fulke: AnimatedSprite2D
var _gond: AnimatedSprite2D
var _ul: Sprite2D
var _t := 0.0
var _szabad_db := 1
var _nezte := 0              # hányszor próbálta a saját asztalát
var _szatyor := Vector2(-99, -99)      # ha letette
var _baba := Vector2(-99, -99)
var _szek := false
var _udv := false             # a D asztal képernyője már a babát köszönti
var _bogre := false
var _banan := true
var _fulkes := 0
var _kerdes := -1            # -1: nincs, 0..2: a kijelölt arc
var _felelt := false
var _este := 0.0
var _pislog := 0.0
var _kocsi := false
signal _arc
var _moraj: AudioStreamPlayer      # a többiek munkadumája

func _ready() -> void:
	super._ready()
	for i in 2:
		var s := hatter(load("res://art/fejezet3/iroda_ter.png"), 1, -10)
		s.region_enabled = true
		s.region_rect = Rect2(i * 480, 0, 480, 270)
		s.position.x += i * 480
	Rajz.uj(self, -7, _hatul_rajz)
	Rajz.uj(self, -4, _kozep_rajz)
	Rajz.uj(self, 4, _elol_rajz)
	Rajz.uj(ui, 5, _ui_rajz)
	_kollega = Sprite2D.new()
	Villodzas.iroda(self, [Rect2(284, 24, 52, 4), Rect2(664, 24, 52, 4), Rect2(844, 24, 52, 4)], -9)
	_kollega.texture = load("res://art/haz/kollega_ul.png")
	_kollega.hframes = 3
	_kollega.position = Vector2(222, 218)
	_kollega.offset = Vector2(0, -29)
	_kollega.z_index = -5
	_kollega.set_meta("mag", 46)
	add_child(_kollega)
	_fulke = figura("kollega_de", 767, 206, true)
	Cselekves.ad(self, _fulke, "kollega_de_kave")
	_fulke.z_index = -8
	_fulke.modulate = Color(0.62, 0.72, 0.84)
	fenyforras([[Vector2(310, 40), 260.0, Color(1.0, 0.84, 0.62, 0.7)], [Vector2(690, 40), 260.0, Color(1.0, 0.84, 0.62, 0.7)]])
	bluem = figura("felnott", 44, 204)
	bluem.sprite_frames = load("res://art/fejezet1/bluem_visz.tres")      # szatyorral a kezében
	bluem.play("idle")
	bluem.z_index = 2
	kamerat(1.0, 135.0, bluem, 960)
	tukor(960.0, 214.0, 0.0, 0.22)
	legkor({"feny": Vector2(500, 130), "sugar": Vector2(620, 190), "sotet": 0.42, "por": 0.25}, 960.0)
	Beall.hatterhang("zsongas", -20.0)
	_moraj = Beall.hurok(self, "iroda_moraj")
	create_tween().tween_property(_moraj, "volume_db", -19.0, 2.0)
	Telefon.setalva(self, 41)
	_menet()

func _menet() -> void:
	if babaval:
		_nezte = 1
	if vissza:
		bluem.position = Vector2(728, TALP)
		kamera.reset_smoothing()
		_szek = true
		_udv = true
		_bogre = true
		_szabad_db = 0
		_szatyor = Vector2(716, TALP)
		bluem.sprite_frames = load("res://art/fejezet1/bluem_felnott.tres")
		_baba = Vector2(633, 201)
		await _leul()
		await _boritek()
		await _felmeres()
		await _estig()
		vege.emit(true)
		return
	var tw := create_tween()
	tw.tween_property(bluem, "position:y", TALP, 0.9)
	bluem.play("walk")
	await tw.finished
	await setal(bluem, 96, 36)
	_app("as_on")      # közben már indulhat
	targy(206, 262, _elso, Rect2(188, 158, 62, 60), Vector2(222, 158))
	diszlet(318, 382, _kabat, Rect2(326, 166, 44, 52), Vector2(350, 172))
	diszlet(462, 520, _noveny, Rect2(466, 146, 44, 72), Vector2(490, 146))
	targy(606, 716, _sajat, Rect2(608, 146, 100, 72), Vector2(D_X, 142))
	helyek[-1].fo = true
	targy(738, 800, _telefonos, Rect2(738, 72, 58, 140), Vector2(767, 90))
	diszlet(856, 940, _gyumolcs, Rect2(884, 126, 44, 28), Vector2(906, 132), true)
	diszlet(100, 156, func(): Beall.hang("kattan", -14.0, 0.7), Rect2(100, 152, 56, 46), Vector2(128, 162))
	iranyit(bluem, 30, 936, 50)
	sugo("sug_szobam")

func _app(kulcs: String) -> void:      # a telefonja szól
	Beall.hang("ding", -12.0, 1.4)
	await mond(null, kulcs, {"hol": Vector2(240, 56), "auto": 2.2})

func _elso() -> void:
	bluem.flip_h = bluem.position.x > 222.0
	_kollega.frame = 1
	await mond(_kollega, "as_a1", {"auto": 1.4})
	_kollega.frame = 0

func _kabat() -> void:
	bluem.flip_h = bluem.position.x > 350.0
	bluem.play("nyul")
	await var_(0.5)
	_kollega.frame = 2
	await mond(_kollega, "as_a2", {"auto": 1.2})
	allj(bluem)
	bluem.flip_h = true
	await var_(0.8)
	await mond(_kollega, "as_a3", {"auto": 1.5})
	_kollega.frame = 0

func _noveny() -> void:
	bluem.flip_h = bluem.position.x > 490.0
	await mond(null, "as_c", {"hol": Vector2(240, 150), "auto": 2.0})

func _telefonos() -> void:
	await mond(_fulke, "as_f1" if _fulkes == 0 else "as_f2", {"auto": 1.0})
	_fulkes += 1

func _gyumolcs() -> void:
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.6)
	_banan = false
	Beall.hang("kattan", -20.0, 1.4)
	await var_(0.5)
	allj(bluem)

func _sajat() -> void:
	_nezte += 1
	if _nezte == 1:
		bluem.flip_h = bluem.position.x > D_X
		await var_(0.7)
		await _app("as_d")
		for q in helyek:      # másodszorra is ide kell jönnie, magától is
			if q.fo:
				q.volt = false
		return
	helyek.clear()
	sugo("")
	await _kiultet()

# leteszi a szatyrot, és a babát az asztalra ülteti
func _kiultet() -> void:
	await setal(bluem, 690, 36)
	bluem.flip_h = true
	await var_(0.4)
	_szatyor = Vector2(716, TALP)
	bluem.sprite_frames = load("res://art/fejezet1/bluem_felnott.tres")
	bluem.play("idle")
	Beall.hang("dobban", -16.0, 1.2)
	await var_(0.8)
	bluem.play("nyul")
	await var_(0.5)
	_baba = Vector2(660, 179)
	Beall.hang("lepes", -20.0, 1.3)
	await var_(1.0)
	allj(bluem)
	elenged()
	await var_(1.0)
	# a rendszer a babát veszi föl: a képernyő fölébred és köszönti, a kijelző átvált, és szék is jár hozzá
	_udv = true
	Beall.hang("kattan", -14.0, 1.2)
	await var_(0.9)
	_szabad_db = 0
	bluem.flip_h = true
	await _app("as_e1")
	await _app("as_e2")
	await _gondnok()
	await _vezeto()
	await _leul()
	await _ketapp()
	await _boritek()
	await _pentek()
	await _felmeres()
	await _estig()
	vege.emit(true)

func _gondnok() -> void:
	_gond = figura("gondnok", bluem.position.x + 280, TALP + 4, true)
	_gond.z_index = 2
	_kocsi = true
	setal(bluem, 728, 30)      # félreáll
	await setal(_gond, 672, 52)
	bluem.flip_h = true
	await mond(_gond, "as_g1", {"auto": 1.6})
	_szek = true
	Beall.hang("dobban", -14.0, 1.1)
	await var_(0.9)
	await setal(bluem, 702, 26)      # ő ülne le
	bluem.play("nyul")
	await var_(0.8)
	_gond.flip_h = false
	await mond(_gond, "as_g2", {"auto": 1.6})
	allj(bluem)
	await setal(bluem, 728, 22)
	bluem.flip_h = true
	_gond.flip_h = true
	await var_(0.5)
	_gond.play("nyul")
	await var_(0.7)
	_baba = Vector2(633, 201)
	Beall.hang("lepes", -18.0, 1.3)
	await var_(0.6)
	allj(_gond)
	await mond(_gond, "as_g3", {"auto": 1.4})
	_el(_gond, 460.0)

func _el(f: AnimatedSprite2D, x: float) -> void:
	await setal(f, x, 46)
	var tw := create_tween()
	tw.tween_property(f, "modulate:a", 0.0, 0.4)
	await tw.finished
	if f == _gond:
		_kocsi = false
		_gond = null
	_figurak.erase(f)
	f.queue_free()

func _vezeto() -> void:
	await var_(1.6)
	var v := figura("vezeto", 420, TALP + 2)
	v.z_index = 2
	v.modulate.a = 0.0
	create_tween().tween_property(v, "modulate:a", 1.0, 0.4)
	await setal(v, 604, 48)
	await mond(v, "as_v1", {"auto": 1.5})
	await get_tree().create_timer(1.8, false).timeout      # vár a válaszra
	await mond(v, "as_v2", {"auto": 1.8})
	v.play("nyul")
	await var_(0.6)
	_bogre = true
	Beall.hang("koppan", -14.0, 1.3)
	await var_(0.5)
	allj(v)
	await setal(v, 612, 30)      # most néz először Bluemre
	await var_(0.5)
	await mond(v, "as_v3", {"auto": 1.8})
	await var_(0.7)
	_el(v, 440.0)

# Bluemnek a szatyor marad
func _leul() -> void:
	await var_(1.0)
	await setal(bluem, 716, 26)
	bluem.visible = false
	_ul = Sprite2D.new()
	_ul.texture = load("res://art/haz/bluem_felnott_ul.png")
	_ul.hframes = 3
	_ul.flip_h = true
	_ul.position = Vector2(712, TALP)
	_ul.offset = Vector2(0, -29)
	_ul.z_index = 5
	add_child(_ul)
	Beall.hang("lepes", -14.0, 0.7)
	await var_(1.8)

# Körbejár a gratulációs boríték. Mindenkinek gyűjtöttek már; Bluem aláírja (lap.gd), és nem felel.
var _bor := Vector2(-99, -99)
var _lap: Lap
func _boritek() -> void:
	# mögötte, a paraván túloldalán a lapról beszélnek; Bluem a képernyőt nézi
	create_tween().tween_property(_moraj, "volume_db", -27.0, 0.8)
	await hallja("lap", -5.0, 1.1)
	create_tween().tween_property(_moraj, "volume_db", -19.0, 1.2)
	await var_(0.6)
	var v := figura("vevo_b", 452, TALP + 2)
	v.z_index = 2
	v.modulate.a = 0.0
	create_tween().tween_property(v, "modulate:a", 1.0, 0.4)
	await setal(v, 600, 46)
	await mond(v, "as_b1", {"auto": 1.5})
	v.play("nyul")
	await var_(0.5)
	_bor = Vector2(676, 176)
	Beall.hang("lepes", -20.0, 1.6)
	await var_(0.7)
	allj(v)
	_ul.frame = 1
	sugo("sug_lap")
	_lap = Lap.nyit(ui)
	await _lap.kesz
	_lap = null
	sugo("")
	_ul.frame = 0
	await var_(0.5)
	v.flip_h = true
	await var_(1.1)      # megnézi, mit írt
	await mond(v, "as_b1b", {"auto": 1.3})
	v.flip_h = false
	await mond(v, "as_b2", {"auto": 1.7})
	v.play("nyul")
	await var_(0.5)
	_bor = Vector2(-99, -99)
	await var_(0.4)
	allj(v)
	await setal(v, 560, 40)
	await var_(0.5)
	v.flip_h = false
	create_tween().tween_property(_moraj, "volume_db", -50.0, 0.5)      # az egész iroda erre figyel
	await mond(v, "as_b3", {"auto": 1.4})
	await get_tree().create_timer(2.4, false).timeout      # senki nem segít ki a csendből
	await mond(v, "as_b4", {"auto": 1.0})
	create_tween().tween_property(_moraj, "volume_db", -17.0, 1.2)
	await _el(v, 430.0)
	await var_(1.2)

# Mosolyogva kérik, hogy ő is Zsoltira emlékezzen. A borítékban még az ő neve is ott van (Virág, 2026-12-27: „több igazi döntés”).
func _pentek() -> void:
	var v := figura("vevo_a", 452, TALP + 2)
	v.z_index = 2
	v.modulate.a = 0.0
	create_tween().tween_property(v, "modulate:a", 1.0, 0.4)
	await setal(v, 604, 50)
	var o := {"auto": 1.5}
	await mond(v, "as_z1", o)
	await mond(v, "as_z2", o)
	_ul.frame = 1
	var h := Node2D.new()
	h.position = _ul.position + Vector2(0, -10)
	add_child(h)
	var m: Array = await Mondat.fut(self, h, [["as_ze1", ["as_zv1", "as_zv2"], ["as_zm1"]], ["as_ze2", ["as_zv3", "as_zv4"], ["as_zm2"]]], 14.0, [[5.0, v, "as_z3", 0]])
	Beall.kiallt = m.size() > 1 and m[1] in ["as_zv1", "as_zv2", "as_zv3"]
	if not m.is_empty():
		await mond_szoveg(h, Mondat.szoveg(m), {"auto": 1.3})
	h.queue_free()
	_ul.frame = 0
	await var_(0.9)
	await mond(v, "as_zk" if Beall.kiallt else "as_zn", o)
	v.flip_h = true
	await _el(v, 430.0)
	await var_(0.8)

func _felmeres() -> void:
	Beall.hang("ding", -12.0, 1.4)
	_kerdes = 1
	sugo("sug_arc")
	await _arc
	_felelt = true
	sugo("")
	Beall.hang("csippan", -14.0, 1.2)
	await get_tree().create_timer(3.2, false).timeout
	_kerdes = -1

# Egy kolléga nagy dologként mutatja be az appját. Bluem egy délelőtt alatt megcsinálja ugyanazt, egymás mellé teszi a kettőt, és bezárja
# (Virág, 2026-12-29: ilyet bárki csinálhat, Bluem is). Az idő múlását maga az app mutatja: mindkét ablak azt írja, hány perc van még ötig.
var _kesz := -1.0      # hány darab van meg Bluem ablakából (0–5); -1: nincs nyitva
var _hatra := 493.0
var _gomb := false     # Bluem ablakában is ott a frissítés gomb
var _iksz := false     # a saját ablaka bezárható
var _siet := false     # gombnyomásra jön a következő darab
func _ketapp() -> void:
	var v := figura("vevo_b", 452, TALP + 2)
	v.z_index = 2
	v.modulate.a = 0.0
	create_tween().tween_property(v, "modulate:a", 1.0, 0.4)
	await setal(v, 604, 50)
	for k in ["as_app1", "as_app2", "as_app3"]:
		await mond(v, k, {"auto": 1.5})
	v.flip_h = true
	_el(v, 430.0)
	_ul.frame = 1
	await var_(1.2)
	var lap := Rajz.uj(ui, 18, _ketapp_rajz)
	lap.modulate.a = 0.0
	create_tween().tween_property(lap, "modulate:a", 1.0, 0.5)
	bemenet = func(e: InputEvent):
		if e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
			_siet = true
	await var_(2.6)      # először csak a kollégáé van nyitva
	_kesz = 0.0
	Beall.hang("kattan", -16.0, 1.1)
	for i in 5:
		await _kopog(1.7)
		_kesz = i + 1.0
		_hatra -= [22.0, 27.0, 31.0, 40.0, 36.0][i]
		if i == 3:      # odateszi a frissítés gombot is; megáll a keze, a szám magától ketyeg tovább, és kitörli (Virág, 2026-12-29)
			_gomb = true
			Beall.hang("kattan", -20.0, 1.3)
			await var_(1.3)
			for k in 2:
				_hatra -= 1.0
				Beall.hang("koppan", -24.0, 1.8)
				await var_(1.0)
			_gomb = false
		Beall.hang("kattan", -20.0, 1.3)
	bemenet = Callable()
	await var_(1.6)
	# a sajátját a játékos zárja be; ha nem teszi, a két szám együtt ketyeg egyet, és mindkettő nyitva marad
	var zar := {"b": false}
	_iksz = true
	bemenet = func(e: InputEvent):
		if e.is_action_pressed("ok") or e.is_action_pressed("megse") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Rect2(428, 30, 24, 20).has_point(e.position)):
			zar.b = true
	var meddig := 14.0
	while not zar.b and meddig > 0.0:
		await get_tree().process_frame
		meddig -= get_process_delta_time()
	bemenet = Callable()
	_iksz = false
	if zar.b:
		Beall.hang("kattan", -14.0, 0.9)
		_kesz = -1.0
	else:
		_hatra -= 1.0
		Beall.hang("koppan", -24.0, 1.8)
	await var_(2.0)
	var tw := create_tween()
	tw.tween_property(lap, "modulate:a", 0.0, 0.5)
	await tw.finished
	lap.queue_free()
	_ul.frame = 0
	await var_(0.8)

func _kopog(mp: float) -> void:
	_siet = false
	var t := 0.0
	var kov := 0.2
	while t < mp and not _siet:
		await get_tree().process_frame
		t += get_process_delta_time()
		if t > kov:
			kov += randf_range(0.09, 0.2)
			Beall.hang("betu", -17.0, randf_range(0.9, 1.15))

func _ketapp_rajz(r: Rajz) -> void:
	r.p(0, 0, 480, 270, Color("15131f"))
	r.p(16, 14, 448, 206, Color("2b3a58"))
	r.p(16, 208, 448, 12, Color("1c2438"))
	r.p(20, 210, 14, 8, Color("c98a3c"))
	r.p(38, 210, 14, 8, Color("3d5078"))
	r.p(16, 220, 448, 5, Color("3a3546"))
	r.p(16, 220, 448, 1, Color("57506a"))
	r.p(16, 225, 448, 1, Color("0c0b12"))
	_ablak(r, 34, 5.0, true)
	if _kesz >= 0.0:
		_ablak(r, 252, _kesz, false)
		if _iksz:
			Jelzo.pont(r, Vector2(439, 40), true, 1.0, _t, true)

func _ablak(r: Rajz, x: float, db: float, ove: bool) -> void:
	r.p(x + 3, 37, 194, 160, Color(0.05, 0.05, 0.1, 0.45))
	r.p(x, 34, 194, 160, Color("e8e2d4"))
	r.p(x, 34, 194, 12, Color("a8492e") if ove else Color("4a5a78"))
	r.p(x + 184, 37, 6, 6, Color("e8e2d4"))
	if ove:
		Iras.rajzol(r, Beall.t("as_abl"), Vector2(x + 6, 36), Color("ffeed0"))
	if db >= 1.0:      # a szám
		var n := str(int(_hatra))
		Iras.rajzol(r, n, Vector2(x + 97 - Iras.szeles(n, 4) / 2.0, 62), Color("2c2a3a"), 4)
	if db >= 2.0:
		var f := Beall.t("as_abl2")
		Iras.rajzol(r, f, Vector2(x + 97 - Iras.szeles(f) / 2.0, 104), Color("6a6476"))
	if db >= 3.0:      # mennyi telt el a napból
		var u := (493.0 - _hatra) / 493.0
		r.p(x + 22, 124, 150, 9, Color("c4bcae"))
		r.p(x + 22, 124, 150.0 * u + 12.0, 9, Color("d07a3a"))
		r.p(x + 22, 131, 150.0 * u + 12.0, 2, Color("a85a2c"))
	if ove or _gomb:
		r.p(x + 62, 144, 70, 17, Color("4a7a78"))
		r.p(x + 62, 159, 70, 2, Color("335856"))
		var g := Beall.t("as_abl3")
		Iras.rajzol(r, g, Vector2(x + 97 - Iras.szeles(g) / 2.0, 147), Color("ffeed0"))
	if ove:
		r.p(x, 182, 194, 12, Color("d6cdbb"))
		Iras.rajzol(r, Beall.t("as_abl4"), Vector2(x + 6, 184), Color("8a4a34"))

func _estig() -> void:
	await var_(0.8)
	var tw := create_tween()
	tw.tween_property(self, "_este", 1.0, 2.6)
	await tw.finished
	_ul.visible = false
	_kollega.visible = false
	_szatyor = Vector2(-99, -99)
	Beall.hatterhang("", 0, true)
	create_tween().tween_property(_moraj, "volume_db", -60.0, 1.6)
	Beall.hang("kattan", -14.0, 0.7)
	await get_tree().create_timer(2.6, false).timeout
	_pislog = 0.18
	await get_tree().create_timer(2.4, false).timeout

func _unhandled_input(e: InputEvent) -> void:
	if _lap:
		_lap.bem(e)
		get_viewport().set_input_as_handled()
		return
	if _kerdes >= 0 and not _felelt:
		if e.is_action_pressed("balra"):
			_kerdes = maxi(_kerdes - 1, 0)
		elif e.is_action_pressed("jobbra"):
			_kerdes = mini(_kerdes + 1, 2)
		elif e.is_action_pressed("ok"):
			_arc.emit()
		elif e is InputEventMouse:
			for i in 3:
				if _archely(i).grow(4).has_point(e.position):
					_kerdes = i
					if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
						_arc.emit()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(e)

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_pislog = maxf(0.0, _pislog - dt)
	_lenget(dt)

# --- rajz ---
func _dolog(r: Rajz, k: int, x: float, y: float, bal := false) -> void:
	r.draw_set_transform(Vector2(x, y), 0.0, Vector2(-1 if bal else 1, 1))
	r.draw_texture_rect_region(_apro, Rect2(-20, -48, 40, 48), Rect2(k * 40, 0, 40, 48))
	r.draw_set_transform(Vector2.ZERO)

func _hatul_rajz(r: Rajz) -> void:
	# a kijelző
	var c := Beall.t("as_cim")
	Iras.rajzol(r, c, Vector2(roundf(128 - Iras.szeles(c) / 2.0), 63), Color("22283e"))
	var n := str(_szabad_db)
	Iras.rajzol(r, n, Vector2(roundf(128 - Iras.szeles(n, 2) / 2.0), 78), Color("f8b85a") if _szabad_db > 0 else Color("dc5660"), 2)
	# az üvegfülke elölről: csillanás
	for i in 3:
		r.p(748 + i * 5, 84 + i * 16, 2, 26, Color(0.8, 0.95, 0.95, 0.14))
	r.p(764, 72, 1, 140, Color("26222e"))
	# az asztalok betűje a képernyők tetején
	for i in 4:
		var x := 240.0 + i * 140.0
		r.p(x - 6, 135, 13, 13, Color("26222e"))
		r.p(x - 5, 136, 11, 11, Color("e08a2a") if i == 3 else Color("ece6da"))
		Iras.rajzol(r, "ABCD"[i], Vector2(roundf(x + 0.5 - Iras.szeles("ABCD"[i]) / 2.0), 136), Color("22283e"))
	if _udv:
		r.p(646, 150, 28, 18, Color("ece6da"))
		r.p(646, 150, 28, 3, Color("e08a2a"))
		var u := Beall.t("as_udv")
		Iras.rajzol(r, u, Vector2(roundf(660 - Iras.szeles(u) / 2.0), 154), Color("22283e"))

func _kozep_rajz(r: Rajz) -> void:
	_dolog(r, 0, 218, 218)
	_dolog(r, 1, 350, 218)
	_dolog(r, 0, 490, 218)
	_dolog(r, 2, 492, 203)
	r.p(500, 190, 14, 9, Color("ece6da"))      # a cetli a növényen
	r.p(502, 192, 10, 1, Color("7c8094"))
	r.p(502, 194, 8, 1, Color("7c8094"))
	r.p(502, 196, 5, 1, Color("c23446"))
	_dolog(r, 5, 906, 151)
	if not _banan:
		r.p(888, 131, 36, 9, Color("4aa4aa"))
	if _szek:
		_dolog(r, 0, 632, 220)
	if _bogre:
		_dolog(r, 3, 644, 179)
	if _bor.x > 0.0:
		r.p(_bor.x, _bor.y, 15, 4, Color("ece6da"))
		r.p(_bor.x, _bor.y + 3, 15, 1, Color("b2bcb3"))
		r.p(_bor.x + 6, _bor.y, 2, 3, Color("dc5660"))
	if _baba.x > 0.0:
		r.draw_texture_rect_region(_babatex, Rect2(_baba.x - 7, _baba.y - 19, 14, 20), Rect2(56 + (14 if _pislog > 0.0 or fposmod(_t, 6.0) < 0.12 and _este < 0.1 else 0), 0, 14, 20))

var _szattex: Texture2D = load("res://art/haz/szatyor.png")
func _batyu(r: Rajz, x: float, y: float) -> void:      # a földön
	if _baba.x < 0.0:      # a baba feje kilóg
		r.draw_texture_rect_region(_babatex, Rect2(x - 6, y - 24, 14, 10), Rect2(56, 0, 14, 10))
	r.draw_texture_rect_region(_szattex, Rect2(x - 12, y - 20, 24, 20), Rect2(24, 0, 24, 20))

# a kézben: a két fül a tenyérbe fut, a szatyor egy ütemmel késve leng utána
const TENYER := [[-3, -21], [-3, -21], [-3, -22], [-3, -22], [-2, -23], [-2, -23], [-1, -22], [0, -22], [0, -21], [0, -21], [0, -22], [0, -22], [-1, -23], [-2, -23], [-2, -22], [-3, -22]]
var _leng := 0.0
var _lengv := 0.0
func _lenget(dt: float) -> void:
	if not bluem or not bluem.visible:
		return
	var cel := 0.0
	if bluem.animation == "walk":
		cel = -1.3 * cos(TAU * (bluem.frame + bluem.frame_progress) / 16.0)
	_lengv += ((cel - _leng) * 55.0 - _lengv * 6.0) * minf(dt, 0.04)
	_leng = clampf(_leng + _lengv * minf(dt, 0.04), -3.0, 3.0)

func _kezben(r: Rajz) -> void:
	var k: Array = TENYER[clampi(bluem.frame, 0, 15)] if bluem.animation == "walk" else [-2, -22]
	var b := bluem.flip_h
	var h := bluem.position + Vector2(-k[0] if b else k[0], k[1])
	var x := h.x + (-_leng if b else _leng) + (-2.0 if b else 2.0)
	var y := bluem.position.y - 3.0
	var fel := y - 15.0
	r.draw_texture_rect_region(_babatex, Rect2(x + (-10 if b else -4), fel - 7.0, 14, 8), Rect2(56, 0, 14, 8))
	for o in [-5.0, 4.0]:
		for i in 6:
			var t := i / 5.0
			r.p(lerpf(h.x, x + o, t * t), lerpf(h.y + 1.0, fel, t), 1, 1.6, Color("8a2436") if o > 0.0 else Color("5e1a28"))
	r.draw_texture_rect_region(_szattex, Rect2(x - 12, fel - 4.0, 24, 20), Rect2(0, 0, 24, 20))
	r.p(h.x - 1.0, h.y - 1.0, 3, 2, Color("daa07c"))      # az ujjai a fülre záródnak
	r.p(h.x - 1.0, h.y + 1.0, 3, 1, Color("9a644c"))

func _elol_rajz(r: Rajz) -> void:
	if _szatyor.x > 0.0:
		_batyu(r, _szatyor.x, _szatyor.y)
	elif bluem and bluem.visible and _este < 1.0:
		_kezben(r)
	if _kocsi and _gond:
		var b := _gond.flip_h
		r.draw_set_transform(Vector2(_gond.position.x + (-24 if b else 24), _gond.position.y), 0.0, Vector2(-1 if b else 1, 1))
		r.draw_texture_rect_region(_apro, Rect2(-20, -48, 40, 48), Rect2(160, 0, 40, 48))
		if not _szek:
			r.draw_texture_rect_region(_apro, Rect2(-14, -70, 40, 48), Rect2(0, 0, 40, 48))
		r.draw_set_transform(Vector2.ZERO)

func _archely(i: int) -> Rect2:
	return Rect2(240 - 42 + i * 32, 62, 20, 20)

func _ui_rajz(r: Rajz) -> void:
	if _este > 0.0:
		r.p(0, 0, 480, 270, Color(0.03, 0.04, 0.1, 0.72 * _este))
		if _este >= 1.0 and kamera:      # a kijelző fénye marad a babán
			var p := kepernyo(_baba)
			for q in [[34, 0.05], [24, 0.06], [15, 0.08]]:
				Kocka.kor(r, p - Vector2(0, 10), q[0], Color(0.98, 0.72, 0.36, q[1]))
	if _kerdes < 0:
		return
	r.p(150, 26, 180, 66, Color("ece6da"))
	r.p(150, 26, 180, 12, Color("e08a2a"))
	Iras.rajzol(r, "Bleibe", Vector2(156, 26), Color("22283e"))
	var s := Beall.t("as_kosz" if _felelt else "as_k")
	r.draw_texture_rect_region(_babatex, Rect2(308, 24, 14, 12), Rect2(56, 0, 14, 12))      # akit kérdeznek
	if _felelt:
		var sor := s.split("! ")
		for i in sor.size():
			var m: String = sor[i] + ("!" if i == 0 else "")
			Iras.rajzol(r, m, Vector2(roundf(240 - Iras.szeles(m) / 2.0), 48 + i * 14), Color("22283e"))
		return
	Iras.rajzol(r, s, Vector2(roundf(240 - Iras.szeles(s) / 2.0), 42), Color("22283e"))
	for i in 3:
		var h := _archely(i)
		var c := h.get_center()
		if i == _kerdes:
			r.p(h.position.x - 2, h.position.y - 2, 24, 24, Color("e08a2a"))
		r.p(h.position.x, h.position.y, 20, 20, Color("f8d890"))
		r.p(c.x - 4, c.y - 4, 2, 3, Color("22283e"))
		r.p(c.x + 2, c.y - 4, 2, 3, Color("22283e"))
		r.p(c.x - 4, c.y + 3, 8, 1, Color("22283e"))
		if i != 1:
			var y := 2 if i == 2 else 4
			r.p(c.x - 5, c.y + y, 1, 1, Color("22283e"))
			r.p(c.x + 4, c.y + y, 1, 1, Color("22283e"))
