extends Jelenet
# A ház: hosszmetszet, két nappali, két tévé, egy antenna (Virág, 2026-12-26; docs/fejezetek/07-otletek-haromszintes-haz.md).
# 1. péntek este: Bluem a padláson forgatja a rudat; amelyik szinten tiszta a kép, a másikon havazik. 2. hétvége nappal.
# 3. évekkel később: elkészül a Bluemnek szánt padlásszoba, aztán megtelik anyu babáival; Bluem sosem lakik ott, elköltözik. A lépcsőház egyetlen út (UT), Bluem azon jár.

const UT := [Vector2(404, 256), Vector2(80, 256), Vector2(146, 189), Vector2(402, 189), Vector2(336, 117), Vector2(118, 117)]
const PAPAKICSI := preload("res://art/haz/papa_kicsi.png")
const PADLO := [256.0, 189.0, 117.0]
const SAMLI := 246.0
const FENT := [[0, 1, 2, 3, 4, 5, 4, 3, 2, 1, 0, 1], [6, 7, 8, 9, 7, 6, 8, 9, 10, 11, 10, 11, 10, 11]]
const LENT := [12, 13, 14, 15, 16, 17, 18, 19]
const EGYUTT := [32, 33, 34, 35, 36, 37, 38, 39]
const VERSENY := [26, 27, 28, 29, 30, 31]
const FOCI := [40, 41, 42, 43, 44, 45]
const GOL := [46, 47]
const VIDRA := [20, 21, 22, 23, 24, 25]

var foci := -1               # próbához: 1 mindig meccs, 0 mindig verseny; magától véletlen
var nappal := false          # próbához: a hétvégétől
var ejjel := false          # próbához: a szobája estéje
var osszeall := false        # próbához: Bluem már a rúdnál áll
var robogos := false        # a menüből: a robogós fiútól
var indul := false          # próbához: az utolsó évtől
var innen := 0               # mentésből: 1 hétvége, 2 a szobája, 3–5 a későbbi évek
var evek := false            # próbához: a kész padlástól
var _resz := 1
var csak := 0                # melyik darabja kell: 1 a péntek és a szombat, 3 csak a péntek, 2 a szobája és a robogós fiú, 0 a többi
var _bl: AnimatedSprite2D
var _s := 0.0                # hol tart az úton
var _celpontja := -1.0
var _celdolog := {}
var _tart := 0.0             # a lenyomva tartott irány a fordulóban is ugyanaz marad
var _tartx := 0.0
var _seb_ := 0.0
var _szabad := false
var _dolgok: Array = []
var _haz: Sprite2D
var _eg: Sprite2D
var _feny: ShaderMaterial
var _figyel := Vector3.ONE
var _szint := Vector3(0.8, 0.8, 0.0)
var _tv: Array = []          # 0: lent, 1: fent
var _tvzaj := [1.0, 1.0]
var _tvbe := [1.0, 1.0]
var _hangs: Array = []
var _hos: Array = []
var _csalad := {}
var _ulo: Sprite2D           # Bluem ülve
var _ul := false
var _fog := false
var _szog := 1.0
var _allas := ""
var _varallas := ""
var _allasido := 0.0
var _kialtva := {}
var _nevet := 0.0
var _egyszer := false        # összeállt-e a két műsor
var _ult := 0
var _t := 0.0
var _nyikor := 0.0
var _fogido := 0.0
var _lent := false
var _allatok: Texture2D = load("res://art/haz/haz_allatok.png")
var _macska := {"hol": Vector2(196, 117), "kep": 0, "simi": 0.0}
var _perzsa := 0.0
var _pinty := 0.0
var _kutya := {"x": 34.0, "cel": 34.0, "bal": false}
var _dio: Array = []
var _kabat := 0.0
var _kabatlatta := false
var _parazs := 0.0
var _fedo: ColorRect
var _kam: Camera2D
var _sepru := 0.0
var _kalap := false
var _fujt := 0.0            # Bluem belefúj papa szájharmonikájába
var _ures := false          # évtizedekkel később: nincs már se pinty, se cica
var _babak: Array = []       # [{p: talp, k: melyik, agy: az ágyon ül-e, hova, t: mozdul, l: pislog}]
var _babatex: Texture2D = load("res://art/haz/haz_babak.png")
var _kor := 0
var _fal := 0.0              # a szobája falán át halkabb a tévé
var _csuk := 0.0             # a szobája ajtaja a nappaliból: becsukja, aztán valaki kinyitja
var _lerakott := 0
var _borond := Vector2(-99, -99)
var _bpislog := 0.0
signal _allj_fel

func _ready() -> void:
	super._ready()
	_eg = hatter(load("res://art/haz/haz_eg.png"), 1, -12)
	_haz = hatter(load("res://art/haz/haz_metszet.png"), 1, -10)
	for s in [_eg, _haz]:
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, 480, 270)
	for i in 2:
		var r := ColorRect.new()
		r.position = Vector2(165, 206 if i == 0 else 138)
		r.size = Vector2(44, 33)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.z_index = 6
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/teve.gdshader")
		m.set_shader_parameter("lap", load("res://art/haz/haz_teve.png"))
		m.set_shader_parameter("lap2", load("res://art/dupla/haz_teve.png"))
		r.material = m
		add_child(r)
		_tv.append(m)
		for l in [_hangs, _hos]:
			var p := AudioStreamPlayer.new()
			p.volume_db = -60.0
			add_child(p)
			l.append(p)
		_szol(_hos[i], "havas", 0.94 + i * 0.1)
	Rajz.uj(self, -8, _hatul_rajz)
	Rajz.uj(self, 1, _baba_rajz)
	Rajz.uj(self, 3, _elol_rajz)
	Rajz.uj(self, 7, _fent_rajz)
	var f := ColorRect.new()
	f.size = Vector2(480, 270)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	f.z_index = 5
	_feny = ShaderMaterial.new()
	_feny.shader = load("res://shaders/haz_feny.gdshader")
	f.material = _feny
	add_child(f)
	for a in [["anyu", 288.0, 189.0], ["apu_nyar", 312.0, 189.0], ["papa_nyar", 280.0, 256.0], ["nagyi_nyar", 320.0, 256.0]]:
		_csalad[a[0].left(4)] = _leul(a[0], a[1], a[2])
	_kam = Camera2D.new()
	_kam.position = Vector2(240, 135)
	add_child(_kam)
	_kam.make_current()
	_fedo = ColorRect.new()
	_fedo.color = Color(0.03, 0.03, 0.05, 0.0)
	_fedo.size = Vector2(480, 270)
	_fedo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(_fedo)
	Rajz.uj(ui, 5, _pont_rajz)
	_resz = 3 if robogos or evek or indul or ejjel or innen > 1 else 2 if nappal or innen == 1 else 1
	_forog()

func _leul(nev: String, x: float, talp: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://art/haz/%s_ul.png" % nev)
	s.hframes = 3
	s.flip_h = true
	var h := s.texture.get_height()
	s.position = Vector2(x, talp)
	s.offset = Vector2(0, h / 2.0 - (46 if h == 48 else 61))
	s.set_meta("mag", 35 if h == 48 else 46)
	s.set_meta("y", talp)
	add_child(s)
	return s

func _szol(p: AudioStreamPlayer, nev: String, mag := 1.0) -> void:
	p.stream = Beall.koros(nev)
	p.pitch_scale = mag
	p.play()

# --- az út ---
func _hossz(i: int) -> float:
	return UT[i].distance_to(UT[i + 1])

func _hol(s: float) -> Array:      # [pont, szakasz]
	for i in UT.size() - 1:
		var l := _hossz(i)
		if s <= l or i == UT.size() - 2:
			return [UT[i].lerp(UT[i + 1], clampf(s / l, 0.0, 1.0)), i]
		s -= l
	return [UT[-1], UT.size() - 2]

func _itt(szint: int, x: float) -> float:
	var s := 0.0
	for i in szint * 2:
		s += _hossz(i)
	return s + absf(x - UT[szint * 2].x)

func _vegig() -> float:
	return _itt(2, UT[-1].x)

func _meddig() -> float:      # a tető legszéle alá felnőtt már guggolva sem fér be
	return _vegig() - (12.0 if _bl and _bl.get_meta("mag") > 50 else 0.0)

func _emelet() -> int:
	var y: float = _hol(_s)[0].y
	return 0 if y > 222.0 else 1 if y > 153.0 else 2

func _kozel(v: Vector2) -> float:      # az út kattintáshoz legközelebbi pontja
	var jo := 0.0
	var d := 1e9
	var s := 0.0
	while s <= _meddig():
		var p: Vector2 = _hol(s)[0] - Vector2(0, 20)
		var q := Vector2(p.x - v.x, (p.y - v.y) * 1.6).length()
		if q < d:
			d = q
			jo = s
		s += 3.0
	return jo

func _dolog(szint: int, x: float, r: Rect2, fn: Callable, kell := Callable()) -> void:
	if not Beall.allat and (fn == _simogat or fn == _simogat2 or fn == _csiripel):
		return
	_dolgok.append({"s": _itt(szint, x), "r": r, "fn": fn, "kell": kell})

func _el(d: Dictionary) -> bool:
	return not d.kell.is_valid() or d.kell.call()

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_teve(dt)
	_babahang(dt)
	_antenna(dt)
	_mozog(dt)
	_nagyitas(dt)
	_dupla()
	_nevet = maxf(0.0, _nevet - dt)
	_gol = maxf(0.0, _gol - dt)
	if _meccsh:
		_meccsh.volume_db = maxf(_hangs[1].volume_db + 3.0, -30.0 if _resz == 2 else -70.0)      # a gól lentre is lehallatszik
	for k in _csalad:
		var s: Sprite2D = _csalad[k]
		var i: int = _csalad.keys().find(k)
		s.position.y = s.get_meta("y") - (1.0 if _nevet > 0.0 and fposmod(_t * (5.0 + i * 0.4), 1.0) < 0.5 else 0.0)
	_macska.simi = maxf(0.0, _macska.simi - dt)
	_perzsa = maxf(0.0, _perzsa - dt)
	_pinty = maxf(0.0, _pinty - dt)
	_kabat = maxf(0.0, _kabat - dt)
	_parazs = maxf(0.0, _parazs - dt)
	_sepru = maxf(0.0, _sepru - dt)
	_bpislog = maxf(0.0, _bpislog - dt)
	_csuk = maxf(0.0, _csuk - dt)
	for b in _babak:
		b.l = maxf(0.0, b.l - dt)
		b.p = b.p.move_toward(b.hova, 150.0 * dt)
	if absf(_kutya.cel - _kutya.x) > 1.0:
		_kutya.bal = _kutya.cel < _kutya.x
		_kutya.x = move_toward(_kutya.x, _kutya.cel, 95.0 * dt)
	for d in _dio.duplicate():
		_gurul(d, dt)
	if _bl:
		_teve_ele(_bl)
		_fejet_le(_bl, 2 if _guggol else -1)
	_feny.set_shader_parameter("szint", _szint)
	var cel := Vector3.ONE
	if _kam and _kam.zoom.x > 1.5 and (_bl or _ulo):
		var itt: float = _ulo.position.y if _ul and _ulo else _bl.position.y if _bl else 189.0
		cel = Vector3(1.0 if itt > 196.0 else 0.34, 1.0 if itt > 122.0 and itt <= 226.0 else 0.34, 1.0 if itt <= 146.0 else 0.3)
	_figyel = _figyel.lerp(cel, minf(1.0, dt * 4.0))
	_feny.set_shader_parameter("figyel", _figyel)
	_feny.set_shader_parameter("alak", Vector2(385, 96) if _resz == 3 else _bl.position - Vector2(0, 22) if _bl and _bl.visible else _ulo.position - Vector2(0, 22) if _ulo else Vector2(-99, -99))
	_feny.set_shader_parameter("hold", 1.0 if _resz == 1 else 0.0)

# a képernyők a fényréteg fölött vannak: aki épp a tévé előtt megy el, az is oda kerül, különben mögé bújna
func _teve_ele(f: AnimatedSprite2D) -> void:
	var y := f.position.y
	var elotte := absf(f.position.x - 189.0) < 40.0 and ((y > 180.0 and y < 194.0) or (y > 246.0 and y < 260.0))
	f.z_index = 7 if elotte else 2
	var v := lerpf(0.42, 0.96, clampf(_szint.y if y < 200.0 else _szint.x, 0.0, 1.0)) if elotte else 1.0
	var c := Color(v, v, minf(v * 1.04, 1.0))
	f.modulate = Color(c.r, c.g, c.b, f.modulate.a)

func _mozog(dt: float) -> void:
	if _bl == null or not _szabad or _fog or _ul:
		_seb_ = 0.0
		return
	var i: int = _hol(_s)[1]
	var ix := signf(UT[i + 1].x - UT[i].x)
	var dx := Input.get_axis("balra", "jobbra")
	var dy := Input.get_axis("le", "fel")
	var ir := 0.0
	if absf(dx) > 0.3:
		if signf(dx) != _tartx:
			_tartx = signf(dx)
			_tart = _tartx * ix
		ir = _tart
	else:
		_tartx = 0.0
	if ir == 0.0 and absf(dy) > 0.3:
		var lepcson: bool = i % 2 == 1
		for k in [1, 2, 3, 4]:
			var v := 0.0
			for q in k:
				v += _hossz(q)
			if absf(_s - v) < 18.0 and signf(dy) == (1.0 if k % 2 == 1 else -1.0):
				lepcson = true
		if lepcson:
			ir = signf(dy)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):      # nyomva tartva végig követi az egeret, akkor is, ha közben megállt valaminél
		_nyomva = maxf(_nyomva, 0.0) + dt
		# a rövid kattintás lassú gépen se vesszen el: a kijelölt dolog csak húzásra engedi el
		if _nyomva > 0.35 and (_celdolog.is_empty() or get_viewport().get_mouse_position().distance_to(_nyomas_hely) > 12.0):
			_celdolog = {}
			_celpontja = _kozel(vilag(get_viewport().get_mouse_position()))
	else:
		_nyomva = -1.0
	if ir != 0.0:
		_celpontja = -1.0
		_celdolog = {}
	elif _celpontja >= 0.0:
		if absf(_celpontja - _s) < 2.0:
			_celpontja = -1.0
			if not _celdolog.is_empty():
				var d := _celdolog
				_celdolog = {}
				_csinal(d)
				return
		else:
			ir = signf(_celpontja - _s)
	var max_ := 96.0 if i % 2 == 0 else 68.0
	_seb_ = move_toward(_seb_, ir * max_, (700.0 if ir != 0.0 else 900.0) * dt)
	if _seb_ == 0.0:
		if _bl.animation == "walk":
			allj(_bl)
		return
	var uj := clampf(_s + _seb_ * dt, 0.0, maxf(_s, _meddig()))
	if _celpontja >= 0.0 and signf(_celpontja - uj) != ir:
		uj = _celpontja
	if uj == _s:
		_seb_ = 0.0
		allj(_bl)
		return
	_s = uj
	var h := _hol(_s)
	_bl.position = h[0]
	_bl.flip_h = _seb_ * signf(UT[h[1] + 1].x - UT[h[1]].x) < 0.0
	if _bl.animation != "walk":
		_bl.play("walk")
	if _resz == 1 and not _kabatlatta and _emelet() == 2 and absf(_bl.position.x - 226.0) < 26.0:
		_kabatlatta = true
		_kabat = 2.4
		Beall.hang("lepes", -22.0, 0.5)

# közelebb: Z, vagy az egér görgője; a kép Bluemet követi (Virág, 2026-12-27)
func _dupla() -> void:
	var d: bool = _kam != null and _kam.is_current() and _kam.zoom.x > 1.5
	Dupla.rendez(self, d)
	for m in _tv + [_feny]:
		m.set_shader_parameter("n", 2.0 if d else 1.0)

func _exit_tree() -> void:
	Dupla.be = false

# A ház csak érkezéskor látszik egészben; utána közelről, szobáról szobára megyünk Bluemmel (Virág, 2026-12-29: a sok perc ugyanabban a metszetben).
# A nagyító gomb és a görgő bármikor visszahozza az egészet. Az antennánál a két tévé miatt a teljes ház kell.
var _nagyc := 1.0
var _kovp := Vector2.ZERO
var _egeszben := 3.0         # ennyi ideig marad még távol a kép; negatív: már közel ment
func _nagyitas(dt: float) -> void:
	if _kam == null or not _kam.is_current() or _ul or _beszel or _bl == null or not _bl.visible:
		if _kam:      # amíg más mozgatja a képet (ülés, beszéd), a követés onnan folytatja majd, ahol a kép éppen áll
			_kovp = _kam.position
		return
	if _egeszben > 0.0 and _szabad and not _fog and not (_resz == 1 and not _forgatta):
		_egeszben -= dt
		if _egeszben <= 0.0:
			_nagyc = 2.0
	var kell := 1.0 if _fog else _nagyc
	var hova := _bl.position - Vector2(0, 26)
	if _kam.zoom.x != kell:      # egész nagyítás, rövid sötéttel: menet közben sem torzulnak a képpontok
		_kovp = hova
		ugrik(_kam, kell, hova if kell > 1.0 else Vector2(240, 135))
		return
	if kell == 1.0:
		return
	_kovp = _kovp.lerp(hova, minf(1.0, dt * 5.0))
	var fel := Vector2(240, 135) / kell
	_kam.position = (_kovp.clamp(fel, Vector2(480, 270) - fel) * kell).round() / kell

func _tavol() -> void:      # új rész, új év: előbb az egész ház
	_nagyc = 1.0
	_egeszben = 3.0
	if _kam and _kam.zoom.x != 1.0:
		_kam.zoom = Vector2.ONE
		_kam.position = Vector2(240, 135)

func _unhandled_input(e: InputEvent) -> void:
	if _szabad and not _ul and not _fog and _bl != null:
		var g: int = e.button_index if e is InputEventMouseButton and e.pressed else 0
		if e.is_action_pressed("nagyit"):
			_nagyc = 2.0 if _nagyc < 1.5 else 1.0      # csak kétszeres van: ahhoz van nagyban megrajzolva minden
		elif g == MOUSE_BUTTON_WHEEL_UP:
			_nagyc = 2.0
		elif g == MOUSE_BUTTON_WHEEL_DOWN:
			_nagyc = 1.0
	var katt: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	var ok := e.is_action_pressed("ok")
	var elenged: bool = e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT      # nyomva tartva forgat; a rövid kattintás lejjebb a házban elengedi
	if _fog:
		if ok or e.is_action_pressed("vissza") or e.is_action_pressed("le") or (_fogido > 0.4 and elenged and _nyomott < 0.22 and _huzott < 6.0 and absf(vilag(e.position).x - 152.0) > 26.0 and vilag(e.position).y > 122.0):
			get_viewport().set_input_as_handled()
			_enged()
		return
	if _ul:
		if (_resz != 3 or _papakep) and (ok or katt or e.is_action_pressed("vissza")):
			get_viewport().set_input_as_handled()
			_allj_fel.emit()
		return
	if not _szabad or _bl == null:
		return
	if ok:
		var jo := {}
		for d in _dolgok:
			if _el(d) and absf(d.s - _s) < 16.0 and (jo.is_empty() or absf(d.s - _s) < absf(jo.s - _s)):
				jo = d
		if not jo.is_empty():
			get_viewport().set_input_as_handled()
			_csinal(jo)
	elif katt:
		var v := vilag(e.position)
		if Rect2(_kutya.x - 18, 246, 36, 24).has_point(v):
			_kutyafut()
			return
		_nyomva = 0.0
		_nyomas_hely = e.position
		_celdolog = {}
		for d in _dolgok:
			if _el(d) and d.r.has_point(v):
				_celdolog = d
				_celpontja = d.s
				return
		_celpontja = _kozel(v)

# Mióta nem csinált semmit. Aki elakad, annál is továbbmegy az idő; kiírás nincs róla (Virág, 2026-12-28).
var _tetlen := 0.0
func magatol() -> bool:      # aki elakad: Bluem magától elindul ahhoz, ami továbbvisz (a kép bezárul, ha épp egy nyitva maradt)
	if _papakep:
		_allj_fel.emit()
		return true
	if _szabad and _bl != null and not _ul and not _fog and not _beszel:
		if _celpontja < 0.0:
			for d in _dolgok:
				if _el(d) and _fodolog(d):
					_celdolog = d
					_celpontja = d.s
					break
		return true      # ha nincs hová, az este magától ér véget; egy odaküldött gomb csak visszaültetné
	return super.magatol()

func _elakadt(mp := 28.0) -> bool:
	# csak a valódi tétlenség számít: aki megy, vagy épp nyomott valamit, attól nem veszik el az irányítást (Virág, 2026-12-29: „befagy”)
	if _ul or _fog or _beszel or not _szabad or _papakep or _megy_e() or Beall.tetlen < 0.3:
		_tetlen = 0.0
	else:
		_tetlen += get_process_delta_time()
	if _tetlen > mp and Beall.magatol_be:
		_tetlen = 0.0
		return true
	return false

func _megy_e() -> bool:
	return _seb_ != 0.0 or _celpontja >= 0.0

func _csinal(d: Dictionary) -> void:
	_tetlen = 0.0
	_celpontja = -1.0
	_seb_ = 0.0
	allj(_bl)
	Beall.cimkek += 1
	d.fn.call()

# a ferde tető alatt lehúzza a fejét, a szélénél guggolva jár (Virág, 2026-12-27)
func _fejet_le(f: AnimatedSprite2D, kell := -1) -> void:
	if not f.has_meta("gugg"):
		var a := f.sprite_frames.resource_path.trim_suffix(".tres")
		var g := [f.sprite_frames]
		for v in ["_g1", "_g2"]:
			if ResourceLoader.exists(a + v + ".tres"):
				g.append(load(a + v + ".tres"))
		f.set_meta("gugg", g)
	var l: Array = f.get_meta("gugg")
	var n := maxi(kell, 0)
	if kell < 0 and f.position.y < 186.0:
		var x := f.position.x
		var hely_ := f.position.y - maxf(77.0 - 0.44 * (x - 118.0), 69.0 + 0.43 * (x - 336.0)) - float(f.get_meta("mag"))
		n = 0 if hely_ >= 1.0 else 1 if hely_ >= -7.0 else 2
	n = mini(n, l.size() - 1)
	if f.sprite_frames == l[n]:
		return
	var an := f.animation
	var kep := f.frame
	var allt := not f.is_playing()
	f.sprite_frames = l[n]
	f.play(an)
	f.frame = kep
	if allt:
		f.pause()

# a babák közelében: minél többen vannak, annál jobban hallani
var _bhang: AudioStreamPlayer
func _babahang(dt: float) -> void:
	var ero := 0.0
	var hol := _bl.position if _bl and _bl.visible else _ulo.position if _ulo else Vector2(-999, 0)
	for b in _babak:
		ero += exp(-Vector2(b.p.x - hol.x, (b.p.y - hol.y) * 1.5).length() / 42.0)
	ero = clampf(ero / 8.0, 0.0, 1.0)
	if _bhang == null:
		if ero < 0.02:
			return
		_bhang = Beall.hurok(self, "babak")
	_bhang.volume_db = lerpf(_bhang.volume_db, -11.0 + linear_to_db(maxf(ero, 0.002)), minf(1.0, dt * 2.0))

# --- tévé, hang, fény ---
var _guggol := false         # épp a kutyához hajol
var _szolo := -1             # egyszerre csak az egyik készülék szól: a másik előbb elhallgat (Virág, 2026-12-27)
func _tiszta(szint: int) -> float:
	if _resz > 1:
		return 1.0
	return maxf(clampf(1.35 - absf(_szog - (0.5 if szint == 1 else -0.5)) / 0.4, 0.0, 1.0), _kozep())

func _kozep() -> float:
	return clampf(1.5 - absf(_szog) / 0.075, 0.0, 1.0) if _resz == 1 else 0.0

func _teve(dt: float) -> void:
	var em := _emelet() if _bl else 1
	var kell := em if em < 2 else 0 if _tvzaj[0] < _tvzaj[1] - 0.2 else 1
	if _tvbe[kell] < 0.05:
		kell = 1 - kell
	if _szolo < 0 or (_szolo != kell and maxf(_hangs[_szolo].volume_db, _hos[_szolo].volume_db) < -46.0):
		_szolo = kell
	for i in 2:
		_tvzaj[i] = move_toward(_tvzaj[i], 1.0 - _tiszta(i), dt * 3.0)
		var sor: Array = LENT if i == 0 else FENT[int(_t / 9.0) % 2]
		if _resz == 2:
			sor = VIDRA if i == 0 else VERSENY if foci != 1 else GOL if _gol > 0.0 else FOCI
		elif _kozep() > 0.3:
			sor = EGYUTT
		var temp := 0.16 if sor == VERSENY else 0.22 if sor == GOL else 0.3 if sor == FOCI else 0.34 if sor == EGYUTT or sor == LENT else 0.5
		var m: ShaderMaterial = _tv[i]
		m.set_shader_parameter("kep", float(sor[int(_t / temp) % sor.size()]))
		m.set_shader_parameter("zaj", _tvzaj[i])
		m.set_shader_parameter("be", _tvbe[i])
		m.set_shader_parameter("ido", _t)
		var v := 0.75 + 0.25 * sin(_t * 7.0 + i * 2.0) * sin(_t * 3.1)
		var szin: Color = Color(0.5, 0.55, 0.62) if _tvzaj[i] > 0.6 or (i == 0 and _resz != 2 and _kozep() < 0.3) else Color(0.42, 0.46, 0.7)
		_feny.set_shader_parameter("teve%d" % i, szin * v * _tvbe[i])
		var alap := (-13.0 if em == i else -24.0 if absi(em - i) == 1 else -31.0) + _fal
		if i != _szolo or _szolo != kell:
			alap = -70.0
		_hangs[i].volume_db = lerpf(_hangs[i].volume_db, alap + linear_to_db(maxf(0.001, (1.0 - _tvzaj[i]) * _tvbe[i])), minf(1.0, dt * 6.0))
		_hos[i].volume_db = lerpf(_hos[i].volume_db, alap - 6.0 + linear_to_db(maxf(0.001, _tvzaj[i] * _tvbe[i])), minf(1.0, dt * 6.0))

# A meccs (Virág, 2026-12-30): néhány végigjátszásban apuéknál foci megy a verseny helyett; papa följön, és elöl ül. Időnként olé, csörgés, taps.
# Egyszer gól van; utána papa hazasétál a saját foteljébe. A hangok: tools/teve_hang.py.
var _gol := 0.0
var _papa_fent := false
var _papa_hol := [280.0, 256.0]
var _meccsh: AudioStreamPlayer
const HOKEDLI := 220.0
func _papa_ul(x: float, talp: float) -> void:
	var p: Sprite2D = _csalad["papa"]
	p.position.x = x
	p.set_meta("y", talp)

func _meccs() -> void:
	_papa_fent = true
	_papa_ul(HOKEDLI + 6.0, PADLO[1])
	_meccsh = AudioStreamPlayer.new()
	_meccsh.volume_db = -60.0
	add_child(_meccsh)
	var kor := 0
	while is_inside_tree() and _resz == 2:
		await var_(randf_range(4.0, 8.0))
		if not is_inside_tree() or _resz != 2:
			return
		if kor == 1:      # előbb egy olé, aztán a gól
			var ny: String = "tv_gol_" + ("en" if Beall.nyelv == "en" else "hu")
			_meccsh.stream = Beall.hangja(ny)
			_meccsh.play()
			await var_(maxf(0.0, _meccsh.stream.get_length() - 10.0) + 0.9)      # előbb a beadás
			_gol = 5.0
			_nevet = 5.0
			await var_(9.0)
			_papa_haza()
		else:
			_meccsh.stream = Beall.hangja("tv_ole")
			_meccsh.play()
			await var_(9.0)
		kor += 1

func _papa_haza() -> void:
	while _ul and _emelet() == 1:      # amíg együtt nézik, marad
		await get_tree().process_frame
	if _resz != 2:
		return
	var p: Sprite2D = _csalad["papa"]
	p.visible = false
	var f := figura("papa_nyar", HOKEDLI, PADLO[1], true)
	f.z_index = 1
	f.play("walk")
	var s := _itt(1, HOKEDLI)
	var cel := _itt(0, _papa_hol[0] - 8.0)
	while s > cel and _resz == 2 and is_inside_tree():
		s = maxf(cel, s - 27.0 * get_process_delta_time())
		var h: Vector2 = _hol(s)[0]
		f.flip_h = h.x < f.position.x if absf(h.x - f.position.x) > 0.01 else f.flip_h
		f.position = h
		await get_tree().process_frame
	_figurak.erase(f)
	f.queue_free()
	_papa_vissza()

func _papa_vissza() -> void:
	_papa_ul(_papa_hol[0], _papa_hol[1])
	_csalad["papa"].visible = true
	_papa_fent = false

# --- a rúd ---
func _rud() -> void:
	_fog = true
	_fogido = 0.0
	_forgas = 0.0
	_huzx = INF
	_bl.position = Vector2(162, 117)
	_s = _itt(2, 162)
	_bl.flip_h = true
	_bl.play("nyul")
	sugo("sug_rud")

func _enged() -> void:
	_fog = false
	_forgatta = true
	allj(_bl)
	sugo("sug_haz")
	if absf(_szog) < 0.12:      # középen nem áll meg magától
		var tw := create_tween()
		tw.tween_property(self, "_szog", 0.5 if _szog >= 0.0 else -0.5, 0.6)
		Beall.hang("lepes", -14.0, 0.45)
		_nevet = 0.0
		_szolal("apu_", "haz_jaj", 0.9)

var _forgas := 0.0           # milyen gyorsan fordul a rúd
var _huzx := INF
var _huzott := 0.0
var _megfogta := INF
func _antenna(dt: float) -> void:
	if _fog:
		_fogido += dt
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_nyomott = 0.0 if not _lent else _nyomott + dt
		_lent = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		var ir := Input.get_axis("balra", "jobbra")
		var elott := _szog
		var eger := get_viewport().get_mouse_position()
		if _lent:      # egérrel: a rúd a kézzel fordul; aki csak nyomva tartja, annak arra megy, amerre mutat (Virág, 2026-12-28)
			if _huzx == INF:
				_huzx = eger.x
				_huzott = 0.0
			var d := eger.x - _huzx
			_huzx = eger.x
			_huzott += absf(d)
			if d != 0.0:
				_szog += d * 0.0075
				_forgas = d * 0.0075 / maxf(dt, 0.004) * 0.35
			elif _huzott < 3.0 and _nyomott > 0.3:
				var mx := vilag(eger).x - 152.0
				if absf(mx) > 10.0:
					ir = signf(mx)
		else:
			_huzx = INF
		# a jó állások közelében nehezebben mozdul, elengedve magától belesimul
		var cel := 0.0 if absf(_szog) < 0.1 else 0.5 * signf(_szog)
		var fogja := 1.0 - smoothstep(0.02, 0.11, absf(_szog - cel))
		if ir != 0.0:
			_forgas = move_toward(_forgas, ir * lerpf(0.72, 0.3, fogja), dt * 2.2)
		else:
			_forgas = move_toward(_forgas, 0.0, dt * 2.6)
			if not _lent and absf(_szog - cel) < 0.11:
				_szog = lerpf(_szog, cel, minf(1.0, dt * 3.2))
		_szog += _forgas * dt
		if absf(_szog) > 0.62:      # ütköző: tompán megáll, picit visszarúg
			if absf(_forgas) > 0.2:
				Beall.hang("dobban", -22.0, 1.7)
			_szog = clampf(_szog, -0.62, 0.62)
			_forgas *= -0.18
		_nyikor += absf(_szog - elott)
		if _nyikor > 0.07:
			_nyikor = 0.0
			Beall.hang("kattan", -20.0, randf_range(0.42, 0.55))
		if fogja > 0.9 and _megfogta != cel:      # belekattan
			_megfogta = cel
			Beall.rezeg(0.25, 0.5 if cel != 0.0 else 0.25, 0.07)      # a középső állás gyengébben fog: azt tartani kell
			Beall.hang("kattan", -13.0, 0.8 if cel != 0.0 else 1.1)
		elif fogja < 0.2:
			_megfogta = INF
	if _resz != 1:
		return
	var a := "egy" if _kozep() > 0.8 else "fent" if _tiszta(1) > 0.8 else "lent" if _tiszta(0) > 0.8 else "ho"
	if a != _varallas:
		_varallas = a
		_allasido = 0.0
	_allasido += dt
	if _allasido > 0.45 and _allas != a:
		_allas = a
		if _bl:
			_kialt(a)

func _szolal(ki: String, kulcs: String, auto := 1.3) -> void:
	await mond(_csalad[ki], kulcs, {"auto": auto})

func _kialt(a: String) -> void:
	var n: int = _kialtva.get(a, 0)
	_kialtva[a] = n + 1
	match a:
		"fent":
			if n % 2 == 0:
				await _szolal("apu_", "haz_fent1")
				if _allas == a:
					_kopog(3)
					await _szolal("papa", "haz_fent2")
			else:
				await _szolal("anyu", "haz_fent3")
				if _allas == a:
					_kopog(2)
					await _szolal("nagy", "haz_fent4")
		"lent":
			if n % 2 == 0:
				await _szolal("nagy", "haz_lent1")
				if _allas == a:
					await _szolal("apu_", "haz_lent2")
			else:
				await _szolal("papa", "haz_lent3")
				if _allas == a:
					await _szolal("anyu", "haz_lent4")
		"egy":
			if n > 0:
				_nevet = 3.0
				return
			await var_(0.8)
			if _allas != a:
				return
			_egyszer = true
			await _szolal("anyu", "haz_egy1", 1.6)
			await _szolal("papa", "haz_egy2", 1.6)
			if _allas == a:
				_nevet = 7.0
				await var_(3.4)
			if _allas == a:
				await _szolal("nagy", "haz_egy3", 1.8)

func _kopog(n: int, ero := -6.0) -> void:
	for i in n:
		_sepru = 0.16
		Beall.hang("koppan", ero, randf_range(0.92, 1.0))
		await get_tree().create_timer(0.3, false).timeout

# --- leülni valahová ---
func _samli(szint: int) -> void:
	_ul = true
	_bl.visible = false
	_ulo = _leul("bluem_ovis", SAMLI + 4.0, PADLO[szint])
	_ulo.z_index = 1
	sugo("sug_haz_ul")
	ugrik(_kam, 2.0, Vector2(248, PADLO[szint] - 40.0), 0.7)
	_beszelget(szint)
	await _allj_fel
	levego.kezi = 0.0
	_ult += 1
	_nagyc = 2.0
	_ulo.queue_free()
	_ulo = null
	_bl.visible = true
	_s = _itt(szint, SAMLI - 8.0)
	_bl.position = _hol(_s)[0]
	allj(_bl)
	_ul = false
	sugo("sug_haz")

# amit a tévé előtt mondanak: attól függ, mi látszik
func _beszelget(szint: int) -> void:
	var n := _ult
	await var_(2.2)
	var sor: Array
	if _resz == 2:
		while szint == 0 and _papa_fent and _ul and _ult == n:      # nagyi egyedül nézi a vidrát, amíg papa haza nem ér
			await get_tree().process_frame
		sor = [["apu_", "haz_f1"], ["anyu", "haz_ff1"], ["apu_", "haz_ff2"], ["papa" if _papa_fent else "apu_", "haz_ff3"]] if szint == 1 and foci == 1 else [["apu_", "haz_f1"], ["anyu", "haz_f2"], ["apu_", "haz_f3"]] if szint == 1 else [["papa", "haz_v1"], ["nagy", "haz_v2"], ["papa", "haz_v3"]]
	elif _tiszta(szint) < 0.6:
		sor = [["apu_", "haz_h1"], ["anyu", "haz_h2"]] if szint == 1 else [["papa", "haz_h3"], ["nagy", "haz_h4"]]
	elif szint == 1:
		sor = [["anyu", "haz_s1"], ["apu_", "haz_s2"], ["anyu", "haz_s3"], ["anyu", "haz_k1"], ["apu_", "haz_k2"], ["anyu", "haz_k3"], ["apu_", "haz_k4"], ["anyu", "haz_k5"], ["anyu", "haz_k6"]]
	else:
		sor = [["nagy", "haz_g1"], ["papa", "haz_g2"], ["nagy", "haz_g3"], ["papa", "haz_g4"]]
	for m in sor:
		if not _ul or _ult != n:
			return
		if m[1] == "haz_k5":      # innen már nem a képernyőről beszélnek; felállni bármikor fel lehet
			levego.kezi = -0.9
		await _szolal(m[0], m[1], 1.5)
		if m[1] == "haz_v1" and _ul and _ulo:      # papa mondta; a szó Bluemnél marad
			_szot("teesz", _csalad["papa"].position - Vector2(0, 40))
		if m[1] == "haz_k6":      # amit egyszer mondtak rá, az úgy marad (Virág, 2026-12-27)
			Beall.itelet = true
			if _ulo:
				_ulo.offset.y -= 1.0
				Beall.hang("nesz_dzseki1", -14.0, 1.3)
		await var_(1.1)

# --- apróságok ---
func _simogat() -> void:
	_macska.simi = 2.4
	Beall.hang("dorom", -6.0)

func _simogat2() -> void:
	_perzsa = 2.6
	Beall.hang("dorom", -7.0, 0.8)

func _csiripel() -> void:
	_pinty = 0.9 if _resz == 2 else 0.25      # este le van takarva
	Beall.hang("pinty", -12.0 if _resz == 2 else -24.0, randf_range(0.95, 1.08))

func _kutyafut() -> void:
	if Beall.allat:
		Beall.hang("kutya_orul", -14.0, 0.9)
	_kutya.cel = 34.0 if _kutya.x > 120.0 else 212.0

func _telefon() -> void:
	Beall.hang("ding", -18.0, 1.6)

func _kalyha() -> void:
	_parazs = 2.0
	Beall.hang("kattan", -12.0, 0.6)

func _diot() -> void:      # legurul a lépcsőn, végig a házon
	if _dio.size() < 6:
		_dio.append({"s": _itt(2, 284), "v": 30.0, "ug": 0.0, "uv": 0.0, "lep": 0})
	Beall.hang("kattan", -16.0, 1.5)

func _gurul(d: Dictionary, dt: float) -> void:
	var i: int = _hol(d.s)[1]
	if i % 2 == 1:
		d.v = minf(d.v + 60.0 * dt, 70.0)
		var fok := int((d.s - _itt(i / 2, UT[i].x)) / (_hossz(i) / 10.0))
		if fok != d.lep:
			d.lep = fok
			d.uv = 34.0
			Beall.hang("kattan", -17.0, randf_range(1.1, 1.4))
	else:
		d.v = maxf(d.v - 9.0 * dt, 0.0 if i == 0 else 26.0)
	d.s = maxf(d.s - d.v * dt, 0.0)
	d.ug = maxf(0.0, d.ug + d.uv * dt)
	d.uv -= 190.0 * dt

# --- rajz ---
func _allat(r: Rajz, k: int, hol: Vector2, bal := false) -> void:
	r.draw_set_transform(hol, 0.0, Vector2(-1 if bal else 1, 1))
	Dupla.rajz(r, _allatok, Rect2(-16, -23, 32, 24), Rect2(k * 32, 0, 32, 24))
	r.draw_set_transform(Vector2.ZERO)

func _antenna_kozel(r: Rajz, a: float, h: Color, s: Color) -> void:
	r.f(152.5, 19, 0.5, 41, Color("33353e"))
	for y in [21.0, 30.0]:
		var w: float = (22.0 if y > 25.0 else 17.0) * cos(a)
		Kocka.vonal(r, Vector2(152 - w, y), Vector2(152 + w, y), h, 0.5)
		Kocka.vonal(r, Vector2(152 - w, y + 0.5), Vector2(152 + w, y + 0.5), s, 0.5)
		for k in 7:
			var x: float = 152.0 + (k - 3) * w / 3.0
			var e := Vector2((4.0 + absf(k - 3.0)) * sin(a), 2 + absf(sin(a)) * 1.5)
			Kocka.vonal(r, Vector2(x, y) - e, Vector2(x, y) + e, h if k % 2 else s, 0.5)
			r.f(x - 0.5, y - 0.5, 1.5, 1.5, s)
		r.f(150, y - 1, 4, 3, s)
		r.f(150, y - 1, 4, 0.5, h)

var _ablak: Texture2D = load("res://art/haz/haz_ablak_nappal.png")
func _nappal() -> float:
	return 1.0 if _resz == 2 else 0.0

func _hatul_rajz(r: Rajz) -> void:
	var nap := _nappal()
	if nap > 0.02:      # nappal a földszinti ablakban is nappal van
		Dupla.rajz(r, _ablak, Rect2(224, 206, 34, 28), Rect2(0, 0, 34, 28), Color(1, 1, 1, nap))
	# az antenna a tetőn: a szöge szerint rövidül
	var h := Color("8e9098")
	var s := Color("4a4c56")
	r.p(151, 19, 2, 41, s)
	r.p(151, 19, 1, 41, h)
	var a := _szog * 2.0
	if Dupla.be:
		_antenna_kozel(r, a, h, s)
	for y in ([] if Dupla.be else [21.0, 30.0]):
		var w: float = (22.0 if y > 25.0 else 17.0) * cos(a)
		Kocka.vonal(r, Vector2(152 - w, y), Vector2(152 + w, y), h, 1.0)
		for k in 7:
			var x: float = 152.0 + (k - 3) * w / 3.0
			var e: float = (4.0 + absf(k - 3.0)) * sin(a)
			Kocka.vonal(r, Vector2(x - e, y - 2 - absf(sin(a)) * 1.5), Vector2(x + e, y + 2 + absf(sin(a)) * 1.5), h if k % 2 else s, 1.0)
		r.p(150, y - 1, 4, 3, s)
	if _ures:
		return
	if _kalap:      # a falon papa képe, alatta polcon az urna
		Dupla.rajz(r, PAPAKICSI, Rect2(281, 202, 30, 34), Rect2(0, 0, 30, 34))
	if _resz < 3:      # a rúdon a fogantyú vele fordul
		r.p(152 - roundf(9 * cos(a)), 92, maxf(2.0, roundf(absf(18 * cos(a)))), 2, h)
		r.p(152 + roundf(9 * sin(a)) - 1, 91, 3, 4, Color("c23446"))
		if _kabat > 0.0:      # a kabát ujja
			r.p(210 - 3 * sin(_kabat * 5.0) * minf(1.0, _kabat), 90, 4, 9, Color("2a2838"))
	if _resz == 3 and _csuk <= 0.0:      # a szobája ajtaja nyitva
		r.p(228, 144, 18, 44, Color("b8a070"))
		r.p(228, 144, 18, 6, Color("9a8458"))
		r.p(231, 153, 8, 10, Color("ece6da"))
		r.p(232, 154, 6, 8, Color("26324a"))
		r.p(228, 181, 18, 7, Color("6e4a30"))
		r.p(242, 143, 5, 46, Color("8a5a38"))
		r.p(242, 143, 1, 46, Color("a8744a"))
	if Beall.allat:
		_hatul_allatok(r)
		if _resz == 3:
			_halmok(r, 1)
	_kepeslap(r)
	_taska(r)
	_kolbasz(r)
	if _parazs > 0.0:
		r.p(360, 242, 8, 5, Color("f6b85a"))
		r.p(361 + int(_t * 9.0) % 4, 243, 3, 3, Color("fff0b8"))
	if _resz < 3:
		if _resz == 2 and foci == 1:      # papa hokedlije a tévé előtt
			var hx := HOKEDLI + 4.0
			r.p(hx - 10, 171, 20, 1, Color("d8b080"))
			r.p(hx - 10, 172, 20, 2, Color("a87848"))
			r.p(hx - 9, 174, 18, 2, Color("7c5434"))
			for x in [-9, 6]:
				r.p(hx + x, 176, 3, 13, Color("8c6040"))
				r.p(hx + x, 176, 1, 13, Color("b08050"))
			r.p(hx - 6, 183, 12, 1, Color("6a4630"))
		for y in [189, 256]:      # samlik
			r.p(SAMLI - 6, y - 11, 14, 2, Color("9a6a42"))
			r.p(SAMLI - 6, y - 9, 14, 1, Color("5a3a26"))
			r.p(SAMLI - 5, y - 8, 2, 9, Color("6e4a30"))
			r.p(SAMLI + 5, y - 8, 2, 9, Color("6e4a30"))
			if Dupla.be:
				r.f(SAMLI - 6, y - 11, 14, 0.5, Color("c48a50"))
				r.f(SAMLI - 4, y - 10, 5, 0.5, Color("7c4e30"))
				r.f(SAMLI + 1, y - 9.5, 4, 0.5, Color("7c4e30"))
				for x in [-5.0, 5.0]:
					r.f(SAMLI + x, y - 8, 0.5, 9, Color("8a5a38"))
					r.f(SAMLI + x + 1.5, y - 8, 0.5, 9, Color("4a2e1e"))
				r.f(SAMLI - 3, y - 4, 8, 1, Color("5a3a26"))
				r.f(SAMLI - 3, y - 4, 8, 0.5, Color("8a5a38"))

func _hatul_allatok(r: Rajz) -> void:
	# kalitka állványon
	r.p(129, 176, 2, 12, Color("5a3a26"))
	r.p(124, 187, 12, 2, Color("4a2e1e"))
	_allat(r, 15 if _pinty > 0.0 and fposmod(_t * 6.0, 1.0) < 0.5 else 14, Vector2(130, 176))
	if _resz != 2:
		r.p(121, 156, 17, 18 if _pinty <= 0.0 else 17, Color("7c8cae"))
		for x in [122, 126, 130, 134]:
			r.p(x, 157, 1, 16, Color("63719a"))
		r.p(121, 173, 17, 1, Color("d8dce8"))
	# a perzsa az ágyon
	_allat(r, 5 if _resz != 2 or _perzsa > 0.0 or fposmod(_t, 5.0) < 0.2 else 4, Vector2(398, 235), true)

# a kert végében: ki van már ott. Szöveg nem beszél róla.
func _halmok(r: Rajz, db: int) -> void:
	for i in db:
		var x: float = [38.0, 47.0, 40.0, 48.0][i]
		var y: float = [246.0, 248.0, 255.0, 257.0][i]
		var sz: float = [6.0, 6.0, 8.0, 9.0][i]
		r.p(x - sz / 2, y - 1, sz, 2, Color("4c382c"))
		r.p(x - sz / 2 + 1, y - 2, sz - 2, 1, Color("6a4e38"))
		r.p(x - sz / 2 + 2, y - 3, sz - 4, 1, Color("5a7a44"))
		r.p(x + sz / 2 - 1, y - 3, 3, 3, Color("8e8a8c"))
		r.p(x + sz / 2 - 1, y - 3, 2, 1, Color("b4b0ac"))
		if i % 2 == 0:      # egy szál virág
			r.p(x - 1, y - 6, 1, 4, Color("5f8a4a"))
			r.p(x - 2, y - 7, 3, 2, Color("e6cf7a"))

func _argosz(r: Rajz) -> void:
	var k := 13
	if absf(_kutya.cel - _kutya.x) > 1.0:
		k = 9 + int(_t * 10.0) % 4
	elif _resz == 2:
		k = 7 + int(_t * 5.0) % 2
	_allat(r, k, Vector2(_kutya.x, 268), _kutya.bal)

func _elol_rajz(r: Rajz) -> void:
	if _kalap:      # papa kalapja a fotel karfáján
		r.p(266, 236, 13, 2, Color("6a4026"))
		r.p(268, 232, 9, 4, Color("8a5632"))
		r.p(269, 231, 6, 1, Color("a46c3e"))
		r.p(268, 235, 9, 1, Color("2e1e16"))
		r.p(279, 236 if _fujt <= 0.0 else -40, 6, 1, Color("ccd4da"))      # és a szájharmonikája
		r.p(279, 237 if _fujt <= 0.0 else -40, 6, 1, Color("7a3a34"))
	var m := 0 if fposmod(_t, 1.6) < 1.1 else 1
	if _macska.simi > 1.2:
		m = 3
	elif _macska.simi > 0.0 or _resz == 3:
		m = 2
	if _ures:
		return
	if _resz < 3 and Beall.allat:      # a cirmos Bluem kamaszkorára már nincs meg
		_allat(r, m, _macska.hol)
	for d in _dio:
		var p: Vector2 = _hol(d.s)[0] - Vector2(1, 1 + d.ug)
		r.p(p.x, p.y, 3, 2, Color("9a6a42"))
		r.p(p.x + int(d.s * 0.3) % 3, p.y, 1, 1, Color("5a3a26"))
	if Beall.allat:
		_argosz(r)
	if _sepru > 0.0:
		var y := 197.0 if _sepru > 0.06 else 200.0
		r.p(273, y, 2, 42, Color("b09c70"))
		r.p(273, y, 1, 42, Color("cdbb8c"))
		r.p(270, y + 40, 8, 9, Color("c8803c"))
		if _sepru > 0.06:
			for q in [[268, 198], [279, 199], [271, 202]]:
				r.p(q[0], q[1], 1, 1, Color("e8e2d4"))

func _fent_rajz(r: Rajz) -> void:
	# a terítő csipkéje a képernyő elé lóg
	for x in ([] if Dupla.be else range(171, 207)):
		var l := int(3.0 - absf(fposmod(x - 170.0, 12.0) - 6.0) * 0.5)
		if l > 0:
			r.p(x, 206, 1, l, Color("ece6da").lerp(Color("4a4a66"), 1.0 - clampf(_szint.x + 0.2, 0.0, 1.0)))
	if Dupla.be:      # közelről: ívek, bennük lyukacsokkal
		var fe := Color("ece6da").lerp(Color("4a4a66"), 1.0 - clampf(_szint.x + 0.2, 0.0, 1.0))
		for i in 72:
			var u := absf(fposmod(i, 12.0) - 5.5) / 5.5
			var l := roundf(7.0 * sqrt(maxf(0.0, 1.0 - u * u)) + (i / 12) % 2 * 1.0) / 2.0 + 0.5
			r.f(171 + i * 0.5, 206, 0.5, l, fe if int(i) % 12 != 5 or l < 3.0 else fe.darkened(0.12))
		for i in 6:
			r.f(173.5 + i * 6, 207, 0.5, 0.5, Color("3a3846"))
			r.f(172.5 + i * 6, 206.5, 0.5, 0.5, Color("3a3846"))
			r.f(174.5 + i * 6, 206.5, 0.5, 0.5, Color("3a3846"))
	# a sötétben csak a macska szeme látszik
	if Beall.allat and _resz == 1 and _macska.simi <= 0.0 and fposmod(_t, 4.2) > 0.16:
		for x in [1, 5]:
			r.p(_macska.hol.x + x, _macska.hol.y - 14, 1, 1, Color("f6e27a"))

func _pont_rajz(r: Rajz) -> void:
	if not _szabad or _fog or _ul or _bl == null:
		return
	var eg := vilag(get_viewport().get_mouse_position())
	if Beall.tetlen > 3.0 and not _megy_e():      # merre tovább: apró fények indulnak el előtte a padlón, a lépcsőn is
		for d in _dolgok:
			if _el(d) and _fodolog(d) and absf(d.s - _s) > 40.0:
				var ut := []
				for i in 9:
					var q := _s + signf(d.s - _s) * (16.0 + i * 11.0)
					if absf(q - _s) < absf(d.s - _s):
						ut.append(kepernyo(_hol(q)[0] - Vector2(0, 2)))
				Jelzo.futofeny(r, ut, _t, minf(1.0, Beall.tetlen - 3.0))
				break
	for d in _dolgok:
		if not _el(d):
			continue
		var t: float = absf(d.s - _s)
		var rajta: bool = t < 16.0 or (Beall.eger and d.r.has_point(eg)) or is_same(d, _celdolog)
		var c: Vector2 = d.r.get_center()
		var z: float = _kam.zoom.x
		var fo := _fodolog(d)
		var q := kepernyo(Vector2(c.x, d.r.position.y + 2))
		if fo and Beall.tetlen > 7.0:      # ez viszi tovább: meleg fény, fölötte lefelé mutató nyíl
			Jelzo.nyil(r, q, _t)
		if (t < 16.0 and is_same(d, _legkozelebb())) if not Beall.eger else d.r.has_point(eg):
			Jelzo.cimke(r, Vector2(q.x, q.y - (22.0 if fo else 12.0)), _mit(d))
		Jelzo.aura(r, Rect2(kepernyo(c) - d.r.size * z / 2.0, d.r.size * z), rajta, 1.0 if rajta or t < 90.0 else 0.6, _t)
		var m := Jelzo.latszik(rajta, fo, Beall.tetlen)
		if m > 0.0:
			Jelzo.pont(r, q, rajta, m, _t, fo)

func _legkozelebb() -> Dictionary:
	var jo := {}
	for d in _dolgok:
		if _el(d) and absf(d.s - _s) < 16.0 and (jo.is_empty() or absf(d.s - _s) < absf(jo.s - _s)):
			jo = d
	return jo

# kiírja, mit fog csinálni, mielőtt megnyomja (Virág, 2026-12-27: a házban nem volt egyértelmű)
func _mit(d: Dictionary) -> String:
	if d.has("mit"):
		if d.mit == "tel" and _szok and not Beall.szavak.has("hollo") and not _szok.van("hollo"):
			return "kepes"      # előbb a képeslap
		return d.mit
	var n: String = {"_rud": "rud", "_samli": "samli", "_simogat": "macska", "_simogat2": "macska", "_diot": "dio", "_csiripel": "madar", "_telefon": "tel", "_kalyha": "kalyha", "_szobaajto": "ajto", "_fujja": "harm"}.get(d.fn.get_method(), "egyeb")
	if d.fn.get_method() == "_agynal":
		n = "agytele" if _kor == 2 else "agy" if _babak.any(func(b): return b.agy) else "agyul"
	elif n == "egyeb":
		n = "borond" if _resz == 3 and _emelet() == 0 else "kabat" if _emelet() == 2 else "egyeb"
	return n

# mi viszi tovább az estét
func _fodolog(d: Dictionary) -> bool:
	match _resz:
		1: return d.fn == _rud if not _forgatta else _ult == 0 and d.fn.get_method() == "_samli"
		2: return d.fn.get_method() == "_samli" and int(d.s > _itt(0, 470.0)) == (1 if _ult % 2 == 0 else 0)
		3: return d.fn == _agynal if _kor < 2 else _mit(d) == "borond"
	return false
var _forgatta := false

# --- a három rész ---
func _sotet(be_: bool, t := 1.0) -> void:
	if t <= 2.0:
		await Beall.takar(_fedo, be_)
		return
	var tw := create_tween()
	tw.tween_property(_fedo, "color:a", 1.0 if be_ else 0.0, t)
	await tw.finished

func _uj_bluem(nev: String, szint: int, x: float) -> void:
	_tavol()
	if _bl:
		_figurak.erase(_bl)
		_bl.queue_free()
	_bl = figura(nev, x, PADLO[szint])
	_bl.z_index = 2
	_s = _itt(szint, x)

func _forog() -> void:
	if _resz == 3:
		_fedo.color.a = 1.0
	if _resz == 1:
		await _pentek()
		await _sotet(true)
		if csak == 3:
			for p in _hangs + _hos:
				p.stop()
			vege.emit(true)
			return
		_resz = 2
		Beall.pont(1)
	if _resz == 2:
		await _hetvege()
		await _sotet(true, 1.0)
		if csak == 1:
			for p in _hangs + _hos:
				p.stop()
			vege.emit(true)
			return
		_resz = 3
		Beall.pont(2)
	await _kesobb()
	for p in _hangs + _hos:
		p.stop()
	vege.emit(true)

# --- hallott szavak: szombaton Bluem gyűjti és kimondja vagy lenyeli őket (szo.gd) ---
var _szok: Szo
var _beszel := false
func _szot(k: String, hol: Vector2) -> void:
	if _szok and not _szok.van(k) and not Beall.szavak.has(k):
		_szok.ad(k, kepernyo(hol))

func _kabatot() -> void:
	_kabat = 2.4
	Beall.hang("lepes", -22.0, 0.5)
	if _szok:
		await get_tree().create_timer(0.7, false).timeout
		_szot("karl", Vector2(222, 66))

func _telefonnal() -> void:
	if _szok and not Beall.szavak.has("hollo") and not _szok.van("hollo"):
		_szot("hollo", Vector2(400, 152))
	else:
		_telefon()

func _szolit(ki: String) -> void:
	_beszel = true
	_szabad = false
	allj(_bl)
	_bl.flip_h = _csalad[ki].position.x < _bl.position.x
	sugo("sug_szo")
	ugrik(_kam, 2.0, Vector2(clampf(_bl.position.x + 20.0, 130.0, 350.0), _bl.position.y - 40.0), 0.6)
	_nagyc = 2.0
	await get_tree().create_timer(0.62, false).timeout
	var k := await _szok.valaszt(kepernyo(_bl.position - Vector2(0, 44)))
	sugo("")
	if k == "":
		Beall.hang("csepp", -12.0, 0.55)
		_bl.play("nyul")
		await get_tree().create_timer(0.45, false).timeout
	else:
		await mond(_bl, "szk_" + k, {"auto": 1.1})
		await _felel(ki.trim_suffix("_"), k)
	levego.kezi = 0.0
	if _bl:
		allj(_bl)
	_szabad = true
	_beszel = false
	sugo("sug_haz")

func _letette(k: String, ki: String) -> void:      # kimondta, és ott maradt: többé nincs a zsebében
	Beall.szavak[k] = ki
	_szok.el(k)

func _csond(t: float) -> void:      # egy pillanatra mindenki elhallgat
	levego.kezi = -0.8
	create_tween().tween_property(self, "_fal", -16.0, 0.3)
	await get_tree().create_timer(t, false).timeout

var _kerdezte := {}
var _felelt := 0
func _felel(ki: String, k: String) -> void:
	var fent := ki in ["anyu", "apu"]
	_felelt += 1
	if _kerdezte.has(ki + k):      # ugyanazt másodszor: rá se néz
		await _csond(1.0)
		create_tween().tween_property(self, "_fal", 0.0, 0.8)
		return
	_kerdezte[ki + k] = true
	match k:
		"karl":
			if ki == "papa":      # nem felel, hanem játszik
				_letette(k, ki)
				await _csond(1.5)
				levego.kezi = 0.5
				var h := Beall.hurok(self, "harmonika")
				h.volume_db = -11.0
				await get_tree().create_timer(4.6, false).timeout
				await _szolal("nagy", "szv_karl_papa", 1.6)
				var tw := create_tween()
				tw.tween_property(h, "volume_db", -50.0, 1.6)
				await tw.finished
				h.queue_free()
			elif ki == "nagy":
				_letette(k, ki)
				await _csond(1.1)
				await _szolal("nagy", "szv_karl_nagy1", 1.1)
				await _szolal("papa", "szv_karl_nagy2", 0.8)
				await get_tree().create_timer(0.7, false).timeout
				await _szolal("nagy", "szv_karl_nagy3", 1.3)
			elif ki == "apu":
				await _szolal("apu_", "szv_karl_apu1", 1.1)
				await _szolal("anyu", "szv_karl_apu2", 1.3)
			else:
				await _szolal("anyu", "szv_karl_anyu1", 1.2)
				await _szolal("apu_", "szv_karl_anyu2", 1.2)
		"hollo":
			if ki == "apu":
				_letette(k, ki)
				await _csond(0.9)
				await _szolal("apu_", "szv_hollo_apu1", 1.6)
			elif ki == "anyu":
				_letette(k, ki)
				await _szolal("anyu", "szv_hollo_anyu1", 1.2)
				await _csond(0.8)
				await _szolal("apu_", "szv_hollo_anyu2", 1.0)
				await _szolal("anyu", "szv_hollo_anyu3", 1.3)
			elif ki == "papa":
				await _szolal("papa", "szv_hollo_papa1", 1.0)
				await _szolal("nagy", "szv_hollo_papa2", 1.4)
			else:
				await _szolal("nagy", "szv_hollo_nagy1", 1.2)
				_szot("greti", _csalad["nagy"].position - Vector2(-8, 34))
				await _szolal("papa", "szv_hollo_nagy2", 1.0)
				await _szolal("nagy", "szv_hollo_nagy3", 1.2)
		"greti":
			if ki == "apu":
				_letette(k, ki)
				await _csond(1.4)
				await _szolal("apu_", "szv_greti_apu1", 1.0)
				await _szolal("anyu", "szv_greti_apu2", 1.4)
			elif ki == "anyu":
				_letette(k, ki)
				await _szolal("anyu", "szv_greti_anyu1", 1.1)
				await _szolal("apu_", "szv_greti_anyu2", 0.9)
				await _csond(0.9)
				await _szolal("anyu", "szv_greti_anyu2", 1.2)
			else:
				await _szolal("nagy", "szv_greti_nagy1", 1.4)
		"teesz":
			_letette(k, ki)
			if fent:
				await _szolal("anyu", "szv_teesz_szul1", 1.0)
				_nevet = 3.5
				await _szolal("apu_", "szv_teesz_szul2", 1.2)
				await _szolal("anyu", "szv_teesz_szul3", 1.3)
			else:
				await _szolal("papa", "szv_teesz_nagyi1", 1.2)
				_nevet = 2.0
				await _szolal("nagy", "szv_teesz_nagyi2", 1.3)
	create_tween().tween_property(self, "_fal", 0.0, 0.8)

func _szavas(be: bool) -> void:
	if be:
		Beall.szavak = {}
		_szok = Szo.new()
		_szok.z_index = 8
		ui.add_child(_szok)
		for q in [["anyu", 1, 268.0, Rect2(276, 152, 20, 36)], ["apu_", 1, 336.0, Rect2(302, 152, 20, 36)], ["papa", 0, 262.0, Rect2(268, 219, 22, 36)], ["nagy", 0, 340.0, Rect2(308, 219, 22, 36)]]:
			_dolog(q[1], q[2], q[3], _szolit.bind(q[0]), func(): return _szok != null and not _szok.zseb.is_empty() and not (_papa_fent and q[0] == "papa"))
			_dolgok[-1]["mit"] = "szol"
		return
	for z in _szok.zseb:      # ami a zsebében maradt, azt lenyelte; este a párnája alá teszi (szobam.gd)
		Beall.szavak[z.k] = "nyelt"
	_szok.queue_free()
	_szok = null

# az iskolatáskája a lépcső mellett: a vidrás időkben már iskolás (Virág, 2026-12-28)
func _taska(r: Rajz) -> void:
	if _resz == 3:
		return
	var p := Vector2(107, 175)
	r.f(p.x + 9.5, p.y - 4, 1.5, 6, Color("d8b04a"))      # vonalzó áll ki belőle
	r.f(p.x + 9.5, p.y - 4, 0.5, 6, Color("ecd07a"))
	for i in 2:
		r.f(p.x + 10.5, p.y - 3 + i * 1.5, 0.5, 0.5, Color("6a4a24"))
	r.f(p.x + 4, p.y - 1.5, 5, 1, Color("2c2a48"))      # fogó
	r.f(p.x + 4, p.y - 1.5, 1, 2, Color("2c2a48"))
	r.f(p.x + 8, p.y - 1.5, 1, 2, Color("2c2a48"))
	r.f(p.x + 0.5, p.y, 12, 0.5, Color("6a78c0"))
	r.f(p.x, p.y + 0.5, 13, 13.5, Color("3f4c94"))
	r.f(p.x + 11.5, p.y + 0.5, 1.5, 13.5, Color("2f3870"))
	r.f(p.x, p.y + 13, 13, 1, Color("2c2a48"))
	r.f(p.x + 0.5, p.y + 0.5, 12, 6, Color("c23a6a"))      # a fedele
	r.f(p.x + 0.5, p.y + 0.5, 11, 0.5, Color("e06a90"))
	r.f(p.x + 0.5, p.y + 6, 12, 0.5, Color("8c2450"))
	for x in [2.5, 9.0]:      # csatok, sárga macskaszemmel
		r.f(p.x + x, p.y + 4, 1.5, 4.5, Color("2c2a48"))
		r.f(p.x + x, p.y + 7, 1.5, 1.5, Color("f0c84a"))
	r.f(p.x + 2.5, p.y + 9.5, 8, 3, Color("34407e"))      # zseb
	r.f(p.x + 2.5, p.y + 9.5, 8, 0.5, Color("6a78c0"))

# kolbász a padlásgerendán, a paprikafüzér mellett: a volt téeszelnöktől (Virág, 2026-12-28)
func _kolbasz(r: Rajz) -> void:
	if _resz == 3:
		return
	for k in [[260.0, 13.0], [269.0, 10.0]]:      # madzagra fűzött pár: két szál, alul összeér
		var x: float = k[0]
		var h: float = k[1]
		r.f(x + 2.5, 61, 0.5, 3, Color("c8b48a"))
		for b in [0.0, 3.5]:
			r.f(x + b, 64.5, 2.5, h, Color("8e3424"))
			r.f(x + b + 0.5, 64, 1.5, h + 1, Color("8e3424"))
			r.f(x + b + 0.5, 65, 0.5, h - 1.5, Color("c05a3a"))
			r.f(x + b + 2, 65, 0.5, h - 1, Color("5e1e1a"))
			for y in [3.0, 6.5]:
				r.f(x + b + 1.5, 64 + y, 0.5, 0.5, Color("d89a70"))
		r.f(x + 1.5, 64, 3, 0.5, Color("5e1e1a"))
		r.f(x + 1.5, 64.5 + h, 3, 1, Color("8e3424"))
		r.f(x + 1.5, 65 + h, 3, 0.5, Color("5e1e1a"))

# a képeslap: a telefonnál áll; ha anyu mesélt róla, a kék váza mellett; ha apu, akkor sehol
func _kepeslap(r: Rajz) -> void:
	if _resz == 1 or Beall.szavak.get("hollo", "") == "apu" or (_szok and _szok.van("hollo")):
		return
	var p := Vector2(241, 128) if Beall.szavak.get("hollo", "") == "anyu" else Vector2(396, 154)
	r.f(p.x, p.y, 9, 7, Color("e9dcc0"))
	r.f(p.x + 0.5, p.y + 0.5, 8, 3.5, Color("9fc0d0"))
	r.f(p.x + 0.5, p.y + 3, 8, 3.5, Color("6e8a56"))
	r.f(p.x + 1.5, p.y + 2, 3, 2, Color("8a9a68"))
	r.f(p.x + 5.5, p.y + 1.5, 1, 3, Color("ece6da"))      # templomtorony, piros tető
	r.f(p.x + 5.5, p.y + 1, 1, 0.5, Color("a83a3a"))
	r.f(p.x + 6.5, p.y + 3, 1.5, 1.5, Color("ece6da"))
	r.f(p.x + 6.5, p.y + 2.5, 1.5, 0.5, Color("a83a3a"))
	r.f(p.x, p.y + 6.5, 9, 0.5, Color("b8a888"))

func _berendez() -> void:
	_dolgok = []
	_dolog(2, 162, Rect2(140, 54, 24, 64), _rud)
	_dolog(1, SAMLI, Rect2(SAMLI - 9, 174, 20, 16), _samli.bind(1))
	_dolog(0, SAMLI, Rect2(SAMLI - 9, 240, 20, 17), _samli.bind(0))
	_dolog(2, 196, Rect2(180, 96, 32, 22), _simogat)
	_dolog(2, 226, Rect2(208, 52, 28, 50), _kabatot)
	_dolgok[-1]["mit"] = "kabat"
	_dolog(2, 264, Rect2(246, 108, 36, 10), _diot)
	_dolog(1, 150, Rect2(118, 150, 24, 28), _csiripel)
	_dolog(1, 394, Rect2(394, 152, 18, 24), _telefonnal)
	_dolgok[-1]["mit"] = "tel"
	_dolog(0, 364, Rect2(350, 202, 28, 54), _kalyha)
	_dolog(0, 392, Rect2(382, 214, 32, 22), _simogat2)

func _pentek() -> void:
	_szol(_hangs[1], "sorozat")
	_szol(_hangs[0], "regi_film")      # Virág száma régi filmzeneként (tools/regi_film_zene.py)
	_uj_bluem("bluem", 1, 228)      # a samlitól odébb: az első jel ne a leülés legyen, hanem az út fölfelé
	_bl.flip_h = true
	_berendez()
	if osszeall:
		_szog = 0.1
		_szabad = true
		_rud()
	await var_(2.0)
	if osszeall:
		pass
	else:
		await _szolal("apu_", "haz_be1", 1.4)
		await _szolal("anyu", "haz_be2", 1.8)
	_szabad = true
	if not _fog:
		sugo("sug_haz")
	var ott := 0.0
	while true:      # aki egyszer leült és felállt, annak lassan vége az estének
		await get_tree().process_frame
		if _elakadt(60.0):
			break
		if _ul or _fog:
			ott = 0.0
		elif _forgatta and _ult > 0:      # amíg nem járt fent az antennánál, addig nincs vége: ezért jött föl
			ott += get_process_delta_time()
			if (ott > 9.0 and not _megy_e()) or ott > 45.0:
				break
	await _szolal("anyu", "haz_fogmosas", 1.3)      # közben még mehet: nem áll meg a lépcső közepén
	_szabad = false
	if _fog:
		_enged()
	if _ul:
		_allj_fel.emit()
	allj(_bl)
	sugo("")
	create_tween().tween_property(self, "_szint", Vector3(0.3, 0.3, 0.0), 1.2)

func _hetvege() -> void:
	_szabad = false
	_ult = 0
	_tvzaj = [0.0, 0.0]
	_szint = Vector3(1, 1, 0.55)
	_szog = 0.0
	_eg.region_rect.position.x = 480.0
	if foci < 0:
		foci = 1 if randf() < 0.4 else 0
	_szol(_hangs[1], "tv_foci" if foci == 1 else "tv_verseny_en" if Beall.nyelv == "en" else "tv_verseny_hu")
	_szol(_hangs[0], "vidra")
	_macska.hol = Vector2(368 if foci == 1 else 226, 189)
	if foci == 1:
		_meccs()
	_uj_bluem("bluem", 1, 330)
	_bl.flip_h = true
	_berendez()
	_dolgok = _dolgok.filter(func(d): return d.fn != _rud and d.fn != _simogat)
	_dolog(1, _macska.hol.x, Rect2(_macska.hol.x - 14, 168, 26, 22), _simogat)
	_szavas(true)
	await _sotet(false, 1.2)
	_szabad = true
	sugo("sug_haz")
	_kutyafut()
	await var_(1.4)
	await _szolal("nagy", "haz_hiv1", 1.5)
	if not _ul:
		await _szolal("apu_", "haz_hivf1" if foci == 1 else "haz_hiv2", 1.5)
	var ott := 0.0
	var szolt := false
	while true:
		await get_tree().process_frame
		if _elakadt():
			break
		if _ult == 0 or _ul or _beszel:
			continue
		ott += get_process_delta_time()
		if not szolt and ott > 0.8:
			szolt = true
			if _emelet() == 1:
				_szolal("nagy", "haz_hiv3", 1.5)
			else:
				_szolal("apu_", "haz_hivf2" if foci == 1 else "haz_hiv4", 1.5)
		if _megy_e() and ott < 70.0:
			continue
		if ott > 45.0 or _felelt >= 2 or (_szok.zseb.is_empty() and ((_ult >= 2 and ott > 8.0) or ott > 20.0)):      # két felelet elég; a harmadik már ugyanaz
			break
	_szavas(false)
	_szabad = false
	allj(_bl)
	sugo("")

func _szobaajto() -> void:
	if _csuk > 0.0:
		return
	_csuk = 4.0
	Beall.hang("dobban", -18.0, 0.9)
	await get_tree().create_timer(4.0, false).timeout
	Beall.hang("kattan", -16.0, 0.7)
	if not _nyitvaszolt:
		_nyitvaszolt = true
		await _szolal("anyu", "szob_haz", 1.3)
var _nyitvaszolt := false

# anyu babái: honnan nézik, ki mikor kerül fel. [x, talp, az ágyon ül-e]
const HELYEK := [[262, 107, 1], [274, 106, 1], [286, 106, 1],
	[256, 108, 1], [294, 107, 1], [132, 104, 0], [205, 92, 0], [114, 98, 0], [188, 82, 0], [220, 117, 0], [156, 117, 0],
	[197, 82, 0], [232, 117, 0], [98, 117, 0], [86, 117, 0], [112, 117, 0], [126, 117, 0], [143, 117, 0], [168, 117, 0], [244, 117, 0],
	[268, 111, 1], [280, 111, 1], [257, 117, 0], [271, 117, 0], [287, 117, 0], [300, 117, 0], [313, 117, 0], [324, 117, 0]]
const HANY := [3, 11, 28]

func _baba_rajz(r: Rajz) -> void:
	for b in _babak:
		var z := 1 if b.l > 0.0 or _bpislog > 0.0 else 0
		Dupla.rajz(r, _babatex, Rect2(b.p - Vector2(7, 19), Vector2(14, 20)), Rect2((b.k * 2 + z) * 14, 0, 14, 20))
	var b0 := _borond
	if _bl and _borond.x < -90.0 and _kor == 3:
		b0 = _bl.position + Vector2(-7, -13)
	if b0.x > -90.0:
		r.p(b0.x - 8, b0.y - 12, 16, 12, Color("7a3a2c"))
		r.p(b0.x - 8, b0.y - 12, 16, 1, Color("a85a42"))
		r.p(b0.x + 5, b0.y - 11, 3, 11, Color("5c2820"))
		for x in [-5, 3]:
			r.p(b0.x + x, b0.y - 12, 2, 12, Color("c8a05a"))
		r.p(b0.x - 3, b0.y - 14, 6, 1, Color("3a2420"))
		r.p(b0.x - 3, b0.y - 14, 1, 2, Color("3a2420"))
		r.p(b0.x + 2, b0.y - 14, 1, 2, Color("3a2420"))

# minél több a baba, anyu annál ziláltabb (Virág, 2026-12-28: „dishevelled”), és körülötte is minden; a második évben egy baba már az ölében ül. Ezt sem mondja ki senki (Virág, 2026-12-28)
func _anyu_tart(kor: int) -> void:
	if kor > 0:
		_csalad.anyu.texture = load("res://art/haz/anyu_lev%d_ul.png" % kor)
	if _anyurajz == null:
		_anyurajz = Rajz.uj(self, 2, _anyu_elott)
var _anyurajz: Rajz
func _anyu_elott(r: Rajz) -> void:
	if _kor > 0 and _tvbe[1] > 0.5:      # a szekrény tetején a virág: előbb lekonyul, aztán csak a szára marad
		Dupla.rajz(r, _haz.texture, Rect2(226, 122, 14, 8), Rect2(480 + 246, 122, 14, 8))
		for q in ([[229, 127, 4], [233, 125, 6], [237, 128, 3]] if _kor == 1 else [[230, 128, 3], [234, 126, 5]]):
			r.p(q[0], q[1], 1, q[2], Color("5a5a34"))
		if _kor == 1:
			for q in [[226, 128], [238, 129], [234, 126]]:
				r.p(q[0], q[1], 3, 2, Color("7a3a34"))
	if _kor > 0:      # bögrék a kanapé előtt, ledobott ruha a karfán, minden a helyén kívül
		for q in [[262, 189], [253, 190], [330, 189]].slice(0, _kor + 1 if _kor < 3 else 3):
			r.p(q[0], q[1] - 4, 4, 4, Color("d2d7cc"))
			r.p(q[0] + 4, q[1] - 3, 1, 2, Color("b2bcb3"))
			r.p(q[0], q[1] - 4, 4, 1, Color("5a3a26"))
		r.p(325, 168, 9, 3, Color("8a4a56"))
		r.p(328, 171, 7, 6, Color("8a4a56"))
		r.p(328, 177, 3, 4, Color("6e3844"))
		r.p(326, 168, 5, 1, Color("b0707a"))
	if _kor >= 2:      # szétszórt zoknik, összegyűrt pléd a földön
		r.p(338, 185, 15, 4, Color("5a6a4e"))
		r.p(341, 183, 8, 3, Color("768662"))
		r.p(345, 186, 6, 1, Color("42503a"))
		r.p(243, 187, 5, 2, Color("c8b45a"))
		r.p(247, 185, 2, 3, Color("c8b45a"))
	if _kor >= 2 and _csalad.anyu.visible:
		var y := 169.0 if fposmod(_t, 7.0) > 0.5 else 168.0
		Dupla.rajz(r, _babatex, Rect2(268, y - 15, 14, 20), Rect2((5 * 2 + (1 if _bpislog > 0.0 or fposmod(_t, 6.3) < 0.14 else 0)) * 14, 0, 14, 20))
		var k := roundf(sin(minf(fposmod(_t, 7.0), 1.6) / 1.6 * PI) * 3.0)      # néha megigazítja a haját
		r.p(277, y - 11 + k, 4, 2, Color("daa07c"))
		r.p(279, y - 10 + k, 7, 3, Color("a47c86"))

func _babakat(kor: int) -> void:
	_babak = []
	for i in HANY[kor]:
		var h: Array = HELYEK[i]
		_babak.append({"p": Vector2(h[0], h[1]), "hova": Vector2(h[0], h[1]), "k": (i * 5 + 2) % 8, "agy": h[2] == 1, "l": 0.0})

# az ágynál: egyenként lerakja a babákat; ha üres, leül. A végén már nincs hová tenni őket.
func _agynal() -> void:
	var agyon := _babak.filter(func(b): return b.agy)
	if _kor == 2:
		agyon[randi() % agyon.size()].l = 0.35
		Beall.hang("kattan", -20.0, 1.6)
		return
	if agyon.is_empty():
		_ul = true
		_bl.visible = false
		_ulo = _leul("bluem_kamasz", 276, 119)
		_ulo.z_index = 2
		return
	var b: Dictionary = agyon[-1]
	b.agy = false
	b.l = 0.4
	b.hova = Vector2(318 - _lerakott * 11, 117)
	_lerakott += 1
	_bl.play("nyul")
	Beall.hang("lepes", -16.0, 1.3)
	await var_(0.45)
	if _bl:
		allj(_bl)

func _kesobb() -> void:
	if _papa_fent:
		_papa_vissza()
	if _meccsh:
		_meccsh.stop()
	_szabad = false
	_haz.region_rect.position.x = 480.0
	_eg.region_rect.position.x = 0.0
	_szint = Vector3(0.62, 0.62, 0.72)
	_szog = 0.5
	_tvzaj = [0.0, 0.0]
	_dio = []
	_szol(_hangs[1], "sorozat", 0.92)
	_szol(_hangs[0], "regi_film")      # Virág száma régi filmzeneként (tools/regi_film_zene.py)
	_macska.hol = Vector2(304, 106)
	_kutya = {"x": 34.0, "cel": 34.0, "bal": false}
	if not robogos and not indul and innen < 3:      # előbb a saját szobája az emeleten
		_fal = -9.0
		var sz := Szobam.new()
		sz.z_index = 40
		sz.ejjel = ejjel
		if _bl:
			_bl.visible = false
		add_child(sz)
		_fedo.color.a = 0.0
		await sz.vege
		_fedo.color.a = 1.0
		sz.queue_free()
		_kam.make_current()
		_fal = 0.0
	if robogos or (not indul and innen < 3):
		await _robogos()
	if csak == 2:
		return
	for kor in range(2 if indul else clampi(innen - 3, 0, 2), 3):
		_kor = kor
		Beall.pont(3 + kor)
		_lerakott = 0
		_csalad.papa.visible = false      # papa, amikor Bluem tizenhét: az álom és a tükör után már csak a kalapja van ott (Virág, 2026-12-28)
		_kalap = true
		_babakat(kor)
		_anyu_tart(kor)
		_uj_bluem("bluem_kamasz", 1, 380 if kor else 256)
		_dolgok = []
		_dolog(2, 280, Rect2(250, 90, 60, 28), _agynal)
		_dolog(1, 238, Rect2(226, 140, 22, 48), _szobaajto)
		_dolog(1, 150, Rect2(118, 150, 24, 28), _csiripel)
		_dolog(1, 394, Rect2(394, 160, 18, 16), _telefon)
		_dolog(0, 364, Rect2(350, 202, 28, 54), _kalyha)
		_dolog(0, 392, Rect2(382, 214, 32, 22), _simogat2)
		if _kalap:
			_dolog(0, 290, Rect2(264, 228, 24, 14), _fujja)
			_dolog(0, 304, Rect2(284, 200, 32, 27), _papahoz)
		var kesz := {"b": false}
		if kor == 2:
			_borond = Vector2(104, 257)
			_dolog(0, 104, Rect2(92, 240, 24, 18), func(): kesz.b = true)
			_dolgok[-1]["mit"] = "borond"      # a szomszéd szintekről is ez a cél
		await _sotet(false, 1.2)
		_szabad = true
		sugo("sug_haz")
		if kor == 0:
			await _szolal("anyu", "haz_b1", 1.5)
			while _ulo == null and not _elakadt(24.0):      # _ulo: az ágyon ül; papa képénél is „ül”, az nem számít
				await get_tree().process_frame
			await get_tree().create_timer(2.4, false).timeout
		elif kor == 1:
			while _lerakott < 2 and not _elakadt(24.0):
				await get_tree().process_frame
			await _szolal("anyu", "haz_b2", 1.7)
			_nezed()
			var t := 0.0
			while (t < 9.0 or _megy_e()) and _ulo == null and t < 40.0:
				t += get_process_delta_time()
				await get_tree().process_frame
			if _ulo:
				await get_tree().create_timer(2.4, false).timeout
		else:
			_marad()
			while not kesz.b:
				await get_tree().process_frame
				if _elakadt(18.0) and _celpontja < 0.0:      # apu kint beindítja a kocsit; ha ez sem mozdítja, Bluem magától megy a bőröndhöz
					Beall.hang("motor", -15.0, 1.25)
					_celdolog = _dolgok[-1]
					_celpontja = _celdolog.s
		while _papakep or (_ul and _ulo == null):      # a nyitott képpel nem megyünk tovább: ott ragadna a képernyőn
			await get_tree().process_frame
		if kor < 2:
			_szabad = false
			sugo("")
			allj(_bl)
			await _sotet(true, 1.0)
			if _ulo:
				_ulo.queue_free()
				_ulo = null
			_ul = false
	await _elmegy()

# A robogós fiú (Virág, 2026-12-28): séta, telefon, séta. Az utca a robogo.gd; itt a vezetékes csörög, és anyu kerít neki nagy feneket.
func _seta(r: int) -> void:
	_fal = -9.0
	for p in _hangs + _hos:
		p.stream_paused = true
	if _bl:
		_bl.visible = false
	var sz := Robogo.new()
	sz.z_index = 40
	sz.beagyazva = true
	sz.resz = r
	add_child(sz)
	_fedo.color.a = 0.0
	await sz.vege
	_fedo.color.a = 1.0
	sz.queue_free()
	_kam.make_current()
	_fal = 0.0
	for p in _hangs + _hos:
		p.stream_paused = false

func _robogos() -> void:
	await _seta(1)
	_kor = 0
	_uj_bluem("bluem_top", 1, 340)
	_dolgok = []
	var f := {"b": false}
	_dolog(1, 386, Rect2(388, 156, 26, 34), func(): f.b = true)
	await _sotet(false, 1.2)
	_szabad = true
	sugo("sug_haz")
	var t := 1.0
	var csengett := 0
	while not f.b and csengett < 7:
		await get_tree().process_frame
		t += get_process_delta_time()
		if t > 2.6:
			t = 0.0
			csengett += 1
			Beall.hang("robogo_cseng", -13.0)
			if csengett == 4:
				_szolal("anyu", "rb_i1", 1.1)
	_szabad = false
	sugo("")
	await setal_ide(386.0)
	_bl.flip_h = false
	_bl.play("nyul")
	Beall.hang("kattan", -14.0, 0.8)
	var kagylo := {"hol": Vector2(410, 128), "auto": 1.3}
	await var_(0.6)
	await mond(null, "rb_h1", kagylo)
	await mond(null, "rb_h2", {"hol": Vector2(436, 146), "auto": 0.6})
	await mond(null, "rb_h3", kagylo)
	var mit: Array = await Mondat.fut(self, _bl, [["rb_e1", ["rb_v1", "rb_v2"]]], 9.0)
	if mit.size() == 2:
		await mond_szoveg(_bl, Mondat.szoveg(mit), {"auto": 1.0})
	await mond(null, "rb_h4", {"hol": Vector2(410, 128), "auto": 0.8})
	Beall.hang("suttog", -18.0, 1.35)
	await var_(0.4)
	Beall.hang("kattan", -14.0, 0.7)
	allj(_bl)
	_bl.flip_h = true
	await var_(0.6)
	await _szolal("anyu", "rb_a1", 1.0)
	await _szolal("anyu", "rb_a2", 1.2)
	await _szolal("anyu", "rb_a3", 1.3)
	await _szolal("apu_", "rb_p1", 1.1)
	await _szolal("anyu", "rb_a4", 1.7)
	await _szolal("anyu", "rb_a5", 1.2)
	await _sotet(true, 1.0)
	await _seta(2)

func setal_ide(x: float) -> void:      # bárhol jár a házban, odaér a nappaliba
	var cel := _itt(1, x)
	if absf(_s - cel) > 140.0:
		_uj_bluem("bluem_top", 1, x - 40.0)
	await setal(_bl, x, 52)
	_s = _itt(1, x)

func _nezed() -> void:
	await get_tree().create_timer(2.6, false).timeout
	if _kor == 1 and _szabad:
		await _szolal("apu_", "haz_b5", 1.2)
		await get_tree().create_timer(0.9, false).timeout
		await _szolal("anyu", "haz_b6", 1.2)

func _marad() -> void:      # amikor Bluem a nappalin megy át a bőrönddel, anyu a babának mondja
	while _bl and _kor == 2 and not (_emelet() == 1 and _bl.position.x < 350.0 and not _ul):
		await get_tree().process_frame
	if _kor == 2 and _szabad:
		await _szolal("anyu", "haz_b4", 1.8)

# papa a komódon: a fénykép, az urna, a kalapja, a szájharmonika és egy ág orgona. Szöveg nincs (Virág, 2026-12-28)
var _papakep: Sprite2D
func _papahoz() -> void:
	if _papakep:
		return
	_ul = true
	sugo("sug_kepv")
	await _papat(true)
	await _allj_fel
	await _papat(false)
	_ul = false
	sugo("sug_haz")

func _papat(be: bool) -> void:
	if be:
		_papakep = Sprite2D.new()
		_papakep.texture = load("res://art/haz/papa_kozel.png")
		_papakep.centered = false
		_papakep.modulate.a = 0.0
		ui.add_child(_papakep)
		ui.move_child(_papakep, 0)
		var por := Rajz.uj(_papakep, 1, func(r: Rajz):
			for i in 14:      # porszemek a kályha fényében
				var u := fposmod(r.t * 0.035 + i * 0.137, 1.0)
				r.p(30 + (i * 73) % 300 + sin(r.t * 0.5 + i) * 6.0, 176 - u * 150.0, 1, 1, Color(1.0, 0.9, 0.7, 0.5 * sin(u * PI)))
			var c := fposmod(r.t, 6.5) / 6.5      # néha lehull egy szirom
			if c < 0.32:
				r.p(382 + sin(c * 24.0) * 4.0, 108 + c / 0.32 * 82.0, 2, 1, Color("c8a8dc")))
		por.name = "por"
	var tw := create_tween()
	tw.tween_property(_papakep, "modulate:a", 1.0 if be else 0.0, 0.9 if be else 0.7)
	await tw.finished
	if not be:
		_papakep.queue_free()
		_papakep = null

# papa kalapja mellett a szájharmonika: Bluem az első két hangot tudja (Virág, 2026-12-28)
func _fujja() -> void:
	if _fujt > 0.0:
		return
	_fujt = 1.0
	_bl.play("nyul")
	await var_(0.4)
	var h := Beall.hurok(self, "harmonika")
	h.volume_db = -13.0
	await get_tree().create_timer(1.36, false).timeout
	h.queue_free()
	if _bl:
		allj(_bl)
	await get_tree().create_timer(0.5, false).timeout
	_fujt = 0.0

# kilép az ajtón, a kertben balra el; Argosz a kapuig kíséri. Fent égve marad a lámpa.
func _elmegy() -> void:
	_szabad = false
	sugo("")
	_kor = 3
	_borond = Vector2(-99, -99)
	allj(_bl)
	await _szolal("nagy", "haz_b3", 1.5)
	await setal(_bl, 80, 40)
	var tw := create_tween()
	tw.tween_property(_bl, "modulate:a", 0.0, 0.35)
	await tw.finished
	_kor = 4
	Beall.hang("dobban", -16.0, 0.8)
	await var_(0.7)
	_kutya.cel = 14.0
	_bl.position = Vector2(46, 262)
	_bl.modulate.a = 1.0
	_kor = 3
	await setal(_bl, -30, 34)
	_kor = 4
	_bl.visible = false
	_kutya.bal = true
	for i in 2:
		await var_(1.4)
		Beall.hang("kattan", -14.0, 0.7)
		tw = create_tween()
		tw.tween_method(func(v): _tvbe[i] = v, 1.0, 0.0, 0.25)
		tw.parallel().tween_property(self, "_szint:x" if i == 0 else "_szint:y", 0.05, 0.5)
		await tw.finished
		for k in ["papa", "nagy"] if i == 0 else ["apu_", "anyu"]:
			_csalad[k].visible = false
	await get_tree().create_timer(1.8, false).timeout
	# a tévé már nem szól, a keringő mégis: papa szájharmonikáján, az üres házban
	var h := Beall.hurok(self, "harmonika")
	h.volume_db = -12.0
	await _papat(true)
	await get_tree().create_timer(4.2, false).timeout
	await _papat(false)
	await get_tree().create_timer(0.5, false).timeout
	_bpislog = 0.16      # egyszerre pislognak
	await get_tree().create_timer(2.56, false).timeout
	h.stop()
	await get_tree().create_timer(1.2, false).timeout
