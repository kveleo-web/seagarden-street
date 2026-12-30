extends Jelenet
# Hétfő délelőtt, Bluem képernyője (Virág, 2026-12-29). A gyerekkori gép sötét üvegéről ide vágunk: egyik képernyő a másik után.
# Norbi közben mondja a magáét, Bluem addig is használhatja a gépet (ketapp.gd). A játékos lép ki belőle.

func _ready() -> void:
	super._ready()
	Beall.hatterhang("iroda_moraj", -22.0)
	_norbi()
	await Ketapp.fut(self)
	vege.emit(true)

func _norbi() -> void:
	await get_tree().create_timer(0.8, false).timeout
	for k in ["as_app1", "as_app2", "as_app3"]:
		if not is_inside_tree() or not bemenet.is_valid():      # már kilépett
			return
		await mond(null, k, {"hol": Vector2(158, 277), "szeles": 280, "auto": 1.5})
