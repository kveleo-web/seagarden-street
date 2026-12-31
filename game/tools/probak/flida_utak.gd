# k2.gd: ki, mód (kerdez|vitrin), mp
extends SceneTree
var n
func _init(): _f.call_deferred()
func nyom(a, le):
	var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
func _f():
	var a := OS.get_cmdline_user_args()
	var b = root.get_node("Beall")
	b.orarc = a[1] == "kerdez"
	n = load("res://scripts/flida.gd").new()
	var v := {"k": false}
	n.vege.connect(func(_e = null): v.k = true)
	root.add_child(n)
	var i := 0
	var ir := ""
	var tart := ""
	var volt_ir := false
	while i < 20 * float(a[2]) and not v.k:
		await process_frame
		i += 1
		var cel := ""
		if n.jatekos:
			var x: float = n.bluem.position.x
			if a[1] == "vitrin": cel = "jobbra" if x < 600 else ""
			elif n._orhely.is_empty() and not n._kiser: cel = "jobbra" if x < 445 else ""
			elif not n._kiser:
				var d: float = n.orseg.position.x - x
				cel = "" if absf(d) < 13 else ("balra" if d < 0 else "jobbra")
			else: cel = ("jobbra" if x < 688 else "") if n._nala == 0 else ("balra" if x > 610 else "")
		if cel != tart:
			if tart != "": nyom(tart, false)
			if cel != "": nyom(cel, true)
			tart = cel
		if tart == "" or i % 60 < 4:
			if i % 24 == 10: nyom("ok", true)
			if i % 24 == 13: nyom("ok", false)
		if a[1] == "kerdez" and not n.jatekos and not volt_ir and n.bluem.position.x > 400 and not b.ugyes:
			if i % 24 == 0: nyom("jobbra", true)
			if i % 24 == 3: nyom("jobbra", false)
		if n._kiser: volt_ir = true
		if i % 60 == 30:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s_%03d.png" % [a[0], i / 60])
	print("K2 ", a[1], " vege=", v.k, " t=", i / 20.0, " ugyes=", b.ugyes, " bx=", n.bluem.position.x)
	quit()
