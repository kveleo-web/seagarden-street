extends Jelenet
# 3. fejezet, a szóló. Alkotótábor, művelődési ház. Egy balettnövendék táncol a fényben; Bluem a sötétben ül, a fény széle a cipője előtt van.
# Amikor mindenki elment, Bluem beáll ugyanabba a fénybe. A falon nem az ő árnyéka táncol, hanem a lányé.
# Bluem utánozza, mindig egy kicsit később és kisebben, és közben felnő alatta (Virág, 2026-12-25: másfél évtized). Szöveg nincs.

const LAMPA := 57.0
const LANY := Vector2(196, 217)
const HELYEM := Vector2(357, 219)
const KESIK := 0.6           # ennyivel marad le
const VEG := 44.2

class Alak extends Node2D:
	# Egy csontvázas figura és az árnyéka
	var tex: ImageTexture
	var kep := Sprite2D.new()
	func _init(m: ShaderMaterial, z: int) -> void:
		kep.centered = false
		kep.offset = Vector2(-Tancos.KOZ, -Tancos.TALP - 1)
		kep.material = m
		z_index = z
		add_child(kep)
	func rajz(p: Dictionary, a: Dictionary) -> void:
		var im := Tancos.kep(p, a)
		if tex == null:
			tex = ImageTexture.create_from_image(im)
			kep.texture = tex
		else:
			tex.update(im)

var gyorsan := false              # próbához: rögtön a szóló utánjával indul
var _sotet: ColorRect
var _mat: ShaderMaterial          # figurák
var _sm: ShaderMaterial           # sötét réteg
var _am: ShaderMaterial           # árnyék a falon
var _lany: Alak
var _bl: Alak
var _arny: Alak
var _gyerek: Array = []
var _zene: AudioStreamPlayer
var _ero := 0.0
var _lampa := 0.0
var _ido := 0.0
var _kep_ido := 0.0
var _allapot := "ul"              # ul | all | jar | tanc | vege
var _szolo := -1.0                # a lány ideje
var _u := 2.0                     # Bluem utánzásának ideje
var _nyujt := 0.0                 # ennyire nyúl a fény felé
var _enyem := 0.0                 # 0: áll, 1: táncol
var _fel := 0.0
var _kor := 0.0
var _x := HELYEM.x
var _faz := 0.0
var _ny := 0.0                    # gomb lenyomva
var _csere := 0.0                 # 0: Bluem saját árnyéka, 1: a lányé
var _arny_ero := 1.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/fejezet3/tabor_terem.png"))
	_am = _anyag(2)
	_arny = Alak.new(_am, -9)
	add_child(_arny)
	_sotet = ColorRect.new()
	_sotet.size = Vector2(480, 270)
	_sotet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sotet.z_index = -8
	_sm = _anyag(0)
	_sotet.material = _sm
	add_child(_sotet)
	Rajz.uj(self, -7, _padlo)
	_csillag_uj()
	Rajz.uj(self, -9, _lepke_arny)
	Rajz.uj(self, 3, _lepke)
	_mat = _anyag(1)
	for i in 4:
		var g := Alak.new(_mat, 0)
		g.position = Vector2([380, 403, 427, 453][i], 200)
		g.set_meta("a", _gyerek_alak(i))
		add_child(g)
		_gyerek.append(g)
	_lany = Alak.new(_mat, 1)
	_lany.position = LANY
	add_child(_lany)
	_bl = Alak.new(_mat, 2)
	add_child(_bl)
	kamerat(1.0, 135.0, _bl)
	_zene = AudioStreamPlayer.new()
	_zene.stream = load("res://hang/szolo.wav")
	_zene.volume_db = -7.0
	add_child(_zene)
	bemenet = func(_e): pass
	_fut()

func _anyag(m: int) -> ShaderMaterial:
	var a := ShaderMaterial.new()
	a.shader = load("res://shaders/szolo.gdshader")
	a.set_shader_parameter("mit", m)
	return a

func _gyerek_alak(i: int) -> Dictionary:
	var a: Dictionary = Tancos.bluem([0.14, 0.05, 0.24, 0.1][i])
	a.szoknya = 0.0
	a.haj = ["konty", "copf", "copf", "konty"][i]
	a.ruha = [["2c6638", "3f7e44", "62a052"], ["a85a1e", "e08a2a", "f6b85a"], ["1f3a5a", "2f5677", "4c7490"], ["7a2652", "a8386e", "c85690"]][i]
	a.harisnya = [["222a3e", "2e3a54", "3e4c6a"], ["9a644c", "daa07c", "e8b896"], ["45303e", "644656", "7a4e56"], ["9a644c", "daa07c", "e8b896"]][i]
	a.hajsz = [["2c241e", "43362a", "5a4938"], ["3a1610", "5c2018", "802c1e"], ["8c7a52", "b8a172", "d8c596"], ["1e1520", "2e1f2c", "45303e"]][i]
	return a

func _t(cel: String, ertek: float, ido: float) -> void:
	var tw := create_tween()
	tw.tween_property(self, cel, ertek, ido).set_trans(Tween.TRANS_SINE)
	await tw.finished

func _fut() -> void:
	await var_(2.0)
	Beall.hang("kattan", -4.0, 0.7)
	await _t("_ero", 1.0, 0.18)
	await var_(1.0)
	Beall.hang("kattan", -2.0, 1.0)
	_lampa = 1.0
	await var_(0.9)
	_zene.play()
	_szolo = 0.0
	if gyorsan:
		_szolo = 46.4
		_zene.seek(46.4)
	while _szolo < 46.5:
		await get_tree().process_frame
	# a lámpa elalszik, és mire újra ég, már csak Bluem van ott
	Beall.hang("kattan", -4.0, 0.7)
	_lampa = 0.0
	await _t("_arny_ero", 0.0, 0.1)
	await var_(1.8)
	_lany.visible = false
	for g in _gyerek:
		g.visible = false
	_szolo = -1.0
	await var_(0.6)
	Beall.hang("kattan", -2.0, 1.0)
	_lampa = 1.0
	_arny_ero = 1.0
	await var_(1.2)
	_allapot = "all"
	await _t("_fel", 1.0, 1.3)
	_allapot = "jar"
	sugo("sug_jar")
	while _x > 206.0:
		await get_tree().process_frame
	_allapot = "tanc"
	sugo("sug_szolo")
	while _u < VEG:
		await get_tree().process_frame
	_allapot = "vege"
	sugo("")
	await var_(2.4)
	Beall.hang("kattan", -2.0, 0.7)
	_lampa = 0.0
	await var_(1.5)                # az árnyék még egy pillanatig ott marad a sötétben
	await _t("_arny_ero", 0.0, 2.2)
	await var_(0.8)
	vege.emit(null)

func _nyom() -> bool:
	return Input.is_action_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func _process(dt: float) -> void:
	super._process(dt)
	dt = minf(dt, 0.05)
	_ido += dt
	if _szolo >= 0.0:
		_szolo += dt
		if _zene.playing and absf(_zene.get_playback_position() - _szolo) > 0.25:
			_szolo = _zene.get_playback_position()
	var ir := Input.get_axis("balra", "jobbra")
	match _allapot:
		"ul":
			# nincs rá súgó: ha a játékos nyom valamit, Bluem lába a fény felé csúszik, a karja a lányét követi
			_nyujt = move_toward(_nyujt, 1.0 if _szolo > 0.0 and (_nyom() or ir < -0.3) else 0.0, dt * 0.9)
		"jar":
			var cel := ir
			if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
				cel = signf(vilag(get_viewport().get_mouse_position()).x - _x)
			var uj := clampf(_x + cel * 27.0 * dt, 200.0, HELYEM.x)
			_faz += absf(uj - _x)
			_ny = move_toward(_ny, 1.0 if absf(uj - _x) > 0.01 else 0.0, dt * 6.0)
			_x = uj
		"tanc":
			_ny = move_toward(_ny, 1.0 if _nyom() else 0.0, dt * 2.5)
			_u += dt * _ny
			if _ny > 0.0:
				_csere = move_toward(_csere, 1.0, dt * 0.8)
				sugo("" if _u > 6.0 else "sug_szolo")
			_enyem = move_toward(_enyem, 1.0 if _ny > 0.1 else 0.25, dt * 0.8)
			# a zene is csak addig szól, amíg csinálja
			if _ny > 0.0 and not _zene.playing:
				_zene.play(_u)
			_zene.volume_db = lerpf(-30.0, -7.0, sqrt(_ny))
			_zene.pitch_scale = lerpf(0.45, 1.0, _ny)      # ha abbahagyja, a szalag lenyúlik
			_zene.stream_paused = _ny <= 0.0
			_kor = maxf(_kor, smoothstep(12.6, 14.8, _u) * 0.35 + smoothstep(19.8, 22.6, _u) * 0.35 + smoothstep(29.6, 33.4, _u) * 0.3)
	for m in [_mat, _sm]:
		m.set_shader_parameter("ero", _ero)
		m.set_shader_parameter("lampa", _lampa)
	_csillag(dt)
	_kep_ido -= dt
	if _kep_ido <= 0.0:
		_kep_ido = 1.0 / 15.0
		_rajzol()

const ULES := {"t": 12.0, "hd": 4.0, "c1": 142.0, "l1": 22.0, "s1": 88.0, "c2": 136.0, "l2": 16.0, "s2": 88.0, "k1": 58.0, "a1": 84.0, "k2": 52.0, "a2": 80.0, "f": 180.0, "r": 1.0}
const PADON := {"t": 10.0, "hd": 0.0, "c1": 88.0, "l1": 4.0, "s1": 70.0, "c2": 84.0, "l2": -4.0, "s2": 66.0, "k1": 34.0, "a1": 70.0, "k2": 30.0, "a2": 66.0, "f": 180.0, "r": 1.0}

func _rajzol() -> void:
	var lp := Tancos.poz(Tancos.SZOLO, maxf(_szolo, 0.0))
	for i in _gyerek.size():
		if not _gyerek[i].visible:
			continue
		var p := Tancos._teljes(PADON)
		var l := sin(_ido * (0.9 + i * 0.13) + i * 2.0)
		p.l1 += l * (9.0 if _ero < 0.5 else 2.0)      # amíg ég a villany, lóbálják a lábukat
		if i == 0:      # a legközelebbi észreveszi, hogy Bluem lába a fényben van
			p.hd += 26.0 * smoothstep(0.6, 1.0, _nyujt)
			p.t += 9.0 * smoothstep(0.6, 1.0, _nyujt)
		p.hd += clampf((lp.e as float) * -0.4 + (8.0 if _szolo > 34.0 else 0.0), -10.0, 8.0) + l * 1.5
		_gyerek[i].rajz(p, _gyerek[i].get_meta("a"))
	if _lany.visible:
		_lany.rajz(lp, Tancos.TANCOSNO)
	var bp := _bluem_poz(lp)
	var ba := Tancos.bluem(_kor)
	_bl.position = Vector2(roundf(_x), HELYEM.y if _allapot != "tanc" and _allapot != "vege" else 219.0)
	_bl.rajz(bp, ba)
	# az árnyék
	if _lany.visible:
		_arny.rajz(lp, Tancos.TANCOSNO)
		_arny_hely(LANY.x, 1.42)
	elif _csere < 0.5 and _x < 330.0:
		_arny.rajz(bp, ba)
		_arny_hely(_x, 1.75 + (330.0 - _x) * 0.004)
	elif _csere >= 0.5:
		_arny.rajz(Tancos.poz(Tancos.SZOLO, _u), Tancos.TANCOSNO)
		_arny_hely(_x, 1.5)
	_arny.visible = _ero > 0.5 and (_lampa > 0.0 or _allapot == "vege") and (_lany.visible or _x < 330.0)
	_am.set_shader_parameter("suru", _arny_ero * (absf(_csere - 0.5) * 2.0 if not _lany.visible else 1.0))

func _arny_hely(x: float, nagy: float) -> void:
	_arny.position = Vector2(roundf(x + 34.0 + (x - LAMPA) * 0.08), 207)
	_arny.scale = Vector2(nagy, nagy)

func _bluem_poz(lp: Dictionary) -> Dictionary:
	var ul := Tancos._teljes(ULES)
	var all := Tancos._teljes({"f": 180.0, "r": 1.0})
	match _allapot:
		"ul":
			var n := smoothstep(0.0, 1.0, _nyujt)
			ul.c1 = lerpf(ul.c1, 98.0, n)
			ul.l1 = lerpf(ul.l1, 86.0, n)
			ul.s1 = lerpf(ul.s1, 94.0 + sin(_szolo * 1.7) * 14.0, n)
			ul.k1 = lerpf(ul.k1, 40.0 + clampf(lp.k1, 0.0, 170.0) * 0.3, n)
			ul.a1 = lerpf(ul.a1, 50.0 + clampf(lp.a1, 0.0, 190.0) * 0.32, n)
			ul.hd += sin(_ido * 0.8) * 1.5
			return ul
		"all":
			return Tancos.kever(ul, all, _fel)
		"jar":
			var w := _faz / 27.0 * TAU
			var j := all.duplicate()
			j.c1 = lerpf(2.0, sin(w) * 22.0, _ny)
			j.c2 = lerpf(-3.0, -sin(w) * 22.0, _ny)
			j.l1 = j.c1 - maxf(0.0, cos(w)) * 34.0 * _ny
			j.l2 = j.c2 - maxf(0.0, -cos(w)) * 34.0 * _ny
			j.s1 = 88.0 + j.l1 * 0.6
			j.s2 = 88.0 + j.l2 * 0.6
			j.k1 = 6.0 - sin(w) * 18.0 * _ny
			j.k2 = 6.0 + sin(w) * 18.0 * _ny
			j.a1 = j.k1 + 14.0
			j.a2 = j.k2 + 14.0
			return j
	# az utánzás: később, kisebben, és a lába nem megy olyan magasra; a talpa a földön marad
	var c := Tancos.poz(Tancos.SZOLO, maxf(2.0, _u - KESIK))
	var k := Tancos.kever(Tancos._teljes({}), c, 0.62 * _enyem)
	k.f = c.f
	k.x = 0.0
	k.r = 0.0
	k.e = c.e * 0.2
	for o in ["1", "2"]:
		k["c" + o] = clampf(k["c" + o], -44.0, 52.0)
		k["s" + o] = lerpf(c["s" + o], 80.0, 0.7)
		k["k" + o] += sin(_ido * 3.1 + float(o)) * 3.0
	k.t += sin(_ido * 2.3) * 2.5 * _enyem
	return k

# Meglepetések. A füzérről a lány ugrásakor leválik egy papírcsillag, és a padlón marad, amíg Bluem fel nem nő.
const CSILLAG := ["......a......", "......a......", ".....aaa.....", "aaaaaaaaaaaab", ".aaaaaaaaaab.", "..aaaaaaabb..", "...aaaaabb...", "...aaaaabb...", "..aaaa.bbbb..", "..aa.....bb.."]
var _cs: Sprite2D
var _cs_t := 0.0
func _csillag_uj() -> void:
	var im := Image.create(13, 10, false, Image.FORMAT_RGBA8)
	for y in 10:
		for x in 13:
			if CSILLAG[y][x] != ".":
				im.set_pixel(x, y, Color("4aa4aa") if CSILLAG[y][x] == "a" else Color("358a98"))
	_cs = Sprite2D.new()
	_cs.texture = ImageTexture.create_from_image(im)
	_cs.material = _anyag(1)
	_cs.z_index = -6
	_cs.visible = false
	add_child(_cs)
	Rajz.uj(self, -10, func(r: Rajz):
		if _cs.visible:      # az üres hely a madzagon
			r.p(197, 33, 15, 13, Color("9c8962")))

func _csillag(dt: float) -> void:
	if not _cs.visible and (_szolo > 27.2 or _allapot != "ul"):
		_cs.visible = true
	if not _cs.visible:
		return
	_cs_t += dt
	var u := clampf(_cs_t / 6.5, 0.0, 1.0)
	_cs.position = Vector2(lerpf(204.0, 282.0, u) + sin(u * 17.0) * 15.0 * (1.0 - u), lerpf(39.0, 226.0, u) + absf(cos(u * 17.0)) * 6.0 * (1.0 - u)).round()
	_cs.scale = Vector2(1.0 if u >= 1.0 else maxf(0.25, absf(cos(u * 23.0))), 0.5 if u >= 1.0 else 1.0)
	for k in [["ero", _ero], ["lampa", _lampa]]:
		_cs.material.set_shader_parameter(k[0], k[1])

# Egy lepke a lámpánál: ő kicsi, az árnyéka a falon akkora, mint egy gyerek.
func _lepke_hol() -> Vector2:
	var t := _ido * 0.8
	return Vector2(92.0 + sin(t * 1.3) * 20.0 + sin(t * 3.7) * 6.0, 160.0 + sin(t * 2.1) * 9.0 + cos(t * 5.3) * 3.0)

func _lepke(r: Rajz) -> void:
	if _lampa <= 0.0:
		return
	var p := _lepke_hol().round()
	var f := int(_ido * 16.0) % 2
	r.p(p.x, p.y, 1, 2, Color("6e6450"))
	r.p(p.x - 2, p.y - f, 2, 1 + f, Color("fff0d0"))
	r.p(p.x + 1, p.y - f, 2, 1 + f, Color("ecdeb8"))

const LEPKE := [["aa.........aa", "aaaa.....aaaa", "aaaaa.a.aaaaa", ".aaaaaaaaaaa.", "..aaaaaaaaa..", "...aaaaaaa...", "..aaaaaaaaa..", ".aaaa.a.aaaa.", ".aaa..a..aaa."], [".............", "...a.....a...", "...aa.a.aa...", "...aaaaaaa...", "....aaaaa....", ".....aaa.....", "....aaaaa....", "....aa.aa....", "....a...a...."]]
func _lepke_arny(r: Rajz) -> void:
	if _lampa <= 0.0 or _ero < 0.5:
		return
	var p := _lepke_hol()
	var k: Array = LEPKE[int(_ido * 16.0) % 2]
	var hol := Vector2(308.0 + (p.x - 92.0) * 0.9, 108.0 + (p.y - 160.0) * 2.6).round()
	for y in 9:
		for x in 13:
			if k[y][x] == "a":
				r.p(hol.x + (x - 6) * 2, hol.y + (y - 4) * 2, 2, 2, Color(0.11, 0.06, 0.15, 0.4))

# rövid árnyék a talpak mögött, a lámpától elfelé
func _padlo(r: Rajz) -> void:
	if _lampa > 0.0:      # az izzó lencse, és a magnó piros pontja
		r.p(56, 157, 1, 22, Color("fffbe6"))
		r.p(57, 160, 2, 16, Color("fff0d0"))
	if _zene.playing and not _zene.stream_paused:
		r.p(18, 181, 2, 1, Color("ff6a62"))
	var l := []
	if _lany.visible:
		l.append([LANY.x + Tancos.poz(Tancos.SZOLO, maxf(_szolo, 0.0)).x, LANY.y, 30.0])
	l.append([_x + (4.0 if _allapot == "ul" else 0.0), HELYEM.y, 20.0])
	for a in l:
		for y in 4:
			var h: float = a[2] - y * 5.0
			r.p(a[0] - 7.0 + y * 2.0, a[1] - 1.0 + y * 0.8 - 1.0, h, 1, Color(0.05, 0.03, 0.08, 0.42))
