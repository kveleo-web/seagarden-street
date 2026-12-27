class_name Ikonok
# Kis pixelikonok a súgósorok szavai helyett (Virág, 2026-12-27: „kevésbé szájbarágós”). A párosítás a magyar szövegből indul,
# az angol ugyanannak a sornak a párja. Aminek nincs egyértelmű képe, az szöveg marad.

const KEP := {
	"jar": ["...##......", "...##......", "..###......", ".#.##.#....", ".#.###.....", "...##......", "..#..#.....", ".#....#....", "##....##..."],
	"lepcso": [".........##", ".........#.", "......####.", "......#....", "...####....", "...#.......", "####.......", "#..........", "#.........."],
	"szem": ["...........", "...#####...", ".##.....##.", "#...###...#", "#...#.#...#", "#...###...#", ".##.....##.", "...#####...", "..........."],
	"szol": [".#########.", "#.........#", "#.#.#.#.#.#", "#.........#", ".####.####.", "....#.#....", "....##.....", "....#......", "..........."],
	"kez": ["....#.#....", "..#.#.#.#..", "..#.#.#.#..", "..#.#.#.#..", "..#######..", "#.#######..", "#########..", ".########..", "..######..."],
	"villa": [".#.#.#...#.", ".#.#.#..##.", ".#.#.#..##.", ".#####..##.", "...#....##.", "...#.....#.", "...#.....#.", "...#.....#.", "...#.....#."],
	"pohar": [".########..", ".#......###", ".#......#.#", ".#.####.#.#", ".#.####.#.#", ".#.####.###", ".#.####.#..", ".########..", "..######..."],
	"vissza": ["...#.......", "..##.......", ".########..", "..##....##.", "...#.....#.", ".........#.", "........##.", "...#####...", "..........."],
	"tovabb": ["...........", "..##...##..", "...##...##.", "....##...##", "....##...##", "...##...##.", "..##...##..", "...........", "..........."],
	"ajto": [".########..", ".#......#..", ".#.####.#..", ".#.#..#.#..", ".#.#..#.#..", ".#.##.#.#..", ".#.#..#.#..", ".#.#..#.#..", "###########"],
	"ceruza": ["........##.", ".......####", "......#.##.", ".....#.##..", "....#.##...", "...#.##....", "..#.##.....", "..###......", "..#........"],
	"tanc": ["#...##....#", ".#..##...#.", "..#.....#..", "...#####...", "....###....", "....###....", "...#...#...", "..#.....#..", ".#.......##"],
	"fules": ["...#####...", "..#.....#..", ".#.......#.", ".#.......#.", "###.....###", "###.....###", "###.....###", "###.....###", "..........."],
	"ful": ["...####....", "..#....#...", ".#..##..#..", ".#.#..#.#..", "....#.#.#..", "...#..#.#..", "...#...#...", "....#.#....", ".....#....."],
	"valaszt": ["...........", "...........", "###.###.###", "#.#.###.#.#", "#.#.###.#.#", "#.#.###.#.#", "###.###.###", "...........", "..........."],
	"pipa": ["...........", ".........#.", "........##.", ".......##..", ".#....##...", ".##..##....", "..####.....", "...##......", "..........."],
	"ugrik": [".....#.....", "....###....", "...#####...", ".....#.....", ".....#.....", ".....#.....", "...........", ".##.....##.", "##.......##"],
	"forog": ["...####.#..", "..#....##..", ".#....###..", ".#.........", ".........#.", "..###....#.", "..##....#..", "..#.####...", "..........."],
	"telefon": ["..#######..", "..#.....#..", "..#.....#..", "..#.....#..", "..#.....#..", "..#.....#..", "..#######..", "..###.###..", "..#######.."],
	"hold": ["...###.....", "..##.......", ".##........", ".##........", ".##......#.", ".###....##.", "..#######..", "...#####...", "..........."],
}
const SZAVAK := {
	"jar": ["séta", "jár", "megy", "helyezkedik", "be a házba", "jár, lépcsőzik"],
	"lepcso": ["lépcső", "mászik"],
	"szem": ["megnéz", "megnézi", "körülnéz", "odanéz", "közelebb", "megnézi a kabátot", "megnézi magát", "megnézi, mi az", "megnézi a babákat", "megnézi, mi van benne", "benéz a szobájába", "keresgél"],
	"szol": ["megszólal", "kimondja", "ezt mondja", "válasz", "hozzászól", "szól anyunak"],
	"kez": ["kézbe vesz", "elveszi", "csinálja", "simogat", "megsimogatja", "fölveszi, leteszi", "nyitja, csukja", "megpróbálja", "bedugja", "kattint", "megfog egy babát", "elveszi a csillagot"],
	"villa": ["megeszi", "egy falat", "megkóstolja"],
	"vissza": ["vissza", "hátra", "elég", "hagyja", "abbahagyja", "másképp kezdi", "leteszi", "leszáll", "elengedi"],
	"tovabb": ["tovább", "megy tovább", "siet", "gyorsít"],
	"ajto": ["bemegy", "kilép", "benyit", "felszáll", "kinyitja az ajtót", "becsukja az ajtót"],
	"ceruza": ["rajzol", "kifesti", "a naplójába ír", "írja", "leírja"],
	"tanc": ["táncol", "utánozza", "mutatja a mozdulatot"],
	"fules": ["leveszi, visszateszi", "felteszi a fülest", "leveszi a fülest"],
	"ful": ["figyel"],
	"valaszt": ["választ", "válogat", "melyik", "melyiket", "lapoz", "hogyan kezdi", "melyik folt"],
	"pipa": ["ezzel", "ezt", "kész", "ez az", "ezt írja", "elküldi"],
	"telefon": ["tartva a telefonját nézi", "fölveszi a telefont"],
	"ugrik": ["ugrik", "ugrat"],
	"forog": ["elfordul", "forgatja", "tekeri", "megforgatja az antennát"],
}
static var _nev := {}

static func nev(szo: String) -> String:
	if _nev.is_empty():
		for k in SZAVAK:
			for s in SZAVAK[k]:
				_nev[s] = k
		for k in Sz.T:
			if not (k.begins_with("sug_") or k.begins_with("do_")):
				continue
			var h: PackedStringArray = Sz.T[k][0].split("    ", false)
			var e: PackedStringArray = Sz.T[k][1].split("    ", false)
			if h.size() != e.size():
				continue
			for i in h.size():
				var hs := h[i].get_slice(":", 1).strip_edges() if ":" in h[i] else h[i].strip_edges()
				var es := e[i].get_slice(":", 1).strip_edges() if ":" in e[i] else e[i].strip_edges()
				if _nev.has(hs) and not _nev.has(es):
					_nev[es] = _nev[hs]
	return _nev.get(szo.strip_edges(), "")

static func rajzol(ci: CanvasItem, k: String, p: Vector2, c: Color, ar: Color) -> void:
	for f in 2:
		for y in 9:
			var s: String = KEP[k][y]
			var x := 0
			while x < s.length():
				var h := 0
				while x + h < s.length() and s[x + h] == "#":
					h += 1
				if h > 0:
					ci.draw_rect(Rect2(p.x + x - (1 if f == 0 else 0), p.y - 1 + y - (1 if f == 0 else 0), h + (2 if f == 0 else 0), 3 if f == 0 else 1), ar if f == 0 else c)
				x += maxi(h, 1)
