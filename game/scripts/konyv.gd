extends Jelenet
# Gudrun Flibs: Mentális test. Két jelenet között Bluem beleolvas (Virág, 2026-12-29): ferdén fekvő könyv, egy lapozás, és megy tovább a nap.
# A végén üres lapok vannak: oda Bluem magától írja be, kézzel, amit a családjáról tud, és képeket ragaszt mellé (Virág, 2026-12-29). Amit korábban írt, vissza lehet lapozni;
# a képekre kattintva közelről látszanak. Szövegek: hk_*, a betűk: kezuras.gd, a képek: tools/konyv_kepek.py.
# A könyv komolyan veszi magát, a játék nem fűz hozzá semmit; van benne, ami jelenetekre illik, és van, ami félrevisz. A lapok szövegestül: tools/konyv.py.
# Bármelyik bekezdésbe bele lehet nagyítani (kattintás, vagy föl-le), és a szövege a szokásos dobozban olvasható (Virág, 2026-12-30).

const DOL := -0.0454      # ennyit emelkedik a sor képpontonként (tools/konyv.py: -2,6 fok)
const KOZEP := Vector2(480, 266)
const CERUZA := Color("5a524c")
var hanyadik := 1
var _kep: Array = []
var _lapok: Array = []
var _ny := 2              # ennyi oldalpár nyomtatott
var _latta := {}
var _olv := -1            # hányadik bekezdésbe nagyít bele
var _betuk := 0.0
var _doboz: Node2D
var _old := 0             # hányadik nyitott oldalpár: előbb a nyomtatottak, utána a kézzel írtak
var _elozo := 0           # ahonnan lapoz
var _f := 1.0             # 0–1: hol jár a forduló lap
var _nagy := -1           # a közelről nézett kép
var _t := 0.0
var _zar := false
var _r: Rajz

func _ready() -> void:
	super._ready()
	_lapok = ["%da" % hanyadik, "%db" % hanyadik]
	if hanyadik == 1:      # először a védőborító fülénél nyílik ki, szemben a régi gazda ceruzás sora
		_lapok.push_front("0")
	_ny = _lapok.size()
	for b in _lapok:
		_kep.append(load("res://art/kozben/konyv_%s_%s.png" % [b, "en" if Beall.nyelv == "en" else "hu"]))
	for i in hanyadik:
		_kep.append(load("res://art/kozben/konyv_ures%d.png" % (i + 1)))
		_iras_be(i + 1)
	Beall.hatterhang("varo", -9.0)      # a könyvben másik szoba szól (tools/varo.py)
	Beall.hang("nesz_papir", -16.0, 0.85)
	_r = Rajz.uj(self, 0, _lap)
	_r.scale = Vector2(0.5, 0.5)      # az egész jelenet egy finomabb, közös rácson: apró betű, egyetlen képpontméret
	_r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bemenet = _bem
	await var_(1.6)
	if not _zar and _old == 0:
		sugo("sug_lapoz")

func _bem(e: InputEvent) -> bool:
	if e.is_echo():
		return false
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if _nagy < 0 and _f >= 1.0 and _old >= _ny:
			for q in KEZ[_old - _ny + 1]:
				if q[0] == "k" and _keret(q).has_point(e.position * 2.0) and _latszik(_old - _ny + 1, q):
					_nagy = q[1]
					Beall.hang("nesz_papir", -20.0, 1.3)
					return true
		if _olv >= 0:
			_becsuk()
			return true
		var hol := _mi_van(e.position * 2.0)
		if hol >= 0:
			_belenagyit(hol)
			return true
		if _nagy < 0 and e.position.x < 90.0 and _old > 0:
			_vissza()
			return true
		_tovabb()
		return true
	if e.is_action_pressed("le") or e.is_action_pressed("fel"):      # bekezdésről bekezdésre
		var n := _reszek().size()
		if n > 0 and _f >= 1.0:
			_belenagyit(posmod(_olv + 1 if e.is_action_pressed("le") else (_olv if _olv >= 0 else n) - 1, n))
		return true
	if _olv >= 0 and (e.is_action_pressed("ok") or e.is_action_pressed("jobbra") or e.is_action_pressed("balra")):
		_becsuk()
		return true
	if e.is_action_pressed("ok") or e.is_action_pressed("jobbra"):
		_tovabb()
		return true
	if e.is_action_pressed("balra") and _old > 0 and _nagy < 0:
		_vissza()
		return true
	return false

func magatol() -> bool:
	if _olv >= 0:
		_becsuk()
	else:
		_tovabb()
	return true

# --- belenagyítás (Virág, 2026-12-30): a lap kétszeresére nő a bekezdés körül, és a szövege a szokásos dobozban olvasható ---
func _reszek() -> Array:
	return KonyvAdat.R.get("%s_%s" % [_lapok[_old], "en" if Beall.nyelv == "en" else "hu"], []) if _old < _ny else []

func _mi_van(p: Vector2) -> int:
	if _f < 1.0 or _nagy >= 0:
		return -1
	var d := p - KOZEP
	var x := d.x + d.y * DOL
	var y := d.y - x * DOL
	var n := 0
	for q in _reszek():
		if Rect2(q[1], q[2], q[3] - q[1], q[4] - q[2]).has_point(Vector2(x, y)):
			return n
		n += 1
	return -1

func _belenagyit(n: int) -> void:
	_olv = n
	_betuk = 0.0
	Beall.hang("nesz_papir", -22.0, 1.4)
	var k: String = _reszek()[n][0]
	var mas := k + "x"      # másodszorra egy-egy bekezdés mást ír (Virág, 2026-12-30: „elhet sokkal szürreálisabb”)
	_tartalom(mas if _latta.has(k) and Sz.T.has(mas) else k)
	_latta[k] = true
	if _doboz == null:
		_doboz = Node2D.new()
		_doboz.z_index = 5
		add_child(_doboz)
		_doboz.draw.connect(_doboz_rajz)
	Buborek.mer(_doboz, Vector2(240, 120))

func _becsuk() -> void:
	_olv = -1
	_doboz.queue_redraw()
	Beall.hang("nesz_papir", -24.0, 1.2)

var _sorok := PackedStringArray()
var _fo := 0      # ennyi sor a kiemelt cím
func _tartalom(k: String) -> void:
	var r := Beall.t(k).split("|")
	_sorok.clear()
	_fo = 0
	if k.begins_with("kv_k"):      # tartalomjegyzék: cím és oldalszám
		for i in range(0, r.size(), 2):
			_sorok.append("%s, %s." % [r[i], r[i + 1]])
	elif k == "kv_n1":
		_sorok.append(r[0])
		_sorok.append(Beall.t("kv_n2"))
	else:
		var elso := r.size() > 1 and k != "kv_h0"
		for i in r.size():
			for s in Panelbetu.tord(r[i], 400):
				_sorok.append(s)
			if i == 0 and elso:
				_fo = _sorok.size()
	for i in _sorok.size():
		_sorok[i] = _sorok[i].replace("’", "'")

func _doboz_rajz() -> void:
	if _olv < 0:
		return
	var w := 0
	for s in _sorok:
		w = maxi(w, Panelbetu.szeles(s))
	var m := Vector2(w + 28, 17 + _sorok.size() * Panelbetu.SOR)
	var h := Vector2(roundf((480.0 - m.x) / 2.0), 246.0 - m.y)
	Buborek.lap(_doboz, Rect2(h, m), NAN, 1.0, _t)
	var maradt := int(_betuk)
	for i in _sorok.size():
		if maradt <= 0:
			break
		Panelbetu.rajzol(_doboz, _sorok[i], h + Vector2(14, 9 + i * Panelbetu.SOR), Color("f0b49a") if i < _fo else Color("fff1d8"), maradt)
		maradt -= _sorok[i].length()

# a kinagyított lap: minden képpontja kétszeres, vagyis a jelenet saját képpontja; a bekezdés a doboz fölött, középen
func _nagyit(r: Rajz) -> void:
	var q: Array = _reszek()[_olv]
	var bf := _lapon(q[1], q[2])
	var ja := _lapon(q[3], q[4])
	var hely := 492.0 - (17 + _sorok.size() * Panelbetu.SOR) * 2.0      # ennyi marad a doboz fölött
	var kz := Vector2((bf.x + ja.x) / 2.0, minf((bf.y + ja.y) / 2.0, minf(bf.y, ja.y) + hely / 4.0 - 14.0))
	var o := (Vector2(480.0, hely / 2.0) - kz * 2.0).round()
	r.draw_set_transform(o, 0.0, Vector2(2, 2))
	r.draw_texture(_kep[_old], Vector2.ZERO)
	_oldal(r, _old, true)
	_oldal(r, _old, false)
	r.draw_set_transform(Vector2.ZERO)

func _vissza() -> void:
	if _zar or _f < 1.0:
		return
	_elozo = _old
	_old -= 1
	_f = 0.0
	Beall.hang("nesz_papir", -16.0, 1.0)

func _tovabb() -> void:
	if _zar or _t < 0.7 or _f < 1.0:
		return
	if _nagy >= 0:
		_nagy = -1
		return
	if _old < _kep.size() - 1:
		_elozo = _old
		_old += 1
		_f = 0.0
		Beall.hang("nesz_papir", -15.0, 1.1)
		return
	var ir: Dictionary = _iras[hanyadik]
	if ir.n < ir.p.size():      # még ír: előbb befejezi
		ir.gyors = true
		return
	_zar = true
	sugo("")
	Beall.hang("dobban", -20.0, 1.6)      # becsukja
	vege.emit(null)

# --- a kézírás ---
# ["t", szöveg, x, y, szélesség], ["k", kép, x, y]; a gerinctől és a lap közepétől mérve
const KEZ := {
	1: [["t", "hk_1a", -340, -168, 300], ["k", 0, -330, -30], ["t", "hk_1k", -186, 0, 150], ["k", 1, 44, -186], ["t", "hk_1r", 166, -130, 170], ["t", "hk_1b", 40, 2, 300]],
	2: [["t", "hk_2a", -340, -168, 300], ["k", 2, -300, -40], ["t", "hk_2k", -310, 88, 220], ["k", 3, 96, -190], ["t", "hk_2r", 60, -42, 280], ["t", "hk_2b", 40, 24, 300]],
	3: [["t", "hk_3a", -340, -168, 300], ["k", 4, -330, -12], ["t", "hk_3k", -204, 40, 160], ["k", 5, 44, -186], ["t", "hk_3r", 200, -140, 130], ["t", "hk_3b", 40, -46, 300], ["k", 6, 180, 86], ["t", "hk_3c", 86, 140, 90]]}
const KEPEK := preload("res://art/kozben/konyv_kep.png")
const KMERET := [Vector2(130, 104), Vector2(104, 148), Vector2(136, 96), Vector2(160, 122), Vector2(110, 148), Vector2(142, 102), Vector2(124, 76)]
const TOLL := Color("26406a")
var _iras := {}

func _keret(q: Array) -> Rect2:
	return Rect2(_lapon(q[2], q[3]), KMERET[q[1]])

func _latszik(o: int, q: Array) -> bool:
	return q[1] != 6 or Beall.allat

func _iras_be(o: int) -> void:
	var p := PackedVector2Array()
	var g := RandomNumberGenerator.new()
	g.seed = 40 + o
	var sorv := []      # hányadik pontnál kezdődik új sor
	for q in KEZ[o]:
		if q[0] != "t" or (q[1] == "hk_3c" and not Beall.allat):
			continue
		var y: float = q[3]
		for s in Kezuras.tord(Beall.t(q[1]), q[4]):
			var x: float = q[2] + g.randf_range(0.0, 5.0)      # nem egy vonalban kezdi a sorokat
			var len := 0.0
			sorv.append(p.size())
			for ch in s:
				if ch == " " or not Kezuras.B.has(ch):
					x += 5.0 + g.randf_range(0.0, 1.6)
					len = clampf(len + g.randf_range(-0.7, 0.7), -1.4, 1.4)
					continue
				var b: Array = Kezuras.B[ch]
				for i in range(1, b.size(), 2):
					p.append(_lapon(x + b[i], y + b[i + 1] + roundf(len)))
				x += b[0] + 1.0
			y += 21.0
		y += 21.0
	var kep := Image.create(960, 540, false, Image.FORMAT_RGBA8)
	var ir := {"p": p, "n": 0, "kesz": 0.0, "kep": kep, "tex": ImageTexture.create_from_image(kep), "gyors": false, "sor": sorv}
	_iras[o] = ir
	if o < hanyadik:      # régebbi bejegyzés: már rajta van
		_irj(ir, p.size())

func _irj(ir: Dictionary, meddig: int) -> void:
	var n: int = ir.n
	while n < mini(meddig, ir.p.size()):
		var v: Vector2 = ir.p[n]
		ir.kep.set_pixel(int(v.x), int(v.y), TOLL if (n * 7) % 11 else TOLL.lightened(0.2))
		if n in ir.sor:
			Beall.hang("nesz_papir", -34.0, 1.7)
		n += 1
	if n != ir.n:
		ir.n = n
		ir.tex.update(ir.kep)

func _kezzel(r: Rajz, o: int, bal: bool) -> void:
	var ir: Dictionary = _iras[o]
	for q in KEZ[o]:
		if q[0] == "k" and (q[2] < 0) == bal and _latszik(o, q):
			var h := _lapon(q[2], q[3])
			r.p(h.x + 3, h.y + 4, KMERET[q[1]].x, KMERET[q[1]].y, Color(0.25, 0.16, 0.1, 0.22))
			r.draw_texture_rect_region(KEPEK, Rect2(h, KMERET[q[1]]), Rect2(Vector2(q[1] * 160, 0), KMERET[q[1]]))
	var resz := Rect2(0, 0, 480, 540) if bal else Rect2(480, 0, 480, 540)
	r.draw_texture_rect_region(ir.tex, resz, resz)

# a lap síkjának pontja a ferde könyvön; innentől minden 960x540-es rácson van (_r fele akkora)
static func _lapon(x: float, y: float) -> Vector2:
	return KOZEP + Vector2(roundf(x - y * DOL), roundf(y + x * DOL))

# két ismeretlen a margón levelez: az egyik ceruzával, a másik lila tintával; elöl a régi gazda sora, meg valakié, aki utána jött
const JEGY := {
	"0": [[false, "kv_n1", 84, -140, "5a524c"], [false, "kv_n2", 150, -104, "6a4a86"]],
	"1b": [[false, "kv_l1", 140, 44, "5a524c"]], "2a": [[false, "kv_l2", 120, 188, "6a4a86"]], "2b": [[false, "kv_l3", 140, 36, "5a524c"]],
	"3a": [[false, "kv_l4", 70, 184, "6a4a86"]], "3b": [[false, "kv_l5", 206, 36, "5a524c"]]}
func _jegy(r: Rajz, nev: String, bal: bool) -> void:
	for q in JEGY.get(nev, []):
		if q[0] != bal:
			continue
		var y: float = q[3]
		for s in Beall.t(q[1]).split("|"):
			var x: float = q[2]
			for ch in s:
				if ch == " " or not Kezuras.B.has(ch):
					x += 5.0
					continue
				var b: Array = Kezuras.B[ch]
				for i in range(1, b.size(), 2):
					var v := _lapon(x + b[i], y + b[i + 1])
					r.p(v.x, v.y, 1, 1, Color(Color(q[4]), 0.9))
				x += b[0] + 1.0
			y += 20.0

func _oldal(r: Rajz, melyik: int, bal: bool) -> void:
	if melyik >= _ny:
		_kezzel(r, melyik - _ny + 1, bal)
	else:
		_jegy(r, _lapok[melyik], bal)

func _lap(r: Rajz) -> void:
	_t += r.dt
	_f = move_toward(_f, 1.0, r.dt / 0.55)
	if _old == _kep.size() - 1 and _f >= 1.0:
		var ir: Dictionary = _iras[hanyadik]
		ir.kesz += r.dt * (2600.0 if ir.gyors else 420.0)
		_irj(ir, int(ir.kesz))
	r.p(0, 0, 960, 540, Color("2a1c1a"))
	for i in 5:      # ugyanaz az asztal, mint a képeslapnál
		r.p(0, 17 + i * 116, 960, 1, Color("1c1214"))
		r.p(0, 18 + i * 116, 960, 1, Color("38261f"))
		r.p((i * 346 + 80) % 880, 60 + i * 116, 120, 1, Color("241817"))
		r.p((i * 194 + 420) % 800, 92 + i * 116, 180, 1, Color("241817"))
	r.draw_texture(_kep[0], Vector2(9, 11), Color(0.03, 0.01, 0.03, 0.5))
	var g := KOZEP.x
	if _f >= 1.0:
		if _olv >= 0:
			_betuk += r.dt * 95.0
			_nagyit(r)
			_doboz.queue_redraw()
			return
		r.draw_texture(_kep[_old], Vector2.ZERO)
		_oldal(r, _old, true)
		_oldal(r, _old, false)
		var ra := _mi_van(get_global_mouse_position() * 2.0)
		if ra >= 0:      # vékony ceruzavonal a bekezdés mellett, amire az egér mutat
			var q: Array = _reszek()[ra]
			for y in range(q[2], q[4]):
				var v := _lapon(q[1] - 3.0, y)
				r.p(v.x, v.y, 1, 1, CERUZA)
		if _nagy >= 0:      # egy kép közelről: háromszoros, egész számú nagyítás
			r.p(0, 0, 960, 540, Color(0.06, 0.03, 0.04, 0.72))
			var m: Vector2 = KMERET[_nagy] * 3.0
			r.draw_texture_rect_region(KEPEK, Rect2((Vector2(480, 270) - m / 2.0).round(), m), Rect2(Vector2(_nagy * 160, 0), KMERET[_nagy]))
		return
	# lapozás közben: az egyik felén még a régi, a másikon már az új, közöttük a forduló lap; visszafelé fordítva
	var elore := _old > _elozo
	var bal_ := _elozo if elore else _old
	var jobb_ := _old if elore else _elozo
	r.draw_texture_rect_region(_kep[bal_], Rect2(0, 0, g, 540), Rect2(0, 0, g, 540))
	r.draw_texture_rect_region(_kep[jobb_], Rect2(g, 0, 960 - g, 540), Rect2(g, 0, 960 - g, 540))
	_oldal(r, bal_, true)
	_oldal(r, jobb_, false)
	var u := smoothstep(0.0, 1.0, _f if elore else 1.0 - _f)
	var w := int(376.0 * absf(cos(u * PI)))
	var ir := 1.0 if u < 0.5 else -1.0
	for i in w:
		var x := i * ir
		var emel := sin(u * PI) * 30.0 * sin(float(i) / maxf(1.0, w) * PI * 0.6)
		var h := _lapon(x, -216)
		var hon := roundf(float(i) / w * 375.0) * ir      # a lap saját nyomata, összenyomva: előbb a régi jobb oldal, a túlfelén az új bal
		var feny := clampf(float(i) / 376.0 + 0.25, 0.0, 1.0)
		r.draw_texture_rect_region(_kep[bal_ if ir > 0.0 else jobb_], Rect2(g + x, h.y - emel, 1, 430), Rect2(g + hon, _lapon(hon, -216).y, 1, 430), Color(0.88, 0.86, 0.83).lerp(Color.WHITE, feny))
	if w > 0:
		r.p(g + w * ir, _lapon(w * ir, -216).y - sin(u * PI) * 28.5, 1, 430, Color("bca677"))
