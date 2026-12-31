extends SceneTree
# Hozzá sem nyúl a játékhoz: megnézi, magától végigér-e a jelenet (Beall.MAGATOL), és hol vár a legtovább.
# godot --headless --fixed-fps 60 -s tools/tetlen_robot.gd -- <script> [mp] [kulcs=érték..]
func _init(): _f.call_deferred()
func _f():
	var a := OS.get_cmdline_user_args()
	var hossz := float(a[1]) if a.size() > 1 else 600.0
	Engine.time_scale = 4.0
	root.get_node("Beall").magatol_be = not OS.has_environment("VARJ")      # a játékban ez ki van kapcsolva; itt azt nézzük, végigvihető-e
	var n = load("res://scripts/%s.gd" % a[0]).new()
	for k in a.slice(2): n.set(k.split("=")[0], str_to_var(k.split("=")[1]))
	var v := {"k": false}
	if n.has_signal("vege"):
		n.vege.connect(func(_e = null): v.k = true)
	root.add_child(n)
	var t := 0.0
	while t < hossz and not v.k and is_instance_valid(n):
		await process_frame
		t += 4.0 / 60.0
	print("tetlen ", a[0], " ", a.slice(2), " vege=", v.k, " ido=", int(t))
	if not v.k and is_instance_valid(n):
		var fut := []
		for g in [n, n.get("ui")]:
			if g:
				for c in g.get_children():
					if c.get_script() and c.is_processing_unhandled_input() or c.is_processing_input():
						fut.append(c.get_script().resource_path.get_file() if c.get_script() else c.name)
		var hk := []
		for h in n.get("helyek"):
			if not h.has("rejtett"): hk.append("%d-%d%s%s%s" % [h.x0, h.x1, "v" if h.volt else "", "F" if h.fo else "", "E" if h.erint else ""])
		print("  itt all: jatekos=", n.jatekos != null, " x=", n.jatekos.position.x if n.jatekos else 0, " foglalt=", n._foglalt, " bemenet=", n.bemenet.is_valid(), " var_nyomas=", n._var_nyomas, " fut=", fut, " sugo=", n._sugo_kulcs, " helyek=", hk)
	quit()
