extends SceneTree
# jó és rossz út: a hatások tényleg ott vannak-e
func _init(): _f.call_deferred()
func _f():
	var B = root.get_node("Beall")
	for q in [["flida", {"orarc": true}], ["flida", {"orarc": false}], ["seta", {"homok": 3}], ["lakas", {"gondolat": 3}], ["lakas", {"gondolat": 0}]]:
		for k in q[1]: B.set(k, q[1][k])
		var n = load("res://scripts/%s.gd" % q[0]).new()
		if q[0] == "lakas": n.demo = true
		root.add_child(n)
		await create_timer(5.0).timeout
		if q[0] == "flida": n._indul()
		await create_timer(3.0).timeout
		var ki = ""
		match q[0]:
			"lakas": ki = n._fuzer
			"seta": ki = n.get_children().filter(func(c): return c is Sprite2D and c.texture and c.texture.resource_path.ends_with("homoksuti.png")).size()
		if q[0] != "flida": print("HAT ", q, " -> ", ki)
		n.queue_free()
		await create_timer(0.3).timeout
	quit()
