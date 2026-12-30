extends Jelenet
# Berlin, a hotel üvegtetős átriuma (Virág saját története, 2026-12-28; docs/fejezetek/08-otletek-nemetorszag.md). Bluem huszonnégy, sötétbarna, frissen vágott frufruval.
# Tányérral jön le a mikulási svédasztaltól. A vendéggépen elolvas egy kiírást, aztán véletlenül egy kvízt a támogatott cég nyilvános honlapján.
# Senki nem szól érte, senki nem néz rá, minden megy tovább. Hogy mi változott, csak abból látszik, hogyan kér utána teát.

const TALP := 238.0
const PONTY := ["e08a2a", "ece6da", "c25e36", "e08a2a", "8a92a8"]
var bluem: AnimatedSprite2D
var _neni: Sprite2D
var _bacsi: AnimatedSprite2D
var _nagy: AnimatedSprite2D
var _t := 0.0
var _olvasta := false
var _kabatban := false
var _tanyer := 3             # hány falat van még rajta
var _tea := 0                # 0: nem kért, 1: gőzölög a pulton
var _teat := false
var _integet := 0.0          # a macska mancsa felgyorsul
var _szalag := 1.0
var _hal: Array = []
var _csali := Vector2(-1, -1)
var _csali_ido := 0.0
var _morzsa: Array = []
var _lampion: Texture2D = load("res://art/berlin/lampion.png")
var _leng := 0.0             # a lampionok
var _ajto := 0.0
var _galamb := 40.0
var _nyom: Array = []        # a galamb lábnyoma az üvegtetőn
var _suly: Node2D
var _lifte := 0.0
var _babak := 0.0

func _ready() -> void:
	super._ready()
	hatter(load("res://art/berlin/atrium.png"))
	hatter(load("res://art/berlin/atrium_elol.png"), 1, 4)
	Ablak.uj(self, [Rect2(1036, 146, 35, 40), Rect2(1076, 146, 31, 40)], [{"mi": "lufi", "ido": 23.0, "x": 1060.0}], -9, 9.0)
	for i in 5:
		_hal.append({"p": Vector2(randf_range(440, 560), randf_range(247, 257)), "v": 1.0 if i % 2 else -1.0, "s": randf_range(7, 13), "f": randf() * TAU, "c": Color(PONTY[i])})
	Rajz.uj(self, -9, _teto)
	Rajz.uj(self, -8, _hatul)
	Rajz.uj(self, 5, _lampionok)
	_neni = Sprite2D.new()
	_neni.texture = load("res://art/haz/berlini_neni_ul.png")
	_neni.hframes = 3
	_neni.offset = Vector2(0, -29)
	_neni.position = Vector2(254, TALP - 2)
	_neni.flip_h = true
	_neni.material = elfeny_anyag
	_neni.set_meta("mag", 46)
	add_child(_neni)
	_bacsi = figura("berlini_bacsi", 290, TALP - 2, true)
	Cselekves.ad(self, _bacsi, "berlini_bacsi_terkep")
	_nagy = figura("nagydarab", 640, TALP - 1, true)
	_nagy.visible = false
	bluem = figura("bluem_24", 52, 214)
	bluem.modulate.a = 0.0
	_hidon(bluem)
	_hidon(_nagy)
	Rajz.uj(self, 2, _kezben)
	fenyforras([[Vector2(560, 20), 900.0, Color(0.72, 0.82, 1.0, 0.55)], [Vector2(507, 130), 190.0, Color(1.0, 0.62, 0.36, 0.7)], [Vector2(746, 160), 120.0, Color(1.0, 0.88, 0.66, 0.4)], [Vector2(918, 165), 120.0, Color(1.0, 0.86, 0.74, 0.4)]])
	legkor({"feny": Vector2(500, 120), "sugar": Vector2(620, 220), "sotet": 0.3, "por": 0.35}, 1120.0)
	kamerat(1.0, 135.0, bluem, 1120)
	_suly = Node2D.new()
	_suly.set_meta("szorny", 0.0)
	add_child(_suly)
	szorny(_suly)
	Beall.hatterhang("kantin_moraj", -19.0)
	tergi("csepp", Vector2(498, 240), -9.0, 260.0, 0.8)
	tergi("zsongas", Vector2(746, 170), -13.0, 190.0, 1.3)
	lepett.connect(func(f):      # utána a saját lépteit hallja a legjobban
		if f == bluem and _olvasta:
			Beall.hang("lepes", -17.0, 0.92))
	_indul()
	_jarokelo()

# a híd íve: a talp magassága x szerint
func _hidon(f: AnimatedSprite2D) -> void:
	var p := PackedVector2Array([Vector2(0, TALP), Vector2(400, TALP)])
	for i in range(1, 17):
		p.append(Vector2(400 + i * 12, 238.0 - 22.0 * sin(PI * clampf((i * 12 - 4) / 188.0, 0, 1))))
	p.append(Vector2(604, TALP))
	p.append(Vector2(1120, TALP))
	utvonal(f, p)

func _indul() -> void:
	await var_(0.7)
	Beall.hang("ding", -12.0, 1.1)
	_lifte = 1.0
	await create_tween().tween_property(bluem, "modulate:a", 1.0, 0.5).finished
	await var_(0.3)
	_lifte = 0.0
	hely(196, 214, _idosek, true, true, Vector2(262, 178))
	hely(120, 156, _gep, false, true, Vector2(134, 160))
	targy(470, 530, _etet, Rect2(420, 214, 156, 50), Vector2(498, 206))
	targy(700, 792, _pult, Rect2(684, 160, 124, 54), Vector2(746, 172))
	hely(1040, 1120, _kijarat, true, false, Vector2(1072, 150))
	helyek[-1].fo = false
	diszlet(320, 356, _palma, Rect2(316, 160, 50, 54), Vector2(341, 176))
	diszlet(642, 684, _palma, Rect2(640, 160, 50, 56), Vector2(664, 180))
	diszlet(790, 812, func(): _integet = 4.0; Beall.hang("kattan", -20.0, 1.6), Rect2(790, 158, 22, 22), Vector2(800, 164))
	diszlet(850, 926, _kirakat, Rect2(840, 150, 90, 46), Vector2(886, 160))
	diszlet(380, 420, func(): _leng = 1.0; Beall.hang("nesz_papir", -16.0, 1.2), Rect2(376, 96, 264, 34), Vector2(400, 110))
	diszlet(204, 340, _csengo, Rect2(204, 168, 136, 28), Vector2(306, 172))
	iranyit(bluem, 46, 1090, 46)
	sugo("sug_seta")

func _process(dt: float) -> void:
	super._process(dt)
	_t += dt
	_integet = move_toward(_integet, 0.0, dt)
	_leng = move_toward(_leng, 0.0, dt * 0.25)
	_babak = move_toward(_babak, 0.0, dt * 0.5)
	_szalag += dt
	_csali_ido = move_toward(_csali_ido, 0.0, dt)
	_ajto += dt * (1.4 if bluem and bluem.position.x > 1000.0 else 0.25)
	if _neni:
		_neni.frame = 1 if fposmod(_t, 7.3) < 0.5 else 0
	for h in _hal:
		var cel := Vector2(-1, -1)
		if _csali_ido > 0.0:
			cel = _csali + Vector2(cos(h.f) * 11.0, sin(h.f) * 3.0)
			h.p = h.p.move_toward(cel, dt * 34.0)
			h.v = signf(_csali.x - h.p.x) if absf(_csali.x - h.p.x) > 3.0 else h.v
		else:
			h.p += Vector2(h.v * h.s, sin(_t * 0.7 + h.f) * 1.4) * dt
			if (h.p.x > 566.0 and h.v > 0.0) or (h.p.x < 430.0 and h.v < 0.0):
				h.v = -h.v
		h.p.y = clampf(h.p.y, 244.0, 258.0)

# --- az üvegtető: rajta ülepedik a hó, és néha végigsétál egy galamb ---
func _teto(r: Rajz) -> void:
	for i in 34:
		var e := fposmod(r.t * 0.12 + i * 0.137, 1.0)
		var x := fposmod(i * 71.0 + sin(r.t * 0.4 + i) * 5.0, 1120.0)
		r.p(x, 2.0 + (i * 17) % 40, 2 if e > 0.4 else 1, 1, Color(0.96, 0.98, 1.0, sin(e * PI)))
	_galamb += r.dt
	if _galamb > 46.0:
		_galamb = 0.0
		_nyom.clear()
	var gx := 1000.0 - _galamb * 26.0
	if gx > -20.0:
		var lep := int(_galamb * 5.0) % 2
		if _nyom.is_empty() or absf(_nyom[-1].x - gx) > 6.0:
			_nyom.append(Vector2(gx, 26 + _nyom.size() % 2 * 2))
		r.p(gx - 4, 22, 9, 4, Color("6a7696"))
		r.p(gx + 4, 21, 4, 3, Color("5a6684"))
		r.p(gx - 6 - lep, 19, 3, 3, Color("5a6684"))
		r.p(gx - 2, 26, 1, 2 - lep, Color("4a5678"))
		r.p(gx + 1, 26, 1, 1 + lep, Color("4a5678"))
	for n in _nyom:
		r.p(n.x, n.y, 2, 1, Color(0.42, 0.5, 0.66, 0.5 * clampf(1.4 - (n.x - gx) / 420.0, 0, 1)))

func _hatul(r: Rajz) -> void:
	if _lifte > 0.0:      # nyitva a lift
		r.p(24, 146, 56, 52, Color("dcc8a0"))
		r.p(24, 146, 56, 3, Color("fff0c8"))
		r.p(28, 176, 48, 2, Color("a08a68"))
	# a vendéggép kurzora, utána lejárt idő
	if not _olvasta:
		if fposmod(r.t, 1.0) < 0.5:
			r.p(124, 170, 2, 2, Color("ffffff"))
	else:
		r.p(111, 168, 16, 10, Color("1c2440"))
		if fposmod(r.t, 1.6) < 1.0:
			r.p(117, 171, 4, 4, Color("e8b43c"))
	if not _kabatban:      # a kabátja a széken, ahol hagyta
		r.p(126, 194, 18, 5, Color("a8386e"))
		r.p(126, 194, 18, 1, Color("d86a98"))
		r.p(127, 199, 6, 9, Color("7a2652"))
		r.p(137, 199, 6, 7, Color("8c2e5e"))
	# a szalag a pulton: tányérkák mennek körbe
	for i in 7:
		var x := 686.0 + fposmod(i * 18.0 + _szalag * 7.0, 124.0)
		if x > 802.0:
			continue
		r.p(x, 178, 9, 2, [Color("c23446"), Color("e8e0d0"), Color("4a8aa0")][i % 3])
		if i % 4 != 3:
			r.p(x + 1, 175, 7, 3, Color("f4f0e4"))
			r.p(x + 1, 174, 7, 2, [Color("f0885a"), Color("e8b43c"), Color("c24a5a")][i % 3])
			r.p(x + 4, 174, 1, 4, Color("1c3a34"))
	if _tea == 1:
		r.p(732, 175, 5, 5, Color("3e7a5a"))
		r.p(732, 175, 5, 1, Color("7ab08a"))
		for i in 3:
			var e := fposmod(r.t * 0.5 + i * 0.33, 1.0)
			r.p(733 + sin(r.t * 2.0 + i * 2.0) * 1.5, 174 - e * 12.0, 1, 2, Color(1, 1, 1, 0.45 * (1.0 - e)))
	# integető macska a pult végén
	r.p(798, 169, 9, 10, Color("f0ead8"))
	r.p(799, 163, 7, 7, Color("f8f4e8"))
	r.p(799, 161, 2, 3, Color("f8f4e8"))
	r.p(804, 161, 2, 3, Color("f8f4e8"))
	r.p(800, 166, 1, 1, Color("2a2430"))
	r.p(804, 166, 1, 1, Color("2a2430"))
	r.p(799, 170, 7, 1, Color("c23446"))
	r.p(802, 173, 3, 3, Color("e8b43c"))
	var m := sin(_t * (11.0 if _integet > 0.0 else 2.6)) > 0.0
	r.p(806, 161 if m else 165, 3, 8 if m else 5, Color("f0ead8"))
	if _babak > 0.0:      # a flitterek megcsillannak
		for i in 12:
			var x: float = [850, 880, 910][i % 3] + (i * 7) % 13
			if fposmod(r.t * 3.0 + i * 0.37, 1.0) < 0.4:
				r.p(x, 159 + (i * 5) % 16, 1, 1, Color(1, 1, 0.9, _babak))
	for h in _hal:      # pontyok
		var j: float = h.v
		var c: Color = h.c
		var p: Vector2 = h.p.round()
		r.p(p.x - 5, p.y, 10, 3, c)
		r.p(p.x - 3, p.y - 1, 6, 1, c.lightened(0.25))
		r.p(p.x + (5 if j > 0 else -6), p.y + 1, 1, 1, c)
		var f := 1.0 if sin(_t * 5.0 + h.f) > 0.0 else 0.0
		r.p(p.x - (8 if j > 0 else -5), p.y - 1 + f, 3, 3, c.darkened(0.2))
		if c.get_luminance() > 0.7:
			r.p(p.x - 1, p.y - 1, 4, 2, Color("e0603a"))
	for q in _morzsa:
		q.v.y += 90.0 * r.dt
		q.p += q.v * r.dt
		if q.p.y > q.a:
			q.p.y = q.a
			q.v = Vector2.ZERO
			q.k += r.dt
		r.p(q.p.x, q.p.y, 2, 1, Color(0.94, 0.8, 0.56, clampf(2.4 - q.k, 0, 1)))
		if q.k > 0.0 and q.k < 0.8:
			r.p(q.p.x - q.k * 8.0, q.a + 1, 2.0 + q.k * 16.0, 1, Color(0.6, 0.82, 0.86, 0.5 - q.k * 0.5))
	_morzsa = _morzsa.filter(func(q): return q.k < 2.4)

func _lampionok(r: Rajz) -> void:
	for i in 6:
		var x := 366.0 + i * 46.0 + roundf(sin(r.t * (0.7 + _leng * 2.0) + i * 0.8) * (0.8 + _leng * 3.0))
		r.p(379 + i * 46, 94, 1, 5, Color("2a2430"))
		r.draw_texture_rect_region(_lampion, Rect2(x, 98 + i % 2 * 3, 28, 34), Rect2(28 if i == 4 else 0, 0, 28, 34))      # az ötödik régen kiégett

# ami Bluem kezében van: a papírtányér; és a nagydarab fiúé, púpozva
func _kezben(r: Rajz) -> void:
	if _tanyer >= 0 and bluem and bluem.modulate.a > 0.5 and jatekos:
		_tanyert(r, bluem, _tanyer)
	if _nagy and _nagy.visible:
		_tanyert(r, _nagy, 9)

func _tanyert(r: Rajz, f: AnimatedSprite2D, n: int) -> void:
	var b := -1.0 if f.flip_h else 1.0
	var x := f.position.x + b * 9.0
	var y := f.position.y - (25.0 if f == bluem else 27.0)
	var a := f.modulate.a
	r.p(x - 6, y, 13, 2, Color(0.97, 0.97, 0.98, a))
	r.p(x - 4, y + 2, 9, 1, Color(0.7, 0.74, 0.84, a))
	for i in n:
		var c: Color = [Color("c8854a"), Color("9c2438"), Color("e8c87a"), Color("7a4a34"), Color("56805a")][i % 5]
		c.a = a
		var s := i / 4
		r.p(x - 5 + (i % 4) * 3 + s, y - 2 - s * 2, 3, 2, c)

# --- az idősek a padon: kedvesek ---
func _idosek() -> void:
	bluem.flip_h = false
	_bacsi.play("nyul")
	await mond(_bacsi, "be_b1", {"idegen": true, "auto": 1.6})
	allj(_bacsi)
	_neni.frame = 2
	await mond(_neni, "be_n1", {"idegen": true, "auto": 1.8})
	await var_(0.6)
	await mond(_neni, "be_n2", {"idegen": true, "auto": 1.6})
	_neni.frame = 0

# --- a vendéggép ---
func _gep() -> void:
	await setal(bluem, 122, 34)
	bluem.flip_h = false
	bluem.play("nyul")
	Beall.hang("koppan", -14.0, 1.8)      # érme
	await var_(0.6)
	Beall.hang("betu", -12.0)
	await var_(0.6)
	allj(bluem)
	var kep: Texture2D = load("res://art/berlin/monitor.png")
	var hol := Vector2(75, 4)
	await LevelOlvas.fut(self, [
		{"kep": kep, "p": hol, "sorok": ["be_k1", "be_k2", "be_k3"], "sav": [[29, 66], [95, 44], [139, 34]], "rajz": _kiiras},
		{"kep": kep, "p": hol, "sorok": ["be_q1", "be_q2", "be_q3"], "sav": [[29, 40], [69, 50], [119, 68]], "rajz": _kviz},
		{"kep": kep, "p": hol, "sorok": ["be_l1"], "sav": [[29, 165]], "rajz": _lejart}], true)
	_olvasta = true
	Beall.hatterhang("kantin_moraj", -25.0)
	var tw := create_tween()
	tw.tween_method(func(v: float): _suly.set_meta("szorny", v), 0.0, 0.42, 7.0)
	tw.tween_interval(9.0)
	tw.tween_method(func(v: float): _suly.set_meta("szorny", v), 0.42, 0.12, 12.0)
	await var_(1.1)
	bluem.play("nyul")      # fölveszi a kabátját
	Beall.hang("nesz_dzseki1", -10.0, 1.1)
	await var_(0.6)
	_kabatban = true
	bluem.sprite_frames = load(ALAK["bluem_24_kabat"][0])
	allj(bluem)
	for h in helyek:
		if h.x0 == 1040.0:
			h.fo = true
			h.volt = false
	_nagy.visible = true
	_nagy.modulate.a = 0.0
	create_tween().tween_property(_nagy, "modulate:a", 1.0, 0.6)
	hely(590, 616, _talalkozas, true, true, Vector2(640, 170))

const TINTA := Color("2a3350")
func _cim(n: Node2D, p: Vector2, s: String) -> void:
	Iras.rajzol(n, s, p + Vector2(50, 17), Color("4a5678"))

func _kiiras(n: Node2D, p: Vector2) -> void:
	_cim(n, p, "Posteingang: Hausmitteilung")
	n.draw_rect(Rect2(p + Vector2(15, 29), Vector2(300, 20)), Color("9c2438"))
	Iras.rajzol(n, "Nikolaus-Buffet", p + Vector2(24, 34), Color("fff4e0"))
	for i in 9:      # csizmák a fejlécben
		var x := p.x + 150 + i * 18
		n.draw_rect(Rect2(x, p.y + 34, 5, 8), Color("c84a50"))
		n.draw_rect(Rect2(x, p.y + 40, 9, 4), Color("c84a50"))
		n.draw_rect(Rect2(x - 1, p.y + 33, 7, 2), Color("fff4e0"))
	Iras.rajzol(n, "3. Stock, ab 11 Uhr", p + Vector2(28, 64), TINTA)
	Iras.rajzol(n, "Das Buffet ist ausschließlich für die", p + Vector2(28, 100), TINTA)
	Iras.rajzol(n, "Kolleginnen und Kollegen am Standort Berlin.", p + Vector2(28, 116), TINTA)
	Iras.rajzol(n, "Wir bitten um euer Verständnis.", p + Vector2(28, 150), TINTA)
	n.draw_rect(Rect2(p + Vector2(28, 138), Vector2(260, 1)), Color("c4ccd8"))

func _kviz(n: Node2D, p: Vector2) -> void:
	_cim(n, p, "Nordwolke - Strom für alle")
	n.draw_rect(Rect2(p + Vector2(15, 29), Vector2(300, 26)), Color("2a7a8a"))
	for q in [[24, 38, 22, 9], [29, 34, 12, 8], [40, 41, 12, 6]]:
		n.draw_rect(Rect2(p + Vector2(q[0], q[1]), Vector2(q[2], q[3])), Color("eef6f8"))
	Iras.rajzol(n, "nordwolke", p + Vector2(60, 38), Color("eef6f8"))
	Iras.rajzol(n, "Ihre Meinung zählt!", p + Vector2(186, 38), Color("f8e08a"))
	Iras.rajzol(n, "Wie würden Sie sich fühlen, wenn im Kunden-", p + Vector2(28, 74), TINTA)
	Iras.rajzol(n, "service nicht nur Muttersprachler", p + Vector2(28, 88), TINTA)
	Iras.rajzol(n, "arbeiten würden?", p + Vector2(28, 102), TINTA)
	for i in 3:
		var q := p + Vector2(34, 122 + i * 15)
		n.draw_rect(Rect2(q, Vector2(9, 9)), Color("7e8aa4"))
		n.draw_rect(Rect2(q + Vector2(1, 1), Vector2(7, 7)), Color("ffffff"))
		Iras.rajzol(n, ["Gut", "Das ist mir egal", "Das würde mich sehr stören"][i], q + Vector2(16, 0), TINTA)
	n.draw_rect(Rect2(p + Vector2(206, 164), Vector2(92, 18)), Color("e08a2a"))
	Iras.rajzol(n, "Abstimmen", p + Vector2(224, 168), Color("ffffff"))

func _lejart(n: Node2D, p: Vector2) -> void:
	n.draw_rect(Rect2(p + Vector2(15, 14), Vector2(300, 180)), Color("1c2440"))
	Iras.rajzol(n, "Ihre Zeit ist abgelaufen.", p + Vector2(165 - Iras.szeles("Ihre Zeit ist abgelaufen.") / 2, 84), Color("e8ecf0"))
	Iras.rajzol(n, "Bitte 1 € einwerfen.", p + Vector2(165 - Iras.szeles("Bitte 1 € einwerfen.") / 2, 104), Color("e8b43c"))

# --- a pult: előtte kér, utána csak mutat ---
func _pult() -> void:
	bluem.flip_h = false
	if _tea == 1:      # beleiszik
		bluem.play("nyul")
		await var_(1.1)
		_tea = 2
		Beall.hang("koppan", -18.0, 1.5)
		allj(bluem)
		return
	if _teat:
		return
	_teat = true
	var s := {"hol": Vector2(kepernyo(Vector2(720, 150)).x, 128), "idegen": true, "auto": 1.2}
	if not _olvasta:
		await mond(bluem, "be_t1", {"idegen": true, "auto": 1.2})
		await mond(null, "be_t2", s)
	else:
		await mond(bluem, "be_t3", {"idegen": true, "auto": 0.9})
		await var_(0.9)
		bluem.play("nyul")
		await var_(0.9)
		await mond(null, "be_t4", s)
		allj(bluem)
	await var_(0.8)
	Beall.hang("koppan", -14.0, 1.4)
	_tea = 1

# --- a nagydarab fiú ---
func _talalkozas() -> void:
	sugo("")
	bluem.flip_h = false
	await mond(_nagy, "be_m1", {"auto": 1.3})
	await mond(_nagy, "be_m2", {"auto": 2.0})
	_nagy.play("nyul")
	await var_(0.6)
	_tanyer = mini(_tanyer + 2, 5)
	Beall.hang("nesz_papir", -14.0, 1.3)
	allj(_nagy)
	await mond(_nagy, "be_m3", {"auto": 1.6})
	var m: Array = await Mondat.fut(self, bluem, [["be_e1", ["be_v1", "be_v2"]], ["be_e2", ["be_v3", "be_v4"]]], 20.0)
	if m.size() == 2:
		await mond_szoveg(bluem, Mondat.szoveg(m), {"auto": 1.2})
	if m.size() == 2 and m[0] == "be_e1":
		await var_(1.2)
		await mond(_nagy, "be_r1", {"auto": 1.0})
		await var_(1.0)
		await mond(_nagy, "be_r2", {"auto": 1.8})
	else:
		Beall.nyelt += 1      # ezt a hívásban beleegyezésnek veszik (hivas.gd)
		await mond(_nagy, "be_r3", {"auto": 1.3})
	_elmegy()

func _elmegy() -> void:
	await setal(_nagy, 52, 46)
	Beall.hang("ding", -20.0, 1.1)
	await create_tween().tween_property(_nagy, "modulate:a", 0.0, 0.5).finished
	_nagy.visible = false

# --- apróságok ---
func _etet() -> void:
	if _tanyer <= 0:
		return
	bluem.flip_h = false
	bluem.play("nyul")
	await var_(0.4)
	_tanyer -= 1
	for i in 7:
		_morzsa.append({"p": bluem.position + Vector2(10, -24), "v": Vector2(randf_range(4, 26), randf_range(-26, -8)), "a": randf_range(249, 256), "k": 0.0})
	_csali = Vector2(clampf(bluem.position.x + 22.0, 440, 560), 252)
	_csali_ido = 7.0
	await var_(0.9)
	Beall.hang("csepp", -10.0, 1.1)
	allj(bluem)

func _palma() -> void:      # műanyag
	bluem.play("nyul")
	Beall.hang("nesz_dzseki2", -12.0, 1.5)
	await var_(0.6)
	allj(bluem)

func _kirakat() -> void:
	bluem.flip_h = bluem.position.x > 886.0
	_babak = 1.0
	Beall.hang("csillam", -20.0, 1.2)
	await var_(1.2)

func _csengo() -> void:
	bluem.play("nyul")
	Beall.hang("ding", -12.0, 1.9)
	await var_(0.6)
	allj(bluem)

# valaki bőrönddel jön ki a liftből, és átmegy az egészen; nem áll meg
func _jarokelo() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(13.0, 22.0), false).timeout
		var jobbra := randf() < 0.5
		var f := figura(["kollega_de", "flida_ur", "flida_nola"].pick_random(), 52.0 if jobbra else 1076.0, TALP - 3, not jobbra)
		_hidon(f)
		f.modulate.a = 0.0
		create_tween().tween_property(f, "modulate:a", 1.0, 0.5)
		await setal(f, 1076.0 if jobbra else 52.0, 58)
		await create_tween().tween_property(f, "modulate:a", 0.0, 0.5).finished
		_figurak.erase(f)
		f.queue_free()

# --- kifelé: blúzban nem megy ki a hóba ---
func _kijarat() -> void:
	if not _kabatban:
		Beall.hang("arboc", -14.0, 0.8)
		await var_(0.7)
		for i in 4:      # összehúzza magát a huzatban
			bluem.offset.x += 1.0 if i % 2 == 0 else -1.0
			await var_(0.07)
		bluem.flip_h = true
		for h in helyek:      # arra néz, ahol a kabátja maradt
			if h.x0 == 120.0:
				h.fo = true
		await setal(bluem, 970, 44)
		return
	elenged()
	helyek.clear()
	sugo("")
	await setal(bluem, 1076, 40)
	_tanyer = -1
	create_tween().tween_property(bluem, "modulate:a", 0.0, 0.5)
	Beall.hang("dobban", -16.0, 0.8)
	await var_(0.9)
	vege.emit(null)
