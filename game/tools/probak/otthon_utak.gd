# otthon: -- <elotag> <jo|rossz|ugyes|huto>
extends SceneTree
func _init(): _f.call_deferred()
var pre := ""; var sz := 0
func nyom(a):
	for le in [true, false]:
		var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
		for i in 2: await process_frame
func kep():
	sz += 1
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s_%02d.png" % [pre, sz])
var _le := {}
func tart(a, le):
	if _le.get(a, false) == le: return
	_le[a] = le
	var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
func mm(n):
	for c in n.ui.get_children():
		if "_elejek" in c and not c._kesz: return c
	return null
func _f():
	var a := OS.get_cmdline_user_args()
	pre = a[0] + "_" + a[1]
	var b = root.get_node("Beall")
	b.ugyes = a[1] == "ugyes"
	var n = load("res://scripts/otthon.gd").new()
	n.csendes = a[1] == "ugyes"
	n.szavak = ["w_nyitva", "w_egyforma"]
	var v := {"k": ""}
	n.vege.connect(func(e = null): v.k = str(e))
	root.add_child(n)
	for i in 50: await process_frame
	var t := 0; var lepj := 60; var volt := false; var ut := 0.0
	while t < 20 * int(a[2] if a.size() > 2 else '62') and v.k == "":
		await process_frame; t += 1
		if t % (12 if volt or (a[1] == 'ugyes' and t > 160) else 40) == 0:
			await kep()
			print('ALL ', t, ' x=', n.bluem.position.x, ' jat=', n.jatekos != null, ' fogl=', n._foglalt, ' hely=', n.helyek.size(), ' ax=', Input.get_axis('balra','jobbra'), ' volt=', volt)
		var m = mm(n)
		if n.apu: volt = true
		if m:
			tart("balra", false)
			for i in 50: await process_frame
			if a[1] == "rossz":
				await nyom("le")
				await nyom("le")
			await nyom("ok")
			for i in 10: await process_frame
			await kep()
			if a[1] == "rossz": 
				var l: Array = m._lista()
				await nyom("le")
			await nyom("ok"); volt = true
		elif n.jatekos:
			var cel := "balra" if not volt else "jobbra"
			tart("jobbra" if cel == "balra" else "balra", false)
			if (n._foglalt or n.helyek.is_empty()) and not volt: tart("balra", false)
			elif not volt and n.bluem.position.x < 190:
				tart("balra", false)
				if t % 10 == 0: await nyom("ok")
			else: tart(cel, true)
		elif t > lepj:
			lepj = t + 30
			await nyom("ok")
	print("VEGE ", a[1], " ", v.k, " t=", t / 20)
	quit()
