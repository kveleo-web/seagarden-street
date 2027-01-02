# robogós fiú: -- <elotag> <resz> <jo|rossz> ; végigsétál, 2. részben a kátyúnál megáll (jo), vagy csak hazamegy
extends SceneTree
func _init(): _f.call_deferred()
var ny := ""
func tart(a):
	if a == ny: return
	for q in [[ny, false], [a, true]]:
		if q[0] == "": continue
		var e := InputEventAction.new(); e.action = q[0]; e.pressed = q[1]; Input.parse_input_event(e)
	ny = a
func ok():
	for le in [true, false]:
		var e := InputEventAction.new(); e.action = "ok"; e.pressed = le; Input.parse_input_event(e)
		for i in 2: await process_frame
func _f():
	var a := OS.get_cmdline_user_args()
	var n = load("res://scripts/robogo.gd").new(); n.resz = int(a[1])
	root.add_child(n)
	var v := {"k": false}; n.vege.connect(func(_e = null): v.k = true)
	var t := 0.0; var sz := 0; var kov := 0.0; var megvolt := false
	while t < 150.0 and not v.k:
		await process_frame; t += 1.0 / 20.0
		var x: float = n.bluem.position.x
		var elment: bool = not n._fiu.visible
		if n.jatekos and not n._foglalt:
			if not elment: tart("jobbra")
			elif n.resz == 1:
				if absf(x - n.FU) < 20.0: tart(""); await ok()
				else: tart("jobbra" if x < n.FU else "balra")
			elif a[2] == "jo" and not megvolt and (x - n.KATYU > 8.0 or absf(n.kamx() + 240.0 - x) > 12.0): tart("balra" if x - n.KATYU > 8.0 else "")
			elif a[2] == "jo" and not megvolt: tart(""); await ok(); megvolt = true
			elif x > n.KAPU: tart("balra")
			else: tart(""); await ok()
		else:
			tart("")
			if int(t * 20) % 24 == 0: await ok()
		if not (n._loccsok.is_empty() and n._kavics < 0.0) and t >= kov:
			kov = t + 0.2; sz += 1
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s_%03d.png" % [a[0], sz])
	print("VEGE ", v.k, " t=", t, " katyu=", root.get_node("Beall").katyu)
	quit()
