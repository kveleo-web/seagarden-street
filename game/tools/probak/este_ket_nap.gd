# két állapot egymás mellett, a lakás első pillanatai: -- <elotag> jo|ro
extends SceneTree
func _init(): _f.call_deferred()
func _f():
	var a := OS.get_cmdline_user_args(); var B = root.get_node("Beall"); B.uj_jatek()
	var p := PackedByteArray(); p.resize(56 * 32); p.fill(0)
	for y in 32:
		for x in 56:
			if y > 20: p[y * 56 + x] = 2
			if Vector2(x - 42, y - 8).length() < 5: p[y * 56 + x] = 5
			if absi(x - 18) < 8 and y > 10 and y < 24: p[y * 56 + x] = 3
	B.rajz = p
	if a[1] == "jo":
		B.gondolat = 3; B.rajza = 2; B.levele = 3; B.ugyes = true
	else: B.gondolat = 0; B.rajza = 1; B.levele = 2; B.nyelt = 5
	var n = load("res://scripts/lakas.gd").new(); n.demo = true; root.add_child(n)
	await create_timer(2.0).timeout
	B.magatol_be = true
	var i := 0
	while n._gangon and i < 1200: i += 1; await process_frame
	B.magatol_be = false
	for k in 3:
		await create_timer(3.0).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s_%d.png" % [a[0], k])
	print("K9 ", a[1], " fuzer=", n._fuzer, " gang=", n._gangon); quit()
