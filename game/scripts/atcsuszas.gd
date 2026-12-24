extends ColorRect
# Az 1. fejezet átcsúszása: uborkasaláta -> tavacska -> esőáztatta szélvédő -> elbóbiskolás.
# Szöveg nincs. A rajzok a formáik mentén rajzolódnak egymásba (krindzs-szűrő: nincs villanás, nincs csillogás hozzáadva).
# A végén kis szünet, aztán elölről (előnézethez), vagy a nyitányban jelez, hogy vége.

const UBORKA := preload("res://art/atcsuszas_pa/uborka.png")   # pixelartként újraépítve (tools/kep_uborka.py)
const TAVACSKA := preload("res://art/atcsuszas_pa/tavacska.png")
const SZELVEDO := preload("res://art/atcsuszas_pa/szelvedo.png")
# a rajzolási sorrend és a folt-kép (tools/rajzolasi_sorrend.py)
const TAVACSKA_FOLT := preload("res://art/atcsuszas_pa/tavacska_folt.png")
const TAVACSKA_SORREND := preload("res://art/atcsuszas_pa/tavacska_sorrend.png")
const SZELVEDO_FOLT := preload("res://art/atcsuszas_pa/szelvedo_folt.png")
const SZELVEDO_SORREND := preload("res://art/atcsuszas_pa/szelvedo_sorrend.png")
const SZELVEDO_SZET_FOLT := preload("res://art/atcsuszas_pa/szelvedo_szet_folt.png")
const SZELVEDO_SZET_SORREND := preload("res://art/atcsuszas_pa/szelvedo_szet_sorrend.png")

# [kép A, kép B, mód, kitartás A-n (s), átmenet (s), folt-kép, sorrend]
const STEPS := [
	[UBORKA, TAVACSKA, 0, 2.5, 4.0, TAVACSKA_FOLT, TAVACSKA_SORREND],
	[TAVACSKA, SZELVEDO, 1, 2.2, 4.0, SZELVEDO_FOLT, SZELVEDO_SORREND],
	[SZELVEDO, SZELVEDO, 2, 3.5, 3.5, SZELVEDO_SZET_FOLT, SZELVEDO_SZET_SORREND],
]
const END_PAUSE := 2.0

signal vege
@export var ismetel := true   # önállóan ismétlődik; a nyitányban egyszer fut le

var _mat: ShaderMaterial

func _ready() -> void:
	_mat = material as ShaderMaterial
	_run()

func _apply(a: Texture2D, b: Texture2D, m: int, p: float, w: float) -> void:
	_mat.set_shader_parameter("tex_a", a)
	_mat.set_shader_parameter("tex_b", b)
	_mat.set_shader_parameter("mode", m)
	_mat.set_shader_parameter("progress", p)
	_mat.set_shader_parameter("wobble", w)

func _run() -> void:
	while true:
		for s in STEPS:
			var hold_wobble := 1.0 if s[0] == TAVACSKA else 0.0
			_apply(s[0], s[1], s[2], 0.0, hold_wobble)
			_mat.set_shader_parameter("flat_tex", s[5])
			_mat.set_shader_parameter("order_tex", s[6])
			await get_tree().create_timer(s[3]).timeout
			var tw := create_tween()
			tw.tween_method(func(v: float): _mat.set_shader_parameter("progress", v), 0.0, 1.0, s[4]).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			await tw.finished
		await get_tree().create_timer(END_PAUSE).timeout
		if not ismetel:
			vege.emit()
			return
