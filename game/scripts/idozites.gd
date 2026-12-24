class_name Idozites
extends RefCounted
# A „kimondod vagy lenyeled” pillanat. Mások beszélnek, közben szünetek nyílnak.
# Ha Bluem egy szünetben szólal meg (Space / A / kattintás), kimondja. Ha valaki éppen beszél,
# Bluem belekezd, de elnyomják. Ha minden szünet elmegy, a pillanat elmúlik.
# Nincs számláló, nincs villogó jel: csak a beszélgetés ritmusa.

# sor: ["beszel", figura, kulcs, kitartás] vagy ["szunet", mp]
static func fut(j: Jelenet, sorok: Array, bluem: Node2D, nem_kulcs: String) -> bool:
	var allapot := {"beszel": false, "siker": false, "elnyomva": false}
	var figyelo := func(e: InputEvent) -> void:
		if not (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
			return
		if allapot.siker:
			return
		if allapot.beszel:
			if not allapot.elnyomva:
				allapot.elnyomva = true
				j.mond(bluem, nem_kulcs, {"auto": 0.5})
		else:
			allapot.siker = true
	j.bemenet = figyelo
	j.sugo("sug_szolj")
	for s in sorok:
		if allapot.siker:
			break
		if s[0] == "beszel":
			allapot.beszel = true
			allapot.elnyomva = false
			await j.mond(s[1], s[2], {"auto": s[3]})
			allapot.beszel = false
		else:
			var ido := 0.0
			while ido < s[1] and not allapot.siker:
				await j.get_tree().process_frame
				ido += j.get_process_delta_time()
	j.bemenet = Callable()
	j.sugo("")
	return allapot.siker
