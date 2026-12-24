class_name Felirat
extends Node2D
# Kiírt mondat a saját pixelbetűkkel. Doboz nincs: halvány, sötét árnyék a betűk alatt.
# A betűk lassan, egyenként jönnek elő, a végén a sor csendben elhalványul.

signal kiirva
signal eltunt

@export var szoveg := ""
@export var szin := Color("e8e2d4")
@export var arnyek := Color(0.08, 0.07, 0.09, 0.75)
@export var maxw := 180
@export var tempo := 22.0 # betű / mp

var _sorok := PackedStringArray()
var _lathato := 0.0
var _osszes := 0
var _alpha := 1.0
var _fut := false
var halvany := false # pl. idegen nyelvű mondat a gyerek fülének

func mond(s: String, w := 180) -> void:
	szoveg = s
	maxw = w
	_sorok = Betuk.tord(s, maxw)
	_osszes = 0
	for sor in _sorok:
		_osszes += sor.length()
	_lathato = 0.0
	_alpha = 1.0
	_fut = true
	queue_redraw()

func kesz() -> bool:
	return _lathato >= _osszes

func azonnal() -> void:
	_lathato = _osszes

func halvanyit(ido := 0.8) -> void:
	var t := create_tween()
	t.tween_method(func(a): _alpha = a; queue_redraw(), _alpha, 0.0, ido)
	await t.finished
	_fut = false
	eltunt.emit()

func _process(delta: float) -> void:
	if _fut and _lathato < _osszes:
		_lathato = min(_lathato + delta * tempo, float(_osszes))
		queue_redraw()
		if _lathato >= _osszes:
			kiirva.emit()

func szelesseg() -> int:
	var w := 0
	for sor in _sorok:
		w = max(w, Betuk.szelesseg(sor))
	return w

func magassag() -> int:
	return _sorok.size() * Betuk.SORMAGASSAG

func _draw() -> void:
	if _sorok.is_empty() or _alpha <= 0.0:
		return
	var maradt := int(_lathato)
	var c := szin
	if halvany:
		c = c.lerp(Color("9a948a"), 0.35)
	c.a *= _alpha
	var a := arnyek
	a.a *= _alpha
	for si in _sorok.size():
		var sor: String = _sorok[si]
		var w := Betuk.szelesseg(sor)
		var x := -int(w / 2)
		var y := si * Betuk.SORMAGASSAG
		for ch in sor:
			if maradt <= 0:
				return
			maradt -= 1
			if ch == " ":
				x += Betuk.SZOKOZ + Betuk.KOZ
				continue
			var b: Array = Betuk.betu(ch)
			for p in b[0]:
				draw_rect(Rect2(x + p.x + 1, y + p.y + 1, 1, 1), a)
			for p in b[0]:
				draw_rect(Rect2(x + p.x, y + p.y, 1, 1), c)
			x += int(b[1]) + Betuk.KOZ
