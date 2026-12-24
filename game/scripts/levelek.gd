extends Node2D
# Pár levél lassan hullik kint, az ablakok mögött. Csak az üvegtáblák közepén, hogy ne kerüljenek a keret elé.

const SZINEK := [Color("c98a3c"), Color("b8643a"), Color("d9a35a")]
const TABLAK := [[34, 96], [104, 166], [174, 236], [244, 306], [314, 376]]
var _lev: Array = []

func _ready() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 1988
	for i in 4:
		var c := ColorRect.new()
		c.size = Vector2(2, 1)
		c.color = SZINEK[i % 3]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		var t: Array = TABLAK[r.randi_range(0, TABLAK.size() - 1)]
		_lev.append({"c": c, "t": t, "x": r.randf_range(t[0], t[1]), "y": r.randf_range(50, 130), "f": r.randf_range(0, TAU), "v": r.randf_range(6.0, 10.0)})

func _process(d: float) -> void:
	for l in _lev:
		l.y += l.v * d
		l.f += d * 1.3
		var x: float = l.x + sin(l.f) * 4.0
		if l.y > 134.0:
			l.y = 44.0
		var c: ColorRect = l.c
		c.position = Vector2(round(x), round(l.y))
		c.size = Vector2(2, 1) if sin(l.f * 2.0) > 0.0 else Vector2(1, 1)
		c.visible = x > l.t[0] and x < l.t[1]
