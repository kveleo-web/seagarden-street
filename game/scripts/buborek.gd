class_name Buborek
extends Node2D
# Beszéd a saját pixelbetűkkel: lapos, sötét folt világos betűvel, körvonal nélkül, kis farok a beszélő felé.
# A betűk egyenként jönnek elő, halk betűhanggal. Idegen nyelvű mondat: szürkébb, halványabb.
# A vázlat-jel egy apró, tompa sárga pont a jobb felső sarokban (Virág átírja a mondatokat).
# Space / A / kattintás: ha még ír, kiírja; ha kész, bezárja (kivéve az önjáró buborékot).

signal kesz

const PAD_X := 6
const PAD_Y := 5
const MAXW := 168
const JEL := Color("b59a78")
const KITOLT := Color(0.11, 0.085, 0.12, 0.92)
const SZOVEG := Color("ffe9c4")
const IDEGEN_KITOLT := Color(0.11, 0.085, 0.12, 0.8)
const IDEGEN_SZOVEG := Color("a9a2b0")
const VAZLAT := Color("c9a65a")
const TABLA_KITOLT := Color("ffeed0")
const TABLA_SZOVEG := Color("7a2450")

var _sorok := PackedStringArray()
var _osszes := 0
var _lathato := 0.0
var _w := 0
var _h := 0
var _farok_x := 0.0
var _idegen := false
var _tabla := false
var _neman := false      # felolvasott mondat: a betűk hangja kimarad
var _vazlat := true
var _auto := -1.0
var _var_ido := 0.0
var _zar := false
var _kiirva := false
var _utolso_hang := 0
var _alpha := 0.0
var _sima := ""        # a teljes szöveg egy sorban (az írásjeleknél megáll egy pillanatra)
var _megall := 0.0

# anchor: a beszélő feje fölötti pont (képernyő-koordináta).
func mond(szoveg: String, anchor: Vector2, opt := {}) -> void:
	_idegen = opt.get("idegen", false)
	_tabla = opt.get("tabla", false)
	_neman = opt.get("neman", false)
	_vazlat = opt.get("vazlat", true)
	_auto = opt.get("auto", -1.0)
	if _auto > 0.8 and not _neman:      # olvasni kell, nem várni; a hosszú mondat többet kap
		_auto = maxf(0.8, minf(_auto, 0.55 + szoveg.length() * 0.018))
	_sorok = Betuk.tord(szoveg, MAXW)
	_osszes = 0
	_sima = "".join(_sorok)
	_w = 0
	for s in _sorok:
		_osszes += s.length()
		_w = max(_w, Betuk.szelesseg(s))
	_w += PAD_X * 2
	_h = _sorok.size() * Betuk.SORMAGASSAG + PAD_Y * 2 - 2
	var x: float = clamp(anchor.x - _w / 2.0, 4.0, 476.0 - _w)
	var y: float = anchor.y - _h - (0.0 if _tabla else 5.0)
	y = max(y, 4.0)
	position = Vector2(round(x), round(y))
	_farok_x = clamp(anchor.x - float(opt.get("tolt", 0.0)) - position.x, 5.0, _w - 6.0)
	_vele = opt.get("vele")
	_lathato = 0.0
	_kiirva = false
	z_index = 50
	var tw := create_tween()
	tw.tween_property(self, "_alpha", 1.0, 0.16)
	tw.parallel().tween_property(self, "position:y", position.y, 0.12).from(position.y + 2)
	queue_redraw()
	await kesz

# menet közben is a beszélőnél marad
var _vele: Node2D
func _kovet() -> void:
	var j := get_parent().get_parent() as Jelenet if get_parent() else null
	if j == null or not is_instance_valid(_vele):
		return
	var a: Vector2 = j.fej(_vele)
	position.x = roundf(clampf(a.x - _w / 2.0, 4.0, 476.0 - _w))
	_farok_x = clampf(a.x - position.x, 5.0, _w - 6.0)

func _process(delta: float) -> void:
	if _vele != null:
		_kovet()
	if _zar:
		return
	if _lathato < _osszes:
		if _megall > 0.0:
			_megall -= delta
			return
		var elozo := int(_lathato)
		_lathato = min(_lathato + delta * Beall.betutempo(), float(_osszes))
		var n := int(_lathato)
		# beszédritmus: vesszőnél, pontnál rövid szünet
		if n > elozo and n < _osszes and n - 1 < _sima.length():
			var ch := _sima[n - 1]
			if ch in ",;–":
				_megall = 0.07
			elif ch in ".!?…":
				_megall = 0.17
		if n - _utolso_hang >= 2:
			_utolso_hang = n
			if not _neman:
				Beall.hang("betu", -16.0, (0.82 if _idegen else 1.0) * randf_range(0.96, 1.04))
		if _lathato >= _osszes:
			_kiirva = true
		queue_redraw()
	elif _auto >= 0.0:
		_var_ido += delta
		if _var_ido >= _auto:
			bezar()
	elif _alpha < 1.0:
		queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if _zar:
		return
	if _auto >= 0.0:      # önjáró mondat: tovább lehet nyomni, ha közben mást úgysem lehet csinálni; a kimondottat nem
		var j := get_parent().get_parent() as Jelenet if get_parent() else null
		if j == null or _neman or j.jatekos == null or not j._foglalt or j.bemenet.is_valid():
			return
	var nyom: bool = e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if not nyom:
		return
	get_viewport().set_input_as_handled()
	if _lathato < _osszes:
		_lathato = _osszes
		_kiirva = true
		queue_redraw()
	else:
		bezar()

func bezar() -> void:
	if _zar:
		return
	_zar = true
	var tw := create_tween()
	tw.tween_property(self, "_alpha", 0.0, 0.12)
	await tw.finished
	kesz.emit()
	queue_free()

func _set_a(c: Color) -> Color:
	c.a *= _alpha
	return c

func _draw() -> void:
	if _sorok.is_empty():
		return
	var ki := _set_a(TABLA_KITOLT if _tabla else (IDEGEN_KITOLT if _idegen else KITOLT))
	var ko := _set_a(JEL)
	var sz := _set_a(TABLA_SZOVEG if _tabla else (IDEGEN_SZOVEG if _idegen else SZOVEG))
	var w := _w
	var h := _h
	var ny := 1.0 if _zar or _alpha >= 1.0 else smoothstep(0.0, 1.0, _alpha)      # a farkától nyílik ki
	draw_rect(Rect2(roundf(_farok_x * (1.0 - ny)), 0, roundf(w * ny), h), ki)
	if not _tabla:
		var fx := int(_farok_x)
		for i in 3:
			draw_rect(Rect2(fx - 2 + i, h + i, 5 - 2 * i, 1), ki)
	# vázlat-jel
	if _vazlat and not _tabla:
		draw_rect(Rect2(w - 5, 3, 2, 2), _set_a(VAZLAT))
	# szöveg
	var maradt := int(_lathato)
	for i in _sorok.size():
		if maradt <= 0:
			break
		var s: String = _sorok[i]
		var lw := Betuk.szelesseg(s)
		var x := int((w - lw) / 2.0)
		Iras.rajzol(self, s, Vector2(x, PAD_Y + i * Betuk.SORMAGASSAG), sz, 1, Color(0, 0, 0, 0), maradt)
		maradt -= s.length()
	# "tovább" jel, ha bemenetre vár
	if _kiirva and _auto < 0.0:
		draw_rect(Rect2(w - 8, h - 4, 3, 1), ko)
		draw_rect(Rect2(w - 7, h - 3, 1, 1), ko)
