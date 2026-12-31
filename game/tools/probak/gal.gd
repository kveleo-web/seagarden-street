extends SceneTree
func _init(): _f.call_deferred()
func nyom(a, le):
	var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
func _f():
	var a := OS.get_cmdline_user_args()
	var n = load("res://scripts/%s.gd" % a[0]).new()
	for k in a.slice(3): n.set(k.split("=")[0], str_to_var(k.split("=")[1]))
	var v := {"k": false}
	if n.has_signal("vege"): n.vege.connect(func(_e = null): v.k = true)
	root.add_child(n)
	var i := 0
	var db := 0
	while i < 20 * float(a[2]) and not v.k:
		await process_frame
		i += 1
		if i % 60 == 20: nyom("jobbra", true)
		if i % 60 == 42: nyom("jobbra", false)
		if i % 60 == 50: nyom("ok", true)
		if i % 60 == 53: nyom("ok", false)
		if i % 100 == 36:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s_%03d.png" % [a[1], db]); db += 1
	print("GAL ", a[0], " vege=", v.k, " t=", i / 20.0)
	quit()
