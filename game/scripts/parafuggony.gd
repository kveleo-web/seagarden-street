class_name Parafuggony
extends ColorRect
# Két hely és két kor között fénylő esőpára. Hátul teljesen eltakarja a képek találkozását, elöl az alakokat is elnyeli félig:
# aki belép, abból árny lesz, és a túloldalon másik korban jön elő. Vágás, vonal nincs.

var ido := 0.0
static func uj(j: Node, kozep: float, szeles: float, szinek: Array, elol := 0.55) -> Array:
	var ki := []
	for q in [[-2, 1.0, 1.0, 0.07], [6, 0.6, elol, 0.25]]:
		var n := Parafuggony.new()
		n.size = Vector2(roundf(szeles * q[1]), 270)
		n.position = Vector2(roundf(kozep - n.size.x / 2.0), 0)
		n.z_index = q[0]
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/parafuggony.gdshader")
		m.set_shader_parameter("meret", n.size)
		m.set_shader_parameter("ero", q[2])
		m.set_shader_parameter("mag", q[3])
		for i in 3:
			m.set_shader_parameter(["fent", "kozep", "lent"][i], szinek[i])
		n.material = m
		j.add_child(n)
		ki.append(n)
	Rajz.uj(j, -1, func(r: Rajz):      # valahol a párában lámpa ég: arrafelé kell menni
		var u := 0.9 + 0.1 * sin(r.t * 0.6)
		Ragyogas.fenyfolt(r, Vector2(kozep - szeles * 0.16, 150), 200, 130, Color(1.0, 0.8, 0.52, 0.2 * u))
		Ragyogas.fenyfolt(r, Vector2(kozep - szeles * 0.16, 104), 74, 58, Color(1.0, 0.87, 0.62, 0.34 * u))
		Ragyogas.fenyfolt(r, Vector2(kozep - szeles * 0.16, 214), 170, 26, Color(1.0, 0.8, 0.5, 0.2 * u)))
	return ki

func _process(dt: float) -> void:
	ido += dt
	material.set_shader_parameter("ido", ido)

# kort váltani: a régi alak elhalványul, az új közben jön elő ugyanott, ugyanabban a lépésben
static func csere(j: Jelenet, regi: AnimatedSprite2D, uj: AnimatedSprite2D, t := 0.7) -> void:
	uj.z_index = regi.z_index
	if uj.sprite_frames.has_animation(regi.animation):
		uj.play(regi.animation)
	var a := uj.modulate.a
	uj.modulate.a = 0.0
	j._figurak.erase(regi)
	var r := Rajz.uj(j, regi.z_index, func(_r: Rajz):
		if is_instance_valid(regi) and is_instance_valid(uj):
			regi.position = uj.position
			regi.flip_h = uj.flip_h
			regi.frame = uj.frame % maxi(1, regi.sprite_frames.get_frame_count(regi.animation)))
	var tw := j.create_tween()
	tw.tween_property(uj, "modulate:a", a, t * 0.6)
	tw.tween_property(regi, "modulate:a", 0.0, t * 0.6)
	tw.tween_callback(func():
		regi.queue_free()
		r.queue_free())
