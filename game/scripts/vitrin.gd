class_name Vitrin
extends Node2D
# A krémes vitrin közelről, Bluem szemmagasságából. Hat tégely; egyik sincs teszternek jelölve.
# Kettő majdnem egyforma. Kézbe lehet venni őket (német címke, Bluem egy mondata), és egyet odaadni anyának.
# Amit Bluem kézbe vesz, arról lesz egy szava (Szocetli). Közben az üvegben látszik az őr: meg-megáll, és egyre közelebb jön.
# Visszaadja a kiválasztott tégely sorszámát, -1-et, ha Bluem otthagyja a vitrint, -2-t, ha senki nem játszik (próbarobot), -3-at, ha Bluem az üvegben őt nézi: megfordul, és megkérdezi (Virág, 2026-12-29).

signal _vege(i)

const SZO := ["w_nyitva", "w_hideg", "w_csoki", "w_piros", "w_egyforma", "w_sok_betu"]
const LEPES := 1.5      # ennyi ideig jön az őr…
const ALL := 1.3        # …és ennyit áll
const UT := 9           # ennyi nekilendülésből ér oda

const KOZEP := [60, 132, 204, 276, 348, 420]
const SZELES := [34, 28, 38, 30, 34, 26]
const TINTA := Color("2a2430")

var j: Jelenet
var _bg: Texture2D
var _tegely: Texture2D
var sel := 0
var _elozo := 0
var _kezben := -1          # melyik van kézben (-1: egyik sem)
var _opcio := 0            # kézben: 0 = odaadom, 1 = visszateszem
var _szol := false
var _a := 0.0
var _emel := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _rect: Array = []
var allas: Dictionary      # {"ido": mp}: az őr útja megmarad, ha Bluem ellép a vitrintől
var cetli: Szocetli
var _or: SpriteFrames
const ORNAGY := preload("res://art/dupla/or.png")      # nagyban rajzolva: ugyanakkora képpont, mint a tégelyeké
var _lep := 0.0
var _kesz := false

static func nyit(jel: Jelenet, c: Szocetli, all: Dictionary) -> int:
	var v := Vitrin.new()
	v.cetli = c
	v.allas = all
	v._or = load("res://art/fejezet1/or.tres")
	v.j = jel
	v._bg = load("res://art/fejezet1/flida_vitrin_fenyes.png")
	v._tegely = load("res://art/fejezet1/flida_tegelyek.png")
	jel.ui.add_child(v)
	jel.sugo("sug_vitrin")
	var i: int = await v._vege
	v._kesz = true
	jel.sugo("")
	var tw := v.create_tween()
	tw.tween_property(v, "_a", 0.0, 0.3)
	await tw.finished
	v.queue_free()
	return i

func _ready() -> void:
	z_index = 20
	var tw := create_tween()
	tw.tween_property(self, "_a", 1.0, 0.35)
	_kerdez()

func _kerdez() -> void:
	if allas.has("kerdezte"):
		return
	allas["kerdezte"] = true
	_szol = true
	await j.var_(0.5)
	await j.mond(null, "f_a2", {"hol": Vector2(240, 104), "auto": 1.6})
	await _szunet()

func _szunet() -> void:
	await get_tree().process_frame
	_szol = false

func _process(dt: float) -> void:
	for i in 6:
		var cel := 3.0 if (i == sel and _kezben < 0) else 0.0
		_emel[i] = move_toward(_emel[i], cel, dt * 20.0)
	modulate = Color(1, 1, 1, _a)
	queue_redraw()
	# amíg valaki beszél, az idő áll: az olvasás nem kerül időbe
	if _szol or _kesz or _a < 0.9:
		return
	if _ott():      # odaért, és ott áll: a döntés Bluemé marad (Virág, 2026-12-31: semmi nem dől el magától)
		if Beall.magatol_be and Beall.tetlen > 12.0:
			_kesz = true
			_vege.emit(-2)
		return
	allas.ido = minf(allas.ido + dt * Beall.turelem(), UT * (LEPES + ALL))
	if _ott():
		Beall.hang("lepes", -3.0, 0.7)
		Beall.rezeg(0.5, 0.25, 0.2)
	if _jon():
		_lep += dt
		if _lep > 0.42:
			_lep = 0.0
			Beall.hang("lepes", lerpf(-22.0, -6.0, _kozel()), 0.8)

func _ott() -> bool:
	return allas.ido >= UT * (LEPES + ALL)

func _jon() -> bool:
	return not _ott() and fmod(allas.ido, LEPES + ALL) >= ALL

# 0: az ajtónál, 1: mögötted
func _kozel() -> float:
	return messze(allas.ido)

static func messze(ido: float) -> float:
	var k := LEPES + ALL
	return 1.0 if ido >= UT * k else clampf((floorf(ido / k) + maxf(0.0, fmod(ido, k) - ALL) / LEPES) / UT, 0.0, 1.0)

# A harmadik lehetőséget csak az kapja kiírva, akinek eszébe jutott (látta az őr arcát a kocsiablakon át), vagy aki épp az őrt nézi az üvegben (2. kör, 2026-12-31).
func _kiirva() -> bool:
	return Beall.orarc or sel == 6

func _kerd_rect() -> Rect2:
	return Rect2(14, 246, Iras.szeles(Beall.t("v_megkerdez")) + 14, 17)

func _or_rect() -> Rect2:
	return Rect2(roundf(lerpf(-70.0, 190.0, _kozel())) + 44.0, 92, 40, 50)

# az őr tükörképe az üvegben, a tégelyek mögött
func _tukorkep() -> void:
	var kz := _kozel()
	var nev := "walk" if _jon() and not _szol else "idle"
	var n := _or.get_frame_count(nev)
	var t: AtlasTexture = _or.get_frame_texture(nev, int(allas.ido * (24.0 if nev == "walk" else 0.8)) % n)
	draw_texture_rect_region(ORNAGY, Rect2(roundf(lerpf(-70.0, 190.0, kz)), 92, 128, 104), Rect2(t.region.position * 2.0 + Vector2(0, 6), Vector2(128, 104)), (Color(0.62, 0.46, 0.5, 0.92) if _ott() else Color(0.5, 0.34, 0.42, lerpf(0.3, 0.75, kz))) if sel != 6 or _kezben >= 0 else Color(0.95, 0.78, 0.72, 0.95))

func _unhandled_input(e: InputEvent) -> void:
	if _szol or _kesz or _a < 0.9:
		return
	if _kezben < 0:
		if e.is_action_pressed("balra"):
			sel = (sel + 6) % 7
		elif e.is_action_pressed("jobbra"):
			sel = (sel + 1) % 7
		elif e.is_action_pressed("ok"):
			if sel == 6:
				_vege.emit(-3)
			else:
				_kezbe(sel)
		elif e.is_action_pressed("megse") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT):
			_vege.emit(-1)
		elif e is InputEventMouseMotion:
			if sel == 6:
				sel = _elozo
			for i in 6:
				if _tegely_rect(i).grow(4).has_point(e.position):
					sel = i
					_elozo = i
			if _or_rect().has_point(e.position) or (_kiirva() and _kerd_rect().has_point(e.position)):
				sel = 6
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for i in 6:
				if _tegely_rect(i).grow(4).has_point(e.position):
					sel = i
					_kezbe(i)
			if _kezben < 0 and (_or_rect().has_point(e.position) or (_kiirva() and _kerd_rect().has_point(e.position))):
				_vege.emit(-3)
		else:
			return
		get_viewport().set_input_as_handled()
	else:
		if e.is_action_pressed("balra") or e.is_action_pressed("jobbra"):
			_opcio = 1 - _opcio
		elif e.is_action_pressed("ok"):
			_dont(_opcio)
		elif e.is_action_pressed("megse") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT):
			_dont(1)
		elif e is InputEventMouseMotion:
			for i in _rect.size():
				if _rect[i].grow(2).has_point(e.position):
					_opcio = i
		elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			for i in _rect.size():
				if _rect[i].grow(2).has_point(e.position):
					_dont(i)
		else:
			return
		get_viewport().set_input_as_handled()

func _kezbe(i: int) -> void:
	_kezben = i
	j.sugo("")      # a két lehetőség helyén ne legyen súgó
	_opcio = 0
	_szol = true
	Beall.hang("kattan", -20.0, 1.8)
	queue_redraw()
	await j.var_(0.25)
	if i == 0:      # mozog a teteje: elfordul az ujja alatt
		Beall.hang("tegely_ra", -12.0, 1.1)
	await j.mond(null, "f_t%d" % i, {"hol": Vector2(240, 58)})
	cetli.ad(SZO[i], Vector2(200, 130))
	await _szunet()

func _dont(o: int) -> void:
	if o == 0:
		_vege.emit(_kezben)
	else:
		Beall.hang("kattan", -22.0, 1.5)
		_kezben = -1
		j.sugo("sug_vitrin")

func _tegely_rect(i: int) -> Rect2:
	var w: int = SZELES[i]
	return Rect2(KOZEP[i] - w / 2.0 - 1, 141 + 10, w + 2, 46)

func _draw() -> void:
	if _a <= 0.0:
		return
	draw_texture(_bg, Vector2.ZERO)
	_tukorkep()
	for i in 6:
		if i == _kezben:
			continue
		var src := Rect2(i * 56, 0, 56, 56)
		draw_texture_rect_region(_tegely, Rect2(KOZEP[i] - 28, 141 - _emel[i], 56, 56), src)
	if _kezben < 0 and _kiirva():
		var s := Beall.t("v_megkerdez")
		var r := _kerd_rect()
		draw_rect(r.grow(1), TINTA)
		draw_rect(r, Color("f2ecdc") if sel == 6 else Color("a39a94"))
		if sel == 6:
			draw_rect(Rect2(r.position + Vector2(0, r.size.y - 2), Vector2(r.size.x, 2)), Color("e08a2a"))
		Iras.rajzol(self, s, r.position + Vector2(7, 5), TINTA)
	if _kezben >= 0:
		# a tégely közelről: a kép közepén, nagyban, mögötte elhalványul a vitrin
		draw_rect(Rect2(0, 0, 480, 270), Color(0.08, 0.06, 0.08, 0.55))
		var src := Rect2(_kezben * 56, 0, 56, 56)
		draw_texture_rect_region(_tegely, Rect2(240 - 84, 70, 168, 168), src)
		var cim := Beall.t("f_c_t%d" % _kezben)
		var w := Iras.szeles(cim)
		draw_rect(Rect2(240 - w / 2.0 - 5, 238, w + 10, 13), Color("efe6d0"))
		Iras.rajzol(self, cim, Vector2(240 - w / 2.0, 241), TINTA)
		# két lehetőség
		_rect.clear()
		var opts := [Beall.t("v_odaad"), Beall.t("v_vissza")]
		var x := [120.0, 360.0]
		for o in 2:
			var tw := Iras.szeles(opts[o]) + 10
			var r := Rect2(x[o] - tw / 2.0, 254, tw, 13)
			_rect.append(r)
			var akt := o == _opcio
			draw_rect(r, Color("f2ecdc") if akt else Color(0.95, 0.92, 0.86, 0.35))
			if akt:
				draw_rect(Rect2(r.position + Vector2(0, r.size.y - 2), Vector2(r.size.x, 2)), Color("e08a2a"))
			Iras.rajzol(self, opts[o], r.position + Vector2(5, 3), TINTA if akt else Color("e8e2d4"))
