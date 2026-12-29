extends SceneTree
# szünetmenü -> vissza a címképhez, minden állomásról, valódi gombnyomással
var hol := ""
func _initialize(): _f()
func gomb(a):
	for le in [true, false]:
		var e = InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
		await process_frame
func _f():
	await process_frame
	var B = root.get_node("Beall")
	# régi mentés
	var c = ConfigFile.new(); c.set_value("a", "hol", "lift"); c.set_value("a", "ut", {}); c.save("user://allas.cfg")
	B._regi_allas()
	print("regi mentes felre: ", not B.van_allas() and FileAccess.file_exists("user://allas.cfg.regi"))
	for h in OS.get_cmdline_user_args():
		if h == "uj": B.allas_torol()
		else: B.allas_ki(h, {})
		change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
		await process_frame; await process_frame; await process_frame
		var j = current_scene
		await create_timer(1.0).timeout
		j._menu.honnan = 1 if h == "uj" else 0; j._indit()
		await create_timer(9.0).timeout
		await gomb("szunet")
		await create_timer(0.3).timeout
		if j._menu.mod != "szunet": print("ROSSZ nincs szunet ", h)
		await gomb("fel"); await gomb("ok")
		for i in 60: await process_frame
		var u = current_scene
		print("ok " if u != null and u._menu.mod == "cim" and not paused and u._cim != null else "ROSSZ ", h)
	B.allas_torol()
	quit()
