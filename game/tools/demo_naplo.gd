extends SceneTree
# Végigjátssza a demót, két másodpercenként képet ment, és leírja, mikor ki irányít (külső átnézéshez; csomag: tools/atnezo_csomag.py).
# godot --resolution 960x540 --fixed-fps 12 -s tools/demo_naplo.gd -- <mappa> [tetlen]
# A robot egyenletesen nézelődik: minden megfogható dolgot egyszer megnéz, aztán továbbmegy. „tetlen”: hozzá sem nyúl.
var ki := ""
var tetlen := false
var B: Node
var latott := {}
var var_t := 0.0
var fogy := 0
var proba := 0
var bem_t := 0.0      # mióta figyel ugyanaz a külön jelenetrész
var foly := false
func _init(): _f.call_deferred()

func _akcio(a: String, mp: float) -> void:
	for le in [true, false]:
		var e := InputEventAction.new(); e.action = a; e.pressed = le; Input.parse_input_event(e)
		if le: await create_timer(mp).timeout

func _katt(p: Vector2) -> void:
	p *= root.size.x / 480.0
	var m := InputEventMouseMotion.new(); m.position = p; m.global_position = p; Input.parse_input_event(m)
	await create_timer(0.15).timeout
	for le in [true, false]:
		var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = le
		Input.parse_input_event(e)
		await create_timer(0.1).timeout

func _van(n: Node, f: String) -> bool:
	for c in n.get_children():
		if c.get_script() and c.get_script().resource_path.ends_with("/" + f): return true
	return false

func _allapot(n) -> Dictionary:
	var d := {"nev": "atmenet", "buborek": false, "iranyit": false, "mondat": false}
	if n == null: return d
	d.nev = n.get_script().resource_path.get_file().get_basename()
	var ui = n.get("ui")
	for c in [n, ui]:
		if c:
			d.buborek = d.buborek or _van(c, "buborek.gd")
			d.mondat = d.mondat or _van(c, "mondat.gd")
	var kozeli := false      # közelkép, választó: külön rajzolt réteg figyeli a bemenetet
	for c in [n, ui]:
		if c:
			for q in c.get_children():
				if q.get_script() and (q.is_processing_unhandled_input() or q.is_processing_input()) and not q.get_script().resource_path.get_file() in ["telefon.gd", "fules.gd", "buborek.gd", "piszka.gd"]:
					kozeli = true
	var szabad: bool = n.get("jatekos") != null and not n.get("_foglalt")
	if n.get("_szabad") is bool: szabad = n.get("_szabad")
	if n.get("_figyel") is bool: szabad = n.get("_figyel")
	if d.nev == "gep": szabad = n.get("_ki") > -1.5
	if n.get("_epit") == true: kozeli = true      # az oviban, a kockáknál
	if n.get("_kinn") == true: kozeli = true      # az udvaron, a kutyánál
	d.iranyit = d.mondat or kozeli or szabad or (n.get("bemenet") is Callable and n.get("bemenet").is_valid())
	return d

func _kovetkezo(n) -> Variant:
	var l := []
	if n.get("_dolgok") is Array:
		for d in n._dolgok:
			if d is Dictionary and d.has("r") and (not d.has("kell") or not d.kell.is_valid() or d.kell.call()): l.append([d.r, d.get("mit", "") is String and d.get("mit", "") == "kapu"])
	if n.get("helyek") is Array:
		for h in n.helyek:
			if h.has("rejtett") or h.get("erint", false): continue
			var r: Rect2 = h.klikk if h.has("klikk") else Rect2((h.x0 + h.x1) / 2.0 - 4, n.jatekos.position.y - 24 if n.jatekos else 180.0, 8, 8)
			l.append([r, h.get("fo", false)])
	l.sort_custom(func(a, b): return not a[1] and b[1])
	for q in l:
		var k := "%s%s" % [n.get_instance_id(), q[0]]
		if not latott.has(k):
			latott[k] = true
			return n.kepernyo(q[0].get_center()) if n.has_method("kepernyo") else q[0].get_center()
	return null

func _lep(n, a: Dictionary) -> void:
	foly = true
	if a.mondat:
		await _akcio(["balra", "jobbra", "le", "fel"][randi() % 4], 0.1)
		await create_timer(0.5).timeout
		await _akcio("ok", 0.1)
		var_t = 0.8
	elif a.buborek:
		await _akcio("ok", 0.1)
		var_t = 2.2
	elif n.get("bemenet") is Callable and n.bemenet.is_valid() and bem_t > 9.0:      # rajzol: húz pár vonalat, aztán leteszi
		if bem_t > 28.0:
			await _akcio("megse", 0.1)
			var_t = 4.0
		else:
			var i: String = ["balra", "fel", "jobbra", "le"][proba % 4]
			proba += 1
			_akcio("ok", 1.0)
			await _akcio(i, 0.9)
			var_t = 0.4
	elif n.get("_kinn") == true or (a.iranyit and n.get("_szabad") == false):      # megnézi, aztán továbbmegy
		proba += 1
		await _akcio(["ok", "jobbra"][proba % 2], 0.4)
		var_t = 3.5
	elif a.iranyit:
		var p = _kovetkezo(n)
		if p != null:
			fogy = 0
			await _katt(p)
			var o := 0.0      # megvárja, hogy odaérjen
			while is_instance_valid(n) and o < 14.0 and (n.get("_celpontja") is float and n.get("_celpontja") >= 0.0 or n.get("_cel") is float and n.get("_cel") >= 0.0):
				await process_frame
				o += root.get_process_delta_time()
			var_t = 3.0
		elif fogy < 4:
			fogy += 1
			await _akcio("ok", [0.1, 1.6][fogy % 2])
			var_t = 2.0
		else:      # mindent megnézett: öt másodperc múlva a játék magától lép tovább
			if n.get("_tetlen") is float: n._tetlen = maxf(n._tetlen, 24.0)      # a háznak saját órája van
			else: B.tetlen = maxf(B.tetlen, B.MAGATOL - 5.0)
			var_t = 6.0
	elif B.tetlen > 6.0:      # nem világos, mi jön: megpróbálja
		proba += 1
		await _akcio(["ok", "jobbra", "ok", "vissza"][proba % 4], 0.3)
		var_t = 3.0
	else:
		var_t = 0.5
	foly = false

func _f():
	await process_frame
	seed(7)
	ki = OS.get_cmdline_user_args()[0] + "/"
	tetlen = OS.get_cmdline_user_args().has("tetlen")
	B = root.get_node("Beall"); B.uj_jatek()
	var tol := ""      # „tol=haz,498”: a mentésből folytatja, és onnan írja tovább a naplót
	var t := 0.0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tol="):
			tol = a.trim_prefix("tol=").split(",")[0]
			t = float(a.split(",")[1])
	var j = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate(); root.add_child(j); current_scene = j
	await create_timer(0.3).timeout
	j._menu.visible = false; j._cim.queue_free(); j._ment = true; j._fut = true
	var v := {"kesz": false}
	var fn := func():
		if tol == "": await j._fejezet()
		else:
			j._ut = B.allas_be().get("ut", {})
			await j._innentol(tol)
		v.kesz = true; await j._vege(true)
	fn.call()
	var f := FileAccess.open(ki + ("naplo.csv" if tol == "" else "naplo2.csv"), FileAccess.WRITE)
	f.store_line("mp,jelenet,iranyit,buborek,mondatvalasztas")
	var kep := int(t / 2.0); var utan := 0.0; var utnap := -1.0; var elozo := ""
	while utan < 14.0 and t < 3600.0:
		await process_frame
		var dt := root.get_process_delta_time()
		t += dt
		if v.kesz: utan += dt
		var n = B._lev_j if is_instance_valid(B._lev_j) and B._lev_j.is_inside_tree() else null
		var a := _allapot(n)
		if v.kesz: a = {"nev": "kepeslap", "buborek": false, "iranyit": utan > 3.0, "mondat": false}
		if a.nev != elozo: elozo = a.nev; print("%d %s" % [t, a.nev])
		if t - utnap >= 0.25:
			utnap = t
			f.store_line("%.2f,%s,%d,%d,%d" % [t, a.nev, int(a.iranyit), int(a.buborek), int(a.mondat)])
			f.flush()
		if DisplayServer.get_name() != "headless" and t >= kep * 2.0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg("%s%04d.jpg" % [ki, kep * 2], 0.9)
			kep += 1
		var_t -= dt
		bem_t = bem_t + dt if n and n.get("bemenet") is Callable and n.bemenet.is_valid() and not a.mondat else 0.0
		if n and not tetlen and not v.kesz and not foly and var_t <= 0.0: _lep(n, a)
	print("vege kesz=", v.kesz, " t=", int(t)); quit()
