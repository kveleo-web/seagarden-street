# ovi: -- <elotag> <jo|rossz|tetova|ugyes>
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
func mm(n):
	for c in n.ui.get_children():
		if "_elejek" in c and not c._kesz: return c
	return null
func _f():
	var a := OS.get_cmdline_user_args()
	pre = a[0] + "_" + a[1]
	var b = root.get_node("Beall")
	b.ugyes = a[1] == "ugyes"
	var n = load("res://scripts/ovi.gd").new()
	if a[1] != "rossz": n.szavak = ["w_nyitva", "w_egyforma", "w_kosar"]
	var v := {"k": ""}
	n.vege.connect(func(e = null): v.k = str(e))
	root.add_child(n)
	for i in 50: await process_frame
	n._bent.emit()
	var t := 0; var mondatok := 0; var lepj := 60
	while t < 20 * 75 and v.k == "":
		await process_frame; t += 1
		if t % 50 == 0: await kep()
		var m = mm(n)
		if m:
			mondatok += 1
			var var_ := 16.0 if a[1] == "tetova" and mondatok == 2 else 4.0
			while m._ido < var_:
				await process_frame; t += 1
				if t % 60 == 0 or m._roptek.any(func(r): return r.u > 0.45 and r.u < 0.52): await kep()
			var kezd := 0 if mondatok == 1 else (1 if a[1] != "rossz" else 2)
			for i in kezd: await nyom("le")
			await nyom("ok")
			for i in 12: await process_frame
			await kep()
			var l: Array = m._lista()
			var jok := ["v_kiprobalo", "v_or", "v_kerdeztem"]
			for i in l.size():
				if l[i].k in jok and a[1] != "rossz" or (mondatok == 1 and l[i].k in jok):
					for z in i: await nyom("le")
					break
			print("LISTA ", l.map(func(q): return q.k), " sel=", m.sel)
			await kep()
			await nyom("ok")
		elif not n.jatekos and t > lepj:
			lepj = t + 34
			await nyom("ok")
		elif n.eredmeny != "" and n.jatekos:
			var ir := "jobbra" if a[1] == "jo" else "balra"
			for i in 70: await process_frame
			var e := InputEventAction.new(); e.action = ir; e.pressed = true; Input.parse_input_event(e)
			for i in 130:
				await process_frame
				if n.bluem.position.x > 425 and a[1] == "jo": break
				if i % 13 == 12:
					await kep()
					print('ALAK ', sz, ' bluem=', int(n.bluem.position.x), ' a=', int(n.a.position.x), ' b=', int(n.b.position.x), ' c=', int(n.c.position.x))
			n._bent.emit()
	print("VEGE ", a[1], " ", v.k, " t=", t / 20)
	quit()
