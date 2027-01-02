# hazalátogatás 41 évesen: leül, apu gombot kér, lemegy a dobozért, a levelet anyunak viszi; -- <elotag> <mit: mutat|kapu|vissza>
extends SceneTree
var LO = null
func _init(): _f.call_deferred()
func _f():
	LO = load("res://scripts/level_olvas.gd")
	var a := OS.get_cmdline_user_args(); var B = root.get_node("Beall"); B.uj_jatek(); B.magatol_be = true
	var n = load("res://scripts/hazateres.gd").new(); n.honnan = 2; root.add_child(n)
	var v := {"k": false}; n.vege.connect(func(_e = null): v.k = true)
	var i := 0; var ment := ""
	while i < 20 * 200 and not v.k:
		await process_frame; i += 1
		if LO.most:
			B.magatol_be = false
			if i % 20 == 0:
				for le in [true, false]:
					var e := InputEventAction.new(); e.action = "ok"; e.pressed = le; Input.parse_input_event(e)
					await process_frame
		elif n._volt.get("kesz", false) and n._szabad and not n._ul and not n._beszel:
			B.magatol_be = false
			var cel := "doboz" if not B.kathe else ("doboz" if a[1] == "vissza" and B.levele == 1 else "mutat" if a[1] == "mutat" and B.levele == 1 else "kapu")
			if a[1] == "kapu" and not B.kathe: cel = "kapu"
			if n._celpontja < 0.0:
				for d in n._dolgok:
					if d.get("mit", "") == cel and (not (d.get("kell") is Callable) or not d.kell.is_valid() or d.kell.call()): n._celdolog = d; n._celpontja = d.s; break
		elif n._volt.get("kesz", false) or n._ul: B.magatol_be = true
		if i % 50 == 30:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s_%03d.png" % [a[0], i / 50])
	print("H8 ", a[1], " vege=", v.k, " t=", i / 20.0, " levele=", B.levele); quit()
