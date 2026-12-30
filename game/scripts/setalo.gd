class_name Setalo
extends Jelenet
# A sétálóutca (Virág, 2026-12-30: „mehet a főutca az áruházzal és a két toronnyal”; „nem valós várost építünk, hanem core memoryt”). A haza.gd párja, fordítva:
# Bluem kislányként indul a templom elől anyuval, este, és mire az utca végére ér, felnőtt, és borult nappal van. Vágás nincs: az átjáró pillére
# és az áruház oszlopai mögött korosodik. Az áruház boltívenként öregszik vele: kialszik a fény, betűnként a cégér, és ott a mostani üzletsor. Senki nem mond róla semmit.

const PILLER := 893.0                 # az átjáró két íve között
const OSZLOPOK := [1682.0, 1810.0, 1938.0, 2066.0]
const KIK := ["bluem_tini", "bluem_kamasz", "bluem_24", "bluem_30", "felnott"]      # a pilléren, aztán az oszlopokon túl
const TEMPO := [[78.0, 0.44], [73.0, 0.4], [68.0, 0.34], [63.0, 0.27], [58.0, 0.18]]      # lépés és belelendülés: koronként egy kicsivel lassabb, törés nélkül
const BELUL := 201.0                 # anyu a házak felőli sávban megy, a kislány előtte elfér
const AX := 1650.0
const OBOL := 64.0
const VEGE := 2420.0
const TALP := 209.0
const EST := Color(0.5, 0.5, 0.78)
const NAPPAL := Color(0.83, 0.85, 0.89)
const BETUK := [[30, 38], [63, 24], [82, 25], [102, 26], [123, 25], [143, 24], [162, 28], [182, 24], [201, 29], [323, 68], [387, 30], [412, 35], [442, 33], [470, 32], [497, 30]]      # tools/setalo.py írja ki
const UTCA := preload("res://art/setalo/utca.png")
const FENY := preload("res://art/setalo/feny.png")
const KOPAS := preload("res://art/setalo/kopas.png")
const ELOL := preload("res://art/setalo/elol.png")
const TEMPLOM := preload("res://art/setalo/templom.png")
const TFENY := preload("res://art/setalo/templom_feny.png")
const BETU := preload("res://art/setalo/betuk.png")
var bluem: AnimatedSprite2D
var anyu: AnimatedSprite2D
var kezd := 0.0      # próbához: innen indul
var _kor := 0
var _nap := 0.0      # 0: régi este, 1: mai borult nappal
var _obol: Array = []      # az áruház tíz öble: mennyire mai
var _betu: Array = []      # a cégér betűi: mennyire égnek
var _sor: Array = []       # milyen sorrendben alszanak ki
var _galamb: Array = []
var _retegek: Array = []
var _tfeny: Sprite2D      # a templom esti fénye
signal _odaert

func _ready() -> void:
	super._ready()
	for i in 10:
		_obol.append(0.0)
	for i in BETUK.size():
		_betu.append(1.0)
	_sor = [1, 11, 6, 3, 13, 8, 9, 4, 0, 14, 2, 12, 7, 10, 5]
	Rajz.uj(self, -12, _eg)
	for q in [[TEMPLOM, -11], [UTCA, -10], [ELOL, 4]]:
		var s := hatter(q[0], 1, q[1])
		_retegek.append(s)
	_tfeny = hatter(TFENY, 1, -11)
	Rajz.uj(self, -9, _hatul)
	Rajz.uj(self, -8, _madarak)
	Rajz.uj(self, 5, _elol)
	bluem = figura("bluem", 96.0, TALP)
	anyu = figura("anyu", 134.0, BELUL)
	if kezd > 0.0:
		bluem.position.x = kezd
		anyu.position.x = PILLER
	kamerat(1.0, 135.0, bluem, int(UTCA.get_width()))
	Beall.hatterhang("zsongas", -25.0)
	Mutatvany.setalo(self)
	_szinez()
	_indul()

func _indul() -> void:
	iranyit(bluem, 30.0, VEGE + 20.0, 46)
	hely(VEGE - 6.0, VEGE + 26.0, func(): _odaert.emit(), true, true, Vector2(VEGE + 8.0, 150))
	helyek[-1].fo = true
	sugo("sug_jar")
	Beall.hang("harang", -21.0)
	_anyu_megy()
	await _odaert
	elenged()
	sugo("")
	await setal(bluem, VEGE + 60.0, 32)
	vege.emit(true)

# Anyu elöl megy, és bevárja; az átjáró pillére mögé még bemegy.
func _anyu_megy() -> void:
	for x in [330.0, 560.0, 760.0, PILLER]:
		if x < anyu.position.x:
			continue
		await setal(anyu, x, 58)
		if x == PILLER:
			break
		anyu.flip_h = true
		while is_inside_tree() and bluem.position.x < x - 62.0:
			await get_tree().process_frame
		if not is_inside_tree():
			return
	_figurak.erase(anyu)
	anyu.queue_free()
	anyu = null

func _process(dt: float) -> void:
	super._process(dt)
	if bluem == null:
		return
	var x := bluem.position.x
	if _kor < KIK.size() and x > (PILLER if _kor == 0 else OSZLOPOK[_kor - 1]):
		_no()
	# az idő vele megy, visszafelé nem fordul
	_nap = maxf(_nap, smoothstep(1500.0, 2260.0, x))
	for i in 10:
		var kell := x > AX + i * OBOL + 40.0 and _kor >= 2
		if kell and _obol[i] == 0.0:
			Beall.hang("kattan", -26.0, 0.7)
		if kell or _obol[i] > 0.0:
			_obol[i] = minf(1.0, _obol[i] + dt / 2.2)
	var n := int(smoothstep(AX + 90.0, AX + 600.0, x) * BETUK.size() + 0.01)
	for i in n:
		_betu[_sor[i]] = maxf(0.0, _betu[_sor[i]] - dt / 0.8)
	_szinez()

func _szinez() -> void:
	for s in _retegek:
		s.modulate = EST.lerp(NAPPAL, _nap)
	_retegek[0].position.x = roundf(kamera.get_screen_center_position().x - 240.0) * 0.45 if kamera and kamera.is_inside_tree() else 0.0
	_tfeny.position.x = _retegek[0].position.x
	_tfeny.modulate.a = 1.0 - _nap

# a pillér takarásában: visszafelé már nem lesz megint kicsi
func _no() -> void:
	var regi := bluem
	var uj := figura(KIK[_kor], regi.position.x, TALP, regi.flip_h)
	Parafuggony.csere(self, regi, uj, 0.12)
	var cel := _cel
	var fut := _lendul
	bluem = uj
	kovet = uj
	iranyit(uj, regi.position.x, VEGE + 20.0)
	_seb = TEMPO[_kor][0]
	_futam = TEMPO[_kor][1]
	_cel = cel
	_lendul = fut
	_kor += 1
	if _kor == KIK.size():
		Hatizsak.ad(uj)
	if _kor == 2:
		Beall.hatterhang("varos", -24.0, true)
	if _kor == 4:
		Beall.hatterhang("", 0.0)

func _bal() -> float:
	return roundf(get_viewport().get_canvas_transform().affine_inverse().origin.x)

# ég: nagy, lapos, szabálytalan szélű foltok, este és borult nappal között
func _eg(r: Rajz) -> void:
	var b := _bal()
	var sav := [["3c4474", "b4bcc8"], ["4c5084", "bcc4ce"], ["66608e", "c4cad2"], ["866c90", "ccd0d4"], ["a87c8c", "d4d6d6"], ["c89488", "dadad6"]]
	for i in 6:
		var c := Color(sav[i][0]).lerp(Color(sav[i][1]), _nap)
		if i == 0:
			r.p(b, 0, 481, 206, c)
			continue
		for k in 61:
			var u := b + k * 8.0 - fposmod(b, 8.0)
			var y := roundf(i * 27.0 - 4.0 + 5.0 * sin(u / 83.0 + i * 1.7) + 3.0 * sin(u / 29.0 + i * 2.6))
			r.p(u, y, 8, 206.0 - y, c)
	for i in 9:      # felhők, lassan
		var w := 90.0 + (i * 37) % 80
		var x := roundf(b + fposmod(i * 211.0 - b * 0.12 + r.t * 1.6, 760.0) - 180.0)
		var y := 14.0 + (i * 29) % 84
		var c := Color("5a5686" if y < 50.0 else "94708e").lerp(Color("a8b0bc" if i % 2 else "e0e0dc"), _nap)
		for j in 6:
			var be: float = [22, 9, 0, 4, 13, 34][j] + (i * j * 7) % 9
			r.p(x + be, y + j * 2, w - be * 1.7, 2, c)

# ami világít, és ami mára a helyére került
func _hatul(r: Rajz) -> void:
	var b := _bal()
	var a := 1.0 - _nap
	# a régi házak fénye
	if b < AX:
		r.draw_texture_rect_region(FENY, Rect2(0, 0, AX, 270), Rect2(0, 0, AX, 270), Color(1, 1, 1, a))
	r.draw_texture_rect_region(FENY, Rect2(AX + 640.0, 0, 330, 270), Rect2(AX + 640.0, 0, 330, 270), Color(1, 1, 1, a))
	for i in 10:
		var x := AX + i * OBOL
		var h := Rect2(x, 0, OBOL, 270)
		var el := 1.0 - smoothstep(0.0, 0.45, _obol[i])      # előbb kialszik, aztán lesz mai
		r.draw_texture_rect_region(FENY, h, h, Color(1, 1, 1, el))
		var m := EST.lerp(NAPPAL, _nap)
		m.a = smoothstep(0.35, 1.0, _obol[i])
		r.draw_texture_rect_region(KOPAS, h, Rect2(i * OBOL, 0, OBOL, 270), m)
	# a cégér
	r.draw_texture_rect_region(BETU, Rect2(AX, 38, 640, 72), Rect2(0, 0, 640, 72), EST.lerp(NAPPAL, _nap))
	for i in BETUK.size():
		var q := Rect2(BETUK[i][0], 72, BETUK[i][1], 72)
		r.draw_texture_rect_region(BETU, Rect2(AX + q.position.x, 38, q.size.x, 72), q, Color(1, 1, 1, _betu[i]))
		q = Rect2(BETUK[i][0], 144, BETUK[i][1], 72)
		r.draw_texture_rect_region(BETU, Rect2(AX + q.position.x, 38, q.size.x, 72), q, Color(1, 1, 1, _betu[i] * 0.8))

	_cegerek(r)
	# fényfoltok a kövön
	for x in [390, 1312, 1632, 2404]:
		Ragyogas.fenyfolt(r, Vector2(x, 94), 60, 30, Color(1.0, 0.9, 0.65, 0.3 * a))
		Ragyogas.fenyfolt(r, Vector2(x, 212), 120, 26, Color(1.0, 0.85, 0.6, 0.18 * a))
	for x in [487, 604, 707, 1048, 1146, 1251, 1361, 1467, 1566]:
		Ragyogas.fenyfolt(r, Vector2(x, 206), 84, 22, Color(1.0, 0.78, 0.45, 0.24 * a))
	Ragyogas.fenyfolt(r, Vector2(892, 160), 190, 70, Color(1.0, 0.8, 0.45, 0.2 * a))
	for i in 10:
		Ragyogas.fenyfolt(r, Vector2(AX + i * OBOL + 32.0, 212), 110, 34, Color(1.0, 0.84, 0.5, 0.26 * (1.0 - smoothstep(0.0, 0.45, _obol[i]))))
	# szökőkút: vékony sugarak, amíg este van; mára elzárták
	if b < 330.0:
		for k in 4:      # a tálból vékonyan csorog a medencébe
			var x0: float = [223.0, 236.0, 264.0, 277.0][k]
			for j in 6:
				var u := fmod(j / 6.0 + r.t * 1.7 + k * 0.3, 1.0)
				r.p(x0, roundf(156.0 + u * u * 23.0), 1, 3, Color(0.75, 0.86, 0.95, 0.75))
			r.p(x0 - 1 - int(r.t * 5.0 + k) % 2, 181, 4, 1, Color(0.8, 0.9, 0.97, 0.7))

# kis cégérek a konzolokon: óra és kalap, alig lengenek
func _cegerek(r: Rajz) -> void:
	for i in 2:
		var x: float = [1105.0, 1433.0][i] + roundf(sin(r.t * 1.1 + i * 2.0) * 0.8)
		var m := EST.lerp(NAPPAL, _nap)
		if i == 0:
			r.p(x - 5, 124, 11, 13, Color("c8a040") * m)
			r.p(x - 6, 126, 13, 9, Color("c8a040") * m)
			r.p(x - 4, 126, 9, 9, Color("f4ecd4") * m)
			r.p(x, 128, 1, 3, Color("3a2c30") * m)
			r.p(x, 131, 3, 1, Color("3a2c30") * m)
		else:
			r.p(x - 5, 124, 11, 8, Color("3a3040") * m)
			r.p(x - 5, 129, 11, 2, Color("b84a4c") * m)
			r.p(x - 9, 132, 19, 3, Color("3a3040") * m)
			r.p(x - 9, 132, 19, 1, Color("5c5064") * m)

# galambok a kútnál és az áruház előtt; fölrebbennek
func _madarak(r: Rajz) -> void:
	if _galamb.is_empty():
		for i in 9:
			_galamb.append({"x": (300.0 + i * 15.0) if i < 5 else (2215.0 + i * 12.0), "y": 203.0 + (i * 5) % 8, "u": -1.0, "x0": 0.0, "x1": 0.0, "f": i * 0.8, "bal": i % 2 == 0, "c": [Color("8c94a8"), Color("a4a8b4"), Color("747c94")][i % 3]})
	var m := EST.lerp(NAPPAL, _nap)
	for q in _galamb:
		q.f += r.dt
		if q.u < 0.0 and absf(q.x - bluem.position.x) < 34.0:
			q.u = 0.0
			q.x0 = q.x
			q.x1 = q.x + randf_range(120.0, 190.0)
			Beall.hang("nesz_papir", -26.0, randf_range(1.5, 1.9))
		var h := 0.0
		if q.u >= 0.0:
			q.u += r.dt / 1.9
			q.x = lerpf(q.x0, q.x1, smoothstep(0.0, 1.0, q.u))
			h = sin(minf(q.u, 1.0) * PI) * 72.0
			q.bal = false
			if q.u >= 1.0:
				q.u = -1.0
		var x := roundf(q.x)
		var y := roundf(q.y - h)
		var s := -1 if q.bal else 1
		var c: Color = q.c * m
		c.a = 1.0
		var p := func(a: int, o: int, w: int, g: int, sz: Color) -> void: r.p(x + a if s > 0 else x - a - w, y + o, w, g, sz)
		if h > 3.0:
			var f := int(q.f * 14.0) % 2
			p.call(-4, -4, 8, 3, c)
			p.call(4, -5, 2, 2, c.darkened(0.25))
			p.call(-2, -8 if f else -2, 4, 4, c.lightened(0.2))
		else:
			var csip := fmod(q.f, 3.0) < 0.9
			p.call(-4, -4, 7, 3, c)
			p.call(-6, -4, 2, 1, c.darkened(0.3))
			p.call(-1, -4, 3, 1, c.lightened(0.18))
			p.call(3, -2 if csip else -6, 2, 3 if not csip else 2, c.darkened(0.25))
			p.call(-1, -1, 1, 1, Color("b86a60") * m)
			p.call(1, -1, 1, 1, Color("b86a60") * m)

# a járda fénye a figurák előtt: az áruház melege a pilléreken
func _elol(r: Rajz) -> void:
	for x in [1682.0, 1810.0, 1938.0, 2066.0, 2194.0]:
		var i := clampi(int((x - AX) / OBOL), 0, 9)
		var a: float = 1.0 - smoothstep(0.0, 0.45, _obol[i])
		r.p(x + 9, 151, 5, 61, Color(1.0, 0.8, 0.45, 0.4 * a))
		r.p(x - 14, 151, 3, 61, Color(1.0, 0.8, 0.45, 0.3 * a))
