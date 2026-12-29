class_name Ruha
# Melyik Bluem lesz aznap (Virág, 2026-12-28): amit hétfőre fölvesz. A kabát és a csizma a figura saját képpontjait festi át,
# külön rajz nincs hozzá. A „zold” a régi zöldje, az mindig megvan.

const SOR := ["kabat", "csizma", "parfum"]      # ebben a sorrendben kínálja a telefon
const AR := {"kabat": "34 900", "csizma": "42 900", "parfum": "74 900"}
const KABAT := [["28403e", "6a3230"], ["3e5a48", "9a5c2a"], ["66754c", "c48a34"], ["8a9458", "e9b858"], ["4a6248", "aa6c2c"], ["7a8652", "d69e42"]]      # a figura mostani zöldjei (tools/figurak.js)
const CSIZMA := [["16121a", "5c1624"], ["26222e", "962838"], ["38333f", "c8404c"]]
static var _kesz := {}

static func frames(ut: String, visel: String) -> SpriteFrames:
	var eredeti: SpriteFrames = load(ut)
	if not visel in ["kabat", "csizma"]:
		return eredeti
	var k := ut + visel
	if _kesz.has(k):
		return _kesz[k]
	var uj: SpriteFrames = eredeti.duplicate()
	var lap: ImageTexture
	var szel := {}
	for a in eredeti.get_animation_names():
		for i in eredeti.get_frame_count(a):
			var t := eredeti.get_frame_texture(a, i) as AtlasTexture
			if lap == null:
				lap = ImageTexture.create_from_image(_fest(t.atlas.get_image(), KABAT if visel == "kabat" else CSIZMA))
			if not szel.has(t.region):
				var u := AtlasTexture.new()
				u.atlas = lap
				u.region = t.region
				szel[t.region] = u
			uj.set_frame(a, i, szel[t.region], eredeti.get_frame_duration(a, i))
	_kesz[k] = uj
	return uj

static func _fest(kep: Image, szinek: Array) -> Image:
	if kep.is_compressed():
		kep.decompress()
	kep.convert(Image.FORMAT_RGBA8)
	var p := kep.get_data().to_int32_array()
	for q in szinek:
		var a := _szam(q[0])
		var b := _szam(q[1])
		var i := p.find(a)
		while i >= 0:
			p[i] = b
			i = p.find(a, i + 1)
	return Image.create_from_data(kep.get_width(), kep.get_height(), false, Image.FORMAT_RGBA8, p.to_byte_array())

static func _szam(s: String) -> int:
	var c := Color(s)
	return PackedByteArray([c.r8, c.g8, c.b8, 255]).decode_s32(0)

# vállfán vagy polcon, nagyban: x a közepe, y a teteje
static func rajz(r: Rajz, mi: String, x: float, y: float) -> void:
	match mi:
		"kabat", "zold":
			var c: Array = ["6a3f1e", "a2682a", "cc9034", "e9b858"] if mi == "kabat" else ["28403e", "3e5a48", "66754c", "8a9458"]
			r.p(x, y, 1, 4, Color("8a92a8"))
			for i in 5:
				r.p(x - 2 - i * 2, y + 4 + i, 5 + i * 4, 1, Color("6e4a30"))
			for i in 46:      # váll, derék, aztán bővül
				var w := 10.0 + minf(i, 4.0) * 1.6 if i < 5 else 16.0 - sin(clampf((i - 5) / 20.0, 0, 1) * PI) * 2.0 + maxf(0.0, i - 24) * 0.16
				r.p(x - roundf(w / 2.0), y + 7 + i, roundf(w), 1, Color(c[1]))
				r.p(x - roundf(w / 2.0), y + 7 + i, roundf(w * 0.55), 1, Color(c[2]))
				r.p(x - roundf(w / 2.0), y + 7 + i, 2, 1, Color(c[3]))
			for i in 30:      # a két ujja a vállból lóg
				var d := roundf(minf(i, 6) * 0.5 + i * 0.05)
				r.p(x - 10 - d, y + 10 + i, 5, 1, Color(c[2]))
				r.p(x - 10 - d, y + 10 + i, 1, 1, Color(c[3]))
				r.p(x - 6 - d, y + 13 + i, 1, 1, Color(c[0]))
				r.p(x + 6 + d, y + 10 + i, 5, 1, Color(c[1]))
				r.p(x + 6 + d, y + 13 + i, 1, 1, Color(c[0]))
			r.p(x - 3, y + 7, 7, 2, Color(c[0]))
			r.p(x, y + 9, 1, 44, Color(c[0]))
			for i in 4:
				r.p(x + 2, y + 14 + i * 8, 1, 2, Color(c[3]))
			r.p(x - 7, y + 34, 5, 1, Color(c[1]))
			r.p(x + 4, y + 34, 4, 1, Color(c[0]))
		"csizma":
			for q in [[x + 1, 0], [x - 9, 2]]:
				var bx: float = q[0]
				var by: float = y + 22 + q[1]
				var s := 1.0 if q[1] else 0.0
				r.p(bx, by, 8, 20, Color("962838") if s else Color("5c1624"))
				r.p(bx, by, 3, 20, Color("c8404c") if s else Color("962838"))
				r.p(bx, by, 8, 1, Color("5c1624"))
				r.p(bx, by + 20, 9, 3, Color("962838") if s else Color("5c1624"))
				r.p(bx + 1, by + 23, 12, 3, Color("962838") if s else Color("5c1624"))
				r.p(bx + 8, by + 22, 4, 1, Color("c8404c") if s else Color("962838"))
				r.p(bx + 6, by + 26, 8, 1, Color("16121a"))
				r.p(bx, by + 23, 2, 5, Color("16121a"))
		"parfum":
			r.p(x - 4, y + 24, 8, 7, Color("16121a"))
			r.p(x - 4, y + 24, 2, 7, Color("52628a"))
			r.p(x - 2, y + 31, 4, 2, Color("c8a24a"))
			r.p(x - 9, y + 33, 18, 20, Color("2a4a6e"))
			r.p(x - 9, y + 33, 18, 1, Color("7fa8c8"))
			r.p(x - 9, y + 40, 18, 13, Color("1f3658"))
			r.p(x - 8, y + 34, 2, 18, Color("7fa8c8"))
			r.p(x - 4, y + 42, 9, 6, Color("ece6da"))
			r.p(x - 2, y + 44, 5, 1, Color("52628a"))
