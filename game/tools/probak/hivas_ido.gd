# hivas ideje: -- <elotag> <bent|targyalo> <nyelt> ; kiírja, mikor mi szól, és mennyi a csend
extends SceneTree
func _init(): _f.call_deferred()
var t := 0.0
func nyom(a):
	for le in [true, false]:
		var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
		for i in 2: await process_frame
func _f():
	var a := OS.get_cmdline_user_args()
	var b = root.get_node("Beall")
	b.nyelt = int(a[2])
	var n = load("res://scripts/hivas.gd").new()
	n.set(a[1], true)
	var v := {"k": false}
	n.vege.connect(func(_e = null): v.k = true)
	root.add_child(n)
	var elo := []; var utolso := 0.0; var kk := 0; var volt := ""; var kov := 0.0; var sz := 0
	while t < 200.0 and not v.k:
		await process_frame
		t += 1.0 / 20.0
		var most := []
		for c in n.ui.get_children():
			var nm: String = c.get_script().resource_path.get_file() if c.get_script() else ""
			if nm in ["buborek.gd", "mondat.gd", "nyel.gd", "ketto.gd"] and c.visible: most.append(c)
		if most.is_empty() != elo.is_empty():
			if not most.is_empty():
				print("IDO %6.1f  csend %4.1f  %s" % [t, t - utolso, str(most[0].get("_szoveg")) + " " + most[0].get_script().resource_path.get_file()])
			else: utolso = t
		elo = most
		var all := "%s keres=%s ki=%s kartya=%s sotet=%s taps=%s" % [n._dia, n._keres, n._kilephet, n._kartya, n._sotet, n._tapsol]
		if all != volt:
			volt = all; print("IDO %6.1f      %s" % [t, all]); kov = t + 1.5
		if t > kov:
			kov = t + 1.2
			if n._keres: n._ez(n.OV)
			elif n._sotet or n._kilephet or n._kartya > 0 or not most.is_empty() and most[0].get_script().resource_path.get_file() != "buborek.gd": await nyom("ok")
			elif n._tapsol: await nyom("ok")
			elif n._elo() and a.size() > 3: n._integet()
		if int(t * 20) % 80 == 0:
			sz += 1
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s_%03d.png" % [a[0], sz])
	print("VEGE ", a[1], " ", v.k, " ido=", t)
	quit()
