# ház, péntek este: a rúd. -- <elotag>   ; majd a kamaszszoba léptei a másik móddal
extends SceneTree
func _init(): _f.call_deferred()
var e0 := ""
func kep(n):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s_%s.png" % [e0, n])
func var_(s):
	for i in int(s * 20): await process_frame
func _f():
	var a := OS.get_cmdline_user_args(); e0 = a[0]
	if a[1] == "haz":
		var n = load("res://scripts/haz.gd").new(); n.csak = 3
		root.add_child(n)
		var t := 0
		while not n._szabad and t < 900:
			await process_frame; t += 1
		print("szabad ", t / 20.0)
		await kep("00"); await var_(5); await kep("01"); await var_(6); await kep("02")
		n._s = n._itt(2, 200); n._bl.position = n._hol(n._s)[0]
		await var_(1.5); await kep("03")
		n._rud()
		await var_(0.5); await kep("04")
		for q in [["05", 0.5, 2.5], ["06", -0.5, 2.5], ["07", 0.25, 1.0], ["08", 0.0, 1.5], ["09", 0.0, 6.0]]:
			var k := 0
			while k < q[2] * 20:
				n._szog = q[1]; await process_frame; k += 1
			await kep(q[0]); print(q[0], " ", n._allas)
			for c in n.ui.get_children():
				if c is Node2D and c.has_method("_lep"): pass
		print("kesz")
	else:
		var n = load("res://scripts/szobam.gd").new()
		root.add_child(n)
		await var_(2.5); await kep("00")
		n._ir(0)
		var k := 1
		for i in 23:
			await var_(0.5)
			await kep("%02d" % k); k += 1
			if i == 14 and a.size() > 2: n._abba()
	quit()
