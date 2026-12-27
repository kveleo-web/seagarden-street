class_name Para
extends Node2D
# A párás oldalablak. Ahol Bluem ujja végighúz, ott kilátszik az esti táj; a vonalak végéből
# néha lefut egy csepp. Nyilak vagy kar: az ujj mozog. Egér: lenyomva rajzol. Nincs értékelve, nincs cél.

const UVEG := [Vector2(34, 193), Vector2(91, 58), Vector2(107, 41), Vector2(140, 32), Vector2(429, 32), Vector2(439, 193)]
const SZIN := Color(0.36, 0.44, 0.56)
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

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
	for y in range(28, 193):
		for x in range(32, 445):
			if Geometry2D.is_point_in_polygon(Vector2(x, y), pol):
				# a szélek felé sűrűbb a pára
				var d := Vector2((x - 240) / 230.0, (y - 112) / 100.0).length()
				var suru: bool = d * 0.9 > (BAYER[(y % 4) * 4 + x % 4] + 0.5) / 16.0
				_kep.set_pixel(x, y, Color(SZIN, 0.9 if suru else 0.8))
	_tex = ImageTexture.create_from_image(_kep)

func _torol(p: Vector2, r: float) -> void:
	for y in range(int(p.y - r), int(p.y + r) + 1):
		for x in range(int(p.x - r), int(p.x + r) + 1):
			if x < 0 or y < 0 or x > 479 or y > 269:
				continue
			if Vector2(x, y).distance_to(p) <= r + 0.3:
				var c := _kep.get_pixel(x, y)
				if c.a > 0.0:
					c.a = 0.0
					_kep.set_pixel(x, y, c)
	_valtozott = true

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
		draw_rect(Rect2(_ujj.round() - Vector2(1, 1), Vector2(3, 3)), Color("daa07c"))
