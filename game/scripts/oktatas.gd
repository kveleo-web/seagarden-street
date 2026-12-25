class_name Oktatas
extends Rajz
# A Bleibe kötelező online oktatása Bluem képernyőjén: címlap, nem tekerhető videó, kvíz, oklevél.
# Szándékosan kínos: a pont, a konfetti és a kabala a cég tananyagáé, nem a játéké.

signal kesz

const O := Vector2(172, 102)          # a monitor bal felső sarka, 246×114
const TINTA := Color("22283e")
const NAR := Color("f8b85a")
const JO := {"meg": 1, "tuz": 2, "hal": 0}      # a helyes válasz sorszáma
const HOSSZ := 11.4                   # a videó hossza

var tan := "meg"
var lepes := "cim"                    # cim | video | kviz | oklevel
var ido := 0.0
var fok := 0
var rossz: Array = []
var szolt := 9.0                      # mióta látszik a „Majdnem!”
var _konf: Array = []
var _veg := -1

static func nyit(j: Node, melyik: String, z := -6) -> Oktatas:
	var o := Oktatas.new()
	o.tan = melyik
	o.z_index = z
	o.fn = o._kep
	j.add_child(o)
	Beall.hang("ding", -7.0, 1.5)
	return o

func _s(k: String) -> String:
	return Beall.t("ok_%s_%s" % [tan, k])

func _process(delta: float) -> void:
	ido += delta
	szolt += delta
	if lepes == "video":
		var i := int(ido / (HOSSZ / 3.0))
		if i != _veg and i < 3:
			_veg = i
			Beall.hang("csippan", -16.0, [1.0, 1.25, 1.5][i])
		if ido > HOSSZ + 1.6:      # a csík 99%-on még áll egy kicsit
			_ugrik("kviz")
	super._process(delta)

func _ugrik(l: String) -> void:
	lepes = l
	ido = 0.0
	Beall.hang("kattan", -12.0, 1.3)

func _valaszok() -> Array:
	return [0, 1, 2].map(func(i): return Rect2(O.x + 14, O.y + 40 + i * 16, 218, 14))

func bem(e: InputEvent) -> void:
	var kat: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT
	if kat and not Rect2(O, Vector2(246, 114)).has_point(e.position):
		return
	var ok: bool = kat or (e.is_action_pressed("ok") and not e.is_echo())
	match lepes:
		"cim":
			if ok and ido > 0.4:
				_ugrik("video")
		"video":
			if ok:
				szolt = 0.0
				Beall.hang("kattan", -14.0, 0.6)
		"kviz":
			var ir := 0
			if e.is_action_pressed("fel") or e.is_action_pressed("balra"):
				ir = -1
			elif e.is_action_pressed("le") or e.is_action_pressed("jobbra"):
				ir = 1
			if ir != 0:
				fok = posmod(fok + ir, 3)
				while fok in rossz:
					fok = posmod(fok + ir, 3)
				Beall.hang("betu", -16.0, 0.8)
				return
			if kat:
				var v := _valaszok()
				var hol := -1
				for i in 3:
					if v[i].has_point(e.position) and not i in rossz:
						hol = i
				if hol < 0:
					return
				fok = hol
			if ok:
				_felel()
		"oklevel":
			if ok and ido > 1.2:
				Beall.hang("kattan", -10.0, 1.1)
				kesz.emit()
				queue_free()

func _felel() -> void:
	if fok == JO[tan]:
		_ugrik("oklevel")
		Beall.hang("ding", -6.0, 1.9)
		for i in 46:
			_konf.append([Vector2(O.x + 123, O.y + 60), Vector2(randf_range(-95, 95), randf_range(-95, -20)), i % 4])
		return
	rossz.append(fok)
	szolt = 0.0
	Beall.hang("harsanas", -14.0, 0.7)
	while fok in rossz:
		fok = posmod(fok + 1, 3)

# --- rajz ---
func _kozep(s: String, y: float, c: Color, m := 1) -> void:
	Iras.rajzol(self, s, Vector2(roundf(O.x + 123 - Iras.szeles(s) * m / 2.0), O.y + y), c, m)

func _gomb(q: Rect2, s: String, el := true) -> void:
	p(q.position.x, q.position.y, q.size.x, q.size.y, Color("a85a1e") if el else Color("bcb3a8"))
	p(q.position.x, q.position.y, q.size.x, 1, NAR if el else Color("d8d0c2"))
	Iras.rajzol(self, s, Vector2(roundf(q.get_center().x - Iras.szeles(s) / 2.0), q.position.y + 3), Color("fff0d0") if el else Color("78716a"))

func _kep(_r) -> void:
	p(O.x, O.y, 246, 114, Color("fff0d0"))
	p(O.x, O.y, 246, 13, Color("e08a2a"))
	_buborek(Vector2(O.x + 4, O.y + 1), 1)
	Iras.rajzol(self, Beall.t("ok_fej"), O + Vector2(20, 3), TINTA)
	match lepes:
		"cim":
			_kozep(_s("cim"), 26, Color("a85a1e"))
			_kabala(Vector2(O.x + 123, O.y + 72), ido)
			_gomb(Rect2(O.x + 88, O.y + 78, 70, 14), Beall.t("ok_indit"))
			_kozep(Beall.t("ok_kihagy"), 98, Color("9a928a"))
		"video":
			_video()
		"kviz":
			_kviz()
		"oklevel":
			_oklevel()

func _video() -> void:
	var u := ido / HOSSZ
	var j := mini(int(u * 3.0), 2)
	p(O.x + 6, O.y + 16, 234, 68, Color("94d2c8"))
	p(O.x + 6, O.y + 66, 234, 18, Color("4aa4aa"))
	p(O.x + 18, O.y + 24, 40, 26, Color("c4e6de"))      # a tananyagban mindig süt a nap
	p(O.x + 37, O.y + 24, 2, 26, Color("fff0d0"))
	p(O.x + 48, O.y + 27, 6, 6, NAR)
	var t := ido - j * HOSSZ / 3.0
	if tan == "meg":
		_meg(j, t)
	elif tan == "tuz":
		_tuz(j, t)
	else:
		_hal(j, t)
	var sor := _s("v%d" % (j + 1))
	p(O.x + 6, O.y + 84, 234, 14, TINTA)
	_kozep(sor, 87, Color("fff0d0"))
	if szolt < 1.4:
		var m := Beall.t("ok_teker")
		var w := Iras.szeles(m) + 12
		p(O.x + 123 - w / 2.0, O.y + 40, w, 15, Color("9c2438"))
		_kozep(m, 44, Color("fff0d0"))
	p(O.x + 6, O.y + 103, 200, 4, Color("bcb3a8"))
	p(O.x + 6, O.y + 103, 200.0 * minf(u, 0.99), 4, Color("e08a2a"))
	Iras.rajzol(self, "%d%%" % int(minf(u, 0.99) * 100.0), O + Vector2(212, 101), TINTA)

func _meg(j: int, t: float) -> void:
	var y := O.y + 78
	match j:
		0:      # Ottó beúszik a sonkával
			var x := lerpf(O.x + 225, O.x + 140, minf(t / 1.6, 1.0))
			_ember(Vector2(x, y), Color("5c2034"), Color("43362a"), -1, 0.6 + 0.2 * sin(t * 6.0), t if t < 1.6 else 0.0)
			_sonka(Vector2(x - 15, y - 26 + roundf(sin(t * 6.0))))
			_csillag(Vector2(x - 26, y - 34), t)
		1:
			_ember(Vector2(O.x + 164, y), Color("5c2034"), Color("43362a"), -1, 0.7, 0.0)
			_sonka(Vector2(O.x + 149, y - 27))
			_ember(Vector2(O.x + 104, y), Color("e08a2a"), Color("b8a172"), 1, 1.0 if t > 0.8 else 0.0, 0.0)
			if t > 1.0 and fposmod(t, 0.8) < 0.5:      # tiltótábla villan a sonka fölött
				for i in 11:
					p(O.x + 141 + i, y - 34 + i, 3, 2, Color("e0303c"))
					p(O.x + 151 - i, y - 34 + i, 3, 2, Color("e0303c"))
		2:
			_ember(Vector2(O.x + 88, y - absf(sin(t * 5.0)) * 5.0), Color("e08a2a"), Color("b8a172"), 1, 1.5, 0.0)
			_kabala(Vector2(O.x + 146, y), t)
			_csillag(Vector2(O.x + 116, y - 42), t)
			_csillag(Vector2(O.x + 178, y - 36), t + 0.4)

func _tuz(j: int, t: float) -> void:
	var y := O.y + 78
	p(O.x + 128, y - 22, 60, 22, Color("fff0d0"))      # konyhapult, szendvicssütő
	p(O.x + 126, y - 24, 64, 3, Color("8a5632"))
	p(O.x + 146, y - 32, 22, 8, Color("52628a"))
	p(O.x + 146, y - 29, 22, 1, TINTA)
	match j:
		0:
			_ember(Vector2(O.x + 104, y), Color("3f7e44"), Color("2c241e"), 1, 0.7 + 0.15 * sin(t * 5.0), 0.0)
			for i in 4:
				var f := fposmod(t * 0.6 + i * 0.25, 1.0)
				p(O.x + 152 + i * 3 + sin(f * 6.0) * 2.0, y - 34 - f * 14.0, 2, 2, Color(1, 1, 1, 1.0 - f))
		1:
			_ember(Vector2(O.x + 92 + sin(t * 9.0) * 6.0, y), Color("3f7e44"), Color("2c241e"), 1, 2.6, t)
			_lang(Vector2(O.x + 157, y - 32), t)
		2:      # vissza az íróasztalhoz
			var x := lerpf(O.x + 100, O.x + 40, minf(t / 1.4, 1.0))
			_ember(Vector2(x, y), Color("3f7e44"), Color("2c241e"), -1, 0.4, t if t < 1.4 else 0.0)
			p(O.x + 14, y - 14, 20, 2, Color("8a5632"))
			p(O.x + 16, y - 12, 2, 12, Color("8a5632"))
			p(O.x + 30, y - 12, 2, 12, Color("8a5632"))
			p(O.x + 17, y - 24, 12, 8, TINTA)
			p(O.x + 22, y - 16, 2, 2, TINTA)
			_lang(Vector2(O.x + 157, y - 32), t)
			_kabala(Vector2(O.x + 76, y), t)

# adathalászat: Huba horgászik, Kati segítőkész, a végén Huba ül Kati helyén, Kati hajával
func _hal(j: int, t: float) -> void:
	var y := O.y + 78
	var zold := Color("5e664c")
	var kek := Color("b8434e")
	var szoke := Color("d8c596")
	match j:
		0:
			var h := Vector2(O.x + 92, y)
			_ember(h, zold, Color("43362a"), 1, 1.35, 0.0)
			_kalap(h)
			var veg := h + Vector2(46, -52 + roundf(sin(t * 3.0) * 2.0))
			_tag(h + Vector2(13, -27), veg, 2, Color("8a5632"))
			var csali := Vector2(veg.x + roundf(sin(t * 2.2) * 3.0), y - 26)
			_tag(veg, csali, 1, TINTA)
			_boritek(csali)
			_csillag(csali + Vector2(12, -2), t)
		1:
			_asztal(Vector2(O.x + 150, y))
			var le := clampf(t / 1.2, 0.0, 1.0)
			var vissza := clampf((t - 2.3) / 1.1, 0.0, 1.0)      # Kati elvette a levelet; a horgon a jelszava megy föl
			var fogja := t > 1.4
			_ember(Vector2(O.x + 104, y), kek, szoke, 1, 1.35 if fogja else 0.5, 0.0)
			_hosszu(Vector2(O.x + 104, y), szoke, 1)
			var hy := lerpf(O.y + 18, y - 28, le) if vissza == 0.0 else lerpf(y - 28, O.y + 18, vissza)
			p(O.x + 120, O.y + 16, 1, maxf(hy - O.y - 16, 1), TINTA)
			if t < 2.3:
				_boritek(Vector2(O.x + 120, hy))
			else:
				_boritek(Vector2(O.x + 120, y - 26))
				p(O.x + 122, hy, 28, 9, Color("fff0d0"))
				for i in 5:
					p(O.x + 125 + i * 5, hy + 3, 3, 3, TINTA)
		2:
			_asztal(Vector2(O.x + 150, y))
			var h := Vector2(O.x + 130, y)
			_ember(h, zold, szoke, 1, 1.2 + 0.12 * sin(t * 12.0), 0.0)
			_hosszu(h, szoke, 1)
			_tag(Vector2(O.x + 112, y - 1), Vector2(O.x + 116, y - 46), 2, Color("8a5632"))      # a bot a falnak támasztva
			_ember(Vector2(O.x + 76, y), kek, szoke, 1, 0.0, 0.0)
			_hosszu(Vector2(O.x + 76, y), szoke, 1)
			_kabala(Vector2(O.x + 212, y), t)

func _asztal(h: Vector2) -> void:
	p(h.x, h.y - 18, 38, 3, Color("8a5632"))
	p(h.x + 2, h.y - 15, 3, 15, Color("6a4026"))
	p(h.x + 33, h.y - 15, 3, 15, Color("6a4026"))
	p(h.x + 12, h.y - 32, 18, 12, TINTA)
	p(h.x + 14, h.y - 30, 14, 8, Color("94d2c8"))
	p(h.x + 18, h.y - 20, 6, 2, TINTA)

func _boritek(h: Vector2) -> void:
	h = h.round()
	p(h.x - 7, h.y, 14, 10, Color("fff0d0"))
	p(h.x - 7, h.y + 9, 14, 1, Color("bcb3a8"))
	for i in 7:
		var m := mini(i, 13 - i)
		p(h.x - 7 + i, h.y + m * 0.7, 1, 1, Color("a46c3e"))
		p(h.x + 6 - i, h.y + m * 0.7, 1, 1, Color("a46c3e"))

func _kalap(h: Vector2) -> void:
	p(h.x - 3, h.y - 41, 7, 4, Color("78805e"))
	p(h.x - 6, h.y - 37, 13, 2, Color("474e3a"))

func _hosszu(h: Vector2, haj: Color, ir: int) -> void:
	p(h.x - 5 if ir > 0 else h.x + 3, h.y - 38, 3, 14, haj)
	p(h.x - 5 if ir > 0 else h.x + 5, h.y - 36, 1, 12, haj.darkened(0.18))

func _kviz() -> void:
	var sorok := Betuk.tord(_s("k"), 224)
	for i in sorok.size():
		Iras.rajzol(self, sorok[i], O + Vector2(12, 18 + i * 10), TINTA)
	var v := _valaszok()
	for i in 3:
		var q: Rect2 = v[i]
		var ki := i in rossz
		p(q.position.x, q.position.y, q.size.x, q.size.y, Color("e2dccb") if ki else NAR if i == fok else Color("f6d3a8"))
		if i == fok:
			p(q.position.x, q.position.y, 3, q.size.y, Color("a85a1e"))
		Iras.rajzol(self, _s("a%d" % (i + 1)), q.position + Vector2(9, 3), Color("b2a898") if ki else TINTA)
	if szolt < 2.2:
		_kozep(Beall.t("ok_majdnem"), 97, Color("9c2438"))
	else:
		_kozep(Beall.t("ok_kerdes"), 97, Color("9a928a"))

func _oklevel() -> void:
	p(O.x + 22, O.y + 18, 202, 74, Color("ffffff"))
	for q in [[22, 18, 202, 2], [22, 90, 202, 2], [22, 18, 2, 74], [222, 18, 2, 74]]:
		p(O.x + q[0], O.y + q[1], q[2], q[3], NAR)
	_kozep(Beall.t("ok_oklevel"), 25, Color("a85a1e"))
	_kozep(_s("cim"), 38, TINTA)
	_kozep(Beall.t("ok_szint"), 50, Color("78716a"))
	_kabala(Vector2(O.x + 52, O.y + 86), ido)
	_kozep("we beliBE in you", 68, Color("e08a2a"))
	if ido > 1.2:
		_gomb(Rect2(O.x + 73, O.y + 96, 100, 14), Beall.t("ok_vissza"))
	for k in _konf:
		k[1] += Vector2(0, 90) * dt
		k[0] += k[1] * dt
		if k[0].y < O.y + 112 and k[0].x > O.x and k[0].x < O.x + 244 and k[0].y > O.y + 13:
			p(k[0].x, k[0].y, 2, 2, [Color("e0303c"), Color("4aa4aa"), NAR, Color("3f7e44")][k[2]])

# Kliparthoz hasonló alak, arc nélkül. A tag mindig a testből indul; „kar”: 0 lóg, 1 előre, 1.5 fölfelé, 2.6 a feje fölött.
func _ember(h: Vector2, ing: Color, haj: Color, ir: int, kar: float, jar: float) -> void:
	h = h.round()
	var bor := Color("daa07c")
	var l := sin(jar * 9.0) * 4.0 if jar > 0.0 else 2.0
	_tag(h + Vector2(-1, -13), h + Vector2(-1 - l, -1), 3, Color("30354c"))
	_tag(h + Vector2(1, -13), h + Vector2(1 + l, -1), 3, Color("3e4c6a"))
	p(h.x - 4, h.y - 27, 9, 15, ing)
	p(h.x - 4 if ir > 0 else h.x + 3, h.y - 27, 2, 15, ing.darkened(0.2))
	p(h.x - 1, h.y - 29, 3, 3, bor)
	p(h.x - 3, h.y - 37, 7, 8, bor)
	p(h.x - 4, h.y - 39, 9, 4, haj)
	p(h.x - 4 if ir > 0 else h.x + 3, h.y - 37, 2, 6, haj)
	var vall := h + Vector2(ir * 2, -25)
	var kez := vall + Vector2(ir * sin(kar) * 13.0, cos(kar) * 13.0)
	_tag(vall, vall.lerp(kez, 0.75), 3, ing.darkened(0.12))
	_tag(vall.lerp(kez, 0.7), kez, 2, bor)

func _tag(a: Vector2, b: Vector2, v: int, c: Color) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in n + 1:
		var q := a.lerp(b, float(i) / n)
		p(q.x - v / 2, q.y - v / 2, v, v, c)

func _sonka(h: Vector2) -> void:
	for q in [[1, 0, 8, 1], [0, 1, 11, 6], [2, 7, 7, 1]]:
		p(h.x - 5 + q[0], h.y + q[1], q[2], q[3], Color("c4566a"))
	p(h.x - 4, h.y + 2, 4, 3, Color("ecc4b8"))
	p(h.x + 6, h.y + 3, 4, 2, Color("fff0d0"))
	p(h.x - 1, h.y - 2, 3, 3, Color("4aa4aa"))      # masni

func _lang(h: Vector2, t: float) -> void:
	for i in 5:
		var m := 9.0 + 6.0 * absf(sin(t * 7.0 + i * 1.9)) - absf(i - 2) * 2.0
		p(h.x - 10 + i * 4, h.y - m, 4, m, Color("e0303c"))
		p(h.x - 9 + i * 4, h.y - m * 0.55, 2, m * 0.55, NAR)

func _csillag(h: Vector2, t: float) -> void:
	var m := 2 if fposmod(t, 0.6) < 0.3 else 3
	p(h.x - m, h.y, m * 2 + 1, 1, Color("fffbe6"))
	p(h.x, h.y - m, 1, m * 2 + 1, Color("fffbe6"))
	p(h.x - 1, h.y - 1, 3, 3, Color("fffbe6"))

func _buborek(h: Vector2, _m: int) -> void:
	p(h.x + 1, h.y, 9, 11, NAR)
	p(h.x, h.y + 1, 11, 9, NAR)
	p(h.x + 1, h.y + 11, 2, 1, NAR)
	for q in [[3, 2, 2, 7], [5, 5, 3, 1], [5, 8, 3, 1], [7, 6, 2, 2]]:
		p(h.x + q[0], h.y + q[1], q[2], q[3], TINTA)

# Bubi, a kabala: a céglogó kézzel-lábbal; h a talpa
func _kabala(h: Vector2, t: float) -> void:
	h = (h - Vector2(0, absf(sin(t * 4.0)) * 4.0)).round()
	_tag(h + Vector2(-4, -7), h + Vector2(-4, -1), 2, TINTA)
	_tag(h + Vector2(3, -7), h + Vector2(3, -1), 2, TINTA)
	_tag(h + Vector2(8, -15), h + Vector2(14, -20 - 3.0 * sin(t * 8.0)), 2, TINTA)
	_tag(h + Vector2(-9, -14), h + Vector2(-14, -9), 2, TINTA)
	p(h.x - 9, h.y - 24, 18, 18, NAR)
	p(h.x - 10, h.y - 23, 20, 16, NAR)
	p(h.x - 10, h.y - 9, 20, 2, Color("e08a2a"))
	for q in [[-5, -21, 3, 11], [-2, -16, 5, 2], [-2, -12, 5, 2], [2, -15, 3, 4]]:
		p(h.x + q[0], h.y + q[1], q[2], q[3], TINTA)
