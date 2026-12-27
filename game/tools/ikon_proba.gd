extends SceneTree
# Próba: minden súgósorhoz és tárgycímkéhez van-e ikon. Futtatás: godot --headless -s tools/ikon_proba.gd  → „ikon rossz=0”
func _init() -> void:
	_f.call_deferred()

func _f() -> void:
	var rossz := 0
	for k: String in Sz.T:
		if k.begins_with("do_gomb") or not (k.begins_with("sug_") or k.begins_with("do_")):
			continue
		for r in (Sz.T[k][0] as String).split("    ", false):
			var g: Array = Iras._gombok(r) if k.begins_with("sug_") else [[1], r]
			for w in (g[1] as String).split(" / "):
				if g[0].is_empty() or Ikonok.nev(w) == "":
					rossz += 1
					print("rossz ", k, " | ", r)
	print("ikon rossz=", rossz)
	quit()
