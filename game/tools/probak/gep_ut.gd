extends SceneTree
func _init(): _f.call_deferred()
func nyom(a):
	for le in [true, false]:
		var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
		for i in 2: await process_frame
func kep(n):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + n + ".png")
func _f():
	var n = load("res://scripts/gep.gd").new()
	var v := {"k": false}
	n.vege.connect(func(_e = null): v.k = true)
	root.add_child(n)
	for i in 60: await process_frame
	await nyom("ok")
	for i in 60: await process_frame
	var e := InputEventAction.new(); e.action = "ok"; e.pressed = true; Input.parse_input_event(e)
	for a in ["jobbra", "le", "balra"]:
		var f := InputEventAction.new(); f.action = a; f.pressed = true; Input.parse_input_event(f)
		for i in 16: await process_frame
		f = f.duplicate(); f.pressed = false; Input.parse_input_event(f)
	e = e.duplicate(); e.pressed = false; Input.parse_input_event(e)
	await kep("_1")
	await nyom("megse")
	for i in 40: await process_frame
	await kep("_2")
	for i in 40: await process_frame
	await kep("_3")
	for k in 14:
		await nyom("ok")
		for i in 24: await process_frame
		if k % 3 == 1: await kep("_4%02d" % k)
		if n._ki == -1.0: break
	for i in 30: await process_frame
	while n._sel != 7: await nyom("jobbra")
	for i in 20: await process_frame
	await kep("_5")
	await nyom("ok")
	for i in 150: await process_frame
	await kep("_6")
	print("GEP ki=", n._ki, " vege=", v.k)
	quit()
