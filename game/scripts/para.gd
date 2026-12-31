class_name Para
extends Node2D
# A párás oldalablak. Ahol Bluem ujja végighúz, ott kilátszik az esti táj; a vonalak végéből
# néha lefut egy csepp. Nyilak vagy kar: az ujj mozog. Egér: lenyomva rajzol. Nincs értékelve, nincs cél.

const UVEG := [Vector2(38, 195), Vector2(88, 58), Vector2(104, 40), Vector2(136, 30), Vector2(433, 28), Vector2(443, 195)]      # a kerete alá is befut
const SZIN := Color(0.36, 0.44, 0.56)

var aktiv := false
var rajzolt := 0.0        # az eddig húzott vonal hossza
var _kep: Image
var _tex: ImageTexture
var _ujj := Vector2(240, 118)
var _cseppek: Array = []
var _elozo_eger := Vector2(-1, -1)
var _valtozott := false
var _hang: AudioStreamPlayer      # nyiszeg az ujja a vizes üvegen, amíg húzza
var _nyom := 0.0

func _ready() -> void:
	_hang = Beall.hurok(self, "uveg")
	_hang.stop()
	_kep = Image.create(480, 270, false, Image.FORMAT_RGBA8)
	var pol := PackedVector2Array(UVEG)
	for cy in range(14, 98):      # kétszeres képpont, mint a kocsi
		for cx in range(16, 223):
			var p := Vector2(cx * 2 + 1, cy * 2 + 1)
			if Geometry2D.is_point_in_polygon(p, pol):
				# a szélek felé sűrűbb a pára
				var d := Vector2((p.x - 240) / 230.0, (p.y - 112) / 100.0).length()
				_kep.fill_rect(Rect2i(cx * 2, cy * 2, 2, 2), Color(SZIN, 0.8 + 0.1 * snappedf(clampf(d * 0.9, 0.0, 1.0), 0.25)))
	_tex = ImageTexture.create_from_image(_kep)

func _torol(p: Vector2, r: float) -> void:
	var ko := (p * 0.5).floor()
	var n := ceili(r * 0.5)
	for cy in range(int(ko.y) - n, int(ko.y) + n + 1):
		for cx in range(int(ko.x) - n, int(ko.x) + n + 1):
			if cx >= 0 and cy >= 0 and cx < 240 and cy < 135 and Vector2(cx, cy).distance_to(ko) <= r * 0.5 + 0.3:
				_kep.fill_rect(Rect2i(cx * 2, cy * 2, 2, 2), Color(0, 0, 0, 0))
	_valtozott = true

func tiszta(r: Rect2) -> float:      # a terület mekkora részét törölte le
	var n := 0
	var ossz := 0
	for y in range(int(r.position.y), int(r.end.y), 2):
		for x in range(int(r.position.x), int(r.end.x), 2):
			ossz += 1
			if _kep.get_pixel(x, y).a < 0.1:
				n += 1
	return n / maxf(1.0, ossz)

var _rez := 0.0
func _huz(a: Vector2, b: Vector2) -> void:
	var n := maxi(1, int(a.distance_to(b)))
	for i in n + 1:
		_torol(a.lerp(b, float(i) / n).round(), 3.0)
	rajzolt += a.distance_to(b)
	_nyom = minf(1.0, _nyom + a.distance_to(b) * 0.09)
	if randf() < a.distance_to(b) * 0.012:
		_cseppek.append({"p": b.round() + Vector2(0, 3), "ut": randf_range(12, 46), "v": randf_range(9, 20)})

func _process(dt: float) -> void:
	if aktiv:
		var ir := Input.get_vector("balra", "jobbra", "fel", "le")
		if ir.length() > 0.2:
			var uj := (_ujj + ir * 95.0 * dt).clamp(Vector2(48, 36), Vector2(432, 186))
			_huz(_ujj, uj)
			_ujj = uj
			_rez -= dt
			if _rez <= 0.0:      # az ujja akadozik a vizes üvegen
				_rez = 0.09
				Beall.rezeg(0.1 + randf() * 0.08, 0.0, 0.07)
			_elozo_eger = Vector2(-1, -1)
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			var m := get_viewport().get_mouse_position().clamp(Vector2(40, 30), Vector2(440, 190))
			if _elozo_eger.x >= 0.0:
				_huz(_elozo_eger, m)
			_elozo_eger = m
			_ujj = m
		else:
			_elozo_eger = Vector2(-1, -1)
	_nyom = move_toward(_nyom, 0.0, dt * 9.0)
	# csak rajzolás közben szól; ha megáll az ujja, a lejátszó is leáll
	var kell := aktiv and _nyom > 0.02
	if kell and not _hang.playing:
		_hang.play(randf() * 0.5)
	elif not kell and _hang.playing:
		_hang.stop()
	_hang.volume_db = linear_to_db(0.0001 + _nyom * 0.55)
	_hang.pitch_scale = lerpf(_hang.pitch_scale, 0.86 + _nyom * 0.22, minf(1.0, dt * 6.0))
	for c in _cseppek:
		var l: float = c.v * dt * randf_range(0.2, 1.8)
		c.p.y += l
		c.ut -= l
		if c.p.y < 190.0:
			_torol(c.p.round(), 0.4)
	_cseppek = _cseppek.filter(func(c): return c.ut > 0.0 and c.p.y < 190.0)
	if _valtozott:
		_valtozott = false
		_tex.update(_kep)
	queue_redraw()

func _draw() -> void:
	draw_texture(_tex, Vector2.ZERO)
	if aktiv:
		# hol van az ujja: egy apró, meleg folt
		draw_rect(Rect2((_ujj * 0.5).floor() * 2.0 - Vector2(2, 2), Vector2(4, 4)), Color("daa07c"))
