extends Jelenet
# Gudrun Flibs: Mentális test. Két jelenet között Bluem beleolvas (Virág, 2026-12-29): ferdén fekvő könyv, egy lapozás, és megy tovább a nap.
# A könyv komolyan veszi magát, a játék nem fűz hozzá semmit. A lapok: tools/konyv.py; a betűk egyenként lépnek a lap dőlését követve.

const DOL := -0.0454      # ennyit emelkedik a sor képpontonként (tools/konyv.py: -2,6 fok)
const KOZEP := Vector2(480, 266)
const LAPSZAM := [40, 96, 170]
const TINTA := Color("34291f")
const PIROS := Color("b43a2c")
var hanyadik := 1
var _kep: Array = []
var _old := 0             # 0: az első két oldal, 1: lapozott
var _f := 0.0             # 0–1: hol jár a forduló lap
var _t := 0.0
var _zar := false
var _r: Rajz

func _ready() -> void:
	super._ready()
	for b in ["a", "b"]:
		_kep.append(load("res://art/kozben/konyv_%d%s.png" % [hanyadik, b]))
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
	if e.is_action_pressed("ok") or e.is_action_pressed("jobbra") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		_tovabb()
		return true
	if e.is_action_pressed("balra") and _old == 1 and _f >= 1.0:      # vissza is lapozhat
		_old = 0
		Beall.hang("nesz_papir", -16.0, 1.0)
		return true
	return false

func magatol() -> bool:
	_tovabb()
	return true

func _tovabb() -> void:
	if _zar or _t < 0.7 or (_f > 0.0 and _f < 1.0):
		return
	if _old == 0:
		_old = 1
		Beall.hang("nesz_papir", -15.0, 1.1)
		return
	_zar = true
	sugo("")
	Beall.hang("dobban", -20.0, 1.6)      # becsukja
	vege.emit(null)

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
	_f = move_toward(_f, float(_old), r.dt / 0.55)
	r.p(0, 0, 960, 540, Color("2a1c1a"))
	for i in 5:      # ugyanaz az asztal, mint a képeslapnál
		r.p(0, 17 + i * 116, 960, 1, Color("1c1214"))
		r.p(0, 18 + i * 116, 960, 1, Color("38261f"))
		r.p((i * 346 + 80) % 880, 60 + i * 116, 120, 1, Color("241817"))
		r.p((i * 194 + 420) % 800, 92 + i * 116, 180, 1, Color("241817"))
	r.draw_texture(_kep[0], Vector2(9, 11), Color(0.03, 0.01, 0.03, 0.5))
	var g := KOZEP.x
	if _f <= 0.0 or _f >= 1.0:
		r.draw_texture(_kep[_old], Vector2.ZERO)
		_oldal(r, _old, true)
		_oldal(r, _old, false)
		return
	# lapozás közben: bal oldalt még a régi, jobb oldalt már az új, közöttük a forduló lap
	r.draw_texture_rect_region(_kep[0], Rect2(0, 0, g, 540), Rect2(0, 0, g, 540))
	r.draw_texture_rect_region(_kep[1], Rect2(g, 0, 960 - g, 540), Rect2(g, 0, 960 - g, 540))
	_oldal(r, 0, true)
	_oldal(r, 1, false)
	var u := smoothstep(0.0, 1.0, _f)
	var w := int(376.0 * absf(cos(u * PI)))
	var ir := 1.0 if u < 0.5 else -1.0
	for i in w:
		var x := i * ir
		var emel := sin(u * PI) * 30.0 * sin(float(i) / maxf(1.0, w) * PI * 0.6)
		var h := _lapon(x, -216)
		r.p(g + x, h.y - emel, 1, 430, Color("d2c096").lerp(Color("efe2be"), clampf(float(i) / 376.0 + 0.25, 0.0, 1.0)))
	if w > 0:
		r.p(g + w * ir, _lapon(w * ir, -216).y - sin(u * PI) * 28.5, 1, 430, Color("bca677"))
