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
	elado = figura("elado", 419, 191, true)      # dobogón áll: a pult a derekáig ér
	arnyek = falarnyek({"demon": 0.0, "ero": 0.62, "suru": 0.98, "fogy": Vector2(120, 206), "szin": Color(0.13, 0.02, 0.06)})
	# a kassza az eladó előtt
	var k := Sprite2D.new()
	k.texture = load("res://art/bolt/bomido_bent.png")
	k.centered = false
	k.region_enabled = true
	k.region_rect = Rect2(396, 162, 74, 44)
	k.position = Vector2(396, 162)
	add_child(k)
	orseg = figura("or", 379, 209)
	orseg.set_meta("hang", -14.0)
	_dumal = [Cselekves.ad(self, orseg, "or_duma"), Cselekves.ad(self, elado, "elado_duma")]
	var v := figura("vevo_b", 330, 209)
	bluem = figura("felnott", 14, TALP)
	tukor(480.0, 214.0, 0.0, 0.28)
	_cso = Villodzas.uj([Rect2(211, 54, 10, 2), Rect2(265, 54, 10, 2)], Rect2(180, 62, 110, 208), 0.2)
	add_child(_cso)
	fenyforras([[Vector2(235, 120), 260.0, Color(1.0, 0.72, 0.66, 0.85)], [Vector2(425, 60), 170.0, Color(1.0, 0.9, 0.82, 0.7)]])      # a világító plakát, a pénztár lámpái
	legkor({"feny": Vector2(240, 150), "sugar": Vector2(260, 160), "sotet": 0.58, "por": 0.4, "szin": Color(0.16, 0.03, 0.08)})
	kamerat(1.0, 135.0, bluem)
	Telefon.setalva(self, 41)
	Beall.hatterhang("plaza", -12.0)
	hely(186, 288, _asztal, false, true, Vector2(237, 142))
	hely(0, 18, _ki, true, true)
	Beall.illat = 0
	Mutatvany.bolt(self)
	_nezelodo(v)
	_zene = Beall.zene(self, "bomido_lista", ZENE)      # halk háttér (Virág, 2026-12-27), fölötte a bolt zajai
	Beall.zene(self, "bolt_zaj", -17.0)
	_kijelzo()
	_duma()
	_indul()

# A bolt listája a pult képernyőjén: két lejátszási sor, az egyik épp megy. (Kitalált előadók, saját zene.)
const ZENE := -25.0
const MASODIK := 32.98      # itt kezdődik a listán a második szám (tools/bolt_hang.py írja ki)
var _zene: AudioStreamPlayer
func _elso_szam() -> bool:
	return _zene.get_playback_position() < MASODIK
func _kijelzo() -> void:
	Rajz.uj(self, 0, func(r: Rajz):
		r.p(436, 148, 16, 10, Color("161922"))
		var b := Color("d0489a") if _elso_szam() else Color("f6b85a")
		r.p(437, 149, 5, 5, b)
		r.p(438, 150, 2, 2, Color("fff0d0"))
		r.p(443, 149, 8, 1, Color("d8dce8"))
		r.p(443, 151, 5, 1, Color("7c8094"))
		for i in 4:      # a hangerő oszlopai
			var h := 1.0 + roundf(absf(sin(r.t * (3.1 + i * 0.9) + i)) * 2.0)
			r.p(443 + i * 2, 156 - h, 1, h, b)
		r.p(437, 156, 14, 1, Color("4a4e62"))
		var hol := _zene.get_playback_position()
		r.p(437, 156, clampf((hol if _elso_szam() else hol - MASODIK) / 32.0, 0.0, 1.0) * 14.0, 1, b))
	diszlet(370, 390, func():
		bluem.flip_h = false
		await mond(null, "b_lista1" if _elso_szam() else "b_lista2", {"tabla": true, "hol": Vector2(430, 118), "auto": 2.6, "vazlat": false}), Rect2(432, 144, 24, 18), Vector2(444, 146), true)

# Az őr és az eladó a pultnál beszélget, Bluemre rá se néznek (Virág, 2026-12-27). Csak hallani.
# Ha Bluem a teszterhez lép, elhallgatnak; utána onnan folytatják, ahol abbahagyták (Virág, 2026-12-27: kíváncsi lett volna rájuk).
func _duma() -> void:
	await var_(2.2)
	if _kesz:
		return
	var p := Beall.szol(self, "tinder_" + Beall.nyelv, -1.0)
	create_tween().tween_property(_zene, "volume_db", ZENE - 3.0, 0.8)
	var ido := 0.0
	while ido < Beall.hossz("tinder_" + Beall.nyelv) and is_instance_valid(p):
		await get_tree().process_frame
		var csend := _pultnal
		if csend != p.stream_paused:
			p.stream_paused = csend
		if not csend:
			ido += get_process_delta_time()
	if is_instance_valid(p):
		create_tween().tween_property(p, "volume_db", -50.0, 0.5)
	create_tween().tween_property(_zene, "volume_db", ZENE, 1.5)

# A jól elkent krém után egy ideig meleg fény és néhány csillanás kíséri
func _ragyog() -> void:
	var cs: Array = []
	var r := Rajz.uj(self, 0, func(n: Rajz):
		var e := minf(1.0, n.t / 1.2) * clampf((40.0 - n.t) / 8.0, 0.0, 1.0)
		var k := bluem.position + Vector2(0, -44)
		Ragyogas.fenyfolt(n, k, 96, 128, Color(1.0, 0.86, 0.6, (0.68 + 0.06 * sin(n.t * 1.5)) * e))
		if randf() < n.dt * 6.0 * e:
			cs.append([Vector2(randf_range(-26, 26), randf_range(-46, 40)), 0.0, randi_range(2, 4)])
		for c in cs:
			c[1] += n.dt * 0.8
			Ragyogas.csillan(n, k + c[0] - Vector2(0, c[1] * 8.0), minf(1.0, c[1]), Color(1.0, 0.96, 0.8, 0.9 * e), c[2])
		while cs.size() > 0 and cs[0][1] >= 1.0:
			cs.pop_front())
	get_tree().create_timer(41.0, false).timeout.connect(func(): if is_instance_valid(r): r.queue_free())

# A másik vevő kipróbál egy krémet, aztán odébb áll: az asztal szabad. Ebből látszik, mire való (Virág, 2026-12-27: „nem világos, mit lehet csinálni”).
func _nezelodo(v: AnimatedSprite2D) -> void:
	v.position.x = 268.0
	v.flip_h = true
	await var_(2.6)
	for i in 2:
		if _pultnal:
			break
		v.play("nyul")
		await get_tree().create_timer(0.7, false).timeout
		Beall.hang("krem", -13.0, 1.05 + 0.1 * i)
		await get_tree().create_timer(0.9, false).timeout
		allj(v)
		await get_tree().create_timer(1.1, false).timeout
	await setal(v, 334, 30.0, false)
	while not _kesz:
		await var_(randf_range(2.5, 5.0))
		await setal(v, randf_range(300, 346), 22.0, false)
		v.flip_h = randf() < 0.5

func _indul() -> void:
	await setal(bluem, 48, 40 if feloldas != 2 else 62)
	iranyit(bluem, 8, 384, 46 if feloldas != 2 else 62)

func _process(delta: float) -> void:
	super._process(delta)
	if bluem == null or orseg == null:
		return
	bluem.z_index = 1
	for d in _dumal:
		d.be = not _pultnal and (not _kesz or feloldas == 1)
	arnyek_kovet(arnyek, elado, Vector2(392, 205), 1.75)
	if jatekos and not _foglalt:
		# az őr utánafordul
		orseg.flip_h = _kesz and bluem.position.x < orseg.position.x
		var k := "sug_megnez" if bluem.position.x >= 186 and bluem.position.x <= 288 and not _kesz else ("sug_jar" if bluem.position.x < 90 or _kesz else "")
		if k != _kiirt:
			_kiirt = k
			sugo(k)

var _pultnal := false
var _dumal: Array = []      # az őr a pultnak dőlve mutogatja a telefonját az eladónak (Virág, 2026-12-29); ha Bluem a krémhez nyúl, abbahagyják
func _asztal() -> void:
	_pultnal = true
	await _teszter()
	_pultnal = false

func _teszter() -> void:
	sugo("")
	_kiirt = ""
	_kesz = true
	match feloldas:
		1:
			await setal(bluem, 218, 34)
			bluem.flip_h = false
			if Beall.ugyes:      # megkérdezi, mint gyerekként
				await mond(bluem, "b_0")
				await mond(elado, "b_0b")
			else:
				demon(arnyek, 1.0, -1.0)          # ahogy Bluem hallja; a nyugodt válaszra visszahúzódik
				await mond(elado, "b_elado")
				await mond(bluem, "b_1")
			create_tween().tween_property(arnyek.material, "shader_parameter/demon", 0.0, 1.0)
			bluem.play("nyul")
			await var_(1.4)
			var jo: bool = await Krem.nyit(self)
			allj(bluem)
			if jo:
				_ragyog()
			await var_(0.8)
		2:
			await setal(bluem, 234, 80)
			bluem.flip_h = false
			bluem.speed_scale = 2.4
			bluem.play("nyul")
			await var_(0.5)
			setal(orseg, 344, 30)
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
			await setal(orseg, 276, 30)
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
