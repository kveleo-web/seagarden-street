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
	_kijelzo()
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
	Rajz.uj(self, 0, func(r: Rajz): Hatizsak.fold(r, Vector2(158, 184)))      # a széke mellett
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
	_figyelem(dt)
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

# --- figyelem (Virág, 2026-12-29: mi nem játékszerű) ---
# Amerre a játékos néz, azt hallani: a szomszéd asztalt, a hátsót, az esőt vagy a pult rádióját; a többi hátrébb húzódik.
# A fülest a férfi után bármikor visszaveheti. Amit így nem hallott, azt senki nem mondja el még egyszer, és Bluemben sem jön föl.
const HOVA := {"duo": Rect2(92, 128, 100, 74), "tav": Rect2(0, 128, 92, 74), "eso": Rect2(0, 60, 350, 68), "pult": Rect2(352, 60, 128, 140)}
const FEJ := Rect2(202, 150, 26, 24)
var _nezi := ""
var _egerrel := false
var _es: AudioStreamPlayer
var _radio: AudioStreamPlayer
var _tav_p: AudioStreamPlayer
var _kozep := Vector2(239, 186)
var _jart := false      # a férfi már elment
var _levette := 0.0
func _hova_nez() -> String:
	if _piszka and _piszka._sel >= 0:
		return _piszka.dolgok[_piszka._sel].get("hova", "")
	if not _egerrel:
		return ""
	var p := vilag(get_viewport().get_mouse_position())
	for k in HOVA:
		if HOVA[k].has_point(p):
			return k
	return ""

func _figy(k: String) -> float:      # ennyivel hangosabb vagy halkabb, ahogy Bluem figyel
	if _fuleben:
		return -30.0
	return 0.0 if _nezi == "" else 4.0 if _nezi == k else -15.0

func _hallja_oket() -> bool:
	return not _fuleben and _nezi in ["", "duo"]

func _figyelem(dt: float) -> void:
	if _es == null:
		return
	var uj := _hova_nez()
	if uj != _nezi:
		_nezi = uj
		Beall.tetlen = 0.0
	var seb := dt * 26.0
	if _figyel:
		_es.volume_db = move_toward(_es.volume_db, -60.0 if _fuleben else -11.0 if _nezi == "eso" else -34.0, seb)
		_radio.volume_db = move_toward(_radio.volume_db, -60.0 if _fuleben else -15.0 if _nezi == "pult" else -48.0, seb)
		_zaj.volume_db = move_toward(_zaj.volume_db, -46.0 if _fuleben else lerpf(-24.0, -13.0, _falat / 5.0) - (0.0 if _nezi == "" else 7.0), seb)
	if is_instance_valid(_tav_p) and not _csend:
		_tav_p.volume_db = move_toward(_tav_p.volume_db, _hangos() - 3.0 + _figy("tav"), seb)
	_levette = 0.0 if _fuleben else _levette + dt
	if _fuleben and _jart:      # aki visszatette, az most zenét hallgat, nem elakadt
		Beall.tetlen -= dt * 0.66
	_dal.volume_db = move_toward(_dal.volume_db, -9.0 if _fuleben else -32.0 if _levette < 4.0 else -60.0, dt * (60.0 if _fuleben or _levette < 1.0 else 6.0))
	# a sötétedő terem világos foltja kicsit arra húz, amerre néz
	var cel := Vector2(239, 186)
	if HOVA.has(_nezi):
		cel = cel.lerp(HOVA[_nezi].get_center(), 0.32)
	_kozep = _kozep.lerp(cel, 1.0 - exp(-dt * 3.0))
	sotet.set_shader_parameter("kozep", _kozep)

func _fulest() -> void:
	if _foglal or _nyel or _rag:
		return
	_fuleben = not _fuleben
	_bk(0)
	Beall.hang("nesz_dzseki1", -12.0, 1.3)

# megpiszkálható apróság: a fák az ablakon túl
var _level: Array = []
var _piszka: Piszka
const HATTER := "res://art/kantin/kantin_uj.png"
func _apro() -> void:
	_piszka = Piszka.uj(self)
	_piszka.be(FEJ, _fulest, 0.3)
	for q in [["duo", Rect2(136, 150, 16, 16)], ["tav", Rect2(42, 150, 16, 16)], ["pult", Rect2(414, 150, 16, 16)]]:      # billentyűvel ezekre is rá lehet állni; egérrel elég odanézni
		_piszka.be(q[1], func(): pass)
		_piszka.dolgok[-1]["bill"] = true
		_piszka.dolgok[-1]["hova"] = q[0]
	for a in [Rect2(18, 106, 44, 34), Rect2(84, 118, 30, 28), Rect2(174, 98, 44, 36), Rect2(304, 106, 40, 36)]:
		_piszka.be(a, func():      # széllökés kint: levél szakad le a fáról
			Beall.hang("eso", -9.0, 0.7)
			for i in 34:
				_level.append({"p": Vector2(randf_range(a.position.x, a.end.x), randf_range(a.position.y, a.end.y)), "v": Vector2(randf_range(8, 30), randf_range(4, 16)), "f": randf() * TAU, "c": Color(["c25e36", "e08a2a", "802c1e"].pick_random())}))
		_piszka.dolgok[-1]["hova"] = "eso"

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
	_vendegek()
	Rajz.uj(_kocsi, 0, func(r: Rajz):
		for i in 26:      # fényszóró az esőben
			if i % 2 == 0:
				r.p(154 + i * 3, 27 - i * 0.2, 6, 5 + i * 0.7, Color(2.2, 1.9, 1.2, 0.34 * (1.0 - i / 26.0))))

# a hátsó asztaloknál ülők: mesél, hátradől és nevet, a tányérja fölé hajol, az állát támasztja, a telefonját nézi; mindenki a maga idejében mozdul
const VENDEG := [[26, false, 0.0, [[0, 2.6], [1, 0.9], [0, 1.4], [2, 0.7]]], [74, true, 1.7, [[0, 3.8], [1, 1.5], [0, 2.2], [2, 1.1]]], [118, false, 0.6, [[0, 1.9], [1, 0.5], [2, 0.8], [1, 0.4]]], [166, true, 3.1, [[0, 6.5], [1, 2.1], [0, 4.2], [2, 1.2]]], [314, false, 2.2, [[0, 4.4], [1, 0.5], [0, 5.1], [2, 1.6]]]]
func _vendegek() -> void:
	var o := Node2D.new()
	var kep: Texture2D = load("res://art/kantin/vendegek.png")
	var asztal: Texture2D = load("res://art/kantin/kantin_uj.png")
	var ido := [0.0]
	var volt := []
	var allas := func(v: Array) -> int:
		var ossz := 0.0
		for p in v[3]:
			ossz += p[1]
		var t: float = fmod(ido[0] + v[2], ossz)
		for p in v[3]:
			if t < p[1]:
				return p[0]
			t -= p[1]
		return 0
	o.draw.connect(func():
		for i in VENDEG.size():
			var v: Array = VENDEG[i]
			o.draw_set_transform(Vector2(v[0], 145), 0.0, Vector2(-1 if v[1] else 1, 1))
			o.draw_texture_rect_region(kep, Rect2(-32, 0, 64, 64), Rect2(allas.call(v) * 64, i * 64, 64, 64))
		o.draw_set_transform(Vector2.ZERO)
		for x in [33, 125, 321]:      # az asztallap és a tányérok előttük
			var sz := 29 if x == 321 else 33
			o.draw_texture_rect_region(asztal, Rect2(x, 181, sz, 3), Rect2(x, 181, sz, 3)))
	add_child(o)
	var ora := Timer.new()
	ora.wait_time = 0.1
	ora.autostart = true
	ora.timeout.connect(func():
		ido[0] += 0.1
		var most := VENDEG.map(allas)
		if most != volt:
			volt.assign(most)
			o.queue_redraw())
	o.add_child(ora)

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
	"duo_": [[0.0, ["Húszmillió önrész.", "Bleibe verbunden."], ["Twenty million down.", "Bleibe verbunden."]], [0.13, ["Tízes Apgar.", "Jó kezdés."], ["Apgar: ten.", "A good start."]], [0.27, ["Nem saját lakás.", "Saját gyerekszoba."], ["Not your own home.", "Your own bedroom."]], [0.37, ["Három év otthon.", "Így beszéltük meg."], ["Three years at home.", "That's the deal."]], [0.45, ["Kati jól van.", "Persze."], ["Kati is fine.", "Sure."]], [0.57, ["Kertes ház,", "vagy végeztünk."], ["House with a yard,", "or somebody else."]], [0.63, ["Tízet futunk.", "Na jó, ötöt."], ["We run ten.", "All right, five."]], [0.71, ["Ha nem vagyunk ott,", "nem csinálnak semmit."], ["If we're not there,", "nothing gets done."]], [0.8, ["Éjjel nem kelünk.", "Másnap munka."], ["We don't do nights.", "Work tomorrow."]], [0.89, ["Kétszer?", "Kétszer."], ["Twice?", "Twice."]], [0.93, ["A motor marad.", "beliBE"], ["The bike stays.", "beliBE"]]],
	"alfredo_": [[0.0, ["Ötvenezer. Húsz perc.", "Legalább ránk néz."], ["Fifty thousand.", "At least she looks at us."]], [0.11, ["Ez most alfredo?", "Ki van írva."], ["Is this alfredo?", "It's on the sign."]], [0.3, ["Selymes.", "Majonézzel."], ["Smooth.", "With mayo."]], [0.44, ["Zsolti főz.", "Öt doboz cukkini."], ["Zsolti cooks.", "Five boxes of zucchini."]], [0.64, ["Te vagy a legfontosabb.", "Még egy órát."], ["You matter most.", "One more hour."]], [0.93, ["A pogácsa jó volt.", "Anyuka sütötte."], ["The scones were good.", "Mom made them."]]]}
# A mennyezetre szerelt céges kijelző, majdnem falig ér; ugyanaz a reklám fut rajta, mint a nyitó snitten (Virág, 2026-12-29).
const LED := Rect2(14, 5, 452, 50)
func _kijelzo() -> void:
	Rajz.uj(self, 0, func(r: Rajz):
		for x in [40, 150, 320, 430]:      # konzolok a mennyezetig
			r.p(x, 0, 6, 4, Color("3a4058"))
		r.p(LED.position.x - 3, LED.position.y - 3, LED.size.x + 6, LED.size.y + 6, Color("0c0e18"))
		r.p(LED.position.x - 3, LED.end.y + 2, LED.size.x + 6, 1, Color("4a5472"))
		var h := fmod(r.t + 8.8, 15.0)
		var meleg := h >= 8.0 and h < 13.2      # a fénye a gerendán a képpel változik
		r.p(14, 60, 452, 2, Color(0.95, 0.7, 0.35, 0.2) if meleg else Color(0.55, 0.66, 0.95, 0.12)))
	var c := Control.new()
	c.position = LED.position
	c.size = LED.size
	c.clip_contents = true
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	Rajz.uj(c, 0, _kijelzon)      # a nyitó snitt után elölről

# Két reklámkör közé Norbi számlálója is befér (Virág, 2026-12-31: „a frissítős buta humor még több helyen”): a mennyezeten, frissítés gombbal, amit senki nem ér el.
var _norbi := -1.0
func _kijelzon(r: Rajz) -> void:
	if _jart and _norbi < 0.0 and fmod(r.t + 8.8, 15.0) < 0.2:      # két reklámkör határán, amikor Terrence üzenete és a szék már lement
		_norbi = r.t
	var t := fmod(r.t - _norbi, 36.0) if _norbi >= 0.0 else 99.0
	if t > 6.0:
		Reklam.szeles(r, r.t + 8.8)
		return
	r.p(0, 0, 452, 50, Color("1e2234"))      # sötét alapon: ne ez legyen a terem legvilágosabb foltja
	r.p(0, 0, 452, 2, Color("8a5434"))
	Iras.rajzol(r, "0", Vector2(120, 11), Color("d8cfbc"), 3)
	Iras.rajzol(r, Beall.t("op_1"), Vector2(150, 21), Color("8e8aa0"))
	var g := Rect2(322, 14, 90, 22)
	var nyomva := t > 3.0 and t < 3.25      # magától megnyomódik
	r.p(g.position.x, g.position.y + (1.0 if nyomva else 0.0), 90, 22, Color("335856") if nyomva else Color("4a7a78"))
	r.p(g.position.x, g.end.y - 2, 90, 2, Color("335856"))
	var fr := Beall.t("as_abl3")
	Iras.rajzol(r, fr, Vector2(roundf(367 - Iras.szeles(fr) / 2.0), 20), Color("ffeed0"))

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
var _nyel := false
func _feljon(k: String) -> void:
	if _csend:
		return
	_nyel = true      # amíg ezzel küzd, nem eszik, és a jelenet sem érhet véget alatta
	var lenyelte: bool = await Nyel.fut(self, _bluem, k, 5.0, Vector2(238, 142))
	_nyel = false
	if not lenyelte:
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
				# az Apgar-rész közelebbről szól, utána valaki a másik asztalnál megkérdezi, mikorra tervezik a másodikat (Virág, 2026-12-29)
				p.volume_db = move_toward(p.volume_db, -50.0 if _csend else _hangos() + _figy("duo") + (4.5 if b == "duo_" and _hol > 0.09 and _hol < 0.22 else 0.0), dt * (130.0 if _csend else 26.0))
				p.stream_paused = _csend and p.volume_db <= -49.0
			if _csend:
				continue
			ido += dt
			_most = b
			_hol = ido / Beall.hossz(n)
			if b == "duo_" and _hol > 0.14 and not _tizes:      # a tízes
				_tizes = true
				if _hallja_oket() and not _nyel and _figyel:
					Snitt.fut(self, "hatulrol", 2.2)
			if b == "duo_" and _hol > 0.225 and not _masodik:
				_masodik = true
				if Beall.nyelv != "en" and not _fuleben:
					_beszel.append(Beall.szol(self, "kn_18", _hangos() + 2.5))
			if b == "duo_" and _nyi < NYELES.size() and _hol > NYELES[_nyi][0] and _figyel and _falat < FALATOK.size() - 1:
				if _hallja_oket():      # ami nem jutott el hozzá, az nem is jön föl benne
					_feljon(NYELES[_nyi][1])
				_nyi += 1
			if b == t[0]:
				_hallva = minf(1.0, ido / Beall.hossz(n))
			lok += dt
			if lok > 4.5:
				lok = 0.0
				_lok = 0.5

var _tizes := false
var _masodik := false
# tányérok, evőeszközök: hol itt, hol ott, egyre sűrűbben
func _csorgas() -> void:
	while is_inside_tree():
		await var_(randf_range(0.7, 2.6) * lerpf(1.2, 0.6, _falat / 5.0))
		if _figyel and not _csend:
			Beall.hang("tany_%d" % randi_range(1, 5), randf_range(-24.0, -13.0) - (16.0 if _fuleben else 0.0), randf_range(0.85, 1.2))

func _tavoli() -> void:      # a távolabbi asztalok, alattuk
	for i in [17, 19, 20, 21, 22]:
		while _csend:
			await get_tree().process_frame
		if not _figyel and _falat > 0:
			return
		var n := "kn_%d" % i
		_tav_p = Beall.szol(self, n, _hangos() - 3.0 + _figy("tav"))
		_beszel.append(_tav_p)
		await var_(Beall.hossz(n) + 3.0)

# Ahogy a többiek beszélnek, megtelik a levegő (Virág, 2026-12-27): ugyanaz az erőtér, mint a szörnyek körül, csak itt nincs szörny.
# Falatról falatra nő, akkor is, ha Bluem nem eszik tovább; minden mondattal lök egyet. Amikor mindenki elhallgat, a levegő is megáll.
# Az önrész, az Apgar, a futás és a konyhasziget nem bántja, csak untatja: nem irigy (Virág, 2026-12-29). Ilyenkor tiszta a levegő, és az uborkát tologatja.
# Ott sűrűsödik, ahol valakit elintéznek: a „gyerekszoba”, Kati, a „keressen mást”, az éjszakák.
const UNALMAS := [[0.0, 0.22], [0.6, 0.8], [0.87, 1.01]]
var _untan := -1
func _unalmas() -> bool:
	if _most != "duo_" or _csend:
		return false
	for i in UNALMAS.size():
		if _hol >= UNALMAS[i][0] and _hol < UNALMAS[i][1]:
			if _untan != i and _hol > UNALMAS[i][0] + 0.05:
				_untan = i
				_piszkal()
			return true
	return false

func _piszkal() -> void:
	for k in [1, 0, 1, 1, 0]:
		if _rag or _foglal or _nyel or not _figyel:
			return
		_bk(k)
		if k == 1:
			Beall.hang("koppan", -24.0, randf_range(1.5, 1.9))
		await var_(0.3)

var _feszult: Node2D
var _regota := 0.0
var _lok := 0.0
func _levego(dt: float) -> void:
	if _feszult == null:
		return
	if _fuleben:
		_feszult.set_meta("szorny", 0.0)
		return
	_lok = move_toward(_lok, 0.0, dt * 0.35)
	if not _csend:
		_regota += dt
	var cel := 0.3 + 0.32 * _falat + minf(0.8, _regota / 45.0) + _lok
	if _unalmas() or _nezi in ["eso", "pult"]:
		cel *= 0.25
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
	await setal(_ember, 300.0, 112.0)
	_ember.flip_h = true
	_elment = true

# Odaáll elé, mond valamit; a dal alatt nem hallani. Bluem leveszi a fülest, és rászakad a terem.
var _dal: AudioStreamPlayer
var _fuleben := true
var _foglal := false
var _rag := false
func _bk(i: int) -> void:
	_bluem.texture = (KEP_F if _fuleben else KEP)[i]

# Terrence ír (Virág, 2026-12-28: már az első percben legyen ott). A telefon az asztalon fekszik; kattintásra Bluem lefordítja.
const TEL := Vector2(259, 185)
var _irt := 0.0
var _lefordit := false
func _uzenet() -> void:
	_piszka.be(Rect2(TEL - Vector2(5, 8), Vector2(20, 14)), func():
		_lefordit = not _lefordit
		Beall.hang("koppan", -18.0, 1.7), 0.5)
	Rajz.uj(self, 1, func(r: Rajz):
		var el: bool = _irt > 0.0 and _irt < 6.4 and not _lefordit
		var rez := float(int(_irt * 24.0) % 2) if _irt > 0.0 and _irt < 0.5 else 0.0      # rezegve arrébb csúszik
		r.p(TEL.x + rez, TEL.y, 11, 2, Color("12141f"))
		r.p(TEL.x + rez, TEL.y, 11, 1, Color("b8dce0") if el else Color("2c3246")))
	await var_(0.7)
	Beall.hang("ertesites", -13.0)
	Beall.hang("ero_brrt", -20.0, 1.3)
	var lap := Node2D.new()
	ui.add_child(lap)
	Buborek.mer(lap, TEL + Vector2(60, -40))
	lap.draw.connect(func():
		var a := smoothstep(0.1, 0.35, _irt) * (1.0 - smoothstep(6.0, 6.4, _irt)) * (0.0 if _lefordit else 1.0)
		var sz := Beall.t("kn_terr")
		var w := Panelbetu.szeles(sz) + 24
		var h := Vector2(roundf(minf(TEL.x - 14.0, 474.0 - w)), 117)
		if a <= 0.0:
			return
		Buborek.lap(lap, Rect2(h, Vector2(w, 43)), TEL.x + 5 - h.x, a, 1.4)      # a hegye a telefonra mutat
		Panelbetu.rajzol(lap, "Terrence", h + Vector2(12, 9), Color(0.55, 0.8, 0.84, a))
		Panelbetu.rajzol(lap, sz, h + Vector2(12, 24), Color(1.0, 0.95, 0.85, a)))
	while _irt < 6.6:
		_irt += get_process_delta_time()
		lap.queue_redraw()
		await get_tree().process_frame
	lap.queue_free()

func _elviszi() -> void:
	while not _elment or _rag or _irt < 5.0:
		await get_tree().process_frame
	if _fuleben:
		await mond_szoveg(_ember, "…", {"auto": 0.5, "neman": true})
	await mond(_ember, "kn_hiv", {"auto": 0.7})      # az első percben kiderül, hogy ő Bluem (Virág, 2026-12-28)
	while _rag:
		await get_tree().process_frame
	if _fuleben:
		_foglal = true
		_fuleben = false
		_bk(1)
		Beall.hang("nesz_dzseki1", -10.0, 1.3)
		await var_(0.5)
		_foglal = false
	_piszka.dolgok[0].v = 999.0      # amíg vele beszél, nem veszi vissza
	await mond(_ember, "kn_szek", {"auto": 0.9})      # közben ehet
	while _rag:
		await get_tree().process_frame
	_nyel = true
	# amíg Bluem a mondattal küszködik, a férfi a támlánál fogva már kihúzta egy kicsit a széket: látszik, mi múlik rajta (1. kör, 2026-12-31)
	var szx := _szek.position.x
	get_tree().create_timer(0.35, false).timeout.connect(func():
		if _nyel:
			_szek.position.x = szx + 3.0
			Beall.hang("dobban", -17.0, 1.9))
	var lenyelte: bool = await Nyel.fut(self, _bluem, "kn_szek_b", 5.0, Vector2(238, 142))
	_nyel = false
	if lenyelte:
		Beall.hang("dobban", -10.0, 1.5)
		_szek.reparent(_retegek)
		_huzza = true
	else:
		_szek.position.x = szx      # visszatolja
		Beall.hang("dobban", -19.0, 1.7)
		await mond(_ember, "kn_szek_c", {"auto": 0.7})
	_viszi()
	_jart = true
	_piszka.dolgok[0].v = 0.0
	await var_(0.5)
	_asztal()
	if Beall.nyelv != "en":
		_tavoli()

func _viszi() -> void:
	await setal(_ember, -30.0, 62.0)
	if _huzza:
		_szek.visible = false
	_huzza = false
	_ember.visible = false

# Egyetlen engedély van: a kéz és a kattintás is ezt kérdezi. Rágás közben leadott kattintás nem számít.
var _kert := false
var _kez := false      # kint van-e a súgókéz
var _kov := 0          # hányadik falat jön
func _ehet() -> bool:
	return _figyel and not _rag and not _foglal and not _nyel and (_kov < 3 or _jart)

# amit a Space vagy az A most tenne: ha a nyilakkal kiválasztott valamit, akkor nem a falat jön (1. kör, 2026-12-31)
func _gombja() -> String:
	var i := _piszka._sel
	if i < 0 or _piszka.dolgok[i].has("bill"):
		return "sug_falat"
	return "sug_utca" if i == 0 else "sug_megnez"

var _figyel := false
var _zaj: AudioStreamPlayer

func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		_egerrel = true
		_piszka._sel = -1
	super._input(e)      # szünet ikon, súgósáv
	if get_viewport().is_input_handled():
		return
	if _figyel and not _nyel and not e.is_echo() and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_kert = _kert or _ehet()
		get_viewport().set_input_as_handled()

func _run() -> void:
	_zaj = Beall.hurok(self, "kantin_moraj")
	_zaj.volume_db = -44.0
	_es = Beall.hurok(self, "eso")
	_radio = Beall.hurok(self, "radio")
	_radio.pitch_scale = 0.96
	_feszult = Node2D.new()
	add_child(_feszult)
	_feszult.set_meta("szorny", 0.0)      # amíg a dal szól, tiszta a levegő
	szorny(_feszult)
	_dal = AudioStreamPlayer.new()
	_dal.stream = load("res://hang/parkplacc.ogg")
	_dal.volume_db = -30.0
	add_child(_dal)
	_dal.play()
	_dal.finished.connect(func():
		if _figyel:
			_dal.play())
	get_tree().create_timer(4.4, false).timeout.connect(_jon)      # előbb Terrence üzenete
	await Snitt.fut(self, "focista", 6.2)
	_figyel = true
	_csorgas()
	_uzenet()
	_elviszi()
	for i in FALATOK.size():
		if i == 4:      # a széke mellett a hátizsák, benne a könyv
			while _nyel or _csend:
				await get_tree().process_frame
			_foglal = true
			await Snitt.fut(self, "konyv", 2.6)
			_foglal = false
		# Minden kattintás egy falat, csak a második húzza magával a harmadikat; aki siet, az lemarad a beszélgetésről (átnézés, 2026-12-29).
		while true:
			var ehet := _ehet()
			if ehet and (_kert or i == 2):
				break
			var kell := _gombja() if ehet else ""
			if ehet != _kez or (ehet and kell != _sugo_kulcs):
				_kez = ehet
				if ehet or not _nyel:
					sugo(kell)
			if not ehet:
				_kert = false
			await get_tree().process_frame
		_rag = true
		_kert = false
		_kez = false
		sugo("")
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
			_es.stop()
			_dal.stop()
			_radio.stop()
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
		_kov = i + 1
		await var_(0.08)
		_rag = false
