extends Node2D
# Az 1. fejezet nyitánya: a multis étkező, egy őszi hétfő. Bluem egyedül eszik, sietve.
# A stressz a tempóban látszik: a falatok egyre gyorsabban jönnek. Szöveg nincs.
# Az asztalon a fénycsík falatonként egyre jobban vízfényként hullámzik (shaders/vizfeny.gdshader).
# Az utolsó falatnál a kép átvág az uborka-közelire (lásd nyitany.gd).

signal vege

# minden kép egy egész figura (a kar a vállból nő ki): tálnál, félúton, szájnál
const KEP := [preload("res://art/kantin/bluem_ul_0.png"), preload("res://art/kantin/bluem_ul_1.png"), preload("res://art/kantin/bluem_ul_2.png")]
# [szünet a tálnál, egy mozdulat ideje] falatonként: egyre sietősebb
const FALATOK := [[1.6, 0.16], [0.9, 0.13], [0.5, 0.11], [0.35, 0.1]]

@onready var _bluem: Sprite2D = $Bluem
@onready var _szin: CanvasModulate = $Szin
const TENGER := Color(0.9, 1.0, 0.97)   # a terem színe falatonként egy árnyalatnyit a tenger felé fordul
@onready var _viz: ShaderMaterial = ($Vizfeny as ColorRect).material as ShaderMaterial

func _ready() -> void:
	_bluem.texture = KEP[0]
	_run()

func _wait(t: float) -> void:
	await get_tree().create_timer(t, false).timeout

func _run() -> void:
	for i in FALATOK.size():
		var f: Array = FALATOK[i]
		# a vízfény falatonként erősödik (csendes átmenet, nincs villanás)
		var tw := create_tween()
		tw.tween_method(func(v: float): _viz.set_shader_parameter("erosseg", v), _viz.get_shader_parameter("erosseg"), float(i + 1) / FALATOK.size(), f[0] + 0.3)
		create_tween().tween_property(_szin, "color", Color.WHITE.lerp(TENGER, float(i + 1) / FALATOK.size()), f[0] + 0.3)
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
