extends ColorRect
# Az 1. fejezet átcsúszása: uborkasaláta -> tavacska -> esőáztatta szélvédő -> elbóbiskolás.
# Szöveg nincs. Csendes, dithereses átmenetek (krindzs-szűrő: nincs villanás, nincs csillogás hozzáadva).
# A végén kis szünet, aztán elölről (előnézethez).

const UBORKA := preload("res://art/atcsuszas/uborka.png")
const TAVACSKA := preload("res://art/atcsuszas/tavacska.png")
const SZELVEDO := preload("res://art/atcsuszas/szelvedo.png")

# [kép A, kép B, mód, kitartás A-n (s), átmenet (s)]
const STEPS := [
	[UBORKA, TAVACSKA, 0, 2.5, 2.8],
	[TAVACSKA, SZELVEDO, 1, 2.2, 3.0],
	[SZELVEDO, SZELVEDO, 2, 3.5, 2.6],
]
const END_PAUSE := 2.0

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
			await get_tree().create_timer(s[3]).timeout
			var tw := create_tween()
			tw.tween_method(func(v: float): _mat.set_shader_parameter("progress", v), 0.0, 1.0, s[4]).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			await tw.finished
		await get_tree().create_timer(END_PAUSE).timeout
