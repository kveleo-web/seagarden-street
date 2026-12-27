class_name Esotanc
extends Node2D
# Az esőben, a lámpa alatt, fülhallgatóval: Bluem táncol, ahogy jólesik neki (Virág, 2026-12-27: „kevés az öröm”).
# Pont, jó és rossz mozdulat nincs. Minden iránynak saját mozdulata van, a dal ütemére érnek földet, és a ház sötét ablakai sorra kigyulladnak.
# Visszajön benne a tánc, amit abbahagyott (szolo.gd).

const UTEM := 60.0 / 117.5       # a Parkplacc üteme
const ELSO := 0.186
const M := 0.78                  # ennyivel kisebb itt, mint a tornateremben
const ABLAK := [[1009, 53], [977, 53], [1009, 13], [977, 93], [1042, 13], [1009, 93], [978, 13], [1074, 53], [912, 53], [1042, 93], [912, 93], [1139, 53]]
const RING := [{"c1": 20.0, "l1": -26.0, "c2": -6.0, "l2": -20.0, "k1": 34.0, "a1": 98.0, "k2": -26.0, "a2": 34.0, "hd": 10.0, "t": 5.0, "s1": 78.0},
	{"c1": -4.0, "l1": -18.0, "c2": 22.0, "l2": -28.0, "k1": -22.0, "a1": 40.0, "k2": 36.0, "a2": 102.0, "hd": -4.0, "t": -3.0, "s2": 78.0}]
# irány: [[ütem, eltérés az alappóztól], …]
const MOZD := {
	"jobbra": [[0.0, {}], [0.8, {"c1": 74.0, "l1": 52.0, "s1": 60.0, "c2": -8.0, "l2": -14.0, "t": -10.0, "k1": -48.0, "a1": -20.0, "k2": 84.0, "a2": 112.0, "x": 5.0}], [1.5, {"c1": 34.0, "l1": -14.0, "c2": -24.0, "l2": -40.0, "s2": 40.0, "t": 9.0, "k1": 62.0, "a1": 96.0, "k2": -44.0, "a2": -8.0, "x": 13.0}], [2.0, {"x": 13.0}]],
	"balra": [[0.0, {}], [0.8, {"c2": -62.0, "l2": -84.0, "s2": -60.0, "c1": 8.0, "l1": -10.0, "t": 16.0, "k1": 96.0, "a1": 88.0, "k2": -70.0, "a2": -62.0, "x": -4.0}], [1.5, {"c1": 26.0, "l1": -30.0, "c2": -20.0, "l2": -38.0, "s2": 40.0, "k1": -30.0, "a1": 20.0, "k2": 52.0, "a2": 88.0, "x": -13.0}], [2.0, {"x": -13.0}]],
	"fel": [[0.0, {}], [0.4, {"c1": 28.0, "l1": -34.0, "c2": 20.0, "l2": -38.0, "t": 8.0, "k1": 40.0, "a1": 70.0, "k2": -40.0, "a2": -20.0}], [1.0, {"k1": 150.0, "a1": 176.0, "k2": 204.0, "a2": 186.0, "c2": 38.0, "l2": -58.0, "s2": 0.0, "s1": 20.0, "hd": -12.0, "f": 180.0}], [2.4, {"k1": 128.0, "a1": 150.0, "k2": -118.0, "a2": -140.0, "c2": 32.0, "l2": -50.0, "s2": 0.0, "s1": 20.0, "hd": -14.0, "f": 540.0}], [3.0, {"k1": 60.0, "a1": 70.0, "k2": -60.0, "a2": -50.0, "c1": 16.0, "l1": -20.0, "f": 720.0}], [3.5, {"f": 720.0}]],
	"le": [[0.0, {}], [0.6, {"c1": 62.0, "l1": -44.0, "c2": 34.0, "l2": -62.0, "t": 24.0, "k1": -40.0, "a1": -30.0, "k2": -46.0, "a2": -36.0, "hd": 14.0}], [1.0, {"k1": 148.0, "a1": 160.0, "k2": 132.0, "a2": 150.0, "c1": 34.0, "l1": -30.0, "s1": 40.0, "c2": -26.0, "l2": -64.0, "s2": -20.0, "e": 15.0, "hd": -12.0, "t": -6.0}], [1.5, {"c1": 44.0, "l1": -40.0, "c2": 24.0, "l2": -52.0, "t": 14.0, "k1": 70.0, "a1": 84.0, "k2": -64.0, "a2": -50.0, "hd": 6.0}], [2.0, {}]],
}

var j: Jelenet
var z: AudioStreamPlayer
var alak := Tancos.Alak.new(null, 1)
var a := {}
var _sor := []
var _most := ""
var _kov := ""
var _mt := 0.0
var _x := 0.0
var _tetlen := 0.0
var _db := 0
var _ab := []
var _csob := []
var _kep := 0.0
var _be := 0.0
var _foldon := true
var _p := {}
signal kesz

static func fut(jel: Jelenet, bl: AnimatedSprite2D, zene: AudioStreamPlayer) -> void:
	var n := Esotanc.new()
	n.j = jel
	n.z = zene
	n.position = bl.position
	n.z_index = 1
	jel.add_child(n)
	bl.visible = false
	jel.bemenet = n._bem
	await n.kesz
	jel.bemenet = Callable()
	bl.position.x = n.position.x + roundf(n._x)
	bl.set_meta("hol", bl.position)
	bl.flip_h = false
	bl.visible = true
	n.alak.visible = false
	var tw := n.create_tween()      # az ablakok még egy darabig égnek
	tw.tween_interval(14.0)
	tw.tween_property(n, "modulate:a", 0.0, 3.0)
	tw.tween_callback(n.queue_free)

func _ready() -> void:
	for k in Tancos.FELNOTT:
		var v = Tancos.FELNOTT[k]
		a[k] = v.map(func(q): return q * M) if v is Array else v * M
	a.merge({"haj": "copf", "copfh": 15.0 * M, "szoknya": 0.0, "ujj": 2.0, "bor": ["9a644c", "daa07c", "e8b896"], "ruha": ["474e3a", "5e664c", "78805e"],
		"harisnya": ["2e3a54", "3e4c6a", "52628a"], "cipo": ["16121a", "26222e", "38333f"], "hajsz": ["5c2018", "802c1e", "a44228"],
		"fules": [preload("res://scripts/utca.gd").SOT[Beall.fules], preload("res://scripts/utca.gd").SZIN[Beall.fules]]})
	add_child(alak)
	Rajz.uj(j, -6, _ablakok)
	Rajz.uj(self, 2, _viz)
	_ut(0.0)

func _bem(e: InputEvent) -> void:
	if e.is_action_pressed("ok") or e.is_action_pressed("megse"):
		_vege()
		return
	for k in MOZD:
		if e.is_action_pressed(k):
			_kell(k)
			return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var d: Vector2 = j.vilag(e.position) - (position + Vector2(_x, -28))
		if absf(d.x) < 10.0 and absf(d.y) < 26.0:
			_vege()
		elif absf(d.x) > absf(d.y) * 0.8:
			_kell("jobbra" if d.x > 0.0 else "balra")
		else:
			_kell("fel" if d.y < 0.0 else "le")

func _kell(k: String) -> void:
	_tetlen = 0.0
	_kov = k

func _vege() -> void:
	if _be >= 0.0:
		_be = -1.0
		kesz.emit()

func _utem() -> float:
	return (z.get_playback_position() + AudioServer.get_time_since_last_mix() - ELSO) / UTEM if z.playing else Time.get_ticks_msec() / 1000.0 / UTEM

func _process(dt: float) -> void:
	if _be < 0.0:
		return
	_be += dt
	_tetlen += dt
	_kep -= dt
	if _tetlen > 9.0:
		_vege()
		return
	_ut(dt)

func _ut(dt: float) -> void:
	var u := _utem()
	if _most == "" and _kov != "":
		_most = _kov
		_kov = ""
		_mt = 0.0
	var gu := fposmod(u, 2.0)      # ringás: ütemre egyik lábáról a másikra
	var s := smoothstep(0.55, 1.0, fposmod(gu, 1.0))
	var ring := Tancos.kever(Tancos._teljes(RING[int(gu)]), Tancos._teljes(RING[1 - int(gu)]), s)
	var p := ring
	if _most != "":
		_mt += dt / UTEM
		var sor: Array = MOZD[_most]
		var h: float = sor[-1][0]
		p = Tancos.kever(ring, Tancos.poz(sor, minf(_mt, h)), smoothstep(0.0, 0.3, _mt) * (1.0 - smoothstep(h - 0.5, h, _mt)))
		for k in ["f", "x", "e"]:
			p[k] = Tancos.poz(sor, minf(_mt, h))[k]
		if _mt >= h:
			_x += p.x
			_x = clampf(_x, -46.0, 46.0)
			p.x = 0.0
			p.f = 0.0
			_most = ""
			_db += 1
			if _ab.size() < ABLAK.size():
				_ab.append(0.0)
	var fold: bool = p.e < 2.0
	if fold and not _foldon or (fold and dt > 0.0 and fposmod(u, 1.0) < fposmod(u - dt / UTEM, 1.0)):
		Beall.hang("lepes", -19.0 if _foldon else -10.0, 1.5)
		for i in 5 if _foldon else 14:
			_csob.append([Vector2(_x + p.x + randf_range(-7, 7), 0), Vector2(randf_range(-26, 26), randf_range(-46, -18) * (1.0 if _foldon else 1.6)), 0.0])
	_foldon = fold
	for i in _ab.size():
		_ab[i] += dt
	alak.position.x = roundf(clampf(_x + p.x, -52.0, 52.0))
	p.x = 0.0
	if _kep <= 0.0:
		_kep = 1.0 / 20.0
		alak.rajz(p, a)

func _ablakok(r: Rajz) -> void:
	if not is_inside_tree():
		r.queue_free()
		return
	var u := _utem()
	for i in _ab.size():
		var o := Vector2(ABLAK[i][0], ABLAK[i][1])
		var e := minf(1.0, _ab[i] * 5.0) * modulate.a
		Ragyogas.fenyfolt(r, o + Vector2(8, 12), 40, 44, Color(1.0, 0.82, 0.5, 0.3 * e))
		r.p(o.x, o.y, 16, 24, Color(["f6b85a", "f8d88a", "e9a04c"][i % 3], e))
		if i % 3 != 2:      # odabent valaki a maga módján ring
			var b := roundf(sin(u * PI + i) * 1.6)
			var c := Color(Color("5a3a3e"), e)
			r.p(o.x + 6 + b, o.y + 9, 4, 5, c)
			r.p(o.x + 5 + b * 0.5, o.y + 14, 6, 10, c)
			r.p(o.x + (11 if b > 0 else 2), o.y + 11 - absf(b), 3, 4, c)
		r.p(o.x + 7, o.y, 2, 24, Color(Color("6a5a78"), e))
		r.p(o.x, o.y + 8, 16, 1, Color(Color("6a5a78"), e))

func _viz(r: Rajz) -> void:
	Ragyogas.fenyfolt(r, Vector2(alak.position.x, 0), 76, 14, Color(1.0, 0.86, 0.6, 0.3 * (1.0 if alak.visible else 0.0)))
	for c in _csob:
		c[2] += r.dt
		c[1].y += 150.0 * r.dt
		c[0] += c[1] * r.dt
		if c[0].y <= 1.0:
			r.p(roundf(c[0].x), roundf(c[0].y), 1, 1, Color(0.8, 0.88, 1.0, 0.8))
	while _csob.size() > 0 and _csob[0][2] > 1.0:
		_csob.pop_front()
