class_name Rohanas
extends Jelenet
# Az utolsó percben átirányított vonat (Virág, 2026-12-27: gyors jelenet a lassúak közé): az aluljárón át a harmadik vágányra.
# Fel, le: melyik sávban fut; jobbra: hajt; aki neki megy valakinek, megtorpan. Ha lekési, a következőre ugyanígy fut, csak sötétebben.

const KEP := preload("res://art/vonat/aluljaro.png")
const HOSSZ := 2560.0
const SAV := [204.0, 226.0, 248.0]
const IDO := 22.5
var kor := 0
var _x := 40.0
var _sebr := 60.0
var _s := 1
var _y := 226.0
var _t := 0.0
var _rohan := false
var _all := 0.0
var _b: AnimatedSprite2D
var _kamx := 0.0
var _dolgok: Array = []      # {x, s, mi, f, seb, volt}
var _m: CanvasModulate
var _zihal := 0.0

func _ready() -> void:
	super._ready()
	Rajz.uj(self, -10, func(r: Rajz):
		var o := fposmod(_kamx, 1440.0)
		for i in 2:
			r.draw_texture(KEP, Vector2(roundf(_kamx - o + i * 1440.0), 0))
		# a hármas följárata a végén: fény jön le
		var v := HOSSZ - 16.0
		r.draw_texture_rect_region(KEP, Rect2(v, 46, 98, 134), Rect2(24, 46, 98, 134))
		r.p(v + 23, 50, 6, 10, Color("2e3a54"))
		for i in 5:      # a tábla számából hármas lesz
			r.p(v + (23 if i in [0, 4] else 25 if i == 2 else 27), 50 + i * 2, 6 if i in [0, 4] else 4 if i == 2 else 2, 2, Color("fff0d0"))
		Ragyogas.fenyfolt(r, Vector2(v + 66, 84), 130, 110, Color(1.0, 0.86, 0.6, 0.4)))
	Rajz.uj(self, 1, _dolog_rajz)
	_m = CanvasModulate.new()
	add_child(_m)
	_m.color = [Color(1, 1, 1), Color(0.66, 0.68, 0.86), Color(0.45, 0.47, 0.7)][mini(kor, 2)]
	_b = figura("bluem_26", _x, _y)
	_b.speed_scale = 2.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 11 + kor
	var x := 330.0
	var i := 0
	while x < HOSSZ - 160.0:
		var mi: String = ["ember", "bor", "ember", "tocsa", "szembe", "galamb", "ember", "bor", "szembe", "tocsa"][i % 10]
		var d := {"x": x, "s": rng.randi_range(0, 2), "mi": mi, "f": null, "volt": false, "u": 0.0, "seb": 0.0}
		if mi in ["ember", "szembe"]:
			d.f = figura(["vevo_a", "neni", "kollega", "vevo_b"][i % 4], x, SAV[d.s], mi == "szembe")
			d.seb = -44.0 if mi == "szembe" else rng.randf_range(12, 26)
			d.f.play("walk")
			d.f.speed_scale = 0.9 if mi == "szembe" else 0.5
			d.f.set_meta("hang", -80.0)
		_dolgok.append(d)
		x += rng.randf_range(105, 165)
		i += 1
	kamera = Camera2D.new()
	add_child(kamera)
	kamera.position = Vector2(240, 135)
	kamera.make_current()
	tergi("eso", Vector2(236, 150), -10.0, 260.0, 1.7)      # serceg az olaj a lángososnál
	tergi("eso", Vector2(1676, 150), -10.0, 260.0, 1.7)
	tergi("zsongas", Vector2(960, 60), -12.0, 320.0)
	tergi("motor", Vector2(HOSSZ + 100.0, 60), -4.0, 900.0)      # fent már ott áll a vonat
	fuleles(_b)
	Beall.hatterhang("plaza", -20.0)
	_rohan = true
	sugo("sug_rohan")

func _dolog_rajz(r: Rajz) -> void:
	for d in _dolgok:
		var x: float = roundf(d.x)
		var y: float = SAV[d.s]
		match d.mi:
			"bor":      # otthagyott, kerekes bőrönd; ha nekimennek, eldől
				if d.volt:
					r.p(x - 16, y - 11, 30, 11, Color("7a2652"))
					r.p(x - 16, y - 11, 30, 2, Color("a8386e"))
					r.p(x + 14, y - 8, 8, 2, Color("8a8c90"))
				else:
					r.p(x - 5, y - 38, 1, 14, Color("8a8c90"))
					r.p(x + 4, y - 38, 1, 14, Color("8a8c90"))
					r.p(x - 5, y - 39, 10, 2, Color("3a3c46"))
					r.p(x - 9, y - 25, 18, 23, Color("7a2652"))
					r.p(x - 9, y - 25, 18, 2, Color("a8386e"))
					r.p(x + 6, y - 23, 3, 21, Color("501838"))
					r.p(x - 5, y - 18, 11, 1, Color("501838"))
					r.p(x - 7, y - 2, 3, 2, Color("1e1a28"))
					r.p(x + 4, y - 2, 3, 2, Color("1e1a28"))
			"tocsa":
				r.p(x - 17, y - 3, 34, 4, Color("5a7086"))
				r.p(x - 11, y - 4, 24, 1, Color("8aa4b4"))
				r.p(x - 12, y + 1, 26, 1, Color("48586c"))
				if d.volt and d.u < 0.6:
					for i in 9:
						r.p(x - 16 + i * 4, y - 3 - sin(minf(1.0, d.u / 0.6) * PI) * (6 + i * 5 % 9), 2, 2, Color("a8c0cc"))
			"galamb":
				for i in 4:
					var u: float = d.u
					var gx := x + i * 9 - 14 + u * (40 + i * 26)
					var gy := y - 3 - (i % 2) * 3 - u * (52 + i * 14)
					r.p(gx, gy - 4, 7, 4, Color("6a7086"))
					r.p(gx + 6, gy - 7, 3, 4, Color("8a90a4"))
					if d.volt:
						r.p(gx + 1, gy - (9 if fposmod(r.t * 9.0 + i, 1.0) < 0.5 else 2), 4, 4, Color("9aa0b4"))
					else:
						r.p(gx + 2, gy, 1, 2, Color("c87a5a"))

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("fel"):
		_s = maxi(0, _s - 1)
	elif e.is_action_pressed("le"):
		_s = mini(2, _s + 1)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_s = 0 if e.position.y < 206 else 2 if e.position.y > 234 else 1

func _process(dt: float) -> void:
	super._process(dt)
	if _b == null:
		return
	_t += dt
	if not _rohan:
		return
	_all = maxf(0.0, _all - dt)
	var hajt := Input.is_action_pressed("jobbra") or (Beall.eger and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) or Beall.tetlen > Beall.MAGATOL - 8.0
	var cel := 0.0 if _all > 0.0 else (142.0 if hajt else 96.0) if not Input.is_action_pressed("balra") else 50.0
	_sebr = move_toward(_sebr, cel, dt * (300.0 if cel < _sebr else 90.0))
	_x += _sebr * dt
	_y = move_toward(_y, SAV[_s], dt * 95.0)
	_b.position = Vector2(_x, _y)
	_b.z_index = int(_y) - 200
	if _all > 0.0:
		allj(_b)
	else:
		if _b.animation != "walk":
			_b.play("walk")
		_b.speed_scale = clampf(_sebr / 46.0, 0.8, 2.6)
	_zihal -= dt
	if _sebr > 120.0 and _zihal < 0.0:
		_zihal = 2.6
		Beall.hang("nesz_sohaj", -15.0, 1.7)
	for d in _dolgok:
		if d.mi in ["ember", "szembe"]:
			d.x += (0.0 if d.volt and d.u < 1.2 else d.seb) * dt
			d.f.position.x = d.x
			d.f.z_index = int(d.f.position.y) - 200
		if d.volt:
			d.u += dt
		var tav: float = d.x - _x
		if d.mi == "galamb" and tav < 60.0 and not d.volt:      # maguktól felrebbennek
			d.volt = true
			Beall.hang("eso", -12.0, 3.0)
		if d.volt or absf(tav) > 13.0 or absf(_y - SAV[d.s]) > 9.0:
			continue
		d.volt = true
		match d.mi:
			"tocsa":
				Beall.hang("csepp", -6.0, 0.8)
				_sebr *= 0.62
			"bor":
				Beall.hang("dobban", -6.0, 0.8)
				_sebr = 0.0
				_all = 0.55
			"ember", "szembe":
				Beall.hang("nesz_dzseki1", -4.0)
				_sebr = 0.0
				_all = 0.6
				d.f.flip_h = _x < d.x
				allj(d.f)
				mond(d.f, ["ro_1", "ro_2", "ro_3"][randi() % 3], {"auto": 0.5, "vazlat": false})
				_ujra(d)
	_kamx = lerpf(kamera.position.x, _x + 70.0 + _sebr * 0.35, minf(1.0, dt * 4.0)) - 240.0
	_kamx = maxf(0.0, _kamx)
	kamera.position = Vector2(roundf(_kamx) + 240.0, 135)
	if _x > HOSSZ + 8.0:
		_rohan = false
		_veg()

func _ujra(d: Dictionary) -> void:
	await get_tree().create_timer(1.2, false).timeout
	if is_instance_valid(d.f):
		d.f.flip_h = d.seb < 0.0
		d.f.play("walk")

func _veg() -> void:
	sugo("")
	var elerte := _t < IDO or kor >= 2
	# föl a lépcsőn
	_b.speed_scale = 1.8
	var tw := create_tween()
	tw.tween_property(_b, "position", Vector2(HOSSZ + 52.0, 108), 1.5)
	tw.parallel().tween_property(_b, "modulate:a", 0.0, 0.4).set_delay(1.1)
	if not elerte:      # fent becsukódik az ajtó, és elmegy
		Beall.hang("dobban", -4.0, 0.7)
	await tw.finished
	Beall.hatterhang("", 0)
	vege.emit(elerte)
