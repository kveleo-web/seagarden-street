class_name Lap
extends Rajz
# Az Ági lapja közelről (Virág, 2026-12-27). A bal oldalt Zsolti írta tele, a többiek a sarokba firkantottak.
# Bluem épp végighallgatta, mit gondolnak a felkiáltójelről. Bármelyik írásjelet választja, nem jön ki jól:
# a felkiáltójelet áthúzza, és paca lesz; a pont magában rideg, ezért rak mellé még egyet, meg még egyet.

signal kesz

const O := Vector2(82, 40)
const TOLL := Color("23407c")
const PAPIR := Color("f4ecd8")
var _szoveg := ""
var _jel := -1              # -1: még nem választ, 0: felkiáltójel, 1: pont
var _fok := 0
var _valaszt := false
var _paca := 0.0
var _pont := 0
var _toll := Vector2(0, 0)
var _a := 0.0

static func nyit(j: Node) -> Lap:
	var l := Lap.new()
	l.z_index = 6
	l.fn = l._kep
	j.add_child(l)
	l._megy()
	return l

func _var(mp: float) -> void:
	await get_tree().create_timer(mp, false).timeout

func _megy() -> void:
	create_tween().tween_property(self, "_a", 1.0, 0.5)
	_toll = O + Vector2(250, 150)
	await _var(3.2)      # elolvassa a bal oldalt
	var t := create_tween()
	t.tween_property(self, "_toll", _iras(), 0.7).set_trans(Tween.TRANS_SINE)
	await t.finished
	for b in Beall.t("lp_g"):
		_szoveg += b
		_toll = _iras()
		Beall.hang("betu", -14.0, randf_range(0.85, 1.1))
		await _var(0.11)
	await _var(0.5)
	_valaszt = true

func _iras() -> Vector2:
	return O + Vector2(172 + Iras.szeles(_szoveg), 104)

func bem(e: InputEvent) -> void:
	if not _valaszt:
		return
	if e.is_action_pressed("balra"):
		_fok = 0
	elif e.is_action_pressed("jobbra"):
		_fok = 1
	elif e.is_action_pressed("ok") and not e.is_echo():
		_dont()
	elif e is InputEventMouse:
		for i in 2:
			if _gomb(i).grow(3).has_point(e.position):
				_fok = i
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_dont()
					return

func _gomb(i: int) -> Rect2:
	return Rect2(O + Vector2(196 + i * 26, 130), Vector2(20, 18))

func _dont() -> void:
	_valaszt = false
	_jel = _fok
	Beall.hang("betu", -10.0, 0.8)
	if _jel == 0:
		await _var(1.3)      # a szeme átmegy a bal oldalra
		for i in 5:
			_paca = (i + 1) / 5.0
			_toll = _iras() + Vector2(2 + (i % 2) * 4, -1 if i % 2 else 3)
			Beall.hang("betu", -9.0, 0.55 + randf() * 0.1)
			await _var(0.16)
	else:
		_pont = 1
		for i in 3:
			await _var([1.3, 0.5, 1.1][i])
			_pont += 1
			_toll = _iras() + Vector2(_pont * 3, 3)
			Beall.hang("betu", -9.0, 0.7)
	await _var(1.8)
	var t := create_tween()
	t.tween_property(self, "_a", 0.0, 0.4)
	await t.finished
	kesz.emit()
	queue_free()

func _firka(hol: Vector2, n: int, c: Color) -> void:      # olvashatatlan aláírás
	for i in n:
		var u := float(i) / n
		var y := sin(i * (0.7 + 0.5 * sin(hol.y)) + hol.x) * lerpf(4.0, 1.0, u) + (-3.0 if i < 4 else 0.0)      # nagy kezdőbetű, aztán elfut
		p(hol.x + i, hol.y + roundf(y), 1, 2, c)

func _sziv(q: Vector2, c: Color) -> void:
	minta(["aa.aa", "aaaaa", "aaaaa", ".aaa.", "..a.."], q, {"a": c})

func _kep(_r) -> void:
	modulate.a = _a
	p(0, 0, 480, 270, Color(0.04, 0.05, 0.1, 0.62))
	p(O.x + 3, O.y + 4, 316, 176, Color(0, 0, 0, 0.35))
	p(O.x, O.y, 316, 176, PAPIR)
	for i in 7:      # a hajtás két oldalán besötétül a papír
		p(O.x + 157 - i, O.y, 1, 176, Color(0.45, 0.32, 0.2, 0.2 - i * 0.027))
		p(O.x + 158 + i, O.y, 1, 176, Color(0.45, 0.32, 0.2, 0.13 - i * 0.018))
	p(O.x, O.y + 175, 316, 1, Color("c8b48c"))
	# Zsolti oldala
	var z := Color("8a2f6a")
	for i in 6:
		Iras.rajzol(self, Beall.t("lp_z%d" % i), O + Vector2(12 + (i * 5) % 3, 14 + i * 21 + (6 if i else 0)), z)
	var w := Iras.szeles(Beall.t("lp_z5"))
	_sziv(O + Vector2(20 + w, 128), Color("dc5660"))
	_sziv(O + Vector2(28 + w, 125), Color("dc5660"))
	# két kocsi, egymás mellett: ezt is ő rajzolta
	for k in 2:
		var q := O + Vector2(24 + k * 34, 150)
		minta(["....aaaa..........", "..aa...a..........", ".a..a..a........aa", ".a...a.a.......a..", "a.....aa......a...", "aaaaaaaaaaaaaaa...", "a.............a...", "a.............a...", ".a...........a....", "..aaaaaaaaaaa.....", "...a.......a......", "..aaa.....aaa.....", ".a...a...a...a....", ".a.a.a...a.a.a....", ".a...a...a...a....", "..aaa.....aaa....."], q, {"a": z})
	# a többiek
	Iras.rajzol(self, Beall.t("lp_g") + ".", O + Vector2(172, 16), Color("30354c"))
	_firka(O + Vector2(262, 21), 26, Color("30354c"))
	Iras.rajzol(self, Beall.t("lp_g") + ".", O + Vector2(172, 40), Color("6e3a12"))
	_firka(O + Vector2(264, 46), 20, Color("6e3a12"))
	Iras.rajzol(self, Beall.t("lp_g") + ".", O + Vector2(172, 64), Color("1f566c"))
	_firka(O + Vector2(262, 70), 31, Color("1f566c"))
	# Bluem sora
	Iras.rajzol(self, _szoveg, O + Vector2(172, 100), TOLL)
	var v := O + Vector2(173 + Iras.szeles(_szoveg), 100)
	if _jel == 0:
		Iras.rajzol(self, "!", v, TOLL)
		for i in int(_paca * 22.0):
			p(v.x - 3 + (i * 7) % 9, v.y - 1 + (i * 5) % 11, 3, 2, TOLL)
	for i in _pont:
		p(v.x + 1 + i * 4, v.y + 7, 2, 2, TOLL)
	# a toll
	for i in 34:
		p(_toll.x + 1 + i * 0.7, _toll.y + 3 - i, 3, 1, Color("e08a2a") if i > 5 else Color("d8dce8") if i > 1 else TOLL)
	if _valaszt:
		for i in 2:
			var g := _gomb(i)
			p(g.position.x, g.position.y, 20, 18, Color("e08a2a") if i == _fok else Color("d8c596"))
			p(g.position.x + 1, g.position.y + 1, 18, 16, Color("fffbe6"))
			if i == 0:
				p(g.position.x + 9, g.position.y + 4, 2, 6, TOLL)
			p(g.position.x + 9, g.position.y + 12, 2, 2, TOLL)
