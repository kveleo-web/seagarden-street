extends Jelenet
# Gudrun Flibs: Mentális test. Két jelenet között Bluem beleolvas (Virág, 2026-12-29): ferdén fekvő könyv, egy lapozás, és megy tovább a nap.
# A végén üres lapok vannak: oda Bluem magától írja be, kézzel, amit a családjáról tud, és képeket ragaszt mellé (Virág, 2026-12-29). Amit korábban írt, vissza lehet lapozni;
# a képekre kattintva közelről látszanak. Szövegek: hk_*, a betűk: kezuras.gd, a képek: tools/konyv_kepek.py.
# A könyv komolyan veszi magát, a játék nem fűz hozzá semmit. A lapok: tools/konyv.py; a betűk egyenként lépnek a lap dőlését követve.

const DOL := -0.0454      # ennyit emelkedik a sor képpontonként (tools/konyv.py: -2,6 fok)
const KOZEP := Vector2(480, 266)
const LAPSZAM := [40, 96, 170]
const TINTA := Color("34291f")
const PIROS := Color("b43a2c")
var hanyadik := 1
var _kep: Array = []
var _old := 0             # hányadik nyitott oldalpár: 0, 1 nyomtatott, utána a kézzel írtak
var _elozo := 0           # ahonnan lapoz
var _f := 1.0             # 0–1: hol jár a forduló lap
var _nagy := -1           # a közelről nézett kép
var _t := 0.0
var _zar := false
var _r: Rajz

func _ready() -> void:
	super._ready()
	for b in ["a", "b"]:
		_kep.append(load("res://art/kozben/konyv_%d%s.png" % [hanyadik, b]))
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
		if _nagy < 0 and _f >= 1.0 and _old >= 2:
			for q in KEZ[_old - 1]:
				if q[0] == "k" and _keret(q).has_point(e.position * 2.0) and _latszik(_old - 1, q):
					_nagy = q[1]
					Beall.hang("nesz_papir", -20.0, 1.3)
					return true
		if _nagy < 0 and e.position.x < 90.0 and _old > 0:
			_vissza()
			return true
		_tovabb()
		return true
	if e.is_action_pressed("ok") or e.is_action_pressed("jobbra"):
		_tovabb()
		return true
	if e.is_action_pressed("balra") and _old > 0 and _nagy < 0:
		_vissza()
		return true
	return false

func magatol() -> bool:
	_tovabb()
	return true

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

func _sor(r: Rajz, s: String, x: float, y: float, c: Color) -> void:
	for ch in s:
		if ch != " ":
			Iras.rajzol(r, ch, _lapon(x, y), c)
			x += Iras.szeles(ch + "|") - Iras.szeles("|")
		else:
			x += 5

# svájci rend: a számok a keskeny hasábban, a szöveg balra zárva a szélesben, minden sor ugyanazon a 14-es alapvonalrácson
const SZAM := 36.0        # a hasábok kezdete a gerinctől, jobb oldalon; bal oldalon -340
const TORZS := 104.0
func _hasab(r: Rajz, k: String, x: float) -> void:
	var q := Beall.t(k).split("|")
	var y := -136
	for i in range(0, q.size(), 2):
		_sor(r, q[i], x + SZAM, y, PIROS)
		for s in Betuk.tord(q[i + 1], 236):
			_sor(r, s, x + TORZS, y, TINTA)
			y += 14
		y += 14

# a váró pecsétje, és két ismeretlen, aki a margón levelez: az egyik ceruzával, a másik lila tintával
const JEGY := {
	"1a": [[false, "kv_p1", 212, 158, "5a5f9c"]], "1b": [[true, "kv_l1", -340, 60, "77706a"]],
	"2a": [[false, "kv_l2", 104, 126, "6a4a86"]], "2b": [[true, "kv_l3", -272, 96, "77706a"]],
	"3a": [[false, "kv_l4", 104, 132, "6a4a86"]], "3b": [[false, "kv_p1", 212, 158, "5a5f9c"], [true, "kv_l5", -272, 60, "77706a"]]}
func _jegy(r: Rajz, melyik: int, bal: bool) -> void:
	for q in JEGY["%d%s" % [hanyadik, "ab"[melyik]]]:
		if q[0] != bal:
			continue
		var y: int = q[3]
		for s in Beall.t(q[1]).split("|"):
			_sor(r, s, q[2] + (0 if q[1] != "kv_p1" else -Iras.szeles(s) / 2), y, Color(Color(q[4]), 0.85))
			y += 13

func _oldal(r: Rajz, melyik: int, bal: bool) -> void:
	if melyik >= 2:
		_kezzel(r, melyik - 1, bal)
		return
	var x := -376.0 if bal else 0.0
	var lap: int = LAPSZAM[hanyadik - 1] + melyik * 2 + (0 if bal else 1)
	_jegy(r, melyik, bal)
	_sor(r, "Flibs", x + SZAM, -198, TINTA)
	_sor(r, Beall.t("kv_fej"), x + TORZS, -198, TINTA)
	_sor(r, str(lap), x + SZAM, 192, TINTA)
	if melyik == 0 and bal:
		var c := Beall.t("kv_c%d" % hanyadik).split("|")
		_sor(r, c[0], x + SZAM, 130, PIROS)
		_sor(r, c[1], x + TORZS, 130, TINTA)
	elif melyik == 0:
		_hasab(r, "kv_%da" % hanyadik, x)
	elif bal:
		_hasab(r, "kv_%db" % hanyadik, x)
	else:
		_sor(r, Beall.t("kv_f%d" % hanyadik), x + TORZS, 104, TINTA)

func _lap(r: Rajz) -> void:
	_t += r.dt
	_f = move_toward(_f, 1.0, r.dt / 0.55)
	if _old == hanyadik + 1 and _f >= 1.0:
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
		r.draw_texture(_kep[_old], Vector2.ZERO)
		_oldal(r, _old, true)
		_oldal(r, _old, false)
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
		r.p(g + x, h.y - emel, 1, 430, Color("d2c096").lerp(Color("efe2be"), clampf(float(i) / 376.0 + 0.25, 0.0, 1.0)))
	if w > 0:
		r.p(g + w * ir, _lapon(w * ir, -216).y - sin(u * PI) * 28.5, 1, 430, Color("bca677"))
