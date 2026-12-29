extends Jelenet
# Hétfő este, mielőtt hazaér: a régi pesti ház udvara. A gangon két szomszéd a harmadikos fiúról beszél, aki halkan köszön.
# Fölöttük ott áll a fiú a szemeteszsákkal, és nem mer továbbmenni. Senki nem szól róla; aki fölnéz, látja.
# Bluemnek el kell mennie mellettük. Elhallgatnak, mosolyognak. Ha köszön, túl hangosra sikerül; ha nem köszön, rászólnak.

const KEP := preload("res://art/lepcsohaz/lepcsohaz.png")
const KORLAT := preload("res://art/lepcsohaz/korlat.png")
const CICA := preload("res://art/lakas/lakas_targy.png")
const SOROK := {"hu": [0.0, 2.3, 4.8, 10.5, 11.2, 12.9, 14.0, 15.2, 17.5, 22.5, 23.8, 27.1, 29.9, 31.4, 32.3, 35.4, 36.6, 41.2, 43.7, 48.4, 50.3, 52.3, 54.8, 60.2, 61.5, 63.9, 67.1, 70.0, 70.9], "en": [0.0, 3.3, 6.0, 11.7, 12.6, 14.3, 15.4, 16.6, 18.6, 24.3, 25.8, 30.4, 33.3, 35.1, 36.1, 39.4, 40.7, 46.4, 48.9, 54.4, 56.9, 59.1, 61.2, 67.3, 68.5, 70.8, 74.2, 77.6, 78.5]}
const LE := Vector2(320, 244)
const FENT := Vector2(408, 152)
const HATAR := [[16.0, 466.0], [48.0, 466.0]]
const FENYES := [Rect2(83, 9, 20, 9), Rect2(301, 9, 24, 34), Rect2(39, 93, 22, 9), Rect2(229, 95, 26, 38), Rect2(271, 95, 22, 56), Rect2(273, 195, 24, 30)]
const VILAGIT := 34.0        # ennyi ideig ég a lépcsőházi lámpa

var bluem: AnimatedSprite2D
var _neni: AnimatedSprite2D
var _bacsi: AnimatedSprite2D
var _fiu: AnimatedSprite2D
var _korlat: Sprite2D
var _szint := 0
var _t := 0.0
var _ido := VILAGIT
var _feny := 1.0
var _hang: AudioStreamPlayer
var _hol := 0.0               # hol tart a beszélgetés
var _all := false             # elhallgattak
var _koszont := false
var _tul := false
var _bent := false
var _levego: Node2D
var _folebred := 0.0          # a túl hangos köszönés után fölgyulladó ablakok
var _galamb := -1.0
var _posta := 0
var _lap := 0.0
var _macska := -1.0
var _kuka := 0.0
var _por := -1.0
var _zsak := Vector2.ZERO

func _ready() -> void:
	super._ready()
	hatter(KEP, 1, -10)
	Rajz.uj(self, -6, _hatul)
	_korlat = hatter(KORLAT, 1, 3)
	Rajz.uj(self, 2, _kozep)
	Rajz.uj(self, 6, _elol)
	kamerat(1.0, 135.0, self)
	fenyforras([[Vector2(246, 84), 130.0, Color(1.0, 0.85, 0.6, 0.5)], [Vector2(142, 172), 120.0, Color(1.0, 0.85, 0.6, 0.5)], [Vector2(34, 200), 80.0, Color(1.0, 0.8, 0.5, 0.5)]])
	legkor({"feny": Vector2(246, 90), "sugar": Vector2(300, 190), "sotet": 0.35, "por": 0.0}, 480.0)
	Beall.hatterhang("eso", -20.0)
	var dal: AudioStreamOggVorbis = load("res://hang/parkplacc_ablak.ogg")      # valaki fent, csukott ablak mögött ugyanazt hallgatja
	dal.loop = true
	var ab := AudioStreamPlayer2D.new()
	ab.stream = dal
	ab.position = Vector2(312, 30)
	ab.volume_db = -11.0
	ab.max_distance = 420.0
	ab.attenuation = 1.2
	add_child(ab)
	ab.play(randf() * 30.0)
	_neni = figura("szomszed_a", 284, FENT.y, true)
	_bacsi = figura("szomszed_b", 252, FENT.y)
	Cselekves.ad(self, _neni, "szomszed_a_sug")
	Cselekves.ad(self, _bacsi, "szomszed_b_cigi")
	_fiu = figura("szomszed_fiu", 296, 62, true)
	_levego = Node2D.new()
	_levego.set_meta("szorny", 0.0)
	add_child(_levego)
	szorny(_levego)
	Telefon.setalva(self, 41, func(): return {"u": 0.0, "le": false, "ido": "tf_itthon", "jel": 4})
	_futas()

func _futas() -> void:
	bluem = figura("felnott", 34, 240)
	bluem.modulate.a = 0.0
	await var_(0.5)
	Beall.hang("var_kapu", -12.0, 0.8)
	var tw := create_tween().set_parallel()
	tw.tween_property(bluem, "modulate:a", 1.0, 0.5)
	tw.tween_property(bluem, "position:y", LE.y, 0.5)
	_beszelnek()
	_megall_fent()
	await tw.finished
	_szintre(0)

# a fiú kijön, meghallja, hogy róla van szó, és ott marad
func _megall_fent() -> void:
	await var_(1.2)
	await setal(_fiu, 214, 22, false)

# --- a két szomszéd ---
func _beszelnek() -> void:
	await var_(0.8)
	var n := "lepcso_" + Beall.nyelv
	var sorok: Array = SOROK[Beall.nyelv]
	var hossz := Beall.hossz(n)
	_hang = Beall.szol(self, n, -50.0)
	while _hol < hossz and is_instance_valid(_hang):
		await get_tree().process_frame
		var dt := get_process_delta_time()
		if _all:
			_hang.volume_db = move_toward(_hang.volume_db, -60.0, dt * 260.0)
			_hang.stream_paused = _hang.volume_db < -55.0
			_levego.set_meta("szorny", maxf(0.0, _levego.get_meta("szorny") - dt * 0.8))
			_mozdul(_neni, 0)
			_mozdul(_bacsi, 0)
			continue
		if _hang.stream_paused:      # onnan folytatják, ahol abbahagyták
			_hang.stream_paused = false
			var k := 0
			while k + 1 < sorok.size() and sorok[k + 1] <= _hol:
				k += 1
			_hol = sorok[k]
			_hang.seek(_hol)
		var tav := absf(bluem.position.x - 268.0) / 260.0
		var cel := -16.0 if _bent else (-6.0 if _szint == 1 else lerpf(-7.0, -12.0, clampf(tav, 0.0, 1.0)))
		_hang.volume_db = move_toward(_hang.volume_db, cel, dt * 60.0)
		_levego.set_meta("szorny", (0.4 if _bent else 1.0) * minf(1.1, 0.2 + _hol / hossz * 1.3))
		_hol += dt
		var i := 0
		while i + 1 < sorok.size() and sorok[i + 1] <= _hol:
			i += 1
		var kez := 3 + (i / 2) % 2 * 3 if _hol - sorok[i] < 1.0 and i % 4 != 3 else 0
		_mozdul(_neni, kez if i % 2 == 0 else 0)
		_mozdul(_bacsi, kez if i % 2 == 1 else 0)
	_mozdul(_neni, 0)
	_mozdul(_bacsi, 0)
	_levego.set_meta("szorny", 0.0)

func _mozdul(f: AnimatedSprite2D, kez: int) -> void:
	if kez == 0:
		if f.animation == "nyul":
			allj(f)
	else:      # a keze odáig nyúlik, és ott marad
		if f.animation != "nyul":
			f.play("nyul")
		if f.frame < kez:
			if not f.is_playing():
				f.play("nyul")
		elif f.frame > kez:
			if not f.is_playing():
				f.play_backwards("nyul")
		else:
			f.pause()

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	if bluem == null:
		return
	if _lepcso:
		_lepcson()
	_ido -= dt
	if _ido <= 0.0 and _feny > 0.99:
		_feny = 0.98
		Beall.hang("kattan", -10.0, 0.7)
	_feny = 1.0 if _ido > 0.0 else move_toward(_feny, 0.0, dt * 9.0)
	_folebred = maxf(0.0, _folebred - dt)
	if _galamb >= 0.0:
		_galamb += dt
	if _macska >= 0.0:
		_macska += dt
	if _por >= 0.0:
		_por += dt
	var s := Color(0.42, 0.42, 0.6).lerp(Color.WHITE, _feny)
	for f in [_neni, _bacsi, _fiu, bluem]:
		f.modulate = Color(s.r, s.g, s.b, f.modulate.a)
	_korlat.modulate = s
	_zsak = _fiu.position
	if _szint == 1 and not _bent and not _lepcso:
		var x := bluem.position.x
		if not _all and not _tul and x < 352.0:      # észreveszik
			_all = true
			_neni.flip_h = false
			_bacsi.flip_h = false
			_helyek()
		elif _all and not _tul and x < 226.0:
			_tul = true
			_helyek()
			if not _koszont and not _foglalt:
				_raszol()
		if _all:
			_neni.flip_h = x < _neni.position.x
			_bacsi.flip_h = x < _bacsi.position.x

# --- köszönés ---
func _koszon() -> void:
	_koszont = true
	if bluem.position.x > 222.0:      # előttük áll meg, nem közéjük furakszik
		await setal(bluem, 318, 30)
	bluem.flip_h = _neni.position.x < bluem.position.x
	await var_(0.3)
	var y := bluem.position.y      # mekkora levegőt vesz: halkan köszön, vagy zeng tőle a gang
	var u := await tartva("sug_levego", 1.4, func(u): bluem.position.y = y - roundf(u * 2.0))
	bluem.position.y = y
	if u > 0.55:
		Beall.hang("dobban", -14.0, 1.6)
		_galamb = 0.0
		_folebred = 9.0
		await mond(bluem, "lh_b1", {"auto": 0.7})
	else:
		await mond(bluem, "lh_b2", {"auto": 0.7})
	await var_(0.9)      # csend
	_mozdul(_neni, 6)
	await mond(_neni, "lh_a1" if u > 0.55 else "lh_a2", {"auto": 1.6})
	_mozdul(_neni, 0)
	_helyek()

func _raszol() -> void:
	_foglalt = true
	_koszont = true
	allj(bluem)
	await var_(0.4)
	await mond(_neni, "lh_a2", {"auto": 1.4})
	bluem.flip_h = false
	await var_(0.5)
	await mond(bluem, "lh_b2", {"auto": 0.8})
	_helyek()
	_foglalt = false

# fölnéz a fiúra; nem szólnak, csak fölemelik a kezüket
func _felnez() -> void:
	bluem.flip_h = _fiu.position.x < bluem.position.x
	await var_(0.6)
	bluem.play("nyul")
	await var_(0.9)
	_fiu.play("nyul")
	await var_(1.1)
	allj(bluem)
	await var_(0.3)
	allj(_fiu)

func _haza() -> void:
	_bent = true
	helyek.clear()
	await setal(bluem, 50, 40)
	Beall.hang("var_kulcs", -10.0)
	await var_(0.7)
	Beall.hang("kattan", -10.0, 0.9)
	jatekos = null
	var tw := create_tween()
	tw.tween_property(bluem, "modulate:a", 0.0, 0.35)
	await tw.finished
	Beall.hang("dobban", -12.0, 0.9)
	await var_(1.0)
	_neni.flip_h = true
	_bacsi.flip_h = false
	await var_(0.4)
	_all = false      # és folytatják
	await var_(4.0)
	_ido = 0.0        # leoltódik a lámpa
	await var_(1.6)
	Beall.hatterhang("", 0)
	Beall.lepcso_hol = _hol if _hol < Beall.hossz("lepcso_" + Beall.nyelv) - 1.0 else -1.0
	vege.emit(null)

# --- mit lehet csinálni ---
func _szintre(n: int) -> void:
	_szint = n
	sugo("sug_szobam")
	iranyit(bluem, HATAR[n][0], HATAR[n][1], 27)      # halkan lépked, amíg beszélnek
	_helyek()

func _helyek() -> void:
	helyek.clear()
	if _szint == 0:
		targy(64, 77, _kapcsol, Rect2(66, 202, 14, 16), Vector2(73, 202))
		targy(82, 122, _postalada, Rect2(78, 186, 46, 31), Vector2(101, 184))
		diszlet(136, 166, _tabla, Rect2(134, 182, 34, 32), Vector2(151, 181))
		diszlet(184, 222, _kukaz, Rect2(181, 212, 44, 33), Vector2(193, 212))
		hely(313, 334, _maszik.bind(1), false, false, Vector2(322, 206))
		diszlet(428, 462, _porol, Rect2(424, 194, 46, 52), Vector2(444, 192))
	else:
		targy(311, 326, _kapcsol, Rect2(312, 114, 14, 16), Vector2(319, 114))
		hely(400, 416, _maszik.bind(0), false, false, Vector2(408, 112))
		if _all and not _koszont:
			targy(236, 304, _koszon, Rect2(236, 92, 66, 60), Vector2(268, 88))
		if _tul:
			targy(186, 222, _felnez, Rect2(196, 2, 34, 60), Vector2(214, 74))
		hely(42, 62, _haza, false, false, Vector2(50, 88))

func _kapcsol() -> void:
	bluem.play("nyul")
	await var_(0.25)
	Beall.hang("kattan", -8.0, 1.3)
	_ido = VILAGIT
	await var_(0.3)
	allj(bluem)

# csupa szórólap; az egyik kiesik, és ott marad
func _postalada() -> void:
	bluem.play("nyul")
	await var_(0.25)
	Beall.hang("var_kapu", -16.0, 1.7)
	if _posta < 3:
		_posta += 1
		_lap = 1.0
		create_tween().tween_property(self, "_lap", 0.0, 0.9).set_trans(Tween.TRANS_SINE)
	await var_(1.0)
	allj(bluem)

func _kukaz() -> void:
	bluem.play("nyul")
	await var_(0.25)
	create_tween().tween_property(self, "_kuka", 1.0, 0.15)
	if _macska < 0.0:
		_macska = 0.0
		Beall.hang("cica", -8.0)
	await var_(0.7)
	create_tween().tween_property(self, "_kuka", 0.0, 0.12)
	Beall.hang("koppan", -8.0, 0.7)
	await var_(0.2)
	allj(bluem)

func _porol() -> void:
	bluem.play("nyul")
	await var_(0.25)
	_por = 0.0
	Beall.hang("dobban", -8.0, 0.8)
	await var_(0.5)
	allj(bluem)

# a hirdetőtábla közelről: a névtelen lap, mellette a tartozók listája
func _tabla() -> void:
	bluem.play("idle")
	var r := Rajz.uj(self, 0, _tabla_rajz, {"a": 0.0})
	r.reparent(ui)
	var tw := create_tween()
	tw.tween_property(r, "modulate:a", 1.0, 0.25).from(0.0)
	await tw.finished
	await var_nyomas()
	tw = create_tween()
	tw.tween_property(r, "modulate:a", 0.0, 0.2)
	await tw.finished
	r.queue_free()

func _tabla_rajz(r: Rajz) -> void:
	r.p(0, 0, 480, 270, Color(0.05, 0.04, 0.08, 0.72))
	r.p(66, 34, 348, 202, Color("4a2e1e"))
	r.p(66, 34, 348, 3, Color("8a5632"))
	r.p(72, 41, 336, 188, Color("86775a"))
	for i in 90:
		r.p(74 + (i * 97) % 332, 43 + (i * 53) % 184, 2, 1, Color("6e6450"))
	# a lista
	var s := Color("2e3a54")
	r.p(92, 60, 158, 152, Color("5a4938"))
	r.p(90, 57, 158, 152, Color("ecdeb8"))
	r.p(166, 54, 6, 6, Color("a8202e"))
	r.p(167, 55, 2, 2, Color("ff6a62"))
	Iras.rajzol(r, Beall.t("lh_l0"), Vector2(102, 68), s)
	r.p(102, 80, 134, 1, Color("8c7a52"))
	var k := 0
	for q in [["fszt. 1", "lh_l1"], ["I. 1", "lh_l1"], ["I. 4", "lh_l2"], ["II. 3", "lh_l1"], ["III. 2", "lh_l4"]]:
		var y := 90 + k * 22
		Iras.rajzol(r, q[0] if Beall.nyelv == "hu" or k > 0 else "G. 1", Vector2(102, y), s)
		Iras.rajzol(r, Beall.t(q[1]), Vector2(150, y), Color("a8202e") if k == 2 else s)
		r.p(102, y + 14, 134, 1, Color("d8c596"))
		k += 1
	var w := Iras.szeles(Beall.t("lh_l2"))      # a tartozás tollal áthúzva, mellé írva
	r.p(149, 138, w + 3, 1, Color("363f60"))
	Iras.rajzol(r, Beall.t("lh_l3"), Vector2(158 + w, 132), Color("52628a"))
	# a névtelen lap
	r.p(270, 78, 124, 104, Color("5a4938"))
	r.p(268, 75, 124, 104, Color("fffbe6"))
	r.p(327, 72, 6, 6, Color("a8202e"))
	r.p(328, 73, 2, 2, Color("ff6a62"))
	for n in 3:
		var t := Beall.t("lh_t%d" % (n + 1))
		Iras.rajzol(r, t, Vector2(330 - Iras.szeles(t) / 2, [88, 106, 162][n]), s)
	var c := Color("52628a")
	for i in 40:
		var a := i / 40.0 * TAU
		r.p(330 + roundf(cos(a) * 14), 138 + roundf(sin(a) * 13), 1, 1, c)
	# a harmadik cetli: valaki a közös konyháról és a huzatról (a Huntázia-számból, Virág, 2026-12-28)
	r.p(276, 190, 116, 36, Color("5a4938"))
	r.p(274, 188, 116, 36, Color("e8c96a"))
	r.p(329, 185, 4, 4, Color("4a6ea0"))
	for n in 3:
		Iras.rajzol(r, Beall.t("lh_z%d" % (n + 1)), Vector2(281, 192 + n * 10), s)
	r.p(324, 133, 2, 3, c)
	r.p(334, 133, 2, 3, c)
	for i in 11:
		r.p(325 + i, 142 + roundf(sin(i / 10.0 * PI) * 3), 1, 1, c)

# --- a lépcsőn is ő irányítja ---
var _lepcso := false
var _elindult := false
var _utana := Vector2(-1, -1)
func _maszik(cel: int) -> void:
	helyek.clear()
	jatekos = null
	await setal(bluem, LE.x if cel == 1 else FENT.x, 62)
	var p := PackedVector2Array()
	for i in 25:
		p.append(LE.lerp(FENT, i / 24.0))
	utvonal(bluem, p)
	_lepcso = true
	_elindult = false
	iranyit(bluem, LE.x, FENT.x, 13)
	_cel = FENT.x if cel == 1 else LE.x

func _lepcson() -> void:
	var x := bluem.position.x
	if absf(x - LE.x) > 5.0 and absf(x - FENT.x) > 5.0:
		_elindult = true
	if Input.is_action_pressed("fel"):
		_cel = FENT.x
	elif Input.is_action_pressed("le"):
		_cel = LE.x
	if not _elindult:
		return
	for n in 2:
		var v := LE if n == 0 else FENT
		if absf(x - v.x) < 2.5:
			bluem.remove_meta("ut")
			bluem.position.y = v.y
			_lepcso = false
			_szintre(n)
			if _utana.x >= 0.0:
				var u := _utana
				_utana = Vector2(-1, -1)
				_kattint(u)
			return

func _kattint(v: Vector2) -> void:
	var n := 1 if v.y < 162.0 else 0
	if n != _szint:
		_utana = v
		_foglalt = true
		await _maszik(n)
		_foglalt = false
		return
	_celhely = hely_itt(v)
	_cel = clampf(v.x, _xmin, _xmax)
	if not _celhely.is_empty():
		_cel = clampf(v.x, maxf(_xmin, _celhely.x0 + 1.0), minf(_xmax, _celhely.x1 - 1.0))

func _unhandled_input(e: InputEvent) -> void:
	if jatekos != null and not _foglalt and not _bent:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			if not _lepcso:
				_kattint(vilag(e.position))
			else:
				_utana = vilag(e.position)
				_cel = FENT.x if _utana.y < 162.0 else LE.x
			return
		if not _lepcso and e.is_action_pressed("fel") and _szint == 0 and absf(bluem.position.x - LE.x) < 14.0:
			_hely(helyek[4])
			return
	super._unhandled_input(e)

# --- rajz ---
func _hatul(r: Rajz) -> void:
	var s := 1.0 - _feny
	if s > 0.0:
		r.p(0, 0, 480, 270, Color(0.06, 0.05, 0.13, 0.62 * s))
		for f in FENYES:
			r.draw_texture_rect_region(KEP, f, f, Color(1, 1, 1, s))
		for k in [Vector2(70, 206), Vector2(316, 118)]:      # a kapcsoló a sötétben világít
			r.p(k.x + 1, k.y + 2, 4, 4, Color("e08a2a"))
			r.p(k.x + 2, k.y + 3, 2, 2, Color("f6b85a"))
	# kék tévéfény Bluem szomszédjánál
	var v := 0.16 + 0.1 * sin(_t * 7.0) * sin(_t * 2.3)
	r.p(85, 105, 13, 29, Color(0.5, 0.75, 1.0, v))
	r.p(99, 105, 12, 29, Color(0.5, 0.75, 1.0, v * 0.8))
	if _folebred > 0.0:
		for q in [Rect2(213, 9, 24, 34), Rect2(373, 95, 24, 38)]:
			if _folebred < 8.6 or q.position.x < 300.0:
				r.p(q.position.x, q.position.y, q.size.x, q.size.y, Color("f6b85a"))
				r.p(q.position.x + 8, q.position.y + 14, 9, q.size.y - 14, Color("6a4026"))
				r.p(q.position.x + 9, q.position.y + 8, 7, 8, Color("5a2622"))
				r.p(q.position.x + 12, q.position.y - 1, 1, q.size.y + 2, Color("bcb3a8"))
				r.p(q.position.x - 1, q.position.y + 9, q.size.x + 2, 1, Color("bcb3a8"))
	if _szint == 1:
		var x := bluem.position.x
		if x > 172.0 and x < 222.0:      # a csipkefüggöny mögött valaki kinéz
			for y in range(108, 134):
				for i in range(187, 196):
					if (i + y) % 2 == 1 and (y > 116 or absf(i - 191) < 4):
						r.p(i, y, 1, 1, Color("0d0b17"))
	r.p(150, 116, 1, 1, Color("0d0b17") if _szint == 1 and absf(bluem.position.x - 150.0) < 22.0 else Color("f6b85a"))
	if _kuka > 0.0:
		r.p(181, 216, 21, 4, Color("0d0b17"))
		r.p(183, 214 - 6 * _kuka, 19, 3, Color("34584a"))
		r.p(183, 214 - 6 * _kuka, 19, 1, Color("4a6c5a"))

func _kozep(r: Rajz) -> void:
	# a fiú szemeteszsákja
	var b := _fiu.flip_h
	var z := Vector2(roundf(_zsak.x) + (-7 if b else 3), roundf(_zsak.y) - 23)
	var c := Color.WHITE.lerp(Color(0.42, 0.42, 0.6), 1.0 - _feny)
	for q in [[1, 0, 2, 3, "30354c"], [0, 3, 5, 2, "222838"], [-2, 5, 9, 9, "222838"], [-1, 14, 7, 2, "181c28"], [-1, 6, 2, 6, "4b516c"]]:
		r.p(z.x + q[0], z.y + q[1], q[2], q[3], Color(q[4]) * c)
	for i in _posta:      # szórólapok a kövön
		var y := 246.0 + i * 2
		if i == _posta - 1:
			y = lerpf(y, 204.0, _lap)
		r.p(90 + i * 13 + roundf(sin(_lap * 9.0) * 4.0), y, 8, 2 + roundf(_lap * 3.0), Color(["ecdeb8", "f6b85a", "d2e0dc"][i]) * c)
		r.p(92 + i * 13 + roundf(sin(_lap * 9.0) * 4.0), y, 3, 1, Color("a8202e") * c)

func _elol(r: Rajz) -> void:
	for i in 60:      # eső az udvaron
		var y := fposmod(i * 47.0 + _t * (250.0 + i % 5 * 24.0), 290.0) - 12.0
		r.p(roundf(fposmod(i * 83.0 - y * 0.06, 480.0)), roundf(y), 1, 4 + i % 3, Color(0.62, 0.72, 0.86, 0.13 + 0.05 * (i % 3)))
	for i in 12:
		var f := fposmod(_t * 2.2 + i * 0.37, 1.0)
		r.p(roundf(fposmod(i * 71.0 + floorf(_t * 2.2 + i * 0.37) * 53.0, 480.0)) - 1, 250 + (i * 7) % 18, 3 if f < 0.4 else 1, 1, Color(0.7, 0.8, 0.9, 0.35 * (1.0 - f)))
	if _galamb < 2.2:      # két galamb a felső korláton
		for i in 2:
			var g := maxf(0.0, _galamb - i * 0.12)
			var p := Vector2(334 + i * 13 + g * (70 + i * 26), 33 - g * (38 + i * 9))
			if g <= 0.0:
				r.p(p.x, p.y, 5, 3, Color("78716a"))
				r.p(p.x + 4, p.y - 2, 2, 3, Color("57534e"))
				r.p(p.x - 2, p.y + 1, 2, 1, Color("3c3a38"))
			else:
				p = p.round()
				var fel := int(g * 14.0) % 2 == 0
				r.p(p.x, p.y, 6, 2, Color("78716a"))
				r.p(p.x + 5, p.y - 1, 2, 2, Color("57534e"))
				r.p(p.x + 1, p.y - 3 if fel else p.y + 2, 3, 3, Color("9a928a"))
	if _macska >= 0.0 and _macska < 3.6:      # a kukából kiugrik, és el a kapu felé
		var x := 188.0 - _macska * 56.0
		var y := 236.0 - maxf(0.0, sin(minf(_macska * 3.2, PI)) * 24.0) - maxf(0.0, 22.0 - _macska * 40.0)
		r.draw_set_transform(Vector2(x + 16, y + 4), 0.0, Vector2(-1, 1))
		r.draw_texture_rect_region(CICA, Rect2(0, 0, 16, 9), Rect2(361 + 16 * (int(_t * 10.0) % 3), 0, 16, 9))
		r.draw_set_transform(Vector2.ZERO)
	if _por >= 0.0 and _por < 1.3:
		for i in 14:
			var a := i * 2.4
			r.p(444 + roundf(cos(a) * (6 + _por * 16)), 212 + roundf(sin(a) * (7 + _por * 9) - _por * 8), 2, 2, Color(0.75, 0.68, 0.55, 0.5 * (1.0 - _por / 1.3)))

# Ha a játékos sokáig nem nyúl hozzá (Beall.MAGATOL): a jelenet magától lép tovább.
func magatol() -> bool:
	if jatekos == null or _foglalt:
		return false
	if not _lepcso and _cel < 0.0:
		var h: Dictionary = helyek[4 if _szint == 0 else -1]
		if bluem.position.x >= h.x0 and bluem.position.x <= h.x1:
			_hely(h)
		else:
			_celhely = h
			_cel = (h.x0 + h.x1) / 2.0
	return true
