class_name Menu
extends Node2D
# Címkép-menü, szünetmenü és beállítások, a saját pixelbetűkkel.
# Fel/le: választás, balra/jobbra: érték, Space/A: indít, Esc/B: vissza. Egérrel rámutatás és kattintás.

signal inditas
signal folytatas
signal fomenu

const SOR := 16
const AKTIV := Color("efe6d0")
const PASSZIV := Color("8e887c")
const ARNYEK := Color(0.03, 0.03, 0.05, 0.7)

var mod := "cim"     # cim | szunet | beall
var honnan := 1       # melyik fejezettel induljon
var jelenet := 0      # a 3. fejezetben: 0 levél, 1 óra, 2 vendégség, 3 az otthoni gép, 4 mozi, 5 szóló, 6 betárcsázva, 7 Berlin, 8 a robogós fiú
const JELENETEK := ["j_level", "j_ora", "j_vendeg", "j_gep", "j_mozi", "j_szolo", "j_pc", "j_berlin", "j_robogo", "j_panel"]
var _elozo := "cim"
var _val := 0
var _y0 := 150
var _alpha := 1.0
var _tetelek: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 100
	Beall.valtozott.connect(queue_redraw)
	_epit()

func nyit(m: String) -> void:
	mod = m
	_val = 0
	_epit()
	visible = true

func _epit() -> void:
	match mod:
		"cim":
			_tetelek = ["inditas", "fejezetek", "beall"]
			if not OS.has_feature("web"):
				_tetelek.append("kilepes")
			_y0 = 204
			if Beall.van_allas():
				_tetelek.push_front("tovabbi")
				_y0 = 188
		"fejezetek":
			_tetelek = ["fejezet1", "fejezet2", "haz", "fejezet3", "vonat", "hazateres", "asztal", "hivas", "lakas", "vissza"]
			_y0 = 100
		"jelenetek":
			_tetelek = JELENETEK + ["vissza"]
			_y0 = 92
		"szunet":
			_tetelek = ["folytatas", "beall", "fomenu"]
			_y0 = 104
		"beall":
			_tetelek = ["nyelv", "hangero", "hangulat", "tempo", "valasz", "rezges", "teljes", "vissza"]
			_y0 = 84 if _elozo == "szunet" else 120
	_val = clamp(_val, 0, _tetelek.size() - 1)
	queue_redraw()

func _ertek(t: String) -> String:
	match t:
		"nyelv": return Beall.t("nyelv_ertek")
		"hangulat": return Beall.t("hangulat%d" % Beall.hangulat)
		"tempo": return Beall.t("tempo%d" % Beall.tempo)
		"valasz": return Beall.t("valasz%d" % Beall.valasz)
		"rezges": return Beall.t("be" if Beall.rezges else "ki")
		"teljes": return Beall.t("be" if Beall.teljes else "ki")
	return ""

func _unhandled_input(e: InputEvent) -> void:
	if not visible:
		return
	if e.is_action_pressed("le"):
		_val = (_val + 1) % _tetelek.size(); _hang()
	elif e.is_action_pressed("fel"):
		_val = (_val - 1 + _tetelek.size()) % _tetelek.size(); _hang()
	elif e.is_action_pressed("jobbra"):
		_allit(1)
	elif e.is_action_pressed("balra"):
		_allit(-1)
	elif e.is_action_pressed("ok"):
		_valaszt()
	elif e.is_action_pressed("vissza"):
		if mod in ["beall", "fejezetek", "jelenetek"]:
			_vissza_beall()
		elif mod == "szunet":
			folytatas.emit()
		else:
			return
	elif e is InputEventMouseMotion:
		var i := _sor_alatt(e.position)
		if i >= 0 and i != _val:
			_val = i
			queue_redraw()
		return
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var i := _sor_alatt(e.position)
		if i < 0:
			return
		_val = i
		if _tetelek[i] in ["nyelv", "hangulat", "tempo", "valasz", "rezges", "teljes"]:
			_allit(1)
		elif _tetelek[i] == "hangero":
			Beall.hangero = (Beall.hangero + 1) % 11; Beall.alkalmaz(); Beall.ment(); _hang()
		else:
			_valaszt()
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()

func _sor_alatt(p: Vector2) -> int:
	for i in _tetelek.size():
		var y := _y0 + i * SOR
		if p.y >= y - 4 and p.y < y + SOR - 4 and (p.x < 170 if _bal() else abs(p.x - 240) < 110):
			return i
	return -1

func _hang() -> void:
	Beall.hang("betu", -10.0, 1.2)

func _allit(d: int) -> void:
	if mod != "beall":
		return
	match _tetelek[_val]:
		"nyelv": Beall.nyelv = "en" if Beall.nyelv == "hu" else "hu"
		"hangero": Beall.hangero = clamp(Beall.hangero + d, 0, 10)
		"hangulat": Beall.hangulat = (Beall.hangulat + d + 4) % 4
		"tempo": Beall.tempo = (Beall.tempo + d + 3) % 3
		"valasz": Beall.valasz = 1 - Beall.valasz
		"rezges": Beall.rezges = not Beall.rezges
		"teljes": Beall.teljes = not Beall.teljes
		_: return
	Beall.alkalmaz()
	Beall.ment()
	_hang()
	queue_redraw()

func _valaszt() -> void:
	_hang()
	match _tetelek[_val]:
		"tovabbi":
			honnan = 0
			inditas.emit()
		"inditas":
			honnan = 1
			jelenet = 0
			inditas.emit()
		"fejezetek":
			_elozo = mod
			mod = "fejezetek"; _val = 0; _epit()
		"fejezet3":
			mod = "jelenetek"; _val = 0; _epit()
		"j_level", "j_ora", "j_vendeg", "j_gep", "j_mozi", "j_szolo", "j_pc", "j_berlin", "j_robogo", "j_panel":
			honnan = 3
			jelenet = JELENETEK.find(_tetelek[_val])
			inditas.emit()
		"fejezet1", "fejezet2":
			honnan = int(_tetelek[_val].right(1))
			inditas.emit()
		"haz":
			honnan = 4
			inditas.emit()
		"hazateres":
			honnan = 5
			inditas.emit()
		"hivas":
			honnan = 8
			inditas.emit()
		"lakas":
			honnan = 9
			inditas.emit()
		"vonat":
			honnan = 7
			inditas.emit()
		"asztal":
			honnan = 6
			inditas.emit()
		"folytatas": folytatas.emit()
		"fomenu": fomenu.emit()
		"kilepes": get_tree().quit()
		"beall":
			_elozo = mod
			mod = "beall"; _val = 0; _epit()
		"vissza": _vissza_beall()
		"nyelv", "hangulat", "tempo", "valasz", "rezges", "teljes": _allit(1)
	queue_redraw()

func _vissza_beall() -> void:
	if mod == "jelenetek":
		mod = "fejezetek"
		_val = 3
	else:
		mod = _elozo
		_val = 1
	_epit()

# a címképen bal oldalt, az úton állnak a sorok; a szünetben és a beállításoknál középen
func _bal() -> bool:
	return mod in ["cim", "fejezetek", "jelenetek"]

func _draw() -> void:
	if _bal():      # a főmenü alatt sima sötétedés: a virágok és a kövek ne olvadjanak a betűkbe
		for i in 40:
			var a := 0.78 * (1.0 - smoothstep(18.0, 40.0, i))
			for k in 16:
				draw_rect(Rect2(i * 3, 184 + k, 3, 1), Color(0.05, 0.05, 0.1, a * k / 16.0))
			draw_rect(Rect2(i * 3, 200, 3, 70), Color(0.05, 0.05, 0.1, a))
	if mod == "szunet" or (mod == "beall" and _elozo == "szunet"):
		draw_rect(Rect2(0, 0, 480, 270), Color(0.04, 0.04, 0.07, 0.72))
	if mod == "fejezetek":      # tíz sor az autó fölött: sötétebb háttér kell mögé
		draw_rect(Rect2(0, 0, 480, 270), Color(0.03, 0.04, 0.08, 0.8))
	if mod == "jelenetek" or (mod == "beall" and _elozo == "cim"):
		draw_rect(Rect2(0, 0, 480, 270), Color(0.03, 0.04, 0.08, 0.8))
	if mod == "cim":
		var al := Beall.t("alcim")
		Iras.rajzol(self, al, Vector2(462 - Iras.szeles(al), 252), Color("8e887c"), 1, ARNYEK)
	if mod == "szunet":
		var me := Beall.t("mentve")
		Iras.rajzol(self, me, Vector2(240 - Iras.szeles(me) / 2, 168), Color("6e6874"), 1, ARNYEK)
	for i in _tetelek.size():
		var t: String = _tetelek[i]
		var y := _y0 + i * SOR
		var c := AKTIV if i == _val else PASSZIV
		var cimke := Beall.t(t)
		if mod == "beall" and t != "vissza":
			Iras.rajzol(self, cimke, Vector2(150, y), c, 1, ARNYEK)
			if t == "hangero":
				for b in 10:
					var on := b < Beall.hangero
					draw_rect(Rect2(266 + b * 6, y + 1, 4, 6), c if on else Color(c, 0.25))
			else:
				var v := _ertek(t)
				Iras.rajzol(self, v, Vector2(266, y), c, 1, ARNYEK)
		else:
			var w := Iras.szeles(cimke)
			if _bal():
				if i == _val:
					draw_rect(Rect2(20, y - 1, 2, 9), Color("ff5a6e"))
				Iras.rajzol(self, cimke, Vector2(30 if i == _val else 24, y), c, 1, ARNYEK)
				continue
			Iras.rajzol(self, cimke, Vector2(240 - w / 2, y), c, 1, ARNYEK)
		if i == _val:
			var x := 140 if mod == "beall" and t != "vissza" else 240 - Iras.szeles(cimke) / 2 - 10
			draw_rect(Rect2(x, y + 1, 1, 5), c)
			draw_rect(Rect2(x + 1, y + 2, 1, 3), c)
			draw_rect(Rect2(x + 2, y + 3, 1, 1), c)
