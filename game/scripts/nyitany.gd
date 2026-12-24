extends Node
# Az 1. fejezet nyitánya egyben: kantin -> (vágás) uborka-közeli -> átcsúszás. Előnézethez ismétlődik.

const KANTIN := preload("res://scenes/kantin_01.tscn")
const ATCSUSZAS := preload("res://scenes/atcsuszas_01.tscn")

func _ready() -> void:
	_run()

func _run() -> void:
	while true:
		var k := KANTIN.instantiate()
		add_child(k)
		await k.vege
		k.queue_free()
		var a := ATCSUSZAS.instantiate()
		a.ismetel = false
		add_child(a)
		await a.vege
		a.queue_free()
		await get_tree().create_timer(1.0, false).timeout
