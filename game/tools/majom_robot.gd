extends SceneTree
# Véletlenszerűen nyomkod egy jelenetet, és szól, ha elhal alatta a folyamat (SCRIPT ERROR) vagy beragad.
# godot --headless --fixed-fps 60 -s tools/majom_robot.gd -- <script> [mag] [mp] [kulcs=érték..]
var _r := RandomNumberGenerator.new()
func _init(): _f.call_deferred()
func _nyom(akcio: String, le: bool) -> void:
	var e := InputEventAction.new()
	e.action = akcio
	e.pressed = le
	Input.parse_input_event(e)
func _eger(p: Vector2, le: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = le
	Input.parse_input_event(e)
func _moz(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	Input.parse_input_event(e)
func _f():
	var a := OS.get_cmdline_user_args()
	_r.seed = int(a[1]) if a.size() > 1 else 1
	seed(_r.seed)
	var hossz := float(a[2]) if a.size() > 2 else 240.0
	Engine.time_scale = 4.0
	var n = load("res://scripts/%s.gd" % a[0]).new()
	for k in a.slice(3): n.set(k.split("=")[0], str_to_var(k.split("=")[1]))
	var v := {"k": false}
	if n.has_signal("vege"):
		n.vege.connect(func(_e = null): v.k = true)
	root.add_child(n)
	var t := 0.0
	var varj := 0
	var akad := []      # 60 ezredmásodpercnél hosszabb képkockák: hol akad meg betöltés miatt
	var tart := ""
	while t < hossz and not v.k and is_instance_valid(n):
		var ora := Time.get_ticks_usec()
		await process_frame
		ora = Time.get_ticks_usec() - ora
		if ora > 60000 and t > 0.3:
			akad.append([snappedf(t, 0.1), ora / 1000])
		t += 4.0 / 60.0
		varj -= 1
		if varj > 0:
			continue
		if tart != "":
			_nyom(tart, false)
			tart = ""
		varj = _r.randi_range(1, 14)
		var m := _r.randf()
		if m < 0.42:
			var p := Vector2(_r.randf_range(4, 476), _r.randf_range(20, 266))
			_moz(p)
			_eger(p, true)
			for i in _r.randi_range(1, 10): await process_frame
			var q := p + Vector2(_r.randf_range(-60, 60), _r.randf_range(-30, 30)) * float(_r.randf() < 0.3)
			_moz(q)
			_eger(q, false)
		else:
			tart = ["ok", "ok", "ok", "balra", "jobbra", "jobbra", "fel", "le", "vissza", "nagyit"][_r.randi() % 10]
			_nyom(tart, true)
			if tart in ["balra", "jobbra", "ok"] and _r.randf() < 0.5:
				varj = _r.randi_range(14, 70)
	print("majom ", a[0], " mag=", _r.seed, " vege=", v.k, " ido=", int(t), " akad=", akad.slice(0, 12))
	if not v.k and is_instance_valid(n):      # hol tart: a jelenet kapcsolói, és hogy él-e még benne valami
		var l := []
		for q in n.get_property_list():
			if q.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and q.type in [TYPE_BOOL, TYPE_INT, TYPE_DICTIONARY] and str(n.get(q.name)).length() < 90:
				l.append("%s=%s" % [q.name, n.get(q.name)])
		print("majom allapot ", " ".join(l))
	quit()
