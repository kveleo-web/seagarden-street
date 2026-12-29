extends Jelenet
# 3. fejezet: Bluem órát tart egy vidéki tornateremben. A játékos mutatja a mozdulatokat.
# Szöveg nem mondja ki, de látszik: a mozdulat először az ajtóban álló anyun fut végig, aztán Bluemen, aztán a lányokon,
# és a lányok közben az ajtó felé néznek. Ha anyu kimegy, egyedül a legkisebb csinálja tovább.
# Bluem az ablak felé fordulva a tábori lány karmozdulatát kezdi el. Mire visszafordul, áll a sor: anyu visszajött.

const LANY_X := [190.0, 228.0, 266.0, 304.0, 342.0, 380.0]
const LANY_Y := [216.0, 233.0, 216.0, 233.0, 216.0, 233.0]
const KOR := [0.62, 0.5, 0.7, 0.46, 0.58, 0.2]
const BLUEM_X := 118.0
const AJTO := 431.0
const KICSI := 5

var _szinhaz: Sprite2D
var _ajto_elol: Sprite2D
var evek := false               # a szóló után: ugyanez a terem, évekig
var _bl_kor := 0.55
var _nemzedek := 0
var _sor_kar := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _bl: Tancos.Alak
var _anyu: Tancos.Alak
var _anyu_a: Dictionary
var _arny: Sprite2D
var _lany: Array = []
var _p: Dictionary = {}         # figuránként a pillanatnyi póz
var _esem: Array = []           # [idő, mozdulat]
var _ido := 0.0
var _kep_ido := 0.0
var _db := 0
var _szabad := false
var _kedv := [1.0, 1.0, 1.0, 1.0, 1.0, 1.0]      # mennyire csinálják
var _mit := ["", "", "", "", "", ""]             # mit csinál, ha nem táncol
var _nez := 1.0                 # az ajtó felé néznek
var _sotet: ColorRect
var _fedo: ColorRect
var _csuszik := 0.0
var _zene: AudioStreamPlayer
var _ora := 0.0
var _anyu_ott := 1.0
var _bl_f := 0.0
var _bl_kar := 0.0
var _gumi := 0.0
var _repulo := -1.0
var _ajtofeny := 1.0

func _ready() -> void:
	super._ready()
	var t: Texture2D = load("res://art/fejezet3/ora_terem.png")
	hatter(t)
	var tex := t
	Leng.uj(self, tex, [Rect2(8, 30, 13, 102), Rect2(78, 30, 13, 102), Rect2(148, 30, 13, 102)], "log", 1.6, 0.6)      # függönyök
	Leng.uj(self, tex, [Rect2(58, 143, 18, 36), Rect2(77, 143, 15, 32), Rect2(92, 143, 15, 38), Rect2(106, 143, 17, 34), Rect2(122, 143, 18, 39)], "log", 1.4, 0.8)
	Leng.uj(self, tex, [Rect2(335, 41, 14, 71)], "log", 3.0, 0.9)      # kötél
	Leng.uj(self, tex, [Rect2(180, 100, 64, 15), Rect2(296, 121, 33, 12)], "log", 1.6, 1.2)      # zászlócskák
	Rajz.uj(self, -9, _hatul)
	var uv := [Rect2(22, 31, 25, 90), Rect2(50, 31, 25, 90), Rect2(92, 31, 25, 90), Rect2(120, 31, 25, 90)]
	Ablak.uj(self, uv, [{"mi": "vonat", "ido": 9.0, "y": 90.0, "c": "1c2436"}, {"mi": "roka", "ido": 9.0, "y": 121.0}, {"mi": "golya", "ido": 9.0, "y": 60.0}, {"mi": "macska", "ido": 12.0, "y": 121.0}], -9, 5.0)
	_anyu_a = Tancos.ANYU
	_arny = Sprite2D.new()
	_arny.centered = false
	_arny.offset = Vector2(-Tancos.KOZ, -Tancos.TALP - 1)
	_arny.modulate = Color(0.07, 0.05, 0.12, 0.42)
	_arny.material = _egyszinu()
	_arny.z_index = -8
	add_child(_arny)
	_sotet = ColorRect.new()
	_sotet.color = Color(0.03, 0.03, 0.05, 1.0)
	_sotet.size = Vector2(480, 270)
	_sotet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sotet.z_index = -6
	_anyu = Tancos.Alak.new(null, -7)
	_anyu.position = Vector2(AJTO, 205)
	_anyu.set_meta("mag", 78)
	add_child(_anyu)
	var ajto := AtlasTexture.new()      # a kitámasztott ajtószárny anyu előtt van
	ajto.atlas = t
	ajto.region = Rect2(463, 60, 17, 157)
	_ajto_elol = hatter(ajto, 1, -7)
	_ajto_elol.position = Vector2(463, 60)
	add_child(_sotet)
	for i in 6:
		var l := Tancos.Alak.new(null, 0 if LANY_Y[i] < 220.0 else 2)
		l.position = Vector2(LANY_X[i], LANY_Y[i])
		l.set_meta("mag", 58)
		l.set_meta("a", _alak(i))
		l.modulate = Color(0.72, 0.78, 0.86)
		add_child(l)
		_lany.append(l)
	_bl = Tancos.Alak.new(null, 1)
	_bl.position = Vector2(BLUEM_X, 226)
	_bl.set_meta("mag", 60)
	_bl.modulate.a = 0.0
	add_child(_bl)
	Rajz.uj(self, 4, _elol)
	_fedo = ColorRect.new()             # amíg csak a fejek látszanak
	_fedo.color = Color(0.03, 0.03, 0.05, 1.0)
	_fedo.position = Vector2(0, 84)
	_fedo.size = Vector2(480, 186)
	_fedo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fedo.z_index = 5
	add_child(_fedo)
	legkor({"feny": Vector2(420, 150), "sugar": Vector2(400, 220), "sotet": 0.22, "por": 0.5}, 480.0, 3)
	_zene = AudioStreamPlayer.new()
	_zene.stream = load("res://hang/torna.ogg")
	_zene.volume_db = -14.0
	add_child(_zene)
	_zene.finished.connect(_zene.play)      # körbejár
	bemenet = func(_e): pass
	if evek:
		# az évek a színházteremben kezdődnek, és tornateremben folytatódnak (Virág, 2026-12-25: a valóságban is így volt)
		_szinhaz = hatter(load("res://art/fejezet3/tabor_terem.png"), 1, -8)
		_szinhaz.material = ShaderMaterial.new()
		_szinhaz.material.shader = load("res://shaders/lekopik.gdshader")
		_ajto_elol.visible = false
		_csuszik = 1.0
		_fedo.visible = false
		_bl.modulate.a = 1.0
		for i in 6:
			_lany[i].position = Vector2(LANY_X[i], LANY_Y[i])
			_lany[i].modulate = Color.WHITE
		_rajzol(0.0)
		_evek()
		return
	_rajzol(0.0)
	_fut()

func _egyszinu() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	var s := Shader.new()
	s.code = "shader_type canvas_item;\nvarying vec4 m;\nvoid vertex() { m = COLOR; }\nvoid fragment() { COLOR = vec4(m.rgb, m.a * step(0.5, texture(TEXTURE, UV).a)); }"
	m.shader = s
	return m

func _alak(i: int) -> Dictionary:
	var g := _nemzedek * (0 if i == KICSI else 1)
	var a: Dictionary = Tancos.bluem(KOR[(i + g * 2) % 5] if i != KICSI else KOR[KICSI] + _nemzedek * 0.24)
	a.szoknya = 0.0
	var k := Level.kollega((i + g) % 6 if i != KICSI else i)
	a.haj = k.haj if k.haj != "" else "copf"
	a.hajsz = k.hajsz
	a.ruha = [["7a2652", "a8386e", "c85690"], ["1f566c", "286e82", "4aa4aa"], ["a85a1e", "e08a2a", "f6b85a"], ["30294d", "463e66", "675d86"], ["2c6638", "3f7e44", "62a052"], ["9c2438", "e0303c", "ff6a62"]][(i + g * 3) % 5 if i != KICSI else i]
	a.harisnya = [["1e1520", "2e1f2c", "45303e"], ["45303e", "644656", "7a4e56"], ["222a3e", "2e3a54", "3e4c6a"], ["1e1520", "2e1f2c", "45303e"], ["4a4e62", "7c8094", "b2b2bc"], ["222a3e", "3e4c6a", "52628a"]][(i + g) % 6 if i != KICSI else i]
	a.cipo = [["8e9c98", "d2d7cc", "fffbe6"], ["1e1520", "2e1f2c", "45303e"]][i % 2]
	return a

const Level := preload("res://scripts/level.gd")

func _tw(cel: Object, mi: String, ertek: Variant, ido: float) -> void:
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	tw.tween_property(cel, mi, ertek, ido)
	await tw.finished

func _fut() -> void:
	# a kollégák feje lejjebb csúszik, és testük lesz
	await var_(0.8)
	create_tween().tween_property(_fedo, "position:y", 280.0, 2.0).set_trans(Tween.TRANS_SINE)
	for l in _lany:
		create_tween().tween_property(l, "modulate", Color.WHITE, 1.7)
	await _tw(self, "_csuszik", 1.0, 1.7)
	Beall.hang("kattan", -6.0, 0.8)
	_zene.play()
	create_tween().tween_property(_bl, "modulate:a", 1.0, 0.5)
	await _tw(_sotet, "color:a", 0.0, 0.7)
	await var_(0.6)
	bemenet = _bem
	_szabad = true
	sugo("sug_ora")
	await _varj(3)
	_szabad = false
	sugo("")
	await var_(1.2)
	bemenet = Callable()
	await mond(_lany[2], "tt_1")
	await mond(_bl, "tt_2")
	await mond(_lany[2], "tt_3")
	valasz_x = 150.0
	var m := await Mondat.fut(self, _bl, [["tt_e1", ["tt_v1", "tt_v2"]], ["tt_e2", ["tt_v3", "tt_v4"]]], 30.0)
	await mond_szoveg(_bl, Mondat.szoveg(m))
	await mond(_lany[2], "tt_4")
	bemenet = _bem
	_szabad = true
	sugo("sug_ora")
	await _varj(_db + 2, 20.0)
	sugo("")
	# anyu kimegy
	_anyu_ott = 0.0
	for i in 4:
		Beall.hang("lepes", -14.0 - i * 3.0, 0.9)
		await var_(0.42)
	await var_(1.0)
	for i in [0, 3, 1, 4, 2]:
		_kedv[i] = 0.0
		_mit[i] = ["ul", "all", "gumi", "ul", "all"][i]
		await var_(0.75)
	_nez = 0.0
	sugo("sug_ora")
	await _varj(_db + 2, 12.0)
	sugo("")
	_repulo = 0.0
	await var_(2.6)
	_szabad = false
	bemenet = func(_e): pass
	await var_(1.0)
	# Bluem az ablakhoz fordul, és elkezdi, amit a táborban látott
	await _tw(self, "_bl_f", 180.0, 0.9)
	create_tween().tween_property(_zene, "volume_db", -34.0, 2.0)
	await var_(0.7)
	await _tw(self, "_bl_kar", 1.0, 3.0)
	await var_(1.3)
	for i in 3:
		Beall.hang("lepes", -20.0 + i * 3.0, 0.9)
		await var_(0.4)
	_anyu_ott = 1.0
	await var_(0.25)
	Beall.hang("dobban", -8.0)
	for i in 5:
		_mit[i] = ""
	_nez = 1.0
	await var_(0.9)
	await _tw(self, "_bl_f", 0.0, 0.8)
	await var_(2.0)
	# csak Bluem marad, fölemelt karral: innen a szóló folytatja
	_zene.finished.disconnect(_zene.play)
	_zene.stop()
	Beall.hang("kattan", -6.0, 0.7)
	_bl.z_index = 8
	_sotet.z_index = 7
	await _tw(_sotet, "color:a", 1.0, 0.25)
	await var_(1.6)
	await _tw(_bl, "modulate:a", 0.0, 0.8)
	vege.emit(null)

# Bluem huszonhat éves lesz, a lányok cserélődnek; csak a legkisebb marad, és ő is felnő (később ő viszi a csoportot).
# A végén anyu nincs ott, Bluem az ablaknak fordulva fölemeli a karját, és a sor vele mozdul. Ő nem látja, a játékos igen.
func _evek() -> void:
	_zene.play()
	await _tw(_sotet, "color:a", 0.0, 0.7)
	bemenet = _bem
	_szabad = true
	sugo("sug_ora")
	for n in 4:
		if n < 2:      # két évad alatt kopik le a színház
			create_tween().tween_method(func(v: float): _szinhaz.material.set_shader_parameter("k", v), n * 0.5, n * 0.5 + 0.5, 3.0)
		await _varj(_db + (2 if n == 0 else 1), 8.0)
		await var_(1.6)
		sugo("")
		if n == 3:
			break
		await var_(0.9)
		Beall.hang("kattan", -10.0, 0.8)
		await _tw(_sotet, "color:a", 0.96, 0.12)
		_nemzedek += 1
		_ajto_elol.visible = true
		_bl_kor = [0.7, 0.86, 1.0][n]
		for i in 6:
			_lany[i].set_meta("a", _alak(i))
		await var_(0.25)
		await _tw(_sotet, "color:a", 0.0, 0.3)
	_anyu_ott = 0.0
	for i in 4:
		Beall.hang("lepes", -14.0 - i * 3.0, 0.9)
		await var_(0.42)
	for i in [1, 4, 0, 2, 3]:
		_kedv[i] = 0.0
		_mit[i] = ["all", "ul", "gumi", "all", "ul"][i]
		await var_(0.5)
	_nez = 0.0
	await _varj(_db + 1, 6.0)
	_szabad = false
	bemenet = func(_e): pass
	await var_(1.2)
	create_tween().tween_property(_zene, "volume_db", -40.0, 2.5)
	await _tw(self, "_bl_f", 180.0, 0.9)
	await var_(0.6)
	create_tween().tween_property(self, "_bl_kar", 1.0, 3.4).set_trans(Tween.TRANS_SINE)
	await var_(0.7)
	for i in [KICSI, 3, 1, 4, 0, 2]:
		_mit[i] = ""
		create_tween().tween_method(func(v: float): _sor_kar[i] = v, 0.0, 1.0, 2.2).set_trans(Tween.TRANS_SINE)
		await var_(0.45)
	await var_(4.2)
	for i in 6:
		create_tween().tween_method(func(v: float): _sor_kar[i] = v, 1.0, 0.0, 1.3).set_trans(Tween.TRANS_SINE)
	await _tw(self, "_bl_kar", 0.0, 1.5)
	await var_(0.5)
	await _tw(self, "_bl_f", 0.0, 0.9)
	await var_(2.4)
	_zene.finished.disconnect(_zene.play)
	_zene.stop()
	vege.emit(null)

func _varj(n: int, legfoljebb := 40.0) -> void:
	var t := _ido
	while _db < n and _ido - t < legfoljebb:
		await get_tree().process_frame

func _bem(e: InputEvent) -> void:
	if not _szabad or e.is_echo():
		return
	var m := ""
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var d: Vector2 = e.position - Vector2(BLUEM_X, 192)
		m = "kor" if d.length() < 18.0 else ("jobbra" if d.x > 0.0 else "balra") if absf(d.x) > absf(d.y) else "fel" if d.y < 0.0 else "le"
	else:
		for k in ["fel", "le", "balra", "jobbra"]:
			if e.is_action_pressed(k):
				m = k
		if e.is_action_pressed("ok"):
			m = "kor"
	if m == "" or (not _esem.is_empty() and _ido - float(_esem[-1][0]) < 0.42):
		return
	_esem.append([_ido, m])
	_db += 1
	Beall.hang("betu", -14.0, {"fel": 1.5, "le": 0.7, "balra": 0.9, "jobbra": 1.2, "kor": 1.05}[m])

# anyu retró gyerektornája
const MOZ := {
	"fel": {"k1": 172.0, "a1": 178.0, "k2": 164.0, "a2": 172.0, "s1": 12.0, "s2": 12.0, "hd": -12.0},
	"le": {"t": 16.0, "c1": 78.0, "l1": -40.0, "c2": 72.0, "l2": -46.0, "k1": 92.0, "a1": 90.0, "k2": 88.0, "a2": 86.0},
	"balra": {"t": 82.0, "hd": 30.0, "k1": 10.0, "a1": 4.0, "k2": 4.0, "a2": 0.0, "c1": -6.0, "l1": -6.0, "c2": -8.0, "l2": -8.0},
	"jobbra": {"c1": 74.0, "l1": 70.0, "s1": 84.0, "k1": 96.0, "a1": 92.0, "k2": -70.0, "a2": -66.0, "t": -6.0, "r": 1.0},
}
const UL := {"t": 18.0, "hd": 14.0, "c1": 142.0, "l1": 22.0, "c2": 134.0, "l2": 14.0, "k1": 58.0, "a1": 84.0, "k2": 52.0, "a2": 80.0, "r": 1.0}
const ACS := {"t": -4.0, "k1": -14.0, "a1": 58.0, "k2": -10.0, "a2": 52.0, "c1": 8.0, "l1": 2.0}

# mit csinál a figura, ha ennyivel van elmaradva; mer: mekkorát
func _tartas(kesik: float, mer: float) -> Dictionary:
	var alap := Tancos._teljes({"t": sin(_ido * 5.9) * 1.2})
	if mer <= 0.0:
		return alap
	for i in range(_esem.size() - 1, -1, -1):
		var u: float = _ido - kesik - float(_esem[i][0])
		if u < 0.0:
			continue
		if u > 0.85:
			return alap
		if _esem[i][1] == "kor":
			var f := smoothstep(0.0, 0.8, u) * 360.0 * (1.0 if mer > 0.6 else 0.4)
			alap.k1 += f
			alap.a1 = alap.k1 + 6.0
			alap.k2 += f
			alap.a2 = alap.k2 + 6.0
			alap.kor = 1.0
			return alap
		return Tancos.kever(alap, Tancos._teljes(MOZ[_esem[i][1]]), mer)
	return alap

func _kozelit(nev: Variant, cel: Dictionary, dt: float, seb := 11.0) -> Dictionary:
	if not _p.has(nev):
		_p[nev] = cel.duplicate()
	var p: Dictionary = _p[nev]
	var u := 1.0 - exp(-dt * seb)
	for k in Tancos.ALAP:
		var d: float = float(cel[k]) - float(p[k])
		if k in ["k1", "k2", "a1", "a2"] and absf(d) > 200.0:      # körzés után nem teker vissza
			p[k] += 360.0 * signf(d)
			d = float(cel[k]) - float(p[k])
		p[k] = float(p[k]) + d * (1.0 if cel.has("kor") and k in ["k1", "k2", "a1", "a2"] else u)
	return p

func _process(dt: float) -> void:
	super._process(dt)
	dt = minf(dt, 0.05)
	_ido += dt
	if _anyu_ott > 0.5 or _kedv[2] > 0.0 or _sor_kar[2] > 0.0:
		_ora += dt
	_gumi = fposmod(_gumi + dt * 0.42, 1.0)
	if _repulo >= 0.0:
		_repulo += dt
	var ax := AJTO if _anyu_ott > 0.5 else 486.0
	_anyu.position.x = move_toward(_anyu.position.x, ax, dt * 38.0)
	_kep_ido -= dt
	if _kep_ido <= 0.0:
		_rajzol(1.0 / 20.0 - _kep_ido)
		_kep_ido = 1.0 / 20.0

func _rajzol(dt: float) -> void:
	# anyu kezdi
	var a := _tartas(0.0, 1.0)
	var megy := absf(_anyu.position.x - AJTO) > 1.0
	a.f = 180.0
	if megy:
		var w := _anyu.position.x / 34.0 * TAU
		a.f = 0.0 if _anyu_ott < 0.5 else 180.0
		a.c1 = sin(w) * 22.0
		a.c2 = -sin(w) * 22.0
		a.l1 = a.c1 - maxf(0.0, cos(w)) * 30.0
		a.l2 = a.c2 - maxf(0.0, -cos(w)) * 30.0
		a.k1 = -sin(w) * 18.0
		a.k2 = sin(w) * 18.0
		a.a1 = a.k1 + 12.0
		a.a2 = a.k2 + 12.0
	_anyu.visible = _anyu.position.x < 484.0
	_anyu.rajz(_kozelit("anyu", a, dt, 13.0), _anyu_a)
	_arny.texture = _anyu.tex
	_arny.visible = _anyu.visible and _anyu.position.x < 470.0
	_arny.transform = Transform2D(Vector2(0.42, 0.3), Vector2(2.3, -0.42), _anyu.position + Vector2(-3, 2))
	# Bluem egy kicsivel utána
	var b := _tartas(0.13, 1.0)
	b.f = _bl_f
	if _bl_kar > 0.0:
		b = Tancos.kever(b, Tancos._teljes({"k1": 156.0, "a1": 186.0, "k2": 20.0, "a2": 40.0, "s1": 60.0, "s2": 60.0, "hd": -10.0, "t": -3.0, "f": _bl_f}), _bl_kar)
	_bl.rajz(_kozelit("bluem", b, dt), Tancos.bluem(_bl_kor))
	for i in 6:
		var l := _tartas(0.42 + i * 0.07, _kedv[i] * (0.86 + 0.06 * (i % 3)))
		if _mit[i] == "ul":
			l = Tancos._teljes(UL)
			l.hd += sin(_ido * 1.1 + i) * 5.0
		elif _mit[i] in ["all", "gumi"]:
			l = Tancos._teljes(ACS)
			l.hd += sin(_ido * 0.9 + i * 2.0) * 6.0
		if _sor_kar[i] > 0.0:
			l = Tancos.kever(l, Tancos._teljes({"k1": 156.0, "a1": 184.0, "k2": 16.0, "a2": 34.0, "s1": 50.0, "s2": 50.0, "hd": -9.0}), _sor_kar[i])
		elif not evek and i == KICSI and _bl_kar > 0.0:      # ő látja, és utánozza
			l = Tancos.kever(l, Tancos._teljes({"k1": 154.0, "a1": 180.0, "s1": 40.0, "s2": 40.0, "hd": -8.0}), smoothstep(0.25, 1.0, _bl_kar))
		l.f = 180.0 + 24.0 * _nez if _mit[i] == "" else 180.0
		l.hf = _nez * (0.0 if i == KICSI and _anyu_ott < 0.5 else 1.0)
		if i in [0, 3] and _mit[i] != "":      # egymás felé fordulnak
			l.hf = 1.0 if i == 0 else 0.0
		l.hf *= 0.56
		if _csuszik < 1.0:                      # még kollégák: szemből
			l.f = 270.0 - 66.0 * smoothstep(0.55, 1.0, _csuszik)
			l.hf = 0.56 * _nez * smoothstep(0.7, 1.0, _csuszik)
			_p.erase(i)
			_lany[i].position.y = lerpf(_teto(i), LANY_Y[i], _csuszik)
		_lany[i].rajz(_kozelit(i, l, dt, 9.0), _lany[i].get_meta("a"))

# ahol a fej pont ott van, ahol a kollégáé volt
func _teto(i: int) -> float:
	var k: Dictionary = Tancos.csontok(Tancos._teljes({"f": -90.0}), _lany[i].get_meta("a"))
	return 71.0 + (Tancos.TALP - float(k.fej.y))

func _hatul(r: Rajz) -> void:
	# a falióra másodpercmutatója a zenével jár; ha senki nem figyel, megáll
	var s := floorf(_ora * 2.0) / 2.0 * TAU / 12.0
	Kocka.vonal(r, Vector2(178.5, 46.5), Vector2(178.5, 46.5) + Vector2(sin(s), -cos(s)) * 6.0, Color("c23446"), 1.0)
	r.p(178, 41, 1, 6, Color("43362a"))
	r.p(178, 46, 5, 1, Color("43362a"))
	if _zene.playing:
		var b := fposmod(_ido * 1.87, 1.0) < 0.3
		r.p(20 if b else 21, 175 if b else 176, 5 if b else 3, 5 if b else 3, Color("7c8094"))
	# az évszakok az ablakban: hó, tavasz, nyári este
	if _nemzedek > 0:
		for x in [22, 92]:
			for tab in [Rect2(x, 31, 25, 31), Rect2(x + 28, 31, 24, 31), Rect2(x, 64, 25, 57), Rect2(x + 28, 64, 24, 57)]:
				if _nemzedek != 1:
					r.p(tab.position.x, tab.position.y, tab.size.x, tab.size.y, [Color(0.5, 0.8, 0.5, 0.2), Color(1.0, 0.55, 0.3, 0.34)][_nemzedek - 2])
				else:
					for q in 9:
						var h := Vector2(fposmod(q * 17.0 + sin(r.t + q) * 3.0, tab.size.x), fposmod(q * 23.0 + r.t * (9.0 + q % 3 * 3.0), tab.size.y))
						r.p(tab.position.x + floorf(h.x), tab.position.y + floorf(h.y), 1, 1, Color(0.95, 0.97, 1.0))
	# Bluem körül fény: a gimi, a szabadság reménye. Évről évre tágasabb, és fölfelé szállnak benne a porszemek.
	if _bl:
		var no := 0.35 if not evek else 0.55 + 0.15 * _nemzedek
		no = (no + 0.35 * _bl_kar) * _bl.modulate.a
		var ko := _bl.position + Vector2(0, -34)
		Ragyogas.fenyfolt(r, ko, 150, 150, Color(1.0, 0.86, 0.55, 0.34 * no))
		Ragyogas.fenyfolt(r, ko, 84, 104, Color(1.0, 0.93, 0.7, 0.42 * no))
		Ragyogas.fenyfolt(r, _bl.position, 120, 22, Color(1.0, 0.9, 0.6, 0.55 * no))
		for i in 12:
			var u := fposmod(r.t * (0.07 + 0.01 * (i % 4)) + i * 0.29, 1.0)
			r.p(ko.x + sin(i * 2.7) * 38.0 + sin(r.t * 0.6 + i) * 5.0, ko.y + 40.0 - u * 100.0, 1, 1 + i % 2, Color(1.0, 0.95, 0.75, no * sin(u * PI)))
	# a folyosó fénye a padlón
	for y in range(207, 262):
		var u := (y - 207) / 55.0
		r.p(392.0 - u * 118.0, y, 66.0 + u * 58.0, 1, Color(1.0, 0.83, 0.5, 0.24 * (1.0 - u * 0.8) * _ajtofeny))

func _elol(r: Rajz) -> void:
	for i in 6:
		if _mit[i] == "gumi":      # rágógumi: nő, kipukkad
			var q: Dictionary = Tancos.csontok(_p[i], _lany[i].get_meta("a"))
			var f: Vector2 = q.fej + _lany[i].position - Vector2(Tancos.KOZ, Tancos.TALP + 1)
			var m := roundf(clampf(_gumi * 9.0 - 2.0, 0.0, 6.0))
			if m > 0.0 and _gumi < 0.93:
				r.p(f.x - 4.0 - m, f.y - m / 2.0 + 2.0, m, m, Color("f0bba8"))
				r.p(f.x - 3.0 - m, f.y - m / 2.0 + 1.0, maxf(m - 2.0, 1.0), m + 2.0, Color("d6929e"))
				r.p(f.x - 3.0 - m, f.y - m / 2.0 + 2.0, 1, 1, Color("fff0d0"))
	if _repulo >= 0.0 and _sotet.color.a < 0.5:      # egy papírrepülő a sor végéről, Bluem lába elé
		var u := minf(_repulo / 2.4, 1.0)
		var h := Vector2(lerpf(338.0, 134.0, u), lerpf(196.0, 238.0, u * u) - sin(u * PI) * 74.0 + sin(u * 14.0) * 4.0 * (1.0 - u))
		Level.repulo(r, h, 1.0, true)
