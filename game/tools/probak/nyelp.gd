extends SceneTree
func _init(): _f.call_deferred()
func gomb(le):
	var e := InputEventAction.new(); e.action = "ok"; e.pressed = le; Input.parse_input_event(e)
func kep(n): 
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/claude-0/s/137674499259/scratchpad/gal/%s.png" % n)
func var_(mp):
	await create_timer(mp).timeout
func _f():
	var B = root.get_node("Beall")
	var n = load("res://scripts/seta.gd").new(); root.add_child(n)
	await var_(1.0)
	n.allj(n.bluem)
	var ki := []
	for mod in ["rovid", "tart", "semmi"]:
		var v := {"k": null}
		(func(): v.k = await load("res://scripts/nyel.gd").fut(n, n.bluem, "nn_b1")).call()
		await var_(5.0)
		if mod == "rovid":
			await kep("nyel1")
			gomb(true); await var_(0.1); gomb(false)
		elif mod == "tart":
			gomb(true); await var_(1.0); await kep("nyel2"); await var_(4.0); gomb(false)
		await var_(5.0)
		ki.append([mod, v.k, B.nyelt])
		if mod == "semmi": gomb(true); await var_(0.1); gomb(false); await var_(4.0)
	print("NYEL ", ki)
	var m = load("res://scripts/mondat.gd")
	var w := {"k": null}
	n.valasz_x = 40.0
	(func(): w.k = await m.fut(n, n.bluem, [["s_nem", ["v_semmit", "v_nyitva"], ["x_elvittuk", "x_nemszabad", "x_tolvaj"]], ["s_or", ["v_kiabalt", "v_elment"], ["x_elvitt"]]], 3.0)).call()
	await var_(9.0)
	await kep("mondat1")
	print("MONDAT var: ", w.k)
	var e := InputEventAction.new(); e.action = "fel"; e.pressed = true; Input.parse_input_event(e)
	await var_(0.2); gomb(true); await var_(0.1); gomb(false); await var_(0.3)
	print("MONDAT hallgat: ", w.k)
	quit()
