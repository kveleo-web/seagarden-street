# k1.gd: jelenet nev, kimenet, mp, mod (nez|jatszik) : 3 mp-enként kép
extends SceneTree
func _init(): _f.call_deferred()
func nyom(a, le):
	var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
func _f():
	var a := OS.get_cmdline_user_args()
	var n
	if a[0] == "kantin": n = load("res://scenes/kantin_01.tscn").instantiate() if ResourceLoader.exists("res://scenes/kantin_01.tscn") else load("res://scripts/kantin.gd").new()
	else: n = load("res://scripts/%s.gd" % a[0]).new()
	var v := {"k": false}
	n.vege.connect(func(_e = null): v.k = true)
	root.add_child(n)
	var i := 0
	while i < 20 * float(a[2]) and not v.k:
		await process_frame
		i += 1
		if a[3] == "jatszik":
			if i % 60 == 20: nyom("jobbra", true)
			if i % 60 == 42: nyom("jobbra", false)
			if i % 60 == 50: nyom("ok", true)
			if i % 60 == 53: nyom("ok", false)
		if i % 60 == 30:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s_%03d.png" % [a[1], i / 60])
	print("K1 ", a[0], " ", a[3], " vege=", v.k, " t=", i / 20.0)
	quit()
