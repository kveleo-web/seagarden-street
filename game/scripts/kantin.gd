extends Node2D
# Az 1. fejezet nyitánya: a multis étkező, egy őszi hétfő. Bluem egyedül eszik, sietve.
# A stressz a tempóban látszik: a falatok egyre gyorsabban jönnek. Szöveg nincs.
# Az utolsó falatnál a kép átvág az uborka-közelire (lásd nyitany.gd).

signal vege

# minden kép egy egész figura (a kar a vállból nő ki): tálnál, félúton, szájnál
const KEP := [preload("res://art/kantin/bluem_ul_0.png"), preload("res://art/kantin/bluem_ul_1.png"), preload("res://art/kantin/bluem_ul_2.png")]
# [szünet a tálnál, egy mozdulat ideje] falatonként: egyre sietősebb
const FALATOK := [[1.6, 0.16], [0.9, 0.13], [0.5, 0.11], [0.35, 0.1]]

@onready var _bluem: Sprite2D = $Bluem

func _ready() -> void:
	_bluem.texture = KEP[0]
	_run()

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _run() -> void:
	for i in FALATOK.size():
		var f: Array = FALATOK[i]
		await _wait(f[0])
		_bluem.texture = KEP[1]
		await _wait(f[1])
		_bluem.texture = KEP[2]
		if i == FALATOK.size() - 1:
			await _wait(0.25)
			vege.emit()
			return
		await _wait(0.35)
		_bluem.texture = KEP[1]
		await _wait(f[1])
		_bluem.texture = KEP[0]
