extends Jelenet
# Az 1. fejezet nyitánya: a multis étkező, egy esős őszi hétfő. Bluem egyedül eszik, sietve.
# Minden falatot a játékos ad (Virág, 2026-12-25). A mozdulat falatról falatra gyorsabb, és a terem
# falatonként sötétedik Bluem körül. Aki előre nyom, annak a következő falata rögtön jön.
# A szomszéd asztalok közben élik az életüket: ház, gyerek, hitel. A hangjuk falatról falatra közelebb jön, buborék nincs (Virág, 2026-12-27),
# és valaki elkéri az üres széket Bluem asztalától. Addig fülesben eszik, és a saját dalát hallja; le kell vennie, és rászakad a terem
# (Virág, 2026-12-27: az első percben derüljön ki, mi a tétje annak, amit lenyel). Ha lenyeli, viszik a széket; ha szól, ott marad üresen.
# Az utolsó falatnál (harsanás) az ablak.gd veszi át a képet.

# minden kép egy egész figura: tányérnál, félúton, szájnál
const KEP := [preload("res://art/kantin/bluem_ul_0.png"), preload("res://art/kantin/bluem_ul_1.png"), preload("res://art/kantin/bluem_ul_2.png")]
# falatonként: [egy mozdulat ideje, amíg rág, mielőtt a keze visszamegy]
const FALATOK := [[0.2, 0.75], [0.17, 0.6], [0.14, 0.45], [0.12, 0.33], [0.1, 0.24], [0.09, 0.2]]
const KEP_F := [preload("res://art/kantin/bluem_ul_f_0.png"), preload("res://art/kantin/bluem_ul_f_1.png"), preload("res://art/kantin/bluem_ul_f_2.png")]
const VONAL := 213.0

var sotet: ShaderMaterial
var _bluem: Sprite2D
var _tukor: ColorRect
var _tm: ShaderMaterial

func _ready() -> void:
	super._ready()
	_kep(preload("res://art/kantin/kantin_uj.png"), Vector2.ZERO)
	add_child(Hatas.uj("zapor", [Rect2(0, 64, 350, 108)], 70, [Color(0.75, 0.83, 0.92, 0.32), Color(0.85, 0.9, 0.97, 0.22)]))
	_auto_el()
	legkor({"sotet": 0.0, "kod": Vector2(120, 168), "kod_ero": 0.8, "kod_szin": Color(0.5, 0.58, 0.72)}, 352.0, 0)
	Rajz.uj(self, 0, _level_rajz)
	_osztas()
	Rajz.uj(self, 0, _palatabla)
	_apro()
	var s := ColorRect.new()
	s.size = Vector2(480, 270)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sotet = ShaderMaterial.new()
	sotet.shader = load("res://shaders/sotet.gdshader")
	s.material = sotet
	add_child(s)
	_lampafeny()
	_retegek = Node2D.new()      # aki az asztala mögött jár
	add_child(_retegek)
	_bluem = _kep(KEP_F[0], Vector2(180, 150))
	fenyforras([[Vector2(246, 90), 190.0, Color(1.0, 0.78, 0.46, 1.0)], [Vector2(175, 110), 220.0, Color(0.7, 0.82, 1.0, 0.4)]])      # Bluem lámpája, az esős ablak
	_bluem.material = elfeny_anyag
	var asz := _kep(preload("res://art/kantin/kantin_asztal.png"), Vector2.ZERO)
	_szekek(asz)
	_tukor = ColorRect.new()
	_tukor.position = Vector2(0, VONAL)
	_tukor.size = Vector2(480, 270.0 - VONAL)
	_tukor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tm = ShaderMaterial.new()
	_tm.shader = load("res://shaders/tukor.gdshader")
	_tm.set_shader_parameter("vonal", VONAL)
	_tm.set_shader_parameter("hatar", 0.0)
	_tm.set_shader_parameter("ero", 0.5)
	_tukor.material = _tm
	add_child(_tukor)
	_run()

func _process(dt: float) -> void:
	_levego(dt)
	super._process(dt)
	# közelítéskor a tükörvonal együtt mozog a képpel
	_tm.set_shader_parameter("vonal", roundf(position.y + VONAL * scale.y))
	_tm.set_shader_parameter("mely", 57.0 * scale.y)
	if _huzza:      # maga után húzza
		_szek.position.x = roundf(minf(_szek.position.x, _ember.position.x + 6.0))

func _kep(t: Texture2D, p: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = t
	s.centered = false
	s.position = p
	add_child(s)
	return s

# megpiszkálható apróságok: lámpák, étlapok, poharak, tálak, fák
var _level: Array = []
var _piszka: Piszka
const HATTER := "res://art/kantin/kantin_uj.png"
func _apro() -> void:
	_piszka = Piszka.uj(self)
	for x in [36, 106, 246, 316]:
		var l := Targy.uj(self, HATTER, Rect2(x - 10, 64, 21, 26), [[Rect2(x - 32, 64, 21, 26), Vector2(x - 10, 64)]], PackedVector2Array([Vector2(x - 1, 63), Vector2(x + 2, 63), Vector2(x + 2, 78), Vector2(x + 11, 87), Vector2(x + 11, 90), Vector2(x - 10, 90), Vector2(x - 10, 87), Vector2(x - 1, 78)]), 0)
		_piszka.be(Rect2(x - 10, 76, 21, 13), func():
			l.lok(4.0, 4.0)
			Beall.hang("kattan", -16.0, 1.6), 3.0)
	var poh := Targy.uj(self, HATTER, Rect2(450, 124, 25, 6), [[Rect2(450, 117, 25, 6), Vector2(450, 124)]], PackedVector2Array(), 0)
	poh.alul_all = true
	_piszka.be(Rect2(448, 121, 29, 11), func():
		poh.lok(1.4, 26.0)
		Beall.hang("ding", -18.0, 2.4))
	_piszka.be(Rect2(373, 146, 36, 12), func():      # a tálakból gőz csap föl
		Beall.hang("eso", -16.0, 1.4)
		Mutatvany.szor(self, 0, 60, Rect2(375, 143, 32, 5), Vector2(-4, 4), Vector2(-26, -10), -4.0, 2.2, [Color(1, 0.96, 0.86, 0.6), Color(0.78, 0.86, 0.82, 0.5)], 999.0, 3.0), 2.0)
	for a in [Rect2(18, 106, 44, 34), Rect2(84, 118, 30, 28), Rect2(174, 98, 44, 36), Rect2(304, 106, 40, 36)]:
		_piszka.be(a, func():      # széllökés kint: levél szakad le a fáról
			Beall.hang("eso", -9.0, 0.7)
			for i in 34:
				_level.append({"p": Vector2(randf_range(a.position.x, a.end.x), randf_range(a.position.y, a.end.y)), "v": Vector2(randf_range(8, 30), randf_range(4, 16)), "f": randf() * TAU, "c": Color(["c25e36", "e08a2a", "802c1e"].pick_random())}))

func _level_rajz(r: Rajz) -> void:
	for l in _level:
		l.p += (l.v + Vector2(sin(r.t * 4.0 + l.f) * 16.0, cos(r.t * 3.0 + l.f) * 5.0)) * r.dt
		if l.p.x < 349.0:
			r.p(l.p.x, l.p.y, 2 if sin(r.t * 6.0 + l.f) > 0.0 else 1, 1, l.c)
	_level = _level.filter(func(l): return l.p.y < 171.0)

# A harmadik falatnál az esőben elgurul kint egy kombi, fényszóróval. Senki nem szól róla; két jelenettel később Bluem ül benne.
var _kocsi: Sprite2D
func _auto_el() -> void:
	var c := Control.new()
	c.position = Vector2(0, 64)
	c.size = Vector2(350, 108)
	c.clip_contents = true
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	_kocsi = Sprite2D.new()
	_kocsi.texture = load("res://art/auto/franchia.png")
	_kocsi.centered = false
	_kocsi.position = Vector2(-240, 56)
	_kocsi.modulate = Color(0.42, 0.5, 0.58)
	c.add_child(_kocsi)
	_kep(load("res://art/kantin/vendeg_fejek.png"), Vector2(0, 152))      # a vendégek az autó előtt ülnek
	Rajz.uj(_kocsi, 0, func(r: Rajz):
		for i in 26:      # fényszóró az esőben
			if i % 2 == 0:
				r.p(154 + i * 3, 27 - i * 0.2, 6, 5 + i * 0.7, Color(2.2, 1.9, 1.2, 0.34 * (1.0 - i / 26.0))))

# az ablakosztás és a lámpák az eső előtt
func _osztas() -> void:
	var o := Node2D.new()
	var kep: Texture2D = load("res://art/kantin/kantin_uj.png")
	o.draw.connect(func():
		for x in [0, 70, 140, 210, 280]:
			o.draw_texture_rect_region(kep, Rect2(x, 64, 4, 110), Rect2(x, 64, 4, 110))
		o.draw_texture_rect_region(kep, Rect2(0, 92, 350, 2), Rect2(0, 92, 350, 2))
		for x in [36, 106, 246, 316]:
			o.draw_texture_rect_region(kep, Rect2(x, 64, 1, 14), Rect2(x, 64, 1, 14))
			o.draw_texture_rect_region(kep, Rect2(x - 9, 78, 19, 11), Rect2(x - 9, 78, 19, 11)))
	add_child(o)

# meleg fény Bluem lámpája alatt, lapos, egymásba ülő sávokban
func _lampafeny() -> void:
	var o := Node2D.new()
	o.draw.connect(func():
		for i in 3:
			var f := 9.0 + i * 3.0
			var l := 30.0 + i * 11.0
			var y := 89.0
			while y < 212.0:
				var w := roundf(lerpf(f, l, (y - 89.0) / 123.0))
				o.draw_rect(Rect2(246.0 - w, y, w * 2.0 + 1.0, 1), Color(1.0, 0.76, 0.45, 0.055))
				y += 1.0)
	add_child(o)

# --- a szomszéd asztalok ---
# Csak hallani őket (Virág, 2026-12-27). A mondatok: docs/irodai-foszlanyok.md. Falatról falatra közelebbről és sűrűbben jönnek.
var _falat := 0
var _hallva := 0.0      # mennyi hangzott el a szomszéd asztal beszélgetéséből
var _csend := false
var _beszel: Array = []
func _hangos() -> float:      # falatról falatra közelebb
	return lerpf(-9.0, -3.0, _falat / 5.0) + (1.5 if Beall.hangulat >= 2 else 0.0)

# A pult fölött a három étlap helyén palatábla (Virág, 2026-12-27): amit a szomszéd asztalnál mondanak, krétával felírva, mint céges szlogen.
# Halvány, és a beszélgetéssel együtt íródik át. [mikor (a beszélgetés hányadánál), első sor, második sor]
var _most := ""
var _hol := 0.0
const SZLOGEN := {
	"duo_": [[0.0, ["Húszmillió önrész.", "Bleibe verbunden."], ["Twenty million down.", "Bleibe verbunden."]], [0.11, ["Tízes Apgar.", "Jó kezdés."], ["Apgar: ten.", "A good start."]], [0.22, ["Nem saját lakás.", "Saját gyerekszoba."], ["Not your own flat.", "Your own nursery."]], [0.34, ["Három év otthon.", "Így beszéltük meg."], ["Three years at home.", "That's the deal."]], [0.44, ["Kati jól van.", "Persze."], ["Kati is fine.", "Sure."]], [0.52, ["Kertes ház,", "vagy keressen mást."], ["House with a yard,", "or somebody else."]], [0.6, ["Tízet futunk.", "Na jó, ötöt."], ["We run ten.", "All right, five."]], [0.68, ["Ha nem vagyunk ott,", "nem csinálnak semmit."], ["If we're not there,", "nothing gets done."]], [0.8, ["Éjjel nem kelünk.", "Másnap munka."], ["We don't do nights.", "Work tomorrow."]], [0.87, ["Kétszer?", "Kétszer."], ["Twice?", "Twice."]], [0.93, ["A motor marad.", "beliBE"], ["The bike stays.", "beliBE"]]],
	"alfredo_": [[0.0, ["Ötvenezer. Húsz perc.", "Legalább ránk néz."], ["Fifty thousand.", "At least he looks at us."]], [0.13, ["Ez most alfredo?", "Ki van írva."], ["Is this alfredo?", "It's on the sign."]], [0.3, ["Selymes.", "Majonézzel."], ["Silky.", "With mayo."]], [0.5, ["Zsolti főz.", "Öt doboz cukkini."], ["Zsolti cooks.", "Five boxes of zucchini."]], [0.72, ["Nem rossz ember.", "Hát, ő..."], ["Not a bad person.", "He's just..."]], [0.88, ["A pogácsa jó volt.", "Egy kicsit sós."], ["The biscuits were good.", "A bit salty."]]]}
var _szl := -1
var _szlt := 0.0
func _palatabla(r: Rajz) -> void:
	var a := smoothstep(1.5, 4.0, r.t)
	if a <= 0.0:
		return
	r.p(360, 67, 116, 34, Color(Color("6e4426"), a))
	r.p(360, 67, 116, 1, Color(Color("a46c3e"), a))
	r.p(362, 69, 112, 30, Color(Color("22302f"), a))
	for i in 5:      # letörölt kréta foltja
		r.p(368 + i * 21, 73 + i * 7 % 18, 14, 3, Color(0.8, 0.9, 0.86, 0.05 * a))
	if not SZLOGEN.has(_most):
		return
	var i := 0
	for q in SZLOGEN[_most].size():
		if _hol >= SZLOGEN[_most][q][0]:
			i = q
	if i != _szl:
		_szl = i
		_szlt = 0.0
	_szlt += r.dt if not _csend else 0.0
	var s: Array = SZLOGEN[_most][i][2 if Beall.nyelv == "en" else 1]
	var n := int(_szlt * 13.0)
	for k in 2:
		var sor: String = s[k].left(maxi(0, n - (s[0].length() + 4 if k else 0)))
		if sor != "":
			Iras.rajzol(r, sor, Vector2(roundf(418 - Iras.szeles(s[k]) / 2.0), 74 + k * 12), Color(0.86, 0.94, 0.88, (0.62 if k == 0 else 0.46) * a))

# Ami közben Bluemben feljön (nyel.gd). Ha kimondja, a szomszéd asztal elhallgat, és odanéz; ha lenyeli, beszélnek tovább.
const NYELES := [[0.5, "ny_k2"], [0.85, "ny_k3"]]
var _nyi := 0
func _feljon(k: String) -> void:
	if _csend:
		return
	if not await Nyel.fut(self, _bluem, k, 5.0, Vector2(238, 142)):
		_csend = true
		await get_tree().create_timer(2.6, false).timeout
		_csend = false

func _asztal() -> void:      # a szomszéd asztal, egyben felvéve; újra beülve a másik témával kezdik
	var t := ["duo_", "alfredo_"]
	if Beall.kantin_kor % 2 == 1:
		t.reverse()
	Beall.kantin_kor += 1
	Beall.ment()
	for b in t:
		var n: String = b + Beall.nyelv
		var p := Beall.szol(self, n, _hangos())
		_beszel.append(p)
		var ido := 0.0
		var lok := 0.0
		while ido < Beall.hossz(n) + 0.8:
			await get_tree().process_frame
			if not _figyel and _falat > 0:
				return
			var dt := get_process_delta_time()
			if is_instance_valid(p):      # ha mindenki elhallgat, ők is; onnan folytatják, ahol abbahagyták
				p.volume_db = move_toward(p.volume_db, -50.0 if _csend else _hangos(), dt * (130.0 if _csend or p.volume_db < -12.0 else 6.0))
				p.stream_paused = _csend and p.volume_db <= -49.0
			if _csend:
				continue
			ido += dt
			_most = b
			_hol = ido / Beall.hossz(n)
			if b == "duo_" and _nyi < NYELES.size() and _hol > NYELES[_nyi][0] and _figyel:
				_feljon(NYELES[_nyi][1])
				_nyi += 1
			if b == t[0]:
				_hallva = minf(1.0, ido / Beall.hossz(n))
			lok += dt
			if lok > 4.5:
				lok = 0.0
				_lok = 0.5

func _tavoli() -> void:      # a távolabbi asztalok, alattuk
	for i in range(17, 23):
		while _csend:
			await get_tree().process_frame
		if not _figyel and _falat > 0:
			return
		var n := "kn_%d" % i
		_beszel.append(Beall.szol(self, n, _hangos() - 3.0))
		await var_(Beall.hossz(n) + 3.0)

# Ahogy a többiek beszélnek, megtelik a levegő (Virág, 2026-12-27): ugyanaz az erőtér, mint a szörnyek körül, csak itt nincs szörny.
# Falatról falatra nő, akkor is, ha Bluem nem eszik tovább; minden mondattal lök egyet. Amikor mindenki elhallgat, a levegő is megáll.
var _feszult: Node2D
var _regota := 0.0
var _lok := 0.0
func _levego(dt: float) -> void:
	if _feszult == null or _fuleben:
		return
	_lok = move_toward(_lok, 0.0, dt * 0.35)
	if not _csend:
		_regota += dt
	var cel := 0.3 + 0.32 * _falat + minf(0.8, _regota / 45.0) + _lok
	_feszult.set_meta("szorny", 0.25 if _csend else minf(2.4, cel))

# mindenki elhallgat, és ide figyel
func _elhallgat() -> void:
	_csend = true
	for b in _beszel.slice(1):      # a szomszéd asztal magától halkul (_asztal)
		if is_instance_valid(b) and b.stream is AudioStreamWAV:
			create_tween().tween_property(b, "volume_db", -50.0, 0.35)

# --- az üres szék ---
const SZEK := Rect2(276, 174, 13, 40)
var _retegek: Node2D
var _szek: Node2D
var _ember: AnimatedSprite2D
var _huzza := false
var _elment := false

func _szekek(asz: Sprite2D) -> void:
	var t := asz.texture
	var kep := t.get_image()
	kep.convert(Image.FORMAT_RGBA8)
	var sz := Image.create(13, 40, false, Image.FORMAT_RGBA8)
	for y in 40:
		for x in 13:
			if x == 0 and y < 19:      # ez még az asztallap széle
				continue
			sz.set_pixel(x, y, kep.get_pixel(276 + x, 174 + y))
			kep.set_pixel(276 + x, 174 + y, Color(0, 0, 0, 0))
	asz.texture = ImageTexture.create_from_image(kep)
	_szek = _kep(ImageTexture.create_from_image(sz), SZEK.position)

func _jon() -> void:
	_ember = figura("kollega_nagy", -24.0, 209.0)
	_ember.reparent(_retegek)
	await setal(_ember, 300.0, 74.0)
	_ember.flip_h = true
	_elment = true

# Odaáll elé, mond valamit; a dal alatt nem hallani. Bluem leveszi a fülest, és rászakad a terem.
var _dal: AudioStreamPlayer
var _fuleben := true
var _foglal := false
var _rag := false
func _bk(i: int) -> void:
	_bluem.texture = (KEP_F if _fuleben else KEP)[i]

func _elviszi() -> void:
	while not _elment or _rag:
		await get_tree().process_frame
	_foglal = true
	sugo("")
	_bk(1)
	await mond_szoveg(_ember, "…", {"auto": 0.5, "neman": true})
	_fuleben = false
	_bk(1)
	Beall.hang("nesz_dzseki1", -10.0, 1.3)
	create_tween().tween_property(_dal, "volume_db", -32.0, 0.25)      # a kezéből még ciripel
	create_tween().tween_property(_zaj, "volume_db", -16.0, 0.3)
	await var_(0.5)
	await mond(_ember, "kn_szek", {"auto": 0.9})
	if await Nyel.fut(self, _bluem, "kn_szek_b", 5.0, Vector2(238, 142)):
		_ember.play("nyul")
		await var_(0.35)
		Beall.hang("dobban", -10.0, 1.5)
		_szek.reparent(_retegek)
		_huzza = true
	else:
		await mond(_ember, "kn_szek_c", {"auto": 0.7})
	_viszi()
	create_tween().tween_property(_dal, "volume_db", -60.0, 5.0)
	create_tween().tween_property(_zaj, "volume_db", -25.0, 1.5)
	await var_(0.5)
	_asztal()
	if Beall.nyelv != "en":
		_tavoli()
	_foglal = false

func _viszi() -> void:
	await setal(_ember, -30.0, 62.0)
	if _huzza:
		_szek.visible = false
	_huzza = false
	_ember.visible = false

# egy nyomás előre is eltárolódik, így lehet kapkodni
var _kert := false
var _figyel := false
var _zaj: AudioStreamPlayer

func _input(e: InputEvent) -> void:
	if _figyel and not e.is_echo() and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_kert = true
		get_viewport().set_input_as_handled()

func _run() -> void:
	_zaj = Beall.hurok(self, "kantin_moraj")
	_zaj.volume_db = -44.0
	_feszult = Node2D.new()
	add_child(_feszult)
	_feszult.set_meta("szorny", 0.0)      # amíg a dal szól, tiszta a levegő
	szorny(_feszult)
	_dal = AudioStreamPlayer.new()
	_dal.stream = load("res://hang/parkplacc.ogg")
	_dal.volume_db = -30.0
	add_child(_dal)
	_dal.play()
	create_tween().tween_property(_dal, "volume_db", -9.0, 0.8)
	_jon()
	await var_(1.0)
	_figyel = true
	_elviszi()
	sugo("sug_falat")
	for i in FALATOK.size():
		while true:
			while not _kert or _foglal:
				if _foglal:
					_kert = false
				await get_tree().process_frame
			_kert = false
			# A beszélgetés nem veszhet el (Virág, 2026-12-27): aki előreszalad a kattintással, annál Bluem csak piszkálja az ételt.
			if i < 1 or (not _fuleben and _hallva >= [0.0, 0.0, 0.2, 0.42, 0.64, 0.85][mini(i, 5)]):
				break
			for k in [1, 0, 1, 0]:
				_bk(k)
				if k == 1:
					Beall.hang("koppan", -20.0, randf_range(1.5, 1.9))
				await var_(0.16)
			_kert = false
		if i == 0:
			sugo("")
		_rag = true
		if not _fuleben:
			create_tween().tween_property(_zaj, "volume_db", lerpf(-25.0, -13.0, i / 5.0), 0.6)
		_falat = i
		var f: Array = FALATOK[i]
		var lep := 0.52 / FALATOK.size()
		create_tween().tween_method(func(v: float): sotet.set_shader_parameter("mennyi", v), i * lep, (i + 1) * lep, 0.7)
		if i == 2:
			create_tween().tween_property(_kocsi, "position:x", 420.0, 5.5)
			Beall.hang("eso", -17.0, 0.5)
		_bk(1)
		await var_(f[0])
		_bk(2)
		if i == FALATOK.size() - 1:
			_zaj.stop()
			_figyel = false
			_piszka.el = false
			await var_(0.25)
			_feszult.visible = false
			_zaj.stop()      # a harsanásra minden elnémul
			for b in _beszel:
				if is_instance_valid(b):
					b.stop()
			vege.emit(null)
			return
		await var_(f[1])
		_bk(1)
		await var_(f[0])
		_bk(0)
		_rag = false
		await var_(0.08)
