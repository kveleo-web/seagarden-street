class_name Tancos
# Csontvázból rajzolt pixelfigura: szögekből számol pontokat, és képpontonként tölti ki a végtagokat.
# Ott használjuk, ahol a mozgásnak folyamatosnak kell lennie (szóló, 3. fejezet). Az ízületek közösek, így semmi nem válik le.
#
# Póz: minden szög fok, 0 = lefelé, + = előre (amerre néz).
#   t: törzs dőlése, hd: fej, k/a: felkar/alkar, c/l/s: comb/lábszár/lábfej (1: közeli, 2: távoli oldal)
#   hf: a fej elfordulása a testhez képest (0: előre, 1: hátranéz)
#   f: fordulat a függőleges tengely körül, x: hely, e: ugrás magassága, r: 0 = a támasztó láb hegye áll, 1 = a csípő

const M := 144
const TALP := 126
const KOZ := 72
# A törzs a csípőtől a vállig: [magasság, eltolás előre, vastagság oldalról, vastagság szemből]
const TEST := [[0.0, -0.13, 1.0, 1.08], [0.22, -0.06, 0.94, 1.02], [0.5, 0.03, 0.84, 0.92], [0.78, 0.08, 1.0, 1.06], [0.97, 0.0, 0.7, 0.86]]
const ALAP := {"t": 0.0, "hd": 0.0, "k1": 5.0, "a1": 14.0, "k2": 1.0, "a2": 10.0, "c1": 2.0, "l1": 0.0, "s1": 88.0, "c2": -3.0, "l2": -2.0, "s2": 88.0, "f": 0.0, "x": 0.0, "e": 0.0, "r": 0.0, "hf": 0.0}

# Hosszak és vastagságok képpontban; színek: [árnyék, alap, fény]
const TANCOSNO := {"torzs": 23.0, "nyak": 5.0, "fej": 5.0, "comb": 22.0, "lab": 21.0, "lf": 8.5, "kar": 14.0, "alk": 13.0, "kez": 5.0,
	"wt": [8.5, 6.6, 8.4], "wc": [8.0, 5.2], "wl": [5.4, 3.2], "wk": [3.8, 3.0], "haj": "konty", "szoknya": 0.0,
	"bor": ["9a644c", "daa07c", "f0bba8"], "ruha": ["1e1520", "45303e", "644656"], "harisnya": ["a5739a", "d6929e", "f0bba8"], "cipo": ["d6929e", "f0bba8", "fff0d0"], "hajsz": ["2c241e", "43362a", "5a4938"]}
const BLUEM := {"torzs": 14.5, "nyak": 3.0, "fej": 5.0, "comb": 11.0, "lab": 10.5, "lf": 5.5, "kar": 7.6, "alk": 7.0, "kez": 3.0,
	"wt": [8.0, 6.8, 7.0], "wc": [5.0, 4.0], "wl": [4.0, 2.8], "wk": [3.2, 2.6], "haj": "copf", "szoknya": 0.55, "ujj": 0.6,
	"bor": ["9a644c", "daa07c", "e8b896"], "ruha": ["6e1a2c", "c23446", "dc5660"], "harisnya": ["9a644c", "daa07c", "e8b896"], "cipo": ["8e9c98", "d2d7cc", "fffbe6"], "hajsz": ["8c7a52", "b8a172", "d8c596"]}

# Egy csontvázas figura a jelenetben; a talpa a csomópont helyén áll
class Alak extends Node2D:
	var tex: ImageTexture
	var kep := Sprite2D.new()
	func _init(m: Material, z: int) -> void:
		kep.centered = false
		kep.offset = Vector2(-Tancos.KOZ, -Tancos.TALP - 1)
		kep.material = m
		z_index = z
		add_child(kep)
	var elozo := 0
	func rajz(p: Dictionary, a: Dictionary) -> void:
		# ha fél foknyit sem mozdult, marad az előző kép
		var uj := a.hash()
		for k in p:
			uj = hash([uj, roundi(float(p[k]) * (40.0 if k == "r" else 2.0))])
		if uj == elozo and tex != null:
			return
		elozo = uj
		var im := Tancos.kep(p, a)
		if tex == null:
			tex = ImageTexture.create_from_image(im)
			kep.texture = tex
		else:
			tex.update(im)

static func _i(fok: float) -> Vector2:
	var a := deg_to_rad(fok)
	return Vector2(sin(a), cos(a))

# az ízületek helye a csípőhöz képest, már a fordulattal összenyomva
static func csontok(p: Dictionary, a: Dictionary) -> Dictionary:
	var q := {}
	var cs := Vector2.ZERO
	q.csipo = cs
	q.derek = cs - _i(-float(p.t) * 0.55) * float(a.torzs) * 0.5
	q.mell = q.derek - _i(-float(p.t) * 1.25) * float(a.torzs) * 0.5
	q.nyak = q.mell - _i(-(float(p.t) * 0.8 + float(p.hd) * 0.5)) * float(a.nyak)
	q.fej = q.nyak - _i(-(float(p.t) * 0.5 + float(p.hd))) * float(a.fej)
	for o in ["1", "2"]:
		var old := 1.0 if o == "1" else -1.0
		q["v" + o] = q.mell + Vector2(-old * 1.2, 1.6)
		q["ko" + o] = q["v" + o] + _i(p["k" + o]) * float(a.kar)
		q["cs" + o] = q["ko" + o] + _i(p["a" + o]) * float(a.alk)
		q["uj" + o] = q["cs" + o] + _i(float(p["a" + o]) + 12.0) * float(a.kez)
		q["h" + o] = cs + Vector2(old * 0.8, 1.0)
		q["t" + o] = q["h" + o] + _i(p["c" + o]) * float(a.comb)
		q["b" + o] = q["t" + o] + _i(p["l" + o]) * float(a.lab)
		q["o" + o] = q["b" + o] + _i(p["s" + o]) * float(a.lf)
	var sx := cos(deg_to_rad(p.f))
	var le := -999.0
	var melyseg := sin(deg_to_rad(p.f))
	for k in q:
		var n := String(k)
		# szemből és hátulról a vállnak és a csípőnek is van szélessége
		var z := 0.0 if n.length() < 2 or not n.right(1) in ["1", "2"] else (1.0 if n.right(1) == "1" else -1.0) * float(a.torzs) * float({"v": 0.19, "k": 0.225, "c": 0.235, "u": 0.225}.get(n[0], 0.1))
		q[k] = Vector2(q[k].x * sx + z * melyseg, q[k].y)
		var also: float = {"o1": 0.6, "o2": 0.6, "b1": 2.0, "b2": 2.0, "t1": 1.4, "t2": 1.4, "csipo": 3.0}.get(k, -999.0)
		le = maxf(le, q[k].y + also)
	var tol := Vector2(-q.o1.x * (1.0 - float(p.r)), -le - maxf(0.0, p.e))
	for k in q:
		q[k] = q[k] + tol + Vector2(KOZ, TALP)
	return q

# Végtag két pont közt. A fény balról jön; a fényes szél képpontjai 254-es átlátszatlanságot kapnak (a sötétben ez marad látható).
static func _tag(im: Image, a: Vector2, b: Vector2, wa: float, wb: float, sz: Array) -> void:
	var d := b - a
	var h2 := maxf(d.length_squared(), 0.01)
	var r := maxf(wa, wb) * 0.5
	for y in range(maxi(0, floori(minf(a.y, b.y) - r)), mini(M - 1, ceili(maxf(a.y, b.y) + r)) + 1):
		for x in range(maxi(0, floori(minf(a.x, b.x) - r)), mini(M - 1, ceili(maxf(a.x, b.x) + r)) + 1):
			var v := Vector2(x, y) - a
			var t := clampf(v.dot(d) / h2, 0.0, 1.0)
			var q := v - d * t
			var w := lerpf(wa, wb, t) * 0.5
			if q.length_squared() <= w * w:
				var f := (q.x * -0.86 + q.y * -0.5) / w
				im.set_pixel(x, y, sz[2] if f > 0.42 else sz[0] if f < -0.4 else sz[1])

# Egybefüggő testrész több ponton át, pontonként más vastagsággal. Az árnyék az egészen végigfut, az illesztéseknél nem törik meg:
# minden képpont ahhoz a szakaszhoz tartozik, amelyiknek a közepéhez a legközelebb van. A _kozel tárolja, melyik nyert eddig;
# az _alj hívásonként csökken, így a tárat nem kell mindig törölni.
static var _kozel := PackedFloat32Array()
static var _alj := 0.0
static func _lanc(im: Image, pt: Array, w: Array, sz: Array) -> void:
	_alj -= 2.0
	if _kozel.is_empty() or _alj < -4000.0:
		_kozel.resize(M * M)
		_kozel.fill(0.0)
		_alj = -2.0
	for i in pt.size() - 1:
		var a: Vector2 = pt[i]
		var b: Vector2 = pt[i + 1]
		var d := b - a
		var h2 := maxf(d.length_squared(), 0.01)
		var wa: float = w[i] * 0.5
		var wd: float = w[i + 1] * 0.5 - wa
		var r := maxf(wa, wa + wd)
		var x0 := minf(a.x, b.x) - r
		var x1 := maxf(a.x, b.x) + r
		var ferde := absf(d.y) > 1.0
		var fel := r * sqrt(h2) / maxf(absf(d.y), 0.01)
		for y in range(maxi(0, floori(minf(a.y, b.y) - r)), mini(M - 1, ceili(maxf(a.y, b.y) + r)) + 1):
			var bal := x0
			var jobb := x1
			if ferde:      # ferde végtagnál csak a sávját nézzük végig, nem az egész téglalapot
				var kx := a.x + d.x * (y - a.y) / d.y
				bal = maxf(x0, kx - fel)
				jobb = minf(x1, kx + fel)
			for x in range(maxi(0, floori(bal)), mini(M - 1, ceili(jobb)) + 1):
				var v := Vector2(x - a.x, y - a.y)
				var t := clampf(v.dot(d) / h2, 0.0, 1.0)
				var q := v - d * t
				var s := wa + wd * t
				var k := q.length_squared() / (s * s)
				if k < 0.94 and _alj + k < _kozel[y * M + x]:      # 0.94: így nem marad magányos képpont a legszélesebb helyen
					_kozel[y * M + x] = _alj + k
					var f := (q.x * -0.86 + q.y * -0.5) / s
					im.set_pixel(x, y, sz[2] if f > 0.45 else sz[0] if f < -0.4 else sz[1])

static func _szinek(a: Dictionary, nev: String, tavol: bool) -> Array:
	var s: Array = a[nev]
	var ki := [Color(s[0]), Color(s[1]), Color(s[2])]
	if tavol:      # a túloldali végtag árnyékosabb
		ki = [ki[0].darkened(0.12), ki[0].lerp(ki[1], 0.45), ki[1]]
	ki[2].a = 254.0 / 255.0
	return ki

static func kep(p: Dictionary, a: Dictionary) -> Image:
	var im := Image.create(M, M, false, Image.FORMAT_RGBA8)
	var q := csontok(p, a)
	var sx := cos(deg_to_rad(p.f))
	var ir := 1.0 if sx >= 0.0 else -1.0
	var hatul := sin(deg_to_rad(p.f)) > 0.0
	# fordulás közben a két kar és a két láb helyet cserél
	var elol := "1" if sx >= 0.0 else "2"
	var mogott := "2" if sx >= 0.0 else "1"
	var kar := func(o: String, tav: bool):
		var b := _szinek(a, "bor", tav)
		var kw: float = a.wk[1]
		_lanc(im, [q["v" + o], q["ko" + o], q["ko" + o].lerp(q["cs" + o], 0.3), q["cs" + o]], [float(a.wk[0]) * 1.1, kw * 0.94, kw * 1.04, kw * 0.7], b)
		_lanc(im, [q["cs" + o], q["cs" + o].lerp(q["uj" + o], 0.45), q["uj" + o]], [kw * 0.7, kw * 0.92, 1.3], b)
		# ruhaujj: a válltól indul, a törzs színével, így a kar egybeér a testtel
		var u: float = a.get("ujj", 0.0)
		if u > 0.0:
			var rs := _szinek(a, "ruha", tav)
			_tag(im, q["v" + o], q["v" + o].lerp(q["ko" + o], minf(u, 1.0)), float(a.wk[0]) + 0.9, float(a.wk[1]) + 1.0, rs)
			if u > 1.0:
				_tag(im, q["ko" + o], q["ko" + o].lerp(q["cs" + o], u - 1.0), float(a.wk[1]) + 1.0, float(a.wk[1]) + 0.6, rs)
	var lab := func(o: String, tav: bool):
		var h := _szinek(a, "harisnya", tav)
		var c := _szinek(a, "cipo", tav)
		# comb, térd, hátul domborodó vádli, keskeny boka
		var sz: Vector2 = q["b" + o] - q["t" + o]
		var hatra := Vector2(-sz.y, sz.x).normalized() * sx
		_lanc(im, [q["h" + o], q["h" + o].lerp(q["t" + o], 0.35), q["t" + o]], [float(a.wc[0]) * 0.96, float(a.wc[0]) * 0.98, float(a.wc[1]) * 0.88], h)
		_lanc(im, [q["t" + o], q["t" + o] + sz * 0.32 + hatra * float(a.wl[0]) * 0.14, q["t" + o] + sz * 0.62, q["b" + o]], [float(a.wc[1]) * 0.88, float(a.wl[0]) * 1.1, lerpf(a.wl[0], a.wl[1], 0.6), float(a.wl[1]) * 0.94], h)
		_tag(im, q["b" + o], q["b" + o].lerp(q["o" + o], -0.2), float(a.wl[1]), 2.2, c)
		_tag(im, q["b" + o], q["o" + o], float(a.wl[1]) + 0.5, 2.0, c)
		if a.szoknya > 0.0:
			_tag(im, q["h" + o], q["h" + o].lerp(q["t" + o], a.szoknya), float(a.wc[0]) + 1.4, float(a.wc[1]) + 3.4, _szinek(a, "ruha", tav))
	kar.call(mogott, true)
	lab.call(mogott, true)
	lab.call(elol, false)
	var ruha := _szinek(a, "ruha", false)
	var bor := _szinek(a, "bor", false)
	_tag(im, q.mell, q.nyak.lerp(q.fej, 0.4), 3.6, 2.8, bor)
	# törzs: oldalról mell elöl, fenék hátul, köztük homorú derék; szemből váll, derék, csípő
	var tp := []
	var tw := []
	var szem := 1.0 - sx * sx
	for e in TEST:
		var u: float = e[0]
		var ho: Vector2 = q.csipo.lerp(q.derek, u * 2.0) if u < 0.5 else q.derek.lerp(q.mell, u * 2.0 - 1.0)
		var ten: Vector2 = (q.derek - q.csipo if u < 0.5 else q.mell - q.derek).normalized()
		var alapw: float = lerpf(a.wt[0], a.wt[1], u * 2.0) if u < 0.5 else lerpf(a.wt[1], a.wt[2], u * 2.0 - 1.0)
		tp.append(ho + Vector2(-ten.y, ten.x) * sx * float(e[1]) * float(a.wt[2]))
		tw.append(alapw * lerpf(e[2], e[3], szem))
	_lanc(im, tp, tw, ruha)
	if szem > 0.3:
		_tag(im, q.v1, q.v2, float(a.wk[0]) * 0.9, float(a.wk[0]) * 0.9, ruha)
	var fx := cos(deg_to_rad(float(p.f) + float(p.hf) * 180.0))
	if p.hf > 0.05:
		hatul = false
	_fej(im, q, a, 1.0 if fx >= 0.0 else -1.0, absf(fx), hatul, bor)
	if a.has("fules"):
		_fejhallgato(im, q, a, absf(fx), 1.0 if fx >= 0.0 else -1.0)
	if szem > 0.75:      # szemből és hátulról mindkét kar a törzs mellett lóg
		kar.call(mogott, false)
	kar.call(elol, false)
	return im

static func _fej(im: Image, q: Dictionary, a: Dictionary, ir: float, sz: float, hatul: bool, bor: Array) -> void:
	var haj := _szinek(a, "hajsz", false)
	var f: Vector2 = q.fej
	var r: float = a.fej
	var fel: Vector2 = (q.fej - q.nyak).normalized()
	var elo := Vector2(-fel.y, fel.x) * ir
	var hat := f - elo * r * 0.8 * maxf(sz, 0.2)
	var szembol := sz < 0.4 and not hatul      # szemből a haj kétoldalt, az arc mögött látszik
	if szembol and a.haj == "bob":
		for o in [-1.0, 1.0]:
			_tag(im, f + Vector2(o * r * 0.72, -1.0), f + Vector2(o * r * 0.86, r + 1.0), 3.4, 2.6, haj)
	elif a.haj == "bob":      # állig érő haj, a tarkót és a nyak hátulját takarja
		_tag(im, f - elo * r * 0.45 * maxf(sz, 0.1) + fel, f - elo * r * 0.6 * maxf(sz, 0.1) - fel * (r + 2.5), 5.6, 5.0, haj)
	if a.haj == "copf" and not szembol:
		var hossz: float = a.get("copfh", 8.0)      # Bluem haja az évekkel nő, felnőttként a háta közepéig ér
		var kozep := hat - elo * 3.0 + Vector2(0, hossz * 0.5)
		_tag(im, hat + fel * 1.5, kozep, 3.6, 3.4, haj)
		_tag(im, kozep, hat - elo * 3.4 + Vector2(0, hossz), 3.4, 1.6, haj)
	if sz > 0.4:      # áll
		_tag(im, f + elo * r * 0.3 * sz, f + elo * r * 0.42 * sz - fel * r * 0.78, r * 0.9, r * 0.62, bor)
	var fiu: bool = a.haj in ["fiu", "sapka"]
	if fiu and sz < 0.4:
		for o in [-1.0, 1.0]:      # fülek
			_tag(im, f + Vector2(o * r * 0.88, 0.0), f + Vector2(o * r * 0.88, 1.4), 1.8, 1.4, bor)
	for y in range(floori(f.y - r - 1), ceili(f.y + r + 1) + 1):
		for x in range(floori(f.x - r - 1), ceili(f.x + r + 1) + 1):
			if x < 0 or y < 0 or x >= M or y >= M:
				continue
			var v := Vector2(x, y) - f
			var u := v.dot(elo) / (r * 0.86)
			var w := v.dot(fel) / r
			if u * u + w * w > 1.0:
				continue
			var hajas := w > 0.38 or u < -0.12 - w * 0.2
			if sz < 0.4:
				hajas = hatul or w > 0.35
			if fiu:      # rövid haj: a tarkó és a fül szabadon marad
				hajas = w > 0.42 or (u < -0.2 and w > -0.3)
				if sz < 0.4:
					hajas = w > (-0.35 if hatul else 0.42)
			var s: Array = haj if hajas else bor
			var fe := (v.x * -0.86 + v.y * -0.5) / r
			im.set_pixel(x, y, s[2] if fe > 0.5 else s[0] if fe < -0.55 else s[1])
	if a.haj == "sapka":      # baseballsapka
		var sa: Array = _szinek(a, "sapkasz", false)
		_tag(im, f + fel * r * 0.55 - elo * r * 0.4, f + fel * r * 0.55 + elo * r * 0.4, r * 1.25, r * 1.2, sa)
		if sz > 0.4:
			_tag(im, f + fel * r * 0.35 + elo * r * 0.7, f + fel * r * 0.25 + elo * r * 1.55 * sz, 2.0, 1.4, sa)
	if a.haj == "konty":
		_tag(im, hat + fel * 3.2, hat + fel * 3.8 - elo * 0.8, 4.8, 4.4, haj)
	elif a.haj == "copf" and not szembol:
		im.set_pixelv(Vector2i((hat + fel * 1.5).round()).clamp(Vector2i.ZERO, Vector2i(M - 1, M - 1)), Color("dc5660"))

# Bluem nagy fejhallgatója: pánt a haj fölött, kagyló a fülön (esotanc.gd)
static func _fejhallgato(im: Image, q: Dictionary, a: Dictionary, sz: float, ir: float) -> void:
	var s := [Color(a.fules[0]), Color(a.fules[1]), Color(a.fules[1]).lightened(0.25)]
	var fel: Vector2 = (q.fej - q.nyak).normalized()
	var elo := Vector2(-fel.y, fel.x) * ir
	var r: float = a.fej
	for i in 9:
		var w := lerpf(-1.25, 1.25, i / 8.0) if sz < 0.4 else lerpf(-0.1, 0.75, i / 8.0)
		var c: Vector2 = (q.fej + fel * cos(w) * (r + 0.6) + elo * sin(w) * (r + 0.6) * (-1.0 if sz >= 0.4 else 1.0)).round()
		im.set_pixelv(Vector2i(c).clamp(Vector2i.ZERO, Vector2i(M - 1, M - 1)), s[0])
	for o in ([-1.0, 1.0] if sz < 0.4 else [0.0]):
		var f: Vector2 = q.fej + (elo * o * r * 0.95 if sz < 0.4 else -elo * r * 0.15)
		_tag(im, f + fel * 0.9, f - fel * 1.3, 2.4 if sz < 0.4 else 3.6, 2.2 if sz < 0.4 else 3.2, s)

# --- koreográfia: [idő, eltérés az alappóztól] ---
static func _teljes(d: Dictionary) -> Dictionary:
	var k := ALAP.duplicate()
	k.merge(d, true)
	return k

static func poz(sor: Array, t: float) -> Dictionary:
	var i := 0
	while i < sor.size() - 2 and t >= sor[i + 1][0]:
		i += 1
	var a: Dictionary = _teljes(sor[maxi(i - 1, 0)][1])
	var b: Dictionary = _teljes(sor[i][1])
	var c: Dictionary = _teljes(sor[i + 1][1])
	var d: Dictionary = _teljes(sor[mini(i + 2, sor.size() - 1)][1])
	var ta: float = sor[maxi(i - 1, 0)][0]
	var tb: float = sor[i][0]
	var tc: float = sor[i + 1][0]
	var td: float = sor[mini(i + 2, sor.size() - 1)][0]
	var h := tc - tb
	var u := clampf((t - tb) / h, 0.0, 1.0)
	var ki := {}
	for k in ALAP:
		var pb: float = b[k]
		var pc: float = c[k]
		# lendület csak ott, ahol a mozgás ugyanabba az irányba megy tovább: így nem lendül túl
		var m1: float = 0.0 if (pc - pb) * (pb - float(a[k])) <= 0.0 else (pc - float(a[k])) / maxf(tc - ta, 0.01) * h
		var m2: float = 0.0 if (pc - pb) * (float(d[k]) - pc) <= 0.0 else (float(d[k]) - pb) / maxf(td - tb, 0.01) * h
		var hatar := absf(pc - pb) * 2.5
		m1 = clampf(m1, -hatar, hatar)
		m2 = clampf(m2, -hatar, hatar)
		var u2 := u * u
		var u3 := u2 * u
		ki[k] = (2 * u3 - 3 * u2 + 1) * pb + (u3 - 2 * u2 + u) * m1 + (-2 * u3 + 3 * u2) * pc + (u3 - u2) * m2
	return ki

# Bluem évek alatt: 0 = tízéves, 1 = huszonhat. A méretek folyamatosan nőnek, a ruha és a haj lépcsőben vált.
const FELNOTT := {"torzs": 21.5, "nyak": 4.4, "fej": 5.4, "comb": 19.5, "lab": 18.5, "lf": 7.6, "kar": 12.6, "alk": 11.4, "kez": 4.4,
	"wt": [10.4, 8.4, 9.4], "wc": [9.0, 6.4], "wl": [6.2, 4.2], "wk": [4.6, 3.6]}
const KOROK := [
	[0.3, {}],
	[0.62, {"szoknya": 0.0, "ruha": ["6e1a2c", "9c2438", "c23446"], "harisnya": ["222a3e", "2e3a54", "3e4c6a"]}],
	[0.9, {"szoknya": 0.0, "ruha": ["4a4e62", "7c8094", "b2b2bc"], "harisnya": ["4a4e62", "7c8094", "b2b2bc"], "cipo": ["9a644c", "daa07c", "e8b896"]}],
	[9.0, {"szoknya": 0.0, "ruha": ["1e2224", "383f40", "5b6764"], "harisnya": ["1e1520", "2e1f2c", "45303e"], "cipo": ["9a644c", "daa07c", "e8b896"]}]]
# a haja, ahogy Virág felsorolta (2026-12-26): [eddig az életkorig, árnyalatok]; a teljes sor a CLAUDE.md-ben
const HAJAK := [
	[12.0, ["8c7a52", "b8a172", "d8c596"]],      # szőke
	[17.0, ["6e5c3c", "8c7a52", "b8a172"]],      # szőkésbarna
	[17.6, ["92542e", "c2783e", "e0a060"]],      # vörösesszőke színezőbalzsam
	[18.2, ["2e1e16", "4a2e1e", "5e4038"]],      # a csúnyább barna
	[19.0, ["8c7a52", "b8a172", "d8c596"]],      # vissza szőkére, talán
	[20.0, ["6a1a26", "a8202e", "e0303c"]],      # zászlóvörös
	[20.6, ["3a1c1c", "5a2622", "783326"]],      # barnásvörös
	[22.0, ["2c241e", "43362a", "5a4938"]],      # barna
	[26.0, ["8c7a52", "b8a172", "d8c596"]],      # szőke
	[99.0, ["3a1c1c", "783326", "92442e"]]]      # barnásvörös
static func bluem(kor: float) -> Dictionary:
	var k: Dictionary = BLUEM.duplicate()
	k["copfh"] = lerpf(8.0, 15.0, kor)
	for n in FELNOTT:
		if FELNOTT[n] is Array:
			var l := []
			for i in FELNOTT[n].size():
				l.append(lerpf(BLUEM[n][i], FELNOTT[n][i], kor))
			k[n] = l
		else:
			k[n] = lerpf(BLUEM[n], FELNOTT[n], kor)
	for s in KOROK:
		if kor < s[0]:
			k.merge(s[1], true)
			break
	for h in HAJAK:
		if 10.0 + kor * 16.0 < h[0]:
			k["hajsz"] = h[1]
			break
	return k

# két póz között: Bluem ennyire tudja utánozni
static func kever(a: Dictionary, b: Dictionary, u: float) -> Dictionary:
	var k := {}
	for n in ALAP:
		k[n] = lerpf(a[n], b[n], u)
	return k

const ANYU := {"torzs": 23.0, "nyak": 4.6, "fej": 5.6, "comb": 21.0, "lab": 20.0, "lf": 8.0, "kar": 13.6, "alk": 12.4, "kez": 4.6,
	"wt": [12.0, 10.4, 11.4], "wc": [10.0, 7.0], "wl": [6.8, 5.0], "wk": [5.6, 4.4], "haj": "bob", "szoknya": 0.0, "ujj": 1.92,
	"bor": ["9a644c", "daa07c", "e8b896"], "ruha": ["26384a", "2e4452", "3e5a6a"], "harisnya": ["222a3e", "2e3a54", "3e4c6a"], "cipo": ["8e9c98", "d2d7cc", "fffbe6"], "hajsz": ["8c7a52", "b8a172", "d8c596"]}

const ALL := {"hd": 22.0}
const SZOLO := [
	[0.0, ALL], [2.0, ALL],
	[4.2, {"k1": 40.0, "a1": 78.0, "k2": 30.0, "a2": 70.0, "hd": 8.0}],
	[6.4, {"k1": 158.0, "a1": 188.0, "k2": 196.0, "a2": 172.0, "s1": 8.0, "s2": 8.0, "hd": -6.0}],
	[8.4, {"k1": 104.0, "a1": 98.0, "k2": -98.0, "a2": -92.0, "c2": -30.0, "l2": -32.0, "s2": -30.0, "t": -5.0}],
	[10.8, {"k1": 116.0, "a1": 108.0, "k2": -78.0, "a2": -86.0, "c2": -88.0, "l2": -94.0, "s2": -96.0, "t": 22.0, "s1": 6.0, "hd": -8.0}],
	[12.6, {"k1": 122.0, "a1": 114.0, "k2": -80.0, "a2": -90.0, "c2": -100.0, "l2": -104.0, "s2": -108.0, "t": 24.0, "s1": 5.0, "hd": -14.0}],
	[14.8, {"k1": 62.0, "a1": 58.0, "k2": -118.0, "a2": -112.0, "c2": -146.0, "l2": -150.0, "s2": -152.0, "t": 66.0, "s1": 88.0, "hd": 10.0}],
	[17.0, {"k1": 164.0, "a1": 196.0, "k2": -100.0, "a2": -94.0, "c2": -72.0, "l2": -138.0, "s2": -146.0, "t": -8.0, "s1": 6.0, "hd": -12.0}],
	[18.6, {"k1": 70.0, "a1": 112.0, "k2": -84.0, "a2": -76.0, "c1": 34.0, "l1": -28.0, "c2": -14.0, "l2": -52.0, "s2": 40.0, "t": 4.0}],
	[19.5, {"k1": 62.0, "a1": 104.0, "k2": 52.0, "a2": 96.0, "c1": 0.0, "s1": 5.0, "c2": 76.0, "l2": -36.0, "s2": -14.0}],
	[22.3, {"k1": 64.0, "a1": 106.0, "k2": 54.0, "a2": 98.0, "c1": 0.0, "s1": 5.0, "c2": 78.0, "l2": -38.0, "s2": -16.0, "f": 1080.0}],
	[23.6, {"k1": 128.0, "a1": 124.0, "k2": -62.0, "a2": -56.0, "c1": 56.0, "l1": -6.0, "c2": -44.0, "l2": -52.0, "s2": -10.0, "t": 8.0, "f": 1080.0, "hd": -10.0}],
	[25.2, {"k1": 30.0, "a1": 50.0, "k2": -30.0, "a2": -10.0, "c1": 16.0, "l1": -18.0, "c2": -20.0, "l2": -40.0, "s2": 30.0, "t": 6.0, "f": 1260.0, "x": -34.0, "r": 0.6}],
	[26.3, {"k1": 50.0, "a1": 60.0, "k2": -60.0, "a2": -50.0, "c1": 38.0, "l1": -34.0, "c2": -10.0, "l2": -46.0, "s2": 40.0, "t": 14.0, "f": 1440.0, "x": -40.0, "r": 1.0}],
	[27.0, {"k1": 122.0, "a1": 114.0, "k2": -102.0, "a2": -96.0, "c1": 92.0, "l1": 88.0, "s1": 86.0, "c2": -88.0, "l2": -94.0, "s2": -98.0, "t": -4.0, "f": 1440.0, "x": 4.0, "e": 25.0, "r": 1.0, "hd": -8.0}],
	[27.7, {"k1": 96.0, "a1": 90.0, "k2": -84.0, "a2": -76.0, "c1": 26.0, "l1": -24.0, "c2": -52.0, "l2": -70.0, "s2": -80.0, "t": 10.0, "f": 1440.0, "x": 36.0, "r": 0.4}],
	[29.4, {"k1": 116.0, "a1": 106.0, "k2": -80.0, "a2": -88.0, "c2": -92.0, "l2": -98.0, "s2": -100.0, "t": 20.0, "s1": 6.0, "f": 1440.0, "x": 34.0, "hd": -10.0}],
	[33.2, {"k1": 140.0, "a1": 150.0, "k2": -80.0, "a2": -88.0, "c2": -92.0, "l2": -100.0, "s2": -104.0, "t": 18.0, "s1": 6.0, "f": 1800.0, "x": 34.0, "hd": -14.0}],
	[35.4, {"k1": 40.0, "a1": 24.0, "k2": 10.0, "a2": 26.0, "c1": 86.0, "l1": -4.0, "c2": 2.0, "l2": -91.0, "s2": -92.0, "t": 30.0, "f": 1800.0, "x": 40.0, "hd": 34.0}],
	[37.4, {"k1": 32.0, "a1": 12.0, "k2": 16.0, "a2": 20.0, "c1": 88.0, "l1": -4.0, "c2": 4.0, "l2": -91.0, "s2": -92.0, "t": 46.0, "f": 1800.0, "x": 40.0, "hd": 44.0}],
	[39.4, {"k1": 34.0, "a1": 142.0, "k2": 0.0, "a2": 14.0, "c1": 86.0, "l1": -4.0, "c2": 2.0, "l2": -91.0, "s2": -92.0, "t": 6.0, "f": 1800.0, "x": 40.0, "hd": 6.0}],
	[41.6, {"k1": 124.0, "a1": 164.0, "k2": -34.0, "a2": -24.0, "c1": 86.0, "l1": -4.0, "c2": 2.0, "l2": -91.0, "s2": -92.0, "t": -8.0, "f": 1800.0, "x": 40.0, "hd": -14.0}],
	[43.4, {"k1": 166.0, "a1": 170.0, "k2": -52.0, "a2": -42.0, "c1": 86.0, "l1": -4.0, "c2": 2.0, "l2": -91.0, "s2": -92.0, "t": -14.0, "f": 1800.0, "x": 40.0, "hd": -22.0}],
	[50.0, {"k1": 166.0, "a1": 170.0, "k2": -52.0, "a2": -42.0, "c1": 86.0, "l1": -4.0, "c2": 2.0, "l2": -91.0, "s2": -92.0, "t": -14.0, "f": 1800.0, "x": 40.0, "hd": -22.0}],
]
