class_name Sziget
extends RefCounted
# Az ARCHIPEL képszámolója: sugarakat lő egy szigetre, vízre, égre és egy tükrös gömbre, mint a kilencvenes évek tájprogramjai.
# Durva kockákból finomodik. A színek kevés árnyalatú sorokból jönnek, pöttyös átmenettel.

var W := 208
var H := 130
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
# napszakok: ég (alulról föl), felhő, víz, a fény iránya, a fény ereje
const EG := [
	{"eg": ["f2c09a", "e08a92", "a8668e", "5c4a80", "38386a"], "felho": ["b46a88", "f0a890", "ffe0b4"], "viz": ["2e3a62", "5c4a80", "b46a88"], "nap": Vector3(0.75, 0.28, 0.35), "korong": "fff4c4"},
	{"eg": ["c4e0e8", "94bcd8", "6494c4", "3e6cae", "2c5090"], "felho": ["94aac4", "ccd8e0", "f8f8f0"], "viz": ["1a4468", "286e92", "5ca8b4"], "nap": Vector3(-0.5, 0.75, -0.45), "korong": ""},
	{"eg": ["ffcf78", "f09050", "cc5450", "803a66", "40285a"], "felho": ["803a66", "cc5450", "ffb060"], "viz": ["2a2350", "6a3460", "e07a50"], "nap": Vector3(-0.45, 0.16, 0.7), "korong": "ffeeb0"},
	{"eg": ["34507a", "26406a", "1c2e56", "141f42", "0e1530"], "felho": ["1c2e56", "2c4470", "486690"], "viz": ["0c1430", "162a50", "345a86"], "nap": Vector3(0.4, 0.5, -0.3), "korong": "eef2ee"}]
# kőzetek: szikla, növény, part
const KO := [
	[["38302e", "5c4e46", "8a7662", "b8a486"], ["1f3a26", "2f5c34", "4c8444", "82ac58"], ["8a7050", "c0a070", "ecd8a0"]],
	[["3a1e20", "6e322a", "a8543a", "d88a58"], ["3e3a1e", "66602c", "8e8a3c", "b8b45c"], ["7a4030", "b87048", "e8b078"]],
	[["34384a", "5a6078", "8a94a8", "ccd4da"], ["5a6078", "94a2b4", "d0dae0", "f8faf4"], ["5a6078", "94a2b4", "ccd4da"]],
	[["241e3c", "443470", "7450a4", "b48ad0"], ["1c4a50", "2c8078", "52b494", "a0e0b0"], ["443470", "8a5cb0", "e0a8d0"]]]

var mag := 11
var magas := 2      # 0..4
var viz := 1        # 0..4
var eg := 1         # 0..3
var ko := 0         # 0..3
var gomb := 0       # 0..2: nincs, a víz fölött, a sziget mögül
var kep: Image
var tex: ImageTexture
var lepcso := 0     # hanyadik menet: 0..4 (16, 8, 4, 2, 1 képpontos kockák)
var _i := 0
var osszes := 0
var kesz := false
var _z := FastNoiseLite.new()
var _f := FastNoiseLite.new()
var _hmax := 1.0
var _nap := Vector3.UP
var _sor := {}      # szín-gyorstár

func _init(sz := 208, m := 130) -> void:
	W = sz
	H = m
	kep = Image.create(W, H, false, Image.FORMAT_RGBA8)
	kep.fill(Color("16122c"))
	tex = ImageTexture.create_from_image(kep)
	_z.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_z.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_z.fractal_octaves = 4
	_z.frequency = 0.24
	_f.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_f.fractal_octaves = 4
	_f.frequency = 0.5
	ujra()

func masol(m: Sziget) -> void:
	for k in ["mag", "magas", "viz", "eg", "ko", "gomb"]:
		set(k, m.get(k))
	ujra()

func ujra() -> void:
	_z.seed = mag
	_f.seed = mag + 40
	lepcso = 0
	_i = 0
	osszes = 0
	kesz = false
	_hmax = 0.7 + magas * 0.42
	_nap = (EG[eg].nap as Vector3).normalized()

func arany() -> float:
	return clampf(float(osszes) / (W * H), 0.0, 1.0)

# legföljebb n képpontot számol, és legföljebb ms ezredmásodpercig; vege_lepcso: eddig a menetig
func szamol(n: int, ms: float, vege_lepcso := 4) -> int:
	if kesz or lepcso > vege_lepcso:
		return 0
	var t0 := Time.get_ticks_usec()
	var db := 0
	while db < n and lepcso <= vege_lepcso:
		var s := 16 >> lepcso
		var cw := ceili(float(W) / s)
		var ch := ceili(float(H) / s)
		if _i >= cw * ch:
			_i = 0
			lepcso += 1
			if lepcso > 4:
				kesz = true
				break
			continue
		var cx := _i % cw
		@warning_ignore("integer_division")
		var cy := _i / cw
		_i += 1
		if lepcso > 0 and cx % 2 == 0 and cy % 2 == 0:
			continue
		var x := cx * s
		var y := cy * s
		kep.fill_rect(Rect2i(x, y, s, s), pont(x, y))
		db += 1
		osszes += 1
		if db % 8 == 0 and Time.get_ticks_usec() - t0 > ms * 1000.0:
			break
	tex.update(kep)
	return db

func _szin(l: Array, v: float, x: int, y: int) -> Color:
	var u := clampf(v, 0.0, 0.999) * (l.size() - 1)
	var i := int(u)
	if (u - i) * 16.0 > BAYER[(y % 4) * 4 + x % 4] + 0.5:
		i += 1
	var h: String = l[i]
	if not _sor.has(h):
		_sor[h] = Color(h)
	return _sor[h]

func magassag(x: float, z: float) -> float:
	var dx := x * 0.62 + _f.get_noise_2d(z * 0.6, x * 0.6) * 0.7
	var dz := (z - 3.2) * 0.85
	var r := sqrt(dx * dx + dz * dz)
	var m := 1.0 - r / 2.9
	if m <= -0.3:
		return -0.5
	return m * _hmax * (0.62 + 0.5 * _z.get_noise_2d(x, z)) + _f.get_noise_2d(x * 3.0, z * 3.0) * 0.07 - 0.05 - viz * 0.09

func pont(px: int, py: int) -> Color:
	var o := Vector3(0.0, 0.62, -3.6)
	var d := Vector3((px - W * 0.5) / (W * 0.5), (H * 0.47 - py) / (W * 0.5), 1.15).normalized()
	return _lat(o, d, px, py, 0)

func _lat(o: Vector3, d: Vector3, px: int, py: int, mely: int) -> Color:
	# gömb
	var tg := INF
	var gk := Vector3(-1.75, 0.95, 0.4) if gomb == 1 else Vector3(1.5, 1.35, 5.6)
	var gr := 0.52 if gomb == 1 else 1.15
	if gomb > 0 and mely < 2:
		var oc := o - gk
		var b := oc.dot(d)
		var q := b * b - (oc.length_squared() - gr * gr)
		if q > 0.0 and -b - sqrt(q) > 0.01:
			tg = -b - sqrt(q)
	var tv := -o.y / d.y if d.y < -0.0005 else INF
	# sziget: végiglépked a sugáron, a találatot felezéssel pontosítja
	var t := 0.02 if mely else 1.6
	var vege := minf(minf(tv, tg), 12.0)
	var elozo := t
	var talalt := false
	while t < vege:
		var y := o.y + d.y * t
		if y > _hmax * 1.15 and d.y >= 0.0:
			break
		var m := magassag(o.x + d.x * t, o.z + d.z * t)
		if y < m:
			talalt = true
			break
		elozo = t
		t += clampf((y - m) * 0.45, 0.025, 0.3)
	if talalt:
		for i in 5:
			var k := (elozo + t) * 0.5
			if o.y + d.y * k < magassag(o.x + d.x * k, o.z + d.z * k):
				t = k
			else:
				elozo = k
		return _fold(o + d * t, px, py)
	if tg < tv:
		var p := o + d * tg
		var n := (p - gk) / gr
		if n.dot(d) > -0.22:
			return _szin(EG[eg].viz, 0.1, px, py)
		return _lat(p + n * 0.02, d.bounce(n), px, py, mely + 1)
	if tv < INF and tv < 90.0:
		var p := o + d * tv
		var h := 0.05 / (1.0 + tv * 0.05)
		var a := _f.get_noise_2d(p.x * 2.2, p.z * 7.0)
		var n := Vector3(a * h * 1.4, 1.0, _f.get_noise_2d(p.x * 2.6 + 50.0, p.z * 8.0) * h * 2.4).normalized()
		if mely > 1:
			return _szin(EG[eg].viz, 0.5, px, py)
		var tuk := _lat(Vector3(p.x, 0.012, p.z), Vector3(d.x + n.x, absf(d.y) + n.z * 0.4 + 0.004, d.z).normalized(), px, py, 2)
		var viz_c := _szin(EG[eg].viz, 0.35 + a * 0.9, px, py)
		# közelebb a víz saját színe, távolabb a tükörkép; sorokban, ahogy a hullám töri
		var f := clampf(1.05 - absf(d.y) * 2.4, 0.15, 1.0) + a * 0.5
		return tuk.lerp(viz_c, 0.3) if f * 16.0 > BAYER[(py % 4) * 4 + px % 4] else viz_c
	return _egbolt(d, px, py)

func _fold(p: Vector3, px: int, py: int) -> Color:
	var e := 0.03
	var m := magassag(p.x, p.z)
	var n := Vector3(m - magassag(p.x + e, p.z), e, m - magassag(p.x, p.z + e)).normalized()
	var f := 0.24 + maxf(0.0, n.dot(_nap)) * 0.85 + n.y * 0.1
	if eg == 3:
		f *= 0.55
	elif eg != 1:
		f *= 0.9
	# saját árnyék
	var t := 0.08
	while t < 1.6:
		var q := p + _nap * t
		if q.y < magassag(q.x, q.z):
			f *= 0.5
			break
		t += 0.13
	var s: Array = KO[ko]
	var folt := _f.get_noise_2d(p.x * 5.0, p.z * 5.0)
	if m < 0.07 + folt * 0.05:
		return _szin(s[2], f, px, py)
	if n.y > 0.5 + folt * 0.35 and m < _hmax * 0.72:
		return _szin(s[1], f + folt * 0.25, px, py)
	return _szin(s[0], f + folt * 0.2, px, py)

func _egbolt(d: Vector3, px: int, py: int) -> Color:
	var e: Dictionary = EG[eg]
	if e.korong != "":
		var k := d.dot(Vector3(0.42 if eg != 2 else -0.36, 0.2 if eg != 3 else 0.36, 1.0).normalized())
		if k > 0.9988:
			return Color(e.korong)
	var y := maxf(d.y, 0.0)
	if y > 0.012:
		# nagy, lapos, szabálytalan szélű foltok
		var c := _f.get_noise_2d(d.x / (y + 0.16) * 0.8 + 9.0, 1.3 / (y + 0.16))
		var also := _f.get_noise_2d(d.x / (y + 0.16) * 0.8 + 9.0, 1.3 / (y + 0.13))
		if c > 0.06:
			return _szin(e.felho, 0.35 + (c - also) * 3.0 + (c - 0.06) * 1.3, px, py)
	if eg == 3 and y > 0.05 and (px * 7919 + py * 104729) % 331 == 0:
		return Color("eef2ee")
	return _szin(e.eg, pow(y * 1.7, 0.75), px, py)
