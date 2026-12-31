extends SceneTree
func _init(): _f.call_deferred()
func _f():
	var n := 0; var r := 0
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"):
			n += 1
			var s = load("res://scripts/" + f)
			if s == null or not s.can_instantiate(): r += 1; print("ROSSZ ", f)
	print("betoltve=", n, " rossz=", r); quit()
