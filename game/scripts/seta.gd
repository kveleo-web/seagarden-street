class_name Seta
extends Jelenet
# Ovi után, esőben (Virág, 2026-12-29). Bluem kislányként jön ki az ajtón, elmegy a néni és a rakétás mászóka mellett, és ahogy tovább sétál,
# a lakótelep helyén a körút van, ő pedig felnőtt, az irodába tart. A kettő közt széles, fénylő esőpára van, abban korosodik;
# vágás és határvonal nincs (Virág, 2026-12-29).
# A lángos kivilágított ablaka előtt két árnyék (tools/arnyparos.py); a hangjuk a BOMIDO későbbi eladójáé és őréé. Bárki elmehet mellettük, vagy végighallgathatja őket.
# Ha az oviban nem került szóba a bolt, a néni hozza szóba (szoba: került-e).

const KOR0 := 1000.0      # a körút képének ez a pontja a világ bal széle
const VARRAT := 636.0     # innen jobbra az ovi előtti kép
const OSZLOP := 584.0     # hirdetőoszlop, már a pára szélén
const KOROK := [[VARRAT + 62.0, "bluem_tini", 42.0], [VARRAT + 8.0, "bluem_kamasz", 38.0], [VARRAT - 44.0, "bluem_24", 34.0], [470.0, "felnott", 30.0]]      # hol, ki, milyen gyors
const PLAKAT := 470.0     # világító plakát: mögötte lesz felnőtt
const LANGOS := 318.0
const VADKERTI := preload("res://art/snitt/focista.png")
var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D
var neni: AnimatedSprite2D
var kerdez := false       # nem került szóba az oviban
var _kor := 0
var _arnyak: Array = []
var _szoba := "nem"
var _halad := false

func _ready() -> void:
	super._ready()
	var u := Sprite2D.new()
	u.texture = load("res://art/utca/korut.png")
	u.centered = false
	u.region_enabled = true
	u.region_rect = Rect2(KOR0, 0, VARRAT + 60.0, 270)      # a pára mögött egymásra futnak
	u.z_index = -10
	add_child(u)
	var o := Sprite2D.new()
	o.texture = load("res://art/fejezet1/ovi_kint.png")
	o.centered = false
	o.position.x = VARRAT
	o.z_index = -10
	add_child(o)
	var zaszlok := Sprite2D.new()      # ugyanazok, mint reggel (ovi_kint.gd)
	zaszlok.texture = load("res://art/fejezet1/szocreal_ovi_kint.png")
	zaszlok.centered = false
	zaszlok.position.x = VARRAT
	zaszlok.z_index = -9
	add_child(zaszlok)
	for i in Beall.homok:      # amit reggel csinált, az ott van a homokozó szélén; az eső még nem mosta el
		var st := Sprite2D.new()
		st.texture = load("res://art/fejezet1/homoksuti.png")
		st.centered = false
		st.position = Vector2(VARRAT + 98 + i * 7, 197)
		st.z_index = -8
		add_child(st)
	add_child(Hatas.uj("zapor", [Rect2(0, 0, VARRAT + 480.0, 210)], 230, [Color(0.72, 0.78, 0.9, 0.2), Color(0.82, 0.86, 0.95, 0.13)]))
	Rajz.uj(self, -5, _fenyek)
	for q in [["or", LANGOS - 22.0, false], ["elado", LANGOS + 21.0, true]]:
		var f := figura(q[0], q[1], 201, q[2])
		f.self_modulate.a = 0.0      # csak az árnyuk látszik
		f.set_meta("hang", -80.0)
		_arnyak.append(f)
	Rajz.uj(self, 0, _paros)
	neni = figura("neni", VARRAT + 262.0, 210, false)
	anyu = figura("anyu", VARRAT + 398.0, 212, true)
	bluem = figura("bluem", VARRAT + 452.0, 212, true)      # ott lép ki, ahol bent az ajtó volt: a váltás alatt nem ugrik
	bluem.z_index = 2
	Rajz.uj(self, 5, _elol)
	Parafuggony.uj(self, VARRAT + 4.0, 460.0, [Color("3a3f60"), Color("6e6486"), Color("44445c")])
	Rajz.uj(self, 7, _motor)
	kamerat(1.0, 135.0, bluem, int(VARRAT) + 480)
	Beall.hatterhang("eso", -14.0)
	_indul()

# aki beszél, magyaráz; a férfi közben eszik, a nő csípőre teszi a kezét vagy a vape-jét szívja
const NO := preload("res://art/tartas/arny_no.png")
const FERFI := preload("res://art/tartas/arny_ferfi.png")
var _szol := -1
func _paros(r: Rajz) -> void:
	for i in 2:
		var u := int(r.t / 0.55 + i * 3)
		var k: int = [1, 0, 1, 2, 1, 0][u % 6] if i == 1 else [2, 0, 2, 3, 2, 0][u % 6]
		if _szol != i:
			u = int(r.t / 1.3 + i)
			k = [3, 2, 0, 3, 2, 3][u % 6] if i == 1 else [0, 1, 0, 0, 3, 1][u % 6]
		if i == 1:
			_noi = k
		var x: float = _arnyak[i].position.x
		var bal: bool = _arnyak[i].flip_h
		r.draw_set_transform(Vector2(x, 201 - 60), 0.0, Vector2(-1 if bal else 1, 1))
		r.draw_texture_rect_region(NO if i == 1 else FERFI, Rect2(-32, 0, 64, 64), Rect2(k * 64, 0, 64, 64))
	r.draw_set_transform(Vector2.ZERO)
	_goz(r, roundf(_arnyak[1].position.x) - 9.0, 201 - 46)

# a nő vape-je: amikor a szájánál van, kék pont világít rajta; utána édes, nagy felhőt fúj
var _slukk := 0.0
var _felho: Array = []
func _goz(r: Rajz, x: float, y: float) -> void:
	if _noi == 2:
		_slukk += r.dt
		r.p(x - 6, y + 1, 1, 1, Color("8ce8ff"))
	elif _slukk > 0.25:
		_slukk = 0.0
		for i in 26:
			_felho.append({"p": Vector2(x, y + 1), "v": Vector2(randf_range(-34, -12), randf_range(-11, 1)), "t": -i * 0.045, "m": randf_range(6.0, 12.0)})
	for f in _felho:
		f.t += r.dt
		if f.t > 0.0:
			f.v *= 1.0 - r.dt * 1.1
			f.p += (f.v + Vector2(-3, -5)) * r.dt
			var u: float = f.t / 3.4
			Ragyogas.fenyfolt(r, f.p, f.m * (1.0 + u * 3.0), f.m * (0.9 + u * 2.0), Color(0.93, 0.86, 0.9, 0.3 * minf(1.0, f.t * 5.0) * pow(maxf(0.0, 1.0 - u), 1.4)))
	_felho = _felho.filter(func(f): return f.t < 3.4)
var _noi := 0

func _fenyek(r: Rajz) -> void:
	for x in [29, 379]:      # utcai lámpák
		Ragyogas.fenyfolt(r, Vector2(x, 66), 40, 24, Color(1.0, 0.9, 0.65, 0.4))
		Ragyogas.fenyfolt(r, Vector2(x, 196), 110, 28, Color(1.0, 0.85, 0.6, 0.18))
	Ragyogas.fenyfolt(r, Vector2(LANGOS, 160), 120, 60, Color(1.0, 0.7, 0.35, 0.25))
	Ragyogas.fenyfolt(r, Vector2(PLAKAT, 205), 90, 22, Color(0.8, 0.85, 1.0, 0.2))

# ami Bluem előtt áll: a hirdetőoszlop és a világító plakát
func _elol(r: Rajz) -> void:
	oszlop(r, OSZLOP)
	_plakat(r)

static func oszlop(r: Rajz, kozep: float) -> void:
	var x := kozep - 21.0
	r.p(x + 2, 88, 38, 134, Color("3a3444"))
	r.p(x + 2, 88, 3, 134, Color("5a5068"))
	r.p(x + 29, 88, 11, 134, Color("26222e"))
	r.p(x - 2, 82, 46, 7, Color("2c4a42"))
	r.p(x + 4, 76, 34, 6, Color("3a5e54"))
	r.p(x + 12, 72, 18, 4, Color("2c4a42"))
	r.p(x - 1, 214, 44, 10, Color("201c28"))
	r.p(x + 5, 98, 32, 44, Color("c8b888"))
	r.p(x + 28, 98, 9, 44, Color("94845c"))
	Iras.rajzol(r, "HUN", Vector2(x + 9, 103), Color("7a2a3a"))
	Iras.rajzol(r, "TÁZIA", Vector2(x + 7, 115), Color("7a2a3a"))
	r.p(x + 9, 129, 17, 1, Color("5a4a48"))
	r.p(x + 9, 133, 13, 1, Color("5a4a48"))
	r.p(x + 5, 150, 32, 40, Color("3a5470"))
	r.p(x + 28, 150, 9, 40, Color("28394e"))
	r.p(x + 9, 156, 14, 2, Color("d8d0c0"))
	r.p(x + 9, 162, 17, 1, Color("8a94a8"))
	r.p(x + 9, 166, 11, 1, Color("8a94a8"))

func _plakat(r: Rajz) -> void:
	var p := PLAKAT - 25.0
	r.p(p, 118, 50, 100, Color("20222e"))
	r.p(p + 3, 121, 44, 84, Snitt.KEK)
	Snitt.ivek(r, Vector2(PLAKAT, 160), r.t, 18.0, 9.0, Rect2(p + 3, 121, 44, 60))
	r.draw_texture_rect_region(VADKERTI, Rect2(p + 3, 122, 44, 68), Rect2(28, 11, 44, 68))
	Snitt.logo(r, PLAKAT - 6, 178, Color("18264a"), Color("f8c468"))
	r.p(p + 3, 190, 44, 15, Color("e8a03c"))
	Iras.rajzol(r, "BLEIBE", Vector2(roundf(PLAKAT - Iras.szeles("BLEIBE") / 2.0), 194), Color("18264a"))
	r.p(p + 4, 218, 5, 6, Color("20222e"))
	r.p(p + 41, 218, 5, 6, Color("20222e"))

func _process(dt: float) -> void:
	super._process(dt)
	if _mt >= 0.0:
		if _mt < Chopper.ATER / 2.0 - 0.5 and _mt + dt >= Chopper.ATER / 2.0 - 0.5:
			Chopper.odaszol(self, "mt_4")
		_mt += dt
	if bluem == null or not _halad:
		return
	if _mt < 0.0 and _kor == 4 and bluem.position.x < LANGOS - 96.0:
		_mt = 0.0
		Beall.szol(self, "chopper", -9.0)
	var x := bluem.position.x
	bluem.position.y = lerpf(206.0, 212.0, smoothstep(VARRAT - 50.0, VARRAT + 50.0, x))
	if _kor < 4 and x < KOROK[_kor][0]:
		_no()
	# visszafelé nem lesz megint kicsi: ahol már idősebb, onnan nem megy vissza a párába
	if _kor >= 1:
		_xmax = minf(_xmax, KOROK[_kor - 1][0] + 4.0)

func _no() -> void:
	var k: Array = KOROK[_kor]
	_kor += 1
	var regi := bluem
	var uj := figura(k[1], regi.position.x, regi.position.y, regi.flip_h)
	Parafuggony.csere(self, regi, uj, 0.7 if _kor < 4 else 0.35)
	var cel := _cel
	var fut := _lendul
	bluem = uj
	kovet = uj
	iranyit(uj, 14, _xmax, k[2])      # fölnőve lassabban megy
	_cel = cel
	_lendul = fut
	if _kor == 2:
		Beall.hatterhang("varos", -14.0, true)
	if _kor == 4:
		Hatizsak.ad(uj)

func _indul() -> void:
	await var_(0.5)
	setal(anyu, VARRAT + 300.0, 40)
	await setal(bluem, VARRAT + 326.0, 44)
	await _neninel()
	_pletykal()
	anyu.flip_h = true
	_anyu_el()
	_halad = true
	iranyit(bluem, 14, bluem.position.x + 10.0, 40)
	hely(0, 34, func(): _bent.emit(), true, true, Vector2(24, 150))
	helyek[-1].fo = true
	sugo("sug_jar")
	_beszelgetnek()
	await _bent
	elenged()
	sugo("")
	await Snitt.fut(self, "hatul", 3.6)      # a kamera Bluem háta mögött: az üvegiroda
	vege.emit(_szoba)
signal _bent

# a motoros, háta mögött a nővel: elhúznak előtte a vízben, a nő odaszól, és röhög
var _mt := -1.0
func _motor(r: Rajz) -> void:
	if _mt < 0.0 or _mt > Chopper.ATER + 1.0:
		return
	var bal := get_viewport().get_canvas_transform().affine_inverse().origin.x
	var x := roundf(bal + 194.0 + (_mt - Chopper.ATER / 2.0) * 330.0)
	if x > bal - 140.0 and x < bal + 560.0:
		Chopper.rajz(r, x, 196.0, _mt, 1 if _mt < Chopper.ATER / 2.0 + 0.2 else 2)
	if _mt > Chopper.ATER / 2.0 - 0.5:      # a motor előtt, a gombsávtól balra
		r.draw_set_transform(Vector2(roundf(bal), 0))
		Radio.felirat(r, Beall.t("mt_4"), Vector2(240, 268), 1.0 - smoothstep(Chopper.ATER + 0.4, Chopper.ATER + 1.0, _mt), Color("f0e0c8"))
		r.draw_set_transform(Vector2.ZERO)

# anyu megy elöl, ő mutatja az irányt; a párából már nem jön ki
func _anyu_el() -> void:
	while anyu.position.x > VARRAT + 300.5:
		await get_tree().process_frame
	var tw := create_tween()
	tw.tween_interval(3.2)
	tw.tween_property(anyu, "modulate:a", 0.0, 1.6)      # a párában tűnik el, előtte
	await setal(anyu, VARRAT + 60.0, 44)
	_figurak.erase(anyu)
	anyu.queue_free()
	anyu = null

# A néni: akinek reggel köszönt, attól ő kérdez; akinek nem, arról anyunak beszél, és már mindent tud.
func _neninel() -> void:
	neni.flip_h = false
	bluem.flip_h = true
	anyu.flip_h = true
	var kimondta := false
	if not kerdez:
		await mond(neni, "nn_0", {"auto": 1.6})
		await mond(anyu, "nn_0b", {"auto": 1.4})
		await var_(0.3)
		return
	if Beall.koszont:
		await mond(neni, "nn_1", {"auto": 1.6})
		kimondta = not await Nyel.fut(self, bluem, "nn_b1")
		if kimondta:
			await mond(neni, "nn_2", {"auto": 1.4})
			await mond(anyu, "nn_3", {"auto": 1.4})
			await mond(neni, "nn_4", {"auto": 1.8})
		else:
			await mond(neni, "nn_5", {"auto": 1.6})
			await mond(anyu, "nn_6", {"auto": 1.4})
	else:
		await mond(neni, "nn_7", {"auto": 1.6})
		await mond(anyu, "nn_8", {"auto": 1.2})
		await mond(neni, "nn_9", {"auto": 1.8})
		kimondta = not await Nyel.fut(self, bluem, "nn_b2")
		if kimondta:
			await mond(neni, "nn_10", {"auto": 1.6})
		else:
			await mond(anyu, "nn_11", {"auto": 1.4})
			await mond(neni, "nn_12", {"auto": 1.6})
	_szoba = "mondta" if kimondta else "nem" if Beall.koszont else "neni"
	await var_(0.4)

# Szemtől szembe kedves volt. Alig fordulnak el, már egy ismerősének mondja (Virág, 2026-12-30). Nem Bluemnek szól: felirat nincs, csak hallani, a párában is, míg fel nem nő.
# Aki megáll, végighallgathatja. Anyu nem fordul vissza.
var _pl: AudioStreamPlayer
var _pl_ki := false
const PL_BARAT := [[4.9, 6.4], [12.4, 14.6], [19.0, 20.6], [31.0, 33.2], [35.7, 37.6]]      # mikor beszél a másik (mp, hang/pletyka_hu.ogg)
func _pletykal() -> void:
	var b := figura("vevo_b", VARRAT + 505.0, 211, true)
	var v := VARRAT + 288.0
	setal(b, v, 58)
	await var_(1.0)
	neni.flip_h = false
	var van := ResourceLoader.exists("res://hang/pletyka_%s.ogg" % Beall.nyelv)
	if not van:      # angolul még nincs fölvéve: addig buborékban
		while is_instance_valid(b) and b.position.x > v + 12.0:
			await get_tree().process_frame
		for i in 11:
			if not is_instance_valid(b) or bluem.position.x < VARRAT - 20.0:
				break
			await mond(neni if i % 2 == 0 else b, "pl_%d" % (i + 1), {"auto": 1.2, "vele": bluem})
		_pl_ki = true
		return
	_pl = AudioStreamPlayer.new()
	_pl.stream = load("res://hang/pletyka_%s.ogg" % Beall.nyelv)
	_pl.volume_db = -4.0
	add_child(_pl)
	_pl.play()
	var k := -1
	while is_instance_valid(_pl) and _pl.playing:
		await get_tree().process_frame
		if not is_inside_tree():
			return
		var t := _pl.get_playback_position()
		var tav := maxf(0.0, VARRAT + 262.0 - bluem.position.x)
		_pl.volume_db = -4.0 - tav * 0.03 - 60.0 * smoothstep(LANGOS + 190.0, LANGOS + 130.0, bluem.position.x)
		var barat: bool = PL_BARAT.any(func(q): return t > q[0] and t < q[1])
		if is_instance_valid(b) and b.position.x < v + 2.0:
			var uj := int(t / 0.9) % 3
			if uj != k:      # a néni magyaráz, a másik bólint
				k = uj
				if not barat:
					neni.play("nyul") if uj == 1 else allj(neni)
				else:
					allj(neni)
				b.position.y = 211.0 + (0.0 if barat or uj else 1.0)
	_pl_ki = true

# Csak akkor kezdik, amikor Bluem már látja őket. Nem neki beszélnek; amíg a közelben van, folytatják.
func _beszelgetnek() -> void:
	while bluem.position.x > LANGOS + 235.0 or (not _pl_ki and bluem.position.x > LANGOS + 135.0):      # előbb a néni hangja marad el
		await get_tree().process_frame
	for i in 10:
		if not is_inside_tree() or bluem.position.x < 40.0:
			return
		_szol = 1 - i % 2
		await mond(_arnyak[[1, 0, 1, 0, 1, 0, 1, 0, 1, 0][i]], "uj_%d" % (i + 1), {"auto": 0.5, "messze": 620.0, "db": -1.0, "vele": _arnyak[[1, 0, 1, 0, 1, 0, 1, 0, 1, 0][i]]})
		_szol = -1
		await var_(0.35)
