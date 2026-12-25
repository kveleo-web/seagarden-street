class_name Buborek
extends Node2D
# Beszédbuborék a saját pixelbetűkkel: 1 px-es körvonal, lekerekített sarok, kis farok a beszélő felé.
# A betűk egyenként jönnek elő, halk betűhanggal. Idegen nyelvű mondat: szürkébb, halványabb.
# A vázlat-jel egy apró, tompa sárga pont a jobb felső sarokban (Virág átírja a mondatokat).
# Space / A / kattintás: ha még ír, kiírja; ha kész, bezárja (kivéve az önjáró buborékot).

signal kesz

const PAD_X := 6
const PAD_Y := 5
const MAXW := 168
const KONTUR := Color("2a2430")
const KITOLT := Color("f2ecdc")
const SZOVEG := Color("2a2430")
const IDEGEN_KITOLT := Color("d9d5cb")
const IDEGEN_SZOVEG := Color("6e6874")
const VAZLAT := Color("c9a65a")
const TABLA_KITOLT := Color("2a2430")
const TABLA_SZOVEG := Color("efe6d0")

var _sorok := PackedStringArray()
var _osszes := 0
var _lathato := 0.0
var _w := 0
var _h := 0
var _farok_x := 0.0
var _idegen := false
var _tabla := false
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
	_vazlat = opt.get("vazlat", true)
	_auto = opt.get("auto", -1.0)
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
	_farok_x = clamp(anchor.x - position.x, 5.0, _w - 6.0)
	_lathato = 0.0
	_kiirva = false
	z_index = 50
	var tw := create_tween()
	tw.tween_property(self, "_alpha", 1.0, 0.12)
	tw.parallel().tween_property(self, "position:y", position.y, 0.12).from(position.y + 2)
	queue_redraw()
	await kesz

func _process(delta: float) -> void:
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
				_megall = 0.12
			elif ch in ".!?…":
				_megall = 0.26
		if n - _utolso_hang >= 2:
			_utolso_hang = n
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
	if _zar or _auto >= 0.0:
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
	var ko := _set_a(KONTUR)
	var sz := _set_a(TABLA_SZOVEG if _tabla else (IDEGEN_SZOVEG if _idegen else SZOVEG))
	var w := _w
	var h := _h
	# árnyék
	draw_rect(Rect2(2, h, w - 3, 1), _set_a(Color(0, 0, 0, 0.28)))
	# kitöltés és körvonal, levágott sarkokkal
	draw_rect(Rect2(1, 1, w - 2, h - 2), ki)
	draw_rect(Rect2(2, 0, w - 4, 1), ko)
	draw_rect(Rect2(2, h - 1, w - 4, 1), ko)
	draw_rect(Rect2(0, 2, 1, h - 4), ko)
	draw_rect(Rect2(w - 1, 2, 1, h - 4), ko)
	draw_rect(Rect2(1, 1, 1, 1), ko)
	draw_rect(Rect2(w - 2, 1, 1, 1), ko)
	draw_rect(Rect2(1, h - 2, 1, 1), ko)
	draw_rect(Rect2(w - 2, h - 2, 1, 1), ko)
	# farok
	if not _tabla:
		var fx := int(_farok_x)
		draw_rect(Rect2(fx - 2, h - 1, 5, 1), ki)
		draw_rect(Rect2(fx - 3, h - 1, 1, 1), ko)
		draw_rect(Rect2(fx + 3, h - 1, 1, 1), ko)
		draw_rect(Rect2(fx - 1, h, 3, 1), ki)
		draw_rect(Rect2(fx - 2, h, 1, 1), ko)
		draw_rect(Rect2(fx + 2, h, 1, 1), ko)
		draw_rect(Rect2(fx, h + 1, 1, 1), ki)
		draw_rect(Rect2(fx - 1, h + 1, 1, 1), ko)
		draw_rect(Rect2(fx + 1, h + 1, 1, 1), ko)
		draw_rect(Rect2(fx, h + 2, 1, 1), ko)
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
