class_name Levego
extends CanvasLayer
# A jelenet közös levegője. Ha ott vannak a nyugatiak (Virág, 2026-12-27), kivilágosodik: annál jobban, minél közelebb van hozzájuk Bluem;
# amikor elmennek, visszaszürkül. A „koromsötét” hangulatban ellenkezőleg: kúszó sötét, sercegés, visszafelé beszélő hangok, beszivárgó neonköd.

const NYUGAT := ["ingrid", "heidi", "ute", "uwe"]
var j: Jelenet
var kezi := 0.0              # a jelenet maga is kérheti (bécsi álom, puszta)
var kik: Array = []
var e := 0.0
var _volt := false
# Az emlékekben alig látható képernyőcsíkozás van, és ritkán megrebben a kép (Virág, 2026-12-27). A jelenben soha, a feliratokon soha.
const EMLEK := ["auto", "flida", "ovi_kint", "ovi", "otthon", "halasbode", "haz", "nyaralo", "puszta", "ora", "vendeg", "gep", "tabor", "szolo", "szobam", "pc"]
var _emlek := false
var _rebb := 0.0
var _rebbkov := 6.0
var _szuk := 0.0
var _t := 0.0
var _res := 0.0
var _hol := Vector2(240, 150)
var _kor := 175.0
var _all := 0.0
var _elobb := 0.0
var _reskov := 9.0
var _reshol := Vector2(240, 120)
var _lap: ColorRect
var _sutt: AudioStreamPlayer
var _serc: AudioStreamPlayer
var _fesz: AudioStreamPlayer

func _ready() -> void:
	layer = 4
	_lap = ColorRect.new()
	_lap.size = Vector2(480, 270)
	_lap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lap.material = ShaderMaterial.new()
	_lap.material.shader = load("res://shaders/levego.gdshader")
	_lap.visible = false
	add_child(_lap)
	var n: String = j.get_script().resource_path.get_file()
	_emlek = n.get_basename() in EMLEK
	_szuk = (mini(Beall.nyelt, 3) / 3.0 if Beall.jart.get(n, 0) > 0 else 0.0)      # csak annak szűkül, aki lenyelte a mondatait
	Beall.jart[n] = Beall.jart.get(n, 0) + 1

func _process(dt: float) -> void:
	_t += dt
	var cel := kezi
	var n := 0
	for f in kik:
		if is_instance_valid(f) and f.is_visible_in_tree() and f.modulate.a > 0.5 and j.kepernyo(f.position).x > -10.0 and j.kepernyo(f.position).x < 490.0:
			n += 1
			var d := 200.0 if j.jatekos == null else absf(j.jatekos.position.x - f.position.x)
			cel = maxf(cel, 0.62 + 0.38 * clampf(1.0 - d / 130.0, 0.0, 1.0))
	if cel > 0.0:
		_volt = true
	elif _volt:
		cel = -0.6
	var sotet := Beall.hangulat == 3
	e = move_toward(e, cel, dt * (0.5 if cel > e else 0.32))
	for p in j.terhangok:      # velük minden hang tisztább, közelebbi
		if is_instance_valid(p):
			p.volume_db = p.get_meta("db") + 5.0 * e
			p.pitch_scale = p.get_meta("mag") * (1.0 - 0.05 * _szuk)
	_lap.visible = absf(e) > 0.01 or sotet or _szuk > 0.0 or _emlek
	if _emlek:
		_rebbkov -= dt
		if _rebbkov < 0.0:
			_rebbkov = randf_range(0.12, 0.2) if randf() < 0.4 else randf_range(9.0, 20.0)
			_rebb = 1.0
		_rebb = maxf(0.0, _rebb - dt / 0.11)
		_lap.material.set_shader_parameter("crt", 1.0)
		_lap.material.set_shader_parameter("rebb", _rebb)
	if _lap.visible:
		_lap.material.set_shader_parameter("feny", e * (0.55 if sotet else 1.0))
		_lap.material.set_shader_parameter("melyseg", 1.0 - 0.7 * Beall.burok if sotet else 0.0)
		_lap.material.set_shader_parameter("ido", _t)
		if sotet:      # a megmaradó szín kicsit lemaradva követi Bluemet; ha sokáig egy helyben áll, közelebb húzódik a sötét
			var b: Node2D = j.jatekos if j.jatekos != null else j.get("bluem") as Node2D
			var van := is_instance_valid(b) and b.is_visible_in_tree()
			_hol = _hol.lerp(j.kepernyo(b.position) + Vector2(0, -30) if van else Vector2(240, 150), minf(1.0, dt * 2.2))
			var bx := b.position.x if van else 0.0
			_all = 0.0 if absf(bx - _elobb) > 0.2 else _all + dt
			_elobb = bx
			_kor = move_toward(_kor, (122.0 - 44.0 * smoothstep(3.0, 14.0, _all)) if van else 175.0, dt * 26.0)
			_lap.material.set_shader_parameter("bluem", Vector3(_hol.x, _hol.y, _kor + 5.0 * sin(_t * 0.8)))
		_lap.material.set_shader_parameter("szuk", _szuk * (1.0 - Beall.burok) * (1.0 - maxf(e, 0.0)))
	if not sotet:
		if _serc:
			_serc.stop()
			_sutt.stop()
			_fesz.queue_free()
			_serc.queue_free()
			_sutt.queue_free()
			_serc = null
			_lap.material.set_shader_parameter("res", Vector3.ZERO)
		return
	if _serc == null:
		_serc = Beall.hurok(self, "havas")
		_sutt = Beall.hurok(self, "suttog", randf() * 8.0)
		_fesz = Beall.hurok(self, "feszultseg")
	_reskov -= dt
	if _reskov < 0.0:
		_reskov = randf_range(16.0, 28.0)
		_res = 1.0
		_reshol = Vector2([20.0, 460.0, randf_range(120, 360)].pick_random(), randf_range(110, 215))      # a szélről vagy a padló felől
		Beall.hang("eroter", -16.0, 0.6)
	_res = maxf(0.0, _res - dt / 7.0)
	var m := sin((1.0 - _res) * PI) if _res > 0.0 else 0.0
	_lap.material.set_shader_parameter("res", Vector3(_reshol.x, _reshol.y, m))
	_fesz.volume_db = -24.0 + 9.0 * m + 3.0 * sin(_t * 0.17)
	_serc.volume_db = -42.0 + 13.0 * m + 3.0 * sin(_t * 0.5)
	_sutt.volume_db = -30.0 + 11.0 * m + 4.0 * sin(_t * 0.31)
