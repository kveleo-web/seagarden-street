extends SceneTree
# A valódi játékon megy végig: minden jelenetet másfél másodpercig él, aztán a végére ugrik. Az illesztéseket nézi, nem a jeleneteket.
# (Virág, 2026-12-27 után: az étkező utáni befagyást a külön-külön futó próbák nem látták.) Futtatás: --headless --fixed-fps 60 -s tools/lanc_robot.gd -- 1
const VEG := {"flida": ["w_eper", "w_virag", "w_csoki"], "ovi_kint": true, "ovi": "jo", "otthon": "jo", "jelen": true, "nyaralo": "fogat"}
var j; var t := 0; var el := 0; var most: Node; var sor := []; var rovid := ["uvegen_at"]
func _initialize() -> void:
	process_frame.connect(_k)
	await process_frame
	j = load("res://scenes/jatek.tscn").instantiate(); root.add_child(j)
	await create_timer(0.5).timeout
	j._menu.honnan = int(OS.get_cmdline_user_args()[0])
	j._indit()
func _k() -> void:
	t += 1; el += 1
	if j == null or not is_instance_valid(j): return
	var n: Node = j._szin.get_child(j._szin.get_child_count() - 1) if j._szin.get_child_count() else null
	if n != most:
		most = n; el = 0
		var nev: String = n.get_script().resource_path.get_file().get_basename() if n and n.get_script() else ""
		if nev != "": sor.append(nev)
	if n and n.get_script() and n.has_signal("vege") and el == 90:
		var nev: String = n.get_script().resource_path.get_file().get_basename()
		if nev in rovid: return
		if n.get_signal_list().any(func(s): return s.name == "vege" and s.args.is_empty()): n.vege.emit()
		else: n.vege.emit(VEG.get(nev))
	if (sor.size() > 1 and not j._fut) or el > 1500 or t > 16000:
		print("lanc: ", "VEGIG" if not j._fut else "ELAKADT", " ", roundi(t / 60.0), " s ", " > ".join(sor)); quit()
