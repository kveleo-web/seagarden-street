# a vitrin: vár-e; a: üvegbe néz és kérdez, b: visszalép
extends SceneTree
func _init(): _f.call_deferred()
func nyom(a):
	for le in [true, false]:
		var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
		await process_frame
		await process_frame
func kep(n):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(n)
func _f():
	var a := OS.get_cmdline_user_args()
	var b = root.get_node("Beall")
	b.orarc = a[1] == "c"
	var n = load("res://scripts/flida.gd").new()
	var v := {"k": false}
	n.vege.connect(func(_e = null): v.k = true)
	root.add_child(n)
	for i in 60: await process_frame
	n.bluem.position.x = 575.0
	for i in 200: await process_frame
	if b.orarc: await nyom("ok")
	for i in 30: await process_frame
	n._vitrin()
	for i in 20 * 12: await process_frame
	await kep(a[0] + "_" + a[1] + "1.png")
	var t := 0
	while t < 20 * 40 and n._allas.ido < 25.1: await process_frame; t += 1
	for i in 20 * 15: await process_frame
	print("VAR ", a[1], " ido=", n._allas.ido, " vege=", v.k, " el=", n._el)
	await kep(a[0] + "_" + a[1] + "2.png")
	if a[1] == "b":
		await nyom("megse")
		for i in 40: await process_frame
		await kep(a[0] + "_" + a[1] + "3.png")
		print("VISSZA or=", n.orseg.position.x, " bluem=", n.bluem.position.x, " jatekos=", n.jatekos != null)
		quit(); return
	await nyom("balra")
	for i in 6: await process_frame
	await kep(a[0] + "_" + a[1] + "3.png")
	await nyom("ok")
	for i in 60: await process_frame
	await kep(a[0] + "_" + a[1] + "4.png")
	t = 0
	var e := InputEventAction.new(); e.action = "jobbra"; e.pressed = true; Input.parse_input_event(e)
	while t < 20 * 40 and not v.k:
		await process_frame
		t += 1
		if n.jatekos and n._nala == 0 and n.bluem.position.x > 690 and t % 10 == 0: await nyom("ok")
		if n._nala == 1 and n.jatekos:
			e.pressed = false; Input.parse_input_event(e.duplicate())
			n._odaer.emit()
	print("KERDEZ vege=", v.k, " ugyes=", b.ugyes, " t=", t / 20)
	quit()
