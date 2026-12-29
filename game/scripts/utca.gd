extends Jelenet
# Hazafelé a körúton, esőben, gyalog a villamosig (Virág, 2026-12-27: „Bluem tömivel jár”, „mintha valóban Budapesten lennénk”).
# A saját, nagy fejhallgatójában a Huntázia Parkplacc szól; mögötte a város. Ha leveszi, rászakad a zaj, a zene csak a kezéből ciripel.
# Minden hang a helyéről jön. A villamosra akkor száll fel, amikor akar: addig jönnek-mennek.

const KEP := preload("res://art/utca/korut.png")
const TALP := 205.0
const MEG := 1752.0
const SZIN := ["ece6d6", "4a7cd8", "a8386e", "d09a34", "6a4ea8"]
const SOT := ["8a8478", "264692", "5a1a3a", "8a5a18", "3a2a66"]
var bluem: AnimatedSprite2D
var _rajta := true
var _keveres := 1.0          # 1: fülesben, 0: leveszi
var _z: AudioStreamPlayer
var _varos: AudioStreamPlayer
var _tompa: AudioStreamPlayer
var _helyi: Array = []       # [lejátszó, alap hangerő]
var _kocsik: Array = []
var _vill := {}
var _utas := false
var _valaszt := -1
var _val_kesz := false
var _csepp: Array = []
var _madar := 0.0
var _tl := false

func _ready() -> void:
	super._ready()
	hatter(KEP, 1, -10)
	kamera = Camera2D.new()
	add_child(kamera)
	kamera.position = Vector2(240, 135)
	kamera.make_current()
	Beall.hatterhang("", 0)
	bluem = figura("bluem_f%d" % Beall.fules, 34, TALP)
	Rajz.uj(self, -5, _elet)
	Rajz.uj(self, 4, _forgalom)
	Rajz.uj(self, 6, _eso)
	for i in 70:
		_csepp.append([randf() * 500.0, randf() * 270.0, randf_range(170, 260), randf()])
	# csöves krokodil a kiadó üzlet előtt, kéregető galamb a lángosnál, sznob zsiráf a presszónál (Virág, 2026-12-29); senki nem nézi meg őket
	for q in [["krokodil", 591, 186, false], ["galamb", 1330, 188, true], ["zsiraf", 1764, 187, false]]:
		Cselekves.allat(self, q[0], q[1], q[2], q[3], -4).modulate = Color(0.72, 0.7, 0.86)
	fuleles(bluem)
	_varos = Beall.hurok(self, "varos")
	_tompa = Beall.hurok(self, "varos_t")
	_z = AudioStreamPlayer.new()
	_z.stream = load("res://hang/parkplacc.ogg")
	_z.volume_db = -60.0
	add_child(_z)
	for q in [["zsongas", 70, 110, -9.0, 1.0], ["eso", 312, 160, -8.0, 1.8], ["eso", 1310, 160, -8.0, 1.8], ["kantin_moraj", 1842, 160, -3.0, 1.0], ["csepp", 840, 170, -8.0, 1.0]]:
		_helyi.append([tergi(q[0], Vector2(q[1], q[2]), q[3], 230.0, q[4]), q[3]])
	iranyit(bluem, 14, 1862, 42)
	elenged()
	_jarokelok()
	_fut()

func _process(dt: float) -> void:
	super._process(dt)
	if _z == null:
		return
	_keveres = move_toward(_keveres, 1.0 if _rajta else 0.0, dt * 3.2)
	var k := _keveres if _valaszt < 0 else 0.0
	_z.volume_db = lerpf(-60.0 if _valaszt >= 0 else -27.0, -9.0, sqrt(k))
	_varos.volume_db = lerpf(-5.0, -26.0, k)
	_tompa.volume_db = lerpf(-40.0, -8.0, sqrt(k))
	for q in _helyi:
		q[0].volume_db = q[1] - 13.0 * k
	var cel := clampf(bluem.position.x + (26.0 if not bluem.flip_h else -26.0), 240.0, 1680.0)
	kamera.position = Vector2(roundf(lerpf(kamera.position.x, cel, minf(1.0, dt * 3.0))), 135)
	var tl := _tancolna()
	if tl != _tl and jatekos != null and not _foglalt:
		_tl = tl
		sugo("sug_esotanc" if tl else "sug_utca")
	_kocsi(dt, k)
	_villamos(dt, k)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("szunet"):      # a zeneválasztó alatt is meg lehessen állni
		return
	if _valaszt >= 0:
		if e.is_action_pressed("balra"):
			_valaszt = posmod(_valaszt - 1, 5)
			Beall.hang("kattan", -16.0, 1.6)
		elif e.is_action_pressed("jobbra"):
			_valaszt = posmod(_valaszt + 1, 5)
			Beall.hang("kattan", -16.0, 1.6)
		elif e.is_action_pressed("ok"):
			_val_kesz = true
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for i in 5:
				if Rect2(72 + i * 70, 70, 60, 84).has_point(e.position):
					_valaszt = i
					_val_kesz = true
		get_viewport().set_input_as_handled()
		return
	if _tancolna() and (e.is_action_pressed("fel") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and absf(vilag(e.position).x - LAMPA) < 40.0 and vilag(e.position).y > 186.0 and absf(vilag(e.position).x - bluem.position.x) > 11.0)):
		get_viewport().set_input_as_handled()
		_tanc()
		return
	var ra: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Rect2(bluem.position - Vector2(11, 58), Vector2(22, 60)).has_point(vilag(e.position))
	if (e.is_action_pressed("ok") and not (_vill.get("nyitva", false) and bluem.position.x > 1650.0)) or ra:
		if jatekos != null:
			_le_fel()
			get_viewport().set_input_as_handled()
			return
	super._unhandled_input(e)

func _le_fel() -> void:
	_rajta = not _rajta
	Beall.hang("nesz_dzseki1", -14.0, 1.3)
	_csere(("bluem_f%d" % Beall.fules) if _rajta else "felnott")

func _csere(nev: String) -> void:
	var a := bluem.animation
	var fr := bluem.frame
	bluem.sprite_frames = load(ALAK[nev][0])
	bluem.play(a)
	bluem.frame = fr

func _fut() -> void:
	# a táskában öt fejhallgató lapul: ma melyik
	_csere("felnott")
	await var_(1.4)
	_valaszt = Beall.fules
	sugo("sug_ful")
	var t := Rajz.uj(ui, 0, _taska)
	while not _val_kesz:
		await get_tree().process_frame
	Beall.fules = _valaszt
	Beall.hang("nesz_dzseki1", -8.0, 1.2)
	t.queue_free()
	_valaszt = -1
	_keveres = 0.0
	_csere("bluem_f%d" % Beall.fules)
	_z.play()
	iranyit(bluem, 14, 1862, 42)
	sugo("sug_utca")
	while not _utas:
		await get_tree().process_frame
	elenged()
	sugo("")
	# beszáll: a villamos eltakarja, és mire elmegy, nincs ott
	if not _rajta:
		_le_fel()
	bluem.create_tween().tween_property(bluem, "modulate:a", 0.0, 0.5)
	await var_(1.2)
	_vill.nyitva = false
	Beall.hang("villcseng", -9.0)
	_vill.all = 0.0
	await var_(4.6)
	create_tween().tween_property(_z, "volume_db", -40.0, 1.0)
	Beall.fulesben = _rajta      # úgy lép be a házba, ahogy az utcán jött
	vege.emit(null)

# A HASZNÁLT előtti lámpa alatt, amíg szól a dal (esotanc.gd)
const LAMPA := 1029.0
func _tancolna() -> bool:
	return jatekos != null and not _foglalt and _rajta and absf(bluem.position.x - LAMPA) < 34.0
func _tanc() -> void:
	_foglalt = true
	allj(bluem)
	sugo("sug_tancol")
	await Esotanc.fut(self, bluem, _z)
	_foglalt = false
	sugo("sug_utca")

func _fejh(r: Rajz, x: float, y: float, i: int) -> void:      # fejhallgató kicsit oldalról: párnázott pánt, ovális kagylók
	var s := Color(SZIN[i])
	var o := Color(SOT[i])
	var f := s.lightened(0.35)
	for q in 33:
		var yy := y - 22 + q
		var kul := sqrt(maxf(0.0, 1.0 - pow((q - 21) / 21.5, 2.0))) * 22.0 if q < 21 else 22.0
		var bel := sqrt(maxf(0.0, 1.0 - pow((q - 21) / 17.0, 2.0))) * 18.0 if q > 4 and q < 21 else 18.0 if q >= 21 else 0.0
		if q > 26:
			break
		var a := roundf(kul)
		var b := roundf(bel)
		if b <= 0.0:
			r.p(x - a, yy, a * 2, 1, f if q < 2 else s)
		else:
			r.p(x - a, yy, a - b, 1, s)
			r.p(x + b, yy, a - b, 1, o if q > 8 else s)
	for q in 8:      # a pánt bélése
		r.p(x - 8 + q * 2, y - 17 + absf(q - 3.5) * 0.45, 2, 2, o)
	for e in [-1, 1]:
		var kx: float = x + e * 20.0
		for q in 22:
			var w := roundf(sqrt(maxf(0.0, 1.0 - pow((q - 10.5) / 11.2, 2.0))) * 7.0)
			if w < 1.0:
				continue
			r.p(kx - e * 3 - w * 0.6, y - 2 + q, w * 1.2, 1, Color("1e1a28"))      # párna
			r.p(kx + (0 if e > 0 else -w), y - 2 + q, w, 1, s if q < 15 else o)
			if q > 2 and q < 8 and e < 0:
				r.p(kx - w + 1, y - 2 + q, 2, 1, f)
	r.p(x - 24, y + 14, 1, 2, Color("1e1a28"))      # a beépített mikrofon: egy pont

func _taska(r: Rajz) -> void:
	r.p(0, 0, 480, 270, Color(0.05, 0.05, 0.09, 0.72))
	r.p(52, 62, 376, 112, Color("3a2a30"))
	r.p(56, 66, 368, 104, Color("241a24"))
	r.p(52, 62, 376, 2, Color("6a4a48"))
	for i in 46:      # cipzár
		r.p(56 + i * 8, 58 + i % 2 * 2, 4, 2, Color("b8a171"))
	r.p(424, 60, 9, 5, Color("d8c08a"))
	for i in 5:
		var v := i == _valaszt
		var x := 102 + i * 70
		if v:
			Ragyogas.fenyfolt(r, Vector2(x, 112), 74, 84, Color(1.0, 0.86, 0.6, 0.4))
		_fejh(r, x, 116 - (5 if v else 0), i)
		if not v:
			r.p(x - 26, 84, 52, 62, Color(0.14, 0.1, 0.14, 0.45))

# --- ami él: tévéfény, macska, lámpa kialszik, galambok a párkányon, a patika keresztje, ülők a megállóban
func _elet(r: Rajz) -> void:
	var tv := 0.35 + 0.25 * sin(r.t * 7.0) * sin(r.t * 2.3) + 0.1 * floorf(fposmod(r.t * 1.7, 2.0))
	for q in [[86, 0], [610, 1], [1246, 2], [1500, 3]]:
		Ragyogas.fenyfolt(r, Vector2(q[0], 60), 26, 30, Color(0.5, 0.7, 1.0, 0.3 * tv))
	if fposmod(r.t, 6.0) > 0.12:
		Ragyogas.fenyfolt(r, Vector2(887, 135), 46, 46, Color(0.3, 1.0, 0.6, 0.2))
	for x in [221, 629, 1029, 1379]:
		Ragyogas.fenyfolt(r, Vector2(x, 66), 40, 24, Color(1.0, 0.9, 0.65, 0.4))
		Ragyogas.fenyfolt(r, Vector2(x, 196), 110, 28, Color(1.0, 0.85, 0.6, 0.18))
	# macska az erkélyen: ha Bluem alatta jár, utánanéz
	var d := bluem.position.x - 1015.0
	r.p(1010, 113, 9, 4, Color("16141e"))
	r.p(1017 if d > 0 else 1007, 109, 5, 5, Color("16141e"))
	r.p(1017 if d > 0 else 1007, 108, 1, 1, Color("16141e"))
	r.p(1021 if d > 0 else 1011, 108, 1, 1, Color("16141e"))
	if absf(d) < 70.0 and fposmod(r.t, 3.4) > 0.15:
		r.p(1020 if d > 0 else 1008, 111, 1, 1, Color("f2c14e"))
	r.p(1009, 114 + sin(r.t * 1.6) * 1.4, 1, 5, Color("16141e"))
	# galambok a szegélyen, felrebbennek
	if absf(bluem.position.x - 545.0) < 34.0 or _madar > 0.0:
		_madar += r.dt
	for i in 4:
		var u := maxf(0.0, _madar - i * 0.09)
		var g := Vector2(530 + i * 11 + u * (26 + i * 16), 203 - i % 2 * 4 - u * (64 + i * 9))
		if g.y < -10:
			continue
		r.p(g.x, g.y - 4, 7, 4, Color("6a7086"))
		r.p(g.x + (6 if i != 2 else -2), g.y - (7 if u > 0.0 or fposmod(r.t + i, 1.4) > 0.3 else 3), 3, 3, Color("8a90a4"))
		if u > 0.0:
			r.p(g.x + 1, g.y - (9 if fposmod(r.t * 9.0 + i, 1.0) < 0.5 else 2), 4, 4, Color("9aa0b4"))

# --- az úttest: kocsik és a villamos, Bluem előtt
func _kocsi(dt: float, k: float) -> void:
	if _kocsik.size() < 3 and randf() < dt * 0.5:
		var j := randf() < 0.5
		var mento := randf() < 0.1
		var c := {"x": kamera.position.x + (-420.0 if j else 420.0), "v": (1.0 if j else -1.0) * (randf_range(150, 210) if mento else randf_range(75, 130)), "s": randi() % 4, "m": mento}
		var ut_ := false
		for m in _kocsik:
			ut_ = ut_ or signf(m.v) == signf(c.v) and absf(m.x - c.x) < 160.0
		if not ut_:
			c.p = tergi("szirena" if mento else "kerek", Vector2(c.x, 240), -60.0, 620.0 if mento else 330.0)
			c.p2 = tergi("motor", Vector2(c.x, 240), -60.0, 280.0, randf_range(1.0, 1.4))
			_kocsik.append(c)
	for c in _kocsik.duplicate():
		c.x += c.v * dt
		for q in [c.p, c.p2]:
			q.position.x = c.x
			q.volume_db = (-9.0 if c.m else -3.0) - 11.0 * k
		c.p.pitch_scale = 1.0 - 0.07 * clampf((c.x - bluem.position.x) * signf(c.v) / 90.0, -1.0, 1.0)      # elhalad: lejjebb csúszik
		if absf(c.x - kamera.position.x) > 640.0:
			c.p.queue_free()
			c.p2.queue_free()
			_kocsik.erase(c)

func _villamos(dt: float, k: float) -> void:
	if _valaszt >= 0:
		return
	if _vill.is_empty():
		if bluem.position.x > 1100.0:      # a megálló felé közeledve jön az első
			_vill = {"x": 2300.0, "v": 0.0, "all": 11.0, "nyitva": false, "p": tergi("villamos", Vector2(2300, 240), -60.0, 760.0), "volt": false}
		return
	var cel := MEG
	if _vill.all <= 0.0:
		cel = -2000.0
	var tav: float = _vill.x - cel
	var s := clampf(tav * 0.8, 0.0, 120.0) if _vill.all > 0.0 else 120.0
	_vill.v = move_toward(_vill.v, s if tav > 1.0 else 0.0, dt * 46.0)
	_vill.x -= _vill.v * dt
	_vill.p.position.x = _vill.x
	_vill.p.volume_db = lerpf(-30.0, 2.0, clampf(_vill.v / 60.0, 0.0, 1.0)) - 8.0 * k
	_vill.p.pitch_scale = 0.6 + 0.4 * clampf(_vill.v / 90.0, 0.0, 1.0)
	if not _vill.volt and _vill.x < 2020.0:
		_vill.volt = true
		Beall.hang("villcseng", -12.0 - 6.0 * k)
	if _vill.all > 0.0 and tav <= 1.5:
		if not _vill.nyitva and not _utas:
			_vill.nyitva = true
			Beall.hang("nesz_taska", -10.0, 0.7)
			sugo("sug_vill")
			hely(1650.0, 1870.0, func(): _utas = true)
		if not _utas:
			_vill.all -= dt
			if _vill.all <= 0.0:
				_vill.nyitva = false
				helyek.clear()
				sugo("sug_utca")
				Beall.hang("villcseng", -10.0 - 6.0 * k)
	if _vill.x < kamera.position.x - 900.0 and _vill.all <= 0.0 and not _utas:      # jön a következő
		_vill.p.queue_free()
		_vill = {}

func _forgalom(r: Rajz) -> void:
	for c in _kocsik:
		if signf(c.v) < 0.0:
			_auto(r, c, 236)
	if not _vill.is_empty():
		_vill_rajz(r, roundf(_vill.x))
	for c in _kocsik:
		if signf(c.v) > 0.0:
			_auto(r, c, 264)

func _auto(r: Rajz, c: Dictionary, y: float) -> void:
	var x := roundf(c.x)
	var e := int(signf(c.v))
	var s := Color("e8e4d8") if c.m else Color(["3a4a68", "6a2430", "4a4c54", "3e5a4e"][c.s])
	var h := s.darkened(0.35)
	var fut := func(a: float, b: float, w: float, m: float, col: Color):      # a: elejétől mért
		r.p(x + (a if e > 0 else -a - w), y + b, w, m, col)
	fut.call(-31.0, -14.0, 62.0, 10.0, s)
	fut.call(-29.0, -6.0, 58.0, 3.0, h)
	if c.m:
		fut.call(-31.0, -31.0, 46.0, 18.0, s)
		fut.call(-31.0, -20.0, 46.0, 3.0, Color("c23446"))
		fut.call(3.0, -27.0, 11.0, 9.0, Color("1a1c2c"))
		fut.call(15.0, -20.0, 5.0, 7.0, s)
		fut.call(-4.0, -34.0, 9.0, 3.0, Color("4a8af0") if fposmod(r.t * 3.4, 1.0) < 0.5 else Color("24407a"))
		if fposmod(r.t * 3.4, 1.0) < 0.5:
			Ragyogas.fenyfolt(r, Vector2(x, 150), 240, 170, Color(0.3, 0.5, 1.0, 0.2))
	else:
		for i in 9:
			fut.call(-22.0 + i * 0.8, -15.0 - i, 38.0 - i * 2.2, 1.0, s if i > 6 else Color("1a1c2c"))
		fut.call(-3.0, -23.0, 2.0, 9.0, h)
		fut.call(5.0, -20.0, 5.0, 5.0, Color("2e3044"))      # szürke profil bent
	fut.call(29.0, -12.0, 3.0, 4.0, Color("fff0c0"))
	fut.call(-32.0, -12.0, 2.0, 4.0, Color("c23446"))
	Ragyogas.fenyfolt(r, Vector2(x + e * 58, y - 5), 62, 18, Color(1.0, 0.92, 0.7, 0.34))
	for k in [-19, 19]:
		r.p(x + k - 6, y - 8, 12, 9, Color("101018"))
		r.p(x + k - 2, y - 5, 4, 4, Color("6a6a74"))
	for i in 5:      # permet a kerék mögött
		var u := fposmod(r.t * 3.0 + i * 0.21, 1.0)
		r.p(x - e * (32 + u * 20), y - 2 - sin(u * PI) * 6.0 + i % 2, 2, 1, Color(0.6, 0.66, 0.78, 0.5 * (1.0 - u)))

func _vill_rajz(r: Rajz, x: float) -> void:
	var b := x - 214.0
	var ablak := Color("f0c878")
	for i in 3:      # három kocsiszekrény, harmonikával
		var k := b + i * 144.0
		r.p(k, 170, 140, 74, Color("e0a42c"))
		r.p(k, 170, 140, 3, Color("f6d06a"))
		r.p(k, 166, 140, 4, Color("d8d0c0"))
		r.p(k, 216, 140, 3, Color("f4ecd8"))
		r.p(k, 219, 140, 25, Color("c08420"))
		r.p(k + 2, 242, 136, 5, Color("1e1a28"))
		if i < 2:
			r.p(k + 140, 170, 4, 72, Color("26262e"))
		for a in 5:
			if a == 2:      # ajtó
				r.p(k + 59, 178, 24, 64, Color("8a5a18"))
				r.p(k + 61, 180, 10, 60, Color("fae0a4"))
				r.p(k + 72, 180, 10, 60, Color("fae0a4"))
				r.p(k + 71, 180, 1, 60, Color("8a5a18"))
				if _vill.nyitva:      # a túloldalon, a járda felől nyílik: átlátni rajta
					r.p(k + 62, 184, 8, 40, Color("56586a"))
					r.p(k + 73, 184, 8, 40, Color("56586a"))
				continue
			var ax := k + 4 + a * 27 + (3 if a > 2 else 0)
			r.p(ax, 178, 24, 33, ablak)
			r.p(ax, 178, 24, 3, Color("fff0c8"))
			if _utas and i == 1 and a == 1 and bluem.modulate.a < 0.5:      # ő az ablaknál, háttal a többieknek
				r.p(ax + 7, 186, 9, 14, Color("9c3a26"))
				r.p(ax + 6, 187, 5, 7, Color("d8a078"))
				r.p(ax + 6, 184, 10, 3, Color(SZIN[Beall.fules]))
				r.p(ax + 10, 188, 4, 6, Color(SZIN[Beall.fules]))
				r.p(ax + 5, 197, 14, 14, Color("56664a"))
				r.p(ax + 11, 197, 5, 8, Color("7a2a1e"))
			elif (i * 5 + a) % 3 != 1:      # szürke alakok
				r.p(ax + 7 + a % 2 * 4, 188, 7, 7, Color("5a4a50"))
				r.p(ax + 4 + a % 2 * 4, 195, 13, 16, Color("4a3e4a"))
			r.p(ax, 209, 24, 2, Color("8a5a18"))
		for q in [26, 112]:
			r.p(k + q - 13, 242, 26, 6, Color("101018"))
			r.p(k + q - 9, 243, 7, 5, Color("4a4c58"))
			r.p(k + q + 3, 243, 7, 5, Color("4a4c58"))
	# az eleje: ferde homlok, szám, lámpa
	for i in 8:
		r.p(b - 8 + i, 172 + (8 - i), 1, 70 - (8 - i), Color("e0a42c") if i > 1 else Color("c08420"))
	r.p(b - 6, 184, 7, 24, Color("26304a"))
	r.p(b + 8, 168, 20, 9, Color("1e1a28"))
	Iras.rajzol(r, "4", Vector2(b + 15, 169), Color("f2c14e"))
	r.p(b - 8, 226, 3, 5, Color("fff6d8"))
	Ragyogas.fenyfolt(r, Vector2(b - 40, 234), 80, 26, Color(1.0, 0.94, 0.74, 0.4))
	# áramszedő; ha indul, szikrázik
	r.p(b + 208, 150, 2, 16, Color("26262e"))
	r.p(b + 198, 149, 24, 2, Color("26262e"))
	r.p(kamera.position.x - 240, 147, 480, 1, Color("14141e"))
	if _vill.v > 20.0 and fposmod(r.t * 1.9, 1.0) < 0.07:
		r.p(b + 208, 145, 3, 3, Color("e8f4ff"))
		Ragyogas.fenyfolt(r, Vector2(b + 209, 147), 60, 44, Color(0.8, 0.9, 1.0, 0.5))

func _eso(r: Rajz) -> void:
	var b := kamera.position.x - 240.0
	for c in _csepp:
		c[1] += c[2] * r.dt * 1.6
		if c[1] > 262.0:
			r.p(b + c[0], 262, 3, 1, Color(0.7, 0.78, 0.9, 0.3))
			c[0] = randf() * 490.0
			c[1] = -8.0
		var x := fposmod(c[0] - c[1] * 0.12 - b * (0.15 if c[3] < 0.5 else 0.0), 480.0)
		r.p(b + x, c[1], 1, 5 if c[3] > 0.6 else 3, Color(0.72, 0.8, 0.92, 0.3 if c[3] > 0.6 else 0.18))

# Szembejövők és elhaladók; mindenki másfelé siet
func _jarokelok() -> void:
	var i := 0
	while is_inside_tree() and not _utas:
		await var_(randf_range(2.2, 5.0))
		var bal := i % 3 != 2
		var f := figura(["vevo_b", "neni", "kollega", "vevo_a", "elado"][i % 5], kamera.position.x + (275 if bal else -275), TALP - 7 + i % 3 * 5, bal)
		f.z_index = -1 if i % 3 == 0 else 1
		f.modulate = Color(0.78, 0.78, 0.9)
		_megy_el(f, -1.0 if bal else 1.0, randf_range(26, 44))
		i += 1

func _megy_el(f: AnimatedSprite2D, e: float, v: float) -> void:
	f.play("walk")
	f.speed_scale = v / 40.0
	while is_instance_valid(f) and is_inside_tree() and absf(f.position.x - kamera.position.x) < 330.0:
		f.position.x += e * v * get_process_delta_time()
		await get_tree().process_frame
	if is_instance_valid(f):
		f.queue_free()

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if _valaszt >= 0 or jatekos == null or _foglalt:
		return false
	if not helyek.is_empty() and helyek[0].x0 >= 1650.0:
		if bluem.position.x >= helyek[0].x0:
			_hely(helyek[0])
			return true
	_cel = 1764.0
	return true
