class_name Jelenet
extends Node2D
# Közös alap a fejezet jeleneteihez: háttér, figurák, séta, beszédbuborék, súgó, irányítás.
# Minden időzítés a játék szünetével együtt áll meg (create_timer(t, false)).

signal vege(eredmeny)

# figuralapok: [SpriteFrames, képkocka-magasság, a láb sora, a figura magassága]
const GYEREK := 48
const FELNOTT := 64
const NAGY := 96   # a közelebbi szobák nagyobb figurái (tools/figurak.js)
const ALAK := {
	"bluem": ["res://art/fejezet1/bluem_ovis.tres", GYEREK],
	"ovis_a": ["res://art/fejezet1/ovis_a.tres", GYEREK],
	"ovis_b": ["res://art/fejezet1/ovis_b.tres", GYEREK],
	"ovis_c": ["res://art/fejezet1/ovis_c.tres", GYEREK],
	"anyu": ["res://art/fejezet1/anyu.tres", FELNOTT],
	"ovono": ["res://art/fejezet1/ovono.tres", FELNOTT],
	"or": ["res://art/fejezet1/or.tres", FELNOTT],
	"felnott": ["res://art/fejezet1/bluem_felnott.tres", FELNOTT],
	"bluem_f0": ["res://art/fejezet1/bluem_f0.tres", FELNOTT],
	"bluem_f1": ["res://art/fejezet1/bluem_f1.tres", FELNOTT],
	"bluem_f2": ["res://art/fejezet1/bluem_f2.tres", FELNOTT],
	"bluem_f3": ["res://art/fejezet1/bluem_f3.tres", FELNOTT],
	"bluem_f4": ["res://art/fejezet1/bluem_f4.tres", FELNOTT],
	"bluem_tini": ["res://art/fejezet1/bluem_tini.tres", FELNOTT],
	"bluem_kamasz": ["res://art/fejezet1/bluem_kamasz.tres", FELNOTT],
	"bluem_top": ["res://art/fejezet1/bluem_top.tres", FELNOTT],
	"bluem_napsz": ["res://art/fejezet1/bluem_napsz.tres", FELNOTT],
	"bluem_felnott_napsz": ["res://art/fejezet1/bluem_felnott_napsz.tres", FELNOTT],
	"bluem_30": ["res://art/fejezet1/bluem_30.tres", FELNOTT],
	"bluem_39": ["res://art/fejezet1/bluem_39.tres", FELNOTT],
	"bluem_37": ["res://art/fejezet1/bluem_37.tres", FELNOTT],
	"apu_dzseki": ["res://art/fejezet1/apu_dzseki.tres", FELNOTT],
	"apu_oreg": ["res://art/fejezet1/apu_oreg.tres", FELNOTT],
	"nagyi_keret": ["res://art/fejezet1/nagyi_keret.tres", FELNOTT],
	"bluem_26": ["res://art/fejezet1/bluem_26.tres", FELNOTT],
	"bluem_24": ["res://art/fejezet1/bluem_24.tres", FELNOTT],
	"bluem_24_kabat": ["res://art/fejezet1/bluem_24_kabat.tres", FELNOTT],
	"berlini_neni": ["res://art/fejezet1/berlini_neni.tres", FELNOTT],
	"berlini_bacsi": ["res://art/fejezet1/berlini_bacsi.tres", FELNOTT],
	"nagydarab": ["res://art/fejezet1/nagydarab.tres", FELNOTT],
	"kalauz": ["res://art/fejezet1/kalauz.tres", FELNOTT],
	"terrence": ["res://art/fejezet1/terrence.tres", FELNOTT],
	"gondnok": ["res://art/fejezet1/gondnok.tres", FELNOTT],
	"vezeto": ["res://art/fejezet1/vezeto.tres", FELNOTT],
	"szomszed_a": ["res://art/fejezet1/szomszed_a.tres", FELNOTT],
	"szomszed_b": ["res://art/fejezet1/szomszed_b.tres", FELNOTT],
	"szomszed_fiu": ["res://art/fejezet1/szomszed_fiu.tres", FELNOTT],
	"vevo_a": ["res://art/fejezet1/vevo_a.tres", FELNOTT],
	"terianyu": ["res://art/fejezet1/terianyu.tres", FELNOTT],
	"neni": ["res://art/fejezet1/neni.tres", FELNOTT],
	"vevo_b": ["res://art/fejezet1/vevo_b.tres", FELNOTT],
	"apu_nyar": ["res://art/fejezet1/apu_nyar.tres", FELNOTT],
	"papa_nyar": ["res://art/fejezet1/papa_nyar.tres", FELNOTT],
	"nagyi_nyar": ["res://art/fejezet1/nagyi_nyar.tres", FELNOTT],
	"anyu_nyar": ["res://art/fejezet1/anyu_nyar.tres", FELNOTT],
	"bluem_strand": ["res://art/fejezet1/bluem_strand.tres", GYEREK],
	"apu_strand": ["res://art/fejezet1/apu_strand.tres", FELNOTT],
	"papa_strand": ["res://art/fejezet1/papa_strand.tres", FELNOTT],
	"nagyi_strand": ["res://art/fejezet1/nagyi_strand.tres", FELNOTT],
	"anyu_strand": ["res://art/fejezet1/anyu_strand.tres", FELNOTT],
	"kollega": ["res://art/fejezet1/kollega.tres", FELNOTT],
	"flida_nola": ["res://art/fejezet1/flida_nola.tres", FELNOTT],
	"flida_ur": ["res://art/fejezet1/flida_ur.tres", FELNOTT],
	"flida_voros": ["res://art/fejezet1/flida_voros.tres", FELNOTT],
	"flida_penz": ["res://art/fejezet1/flida_penz.tres", FELNOTT],
	"elado": ["res://art/fejezet1/elado.tres", FELNOTT],
	"or_arny": ["res://art/fejezet1/or_arny.tres", 160, 130, 48.0 * 1.36],
	"apu_arny": ["res://art/fejezet1/apu_arny.tres", 160, 130, 48.0 * 1.36],
	"apu_nagy": ["res://art/fejezet1/apu_nagy.tres", NAGY, 86, 48.0],
	"anyu_nagy": ["res://art/fejezet1/anyu_nagy.tres", NAGY, 84, 48.0],
	"anyu_nyar_nagy": ["res://art/fejezet1/anyu_nyar_nagy.tres", NAGY, 84, 48.0],
	"ingrid": ["res://art/fejezet1/ingrid_nagy.tres", NAGY, 73, 48.0],
	"heidi": ["res://art/fejezet1/heidi_nagy.tres", NAGY, 67, 48.0],
	"ute": ["res://art/fejezet1/ute_nagy.tres", NAGY, 83, 48.0],
	"kollega_nagy": ["res://art/fejezet1/kollega_nagy.tres", NAGY, 75, 48.0],
	"uwe": ["res://art/fejezet1/uwe_nagy.tres", NAGY, 88, 48.0],
	"bluem_nyar": ["res://art/fejezet1/bluem_nyar_nagy.tres", NAGY, 57, 32.0],
	"bluem_polo": ["res://art/fejezet1/bluem_polo_nagy.tres", NAGY, 57, 32.0],
	"kollega_de": ["res://art/fejezet1/kollega_de.tres", FELNOTT],
	"liftes_hosszu": ["res://art/intermezzo/liftes_hosszu.tres", 160, 136, 48.0 * 1.6],
	"liftes_sal": ["res://art/intermezzo/liftes_sal.tres", 160, 128, 48.0 * 1.6],
	"liftes_kartyas": ["res://art/intermezzo/liftes_kartyas.tres", 160, 130, 48.0 * 1.6],
	"liftes_pufi": ["res://art/intermezzo/liftes_pufi.tres", 160, 132, 48.0 * 1.6],
	"liftes_dobozos": ["res://art/intermezzo/liftes_dobozos.tres", 160, 136, 48.0 * 1.6],
	"liftes_oreg": ["res://art/intermezzo/liftes_oreg.tres", 160, 124, 48.0 * 1.6],
	"liftes_csuklyas": ["res://art/intermezzo/liftes_csuklyas.tres", 160, 132, 48.0 * 1.6],
	"liftes_hatas": ["res://art/intermezzo/liftes_hatas.tres", 160, 126, 48.0 * 1.6],
	"liftes_apuka": ["res://art/intermezzo/liftes_apuka.tres", 160, 130, 48.0 * 1.6],
	"liftes_testes": ["res://art/intermezzo/liftes_testes.tres", 160, 132, 48.0 * 1.6],
	"kollega_kozel": ["res://art/fejezet1/kollega_kozel.tres", 160, 136, 48.0 * 1.6],
	"kollega_de_kozel": ["res://art/fejezet1/kollega_de_kozel.tres", 160, 136, 48.0 * 1.6],
	"elado_kozel": ["res://art/fejezet1/elado_kozel.tres", 160, 136, 48.0 * 1.6],
	"vevo_a_kozel": ["res://art/fejezet1/vevo_a_kozel.tres", 160, 136, 48.0 * 1.6],
	"vevo_b_kozel": ["res://art/fejezet1/vevo_b_kozel.tres", 160, 136, 48.0 * 1.6],
	"ovono_kozel": ["res://art/fejezet1/ovono_kozel.tres", 160, 136, 48.0 * 1.6],
	"neni_kozel": ["res://art/fejezet1/neni_kozel.tres", 160, 136, 48.0 * 1.6],
	"bluem_felnott_kozel": ["res://art/fejezet1/bluem_felnott_kozel.tres", 160, 136, 48.0 * 1.6],
	"bluem_nagy": ["res://art/fejezet1/bluem_nagy.tres", NAGY, 52, 32.0],
}

var ui: CanvasLayer
var _sugo: Node2D
var _sugo_szoveg := ""
var _sugo_a := 0.0

# játékos-irányítás
var jatekos: AnimatedSprite2D
var alak_feny := Color.WHITE   # a jelenet fényéhez igazítja a figurákat (esti konyha, sötétebb pláza)
var _xmin := 0.0
var _xmax := 480.0
var _seb := 40.0
var _futam := 0.45      # hosszabb úton ennyivel gyorsul bele
var _cel := -1.0
var _v := 0.0                  # a játékos pillanatnyi sebessége
var _lendul := 0.0             # mióta megy megállás nélkül
var _puffer: InputEvent        # kattintás vagy Space, ami közben jött, hogy Bluem épp csinált valamit
var _puffer_ido := 0
var _foglalt := false
var helyek: Array = []   # [{x0, x1, fn: Callable, erint: bool, egyszer: bool, volt: bool}]

func _ready() -> void:
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	_sugo = Node2D.new()
	_sugo.draw.connect(_sugo_rajz)
	_sugo.z_index = 20       # semmi nem takarhatja el
	ui.add_child(_sugo)
	var jz := Jelzo.new()
	_jz = jz
	jz.j = self
	ui.add_child(jz)
	Beall.eszkoz.connect(_ujra_sugo)
	Beall.levegoje(self, get_script().resource_path.get_file().get_basename())

# a hosszabb szüneteket egységesen rövidebbre fogja: a csend megmarad, de nem ül le (a háttérben futó időzítők 5 mp fölött vannak)
func var_(t: float) -> void:
	if t > 0.45 and t < 5.0:      # feszesebb (Virág, 2026-12-27 és 28)
		t = 0.45 + (t - 0.45) * 0.42
	await get_tree().create_timer(t, false).timeout

func hatter(tex: Texture2D, meret := 1, z := -10) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.scale = Vector2(meret, meret)
	s.z_index = z
	add_child(s)
	return s

# fényes padló vagy nedves aszfalt a kép aljától a megadott sorig; hatar: ettől balra kint van
func tukor(szel: float, vonal := 213.0, hatar := 0.0, ero := 0.55) -> void:
	var r := ColorRect.new()
	r.position = Vector2(0, vonal)
	r.size = Vector2(szel, 270.0 - vonal)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.z_index = 7
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/tukor.gdshader")
	m.set_shader_parameter("vonal", vonal)
	m.set_shader_parameter("hatar", hatar)
	m.set_shader_parameter("ero", ero)
	r.material = m
	add_child(r)

# légkör (shaders/legkor.gdshader): sötét szélek, köd, por; csak azt kell megadni, ami eltér
func legkor(opt := {}, szel := 480.0, z := 9) -> ShaderMaterial:
	var r := ColorRect.new()
	r.size = Vector2(szel, 270)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.z_index = z
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/legkor.gdshader")
	for k in opt:
		m.set_shader_parameter(k, opt[k])
	r.material = m
	add_child(r)
	return m

# valakinek az árnyéka a falon (shaders/falarnyek.gdshader)
# --- fényforrások és élfény (shaders/elfeny.gdshader) ---
# lista: [[hely, hatósugár, szín (az alfa az erő)], …], legfeljebb négy. Egy közös anyag van jelenetenként, minden figura ezt
# kapja; más réteg is kérheti (elfeny_anyag). A jelenet a fényeket menet közben is átállíthatja ugyanezzel a hívással.
var elfeny_anyag: ShaderMaterial = _elfeny_uj()
static func _elfeny_uj() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/elfeny.gdshader")
	return m

var feny: Feny
func _feny_be() -> Feny:
	if feny == null:
		feny = Feny.new()
		add_child(feny)
	return feny

func fenyforras(lista: Array) -> void:
	_feny_be().lista = lista
	var hol: Array[Vector3] = []
	var szin: Array[Color] = []
	for i in 4:
		var l: Array = lista[i] if i < lista.size() else [Vector2.ZERO, 1.0, Color(0, 0, 0, 0)]
		hol.append(Vector3(l[0].x, l[0].y, l[1]))
		szin.append(l[2])
	elfeny_anyag.set_shader_parameter("feny", hol)
	elfeny_anyag.set_shader_parameter("fenyszin", szin)

# a szörnyalakok és a démonná növő árnyékok maguktól ide kerülnek
var levego := _levego_uj()
func _levego_uj() -> Levego:
	var l := Levego.new()
	l.j = self
	add_child(l)
	return l

var _eroter: Eroter
func szorny(f: Node2D) -> void:
	if _eroter == null:
		_eroter = Eroter.new()
		add_child(_eroter)
	_eroter.forras.append(f)

# Hallott beszélgetés, amitől közben megtelik a levegő (Virág szabálya, 2026-12-27); a végén a levegő is kiürül.
func hallja(nev: String, db: float, ero := 1.0) -> void:
	var f := Node2D.new()
	f.set_meta("szorny", 0.0)
	add_child(f)
	szorny(f)
	var tw := f.create_tween()
	tw.tween_method(func(v: float): f.set_meta("szorny", v), 0.0, ero, Beall.hossz(nev + "_" + Beall.nyelv) * 0.8)
	await Beall.foszlany(self, nev, db)
	f.queue_free()

# Hang egy helyről a jelenetben (Virág, 2026-12-27): ahogy Bluem közeledik, erősödik, és onnan jön, ahol van. tav: ennyi képpontról már nem hallani.
var _ful_: AudioListener2D
func tergi(nev: String, hely: Vector2, db := -8.0, tav := 300.0, magas := 1.0, hova: Node = null) -> AudioStreamPlayer2D:
	var p := AudioStreamPlayer2D.new()
	p.stream = Beall.koros(nev)
	p.position = hely
	p.volume_db = db
	p.max_distance = tav
	p.attenuation = 1.4
	p.panning_strength = 1.6
	p.pitch_scale = magas
	(hova if hova else self).add_child(p)
	p.play(randf() * minf(4.0, p.stream.get_length()))
	return p

# Ami egy-egy helyen magától szól, a tárgy helyéről: [hang, x, y, hangerő, hallótáv, magasság]. Az első lépéskor indul (iranyit).
const TERHANG := {
	"nyaralo": [["hullam", 245, 150, -5.0, 420.0, 1.0], ["tucsok", 216, 196, -15.0, 260.0, 1.0], ["arboc", 236, 128, -15.0, 240.0, 1.0], ["csepp", 22, 150, -11.0, 130.0, 1.2], ["radio", 470, 120, -24.0, 160.0, 1.0]],
	"lepcsohaz": [["varos_t", 14, 214, -4.0, 210.0, 1.0], ["radio", 312, 26, -15.0, 170.0, 0.94], ["kantin_moraj", 282, 118, -13.0, 120.0, 0.8], ["csepp", 262, 250, -9.0, 200.0, 0.9]],
	"lakas": [["varos_t", 190, 110, -6.0, 330.0, 1.0], ["eso", 190, 120, -13.0, 260.0, 1.0], ["zsongas", 394, 200, -12.0, 170.0, 0.8], ["zsongas", 30, 188, -16.0, 130.0, 1.5], ["csepp", 428, 200, -12.0, 130.0, 1.1]],
	"haz": [["eso", 362, 240, -15.0, 150.0, 2.1], ["ora", 292, 206, -16.0, 150.0, 1.0]],
	"otthon": [["eso", 88, 90, -13.0, 330.0, 1.0], ["zsongas", 384, 165, -14.0, 170.0, 0.8], ["eso", 180, 168, -12.0, 190.0, 2.3], ["ora", 306, 62, -12.0, 240.0, 1.0]],
	"ovi": [["ora", 304, 134, -4.0, 330.0, 1.0], ["eso", 130, 140, -13.0, 380.0, 1.0]],
	"ovi_kint": [["morajlas", 108, 70, -10.0, 400.0, 1.0], ["csepp", 214, 200, -6.0, 190.0, 0.8]],
	"bolt": [["plaza", 14, 150, -8.0, 330.0, 1.0], ["zsongas", 440, 110, -14.0, 170.0, 1.2]],
	"asztal": [["motor", 44, 130, -14.0, 190.0, 0.5], ["zsongas", 238, 160, -14.0, 120.0, 1.4], ["zsongas", 380, 160, -14.0, 120.0, 1.3], ["varos_t", 620, 60, -10.0, 420.0, 1.0]],
}
var _terszol := false
var terhangok: Array = []
func _terhang(f: Node2D) -> void:
	var n: String = get_script().resource_path.get_file().get_basename()
	if _terszol or not TERHANG.has(n):
		return
	_terszol = true
	fuleles(f)
	for q in TERHANG[n]:
		terhangok.append(tergi(q[0], Vector2(q[1], q[2]), q[3], q[4], q[5]))
		terhangok[-1].set_meta("db", q[3])
		terhangok[-1].set_meta("mag", terhangok[-1].pitch_scale)

# innentől az ő fülével hallani
func fuleles(f: Node2D) -> void:
	if not is_instance_valid(_ful_):
		_ful_ = AudioListener2D.new()
	if _ful_.get_parent():
		_ful_.get_parent().remove_child(_ful_)
	f.add_child(_ful_)
	_ful_.make_current()

# Túlfújta magát: pasztell illatfelhő megy vele, és akihez közel ér, az elhajol (Virág, 2026-12-27)
func illatos(f: Node2D, m := 1.0) -> void:
	if Beall.illat < 4 or f.has_meta("illat"):
		return
	f.set_meta("illat", true)
	var szem := []
	for i in 64:
		szem.append([randf(), randf_range(-1, 1), randf_range(0.5, 1.2), randi() % 3])
	var hol := [f.position]
	Rajz.uj(self, 4, func(r: Rajz):
		if not is_instance_valid(f):
			return
		hol[0] = hol[0].lerp(f.position, minf(1.0, r.dt * 1.8))      # lemarad kicsit
		for q in szem:
			var u: float = fposmod(q[0] + r.t * 0.11 * q[2], 1.0)
			var p: Vector2 = f.position.lerp(hol[0], u) + Vector2(q[1] * (12.0 + u * 22.0) + sin(r.t * q[2] + q[0] * 9.0) * 4.0, -10.0 - u * 58.0) * m
			var c: Color = [Color("ffb4a0"), Color("f6b85a"), Color("c8a0dc")][q[3]]
			r.p(p.x, p.y, (2 if q[3] else 3) * m, m, Color(c, 0.85 * sin(u * PI))))

var _jz: Node2D      # a csillanások rétege; közelkép alatt nem látszik
func falarnyek(opt := {}, z := -5) -> Sprite2D:
	var s := Sprite2D.new()
	s.z_index = z
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/falarnyek.gdshader")
	for k in opt:
		m.set_shader_parameter(k, opt[k])
	s.material = m
	add_child(s)
	if "demon" in opt:
		szorny(s)
	return s

func arnyek_kovet(s: Sprite2D, f: AnimatedSprite2D, hol: Vector2, nagy: float) -> void:
	var tex: AtlasTexture = f.sprite_frames.get_frame_texture(f.animation, f.frame)
	if s.texture != tex:
		s.texture = tex
		var p := _pontok(tex)
		s.material.set_shader_parameter("fej", p[0])
		s.material.set_shader_parameter("kez", p[1])
		s.material.set_shader_parameter("meret", tex.region.size.x / 64.0)
	s.flip_h = f.flip_h
	s.scale = Vector2.ONE * nagy
	s.offset = f.offset
	s.position = hol

# a fejtető és az elöl lévő kéz helye egy képkockán: onnan nő az árnyék szarva és ujja
static var _pont := {}
func _pontok(tex: AtlasTexture) -> Array:
	var kulcs := "%s%s" % [tex.atlas.resource_path, tex.region.position]
	if _pont.has(kulcs):
		return _pont[kulcs]
	var kep := tex.atlas.get_image()
	if kep.is_compressed():
		kep.decompress()
	var r := Rect2i(tex.region)
	var fejt := Vector2(-1, -1)
	var kez := Vector2(-99, 0)
	for y in r.size.y:
		var x0 := 999
		var x1 := -1
		for x in r.size.x:
			var c := kep.get_pixel(r.position.x + x, y)
			if c.a < 0.5:
				continue
			x0 = mini(x0, x)
			x1 = maxi(x1, x)
			if y > r.size.y * 0.4 and y < r.size.y * 0.72 and x > kez.x and c.r > 0.55 and c.r - c.b > 0.18 and c.g > c.b and c.g < 0.75:
				kez = Vector2(x, y)
		if fejt.x < 0.0 and x1 >= 0:
			fejt = Vector2((x0 + x1 + 1) / 2.0, y)
	if kez.x >= 0.0:
		kez.x += r.position.x
	_pont[kulcs] = [fejt + Vector2(r.position.x, 0), kez]
	return _pont[kulcs]

# Bántó mondatnál az illető árnyéka démonná nő, aztán visszahúzódik (Virág, 2026-12-25).
# Csak az árnyék változik, az ember nem, és szöveg nem beszél róla.
# Tartani kell: fn(u) minden képkockában megkapja, hol tart (0..1). Visszaadja, meddig jutott, mire elengedték.
func _fogja() -> bool:
	return Input.is_action_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func tartva(kulcs: String, ido: float, fn: Callable) -> float:
	var regi := _sugo_kulcs
	sugo(kulcs)
	var t := 0.0
	while not _fogja() and t < 2.2:
		t += get_process_delta_time()
		await get_tree().process_frame
	var u := 0.0
	while _fogja() and u < 1.0:
		u = minf(1.0, u + get_process_delta_time() / ido)
		fn.call(u)
		await get_tree().process_frame
	_puffer = null
	sugo(regi)
	return u

func demon(s: Sprite2D, no := 1.4, tart := 1.2, vissza := 2.2) -> void:
	if s.has_meta("tw") and s.get_meta("tw").is_valid():
		s.get_meta("tw").kill()
	var tw := create_tween().set_trans(Tween.TRANS_SINE)
	s.set_meta("tw", tw)
	tw.tween_property(s.material, "shader_parameter/demon", 1.0, no)
	if tart >= 0.0:
		tw.tween_interval(tart)
		tw.tween_property(s.material, "shader_parameter/demon", 0.0, vissza)

func figura(nev: String, x: float, talp: float, balra := false) -> AnimatedSprite2D:
	var f := AnimatedSprite2D.new()
	f.sprite_frames = load(ALAK[nev][0])
	if nev.ends_with("_arny"):
		szorny(f)
	if nev in Levego.NYUGAT:
		levego.kik.append(f)
	var fh: int = ALAK[nev][1]
	# a lapok talpra vannak állítva (tools/talpra.py): a legalsó festett sor felnőttnél a 60., gyereknél a 45.
	var talp_sor := 45 if fh == GYEREK else 90 if fh == NAGY else 150 if fh == 160 else 60
	f.offset = Vector2(0, fh / 2.0 - (talp_sor + 1))
	f.position = Vector2(x, talp)
	f.flip_h = balra
	f.modulate = alak_feny
	f.material = elfeny_anyag
	f.set_meta("mag", ALAK[nev][2] if fh >= NAGY else 39 if fh == GYEREK else 57)
	# mindenki kicsit más ütemben lélegzik és lép, hogy ne mozogjanak egyszerre
	f.set_meta("tempo", randf_range(0.93, 1.07))
	f.speed_scale = f.get_meta("tempo")
	f.play("idle")
	f.frame = randi() % 2
	f.set_meta("kor", ALAK[nev][3] if fh >= NAGY else KOR_GYEREK if fh == GYEREK else KOR_FELNOTT)
	f.set_meta("kor_alap", f.get_meta("kor"))
	f.set_meta("faz", ALLO)
	f.set_meta("hol", f.position)
	f.add_child(Arnyek.new(fh == GYEREK, 0 if fh < NAGY else 7 if f.get_meta("mag") > 60 else 2))
	if float(f.get_meta("mag", 0.0)) < 90.0 and not get_script().resource_path.get_file().get_basename() in Feny.METSZET:
		var v := Feny.Vetett.new()
		v.f = f
		v.feny = _feny_be()
		f.add_child(v)
	add_child(f)
	_figurak.append(f)
	return f

# --- séta: a képkockát a megtett út adja, nem az idő ---
# Egy teljes kör (két lépés) hossza képpontban; a rajzok ehhez készültek (tools/figurak.js), így a talpon lévő láb áll.
const KOR_FELNOTT := 32.0
const KOR_GYEREK := 64.0 / 3.0
const LEPES_KEP := 16
const ALLO := 0.3        # itt (és 0.8-nál) ér össze a két láb: innen indul és itt áll meg

# --- mélység: aki lejjebb áll, az van közelebb, és ő takar ---
# A figurák egymás közti rajzolási sorrendje a talpuk magasságát követi; a többi réteg (z_index) érintetlen marad.
func _melyseg() -> void:
	var sor: Array = _figurak.filter(func(f): return is_instance_valid(f) and f.get_parent() == self)
	var hely_: Array = sor.map(func(f): return f.get_index())
	var rend := sor.duplicate()
	rend.sort_custom(func(a, b): return a.position.y < b.position.y or (a.position.y == b.position.y and a.get_index() < b.get_index()))
	if rend == sor:
		return
	hely_.sort()
	for i in rend.size():
		move_child(rend[i], hely_[i])
	_figurak = rend

# Útvonal a térben: [Vector2(x, talp), …], x szerint növekvő. Az x-et a séta adja, a talp magasságát ez,
# így a figura megkerüli a bútort, nem átmegy rajta.
func utvonal(f: AnimatedSprite2D, pontok: PackedVector2Array) -> void:
	f.set_meta("ut", pontok)
	f.position.y = _talp(pontok, f.position.x)

static func _talp(p: PackedVector2Array, x: float) -> float:
	for i in range(1, p.size()):
		if x <= p[i].x:
			return lerpf(p[i - 1].y, p[i].y, smoothstep(p[i - 1].x, p[i].x, x)) if x > p[i - 1].x else p[i - 1].y
	return p[p.size() - 1].y

signal lepett(f)         # valaki letette a lábát
var _figurak: Array = []

func _leptet() -> void:
	for f in _figurak.duplicate():
		if not is_instance_valid(f):
			_figurak.erase(f)
			continue
		if f.has_meta("ut") and f.animation == "walk":
			f.position.y = _talp(f.get_meta("ut"), f.position.x)
		var ut: float = f.position.distance_to(f.get_meta("hol"))
		f.set_meta("hol", f.position)
		if f.animation != "walk":
			f.set_meta("faz", ALLO)
			continue
		f.pause()
		var elott: float = f.get_meta("faz")
		var utan: float = elott + ut / float(f.get_meta("kor"))
		f.set_meta("faz", utan)
		f.frame = int(fposmod(utan, 1.0) * LEPES_KEP) % LEPES_KEP
		# sarokérintés: a kör elején és felénél
		if floorf(utan * 2.0 - 0.1) > floorf(elott * 2.0 - 0.1):
			lepett.emit(f)
			var ero: float = f.get_meta("hang", -18.0)
			if ero > -40.0:
				Beall.hang("lepes", ero, randf_range(0.9, 1.1))

func allj(f: AnimatedSprite2D) -> void:
	f.speed_scale = float(f.get_meta("tempo", 1.0))
	if f.animation == "nyul" and f.frame > 2 and f.is_inside_tree():
		f.speed_scale = 1.8
		f.play_backwards("nyul")
		if not f.animation_finished.is_connected(_visszahuzta):
			f.animation_finished.connect(_visszahuzta.bind(f), CONNECT_ONE_SHOT)
		return
	f.position = f.position.round() if not Dupla.be else (f.position * 2.0).round() / 2.0      # menet közben simán csúszik, állva a rajz rácsán áll
	f.play("idle")

func _visszahuzta(f: AnimatedSprite2D) -> void:
	if is_instance_valid(f) and f.animation == "nyul" and f.frame == 0:
		f.speed_scale = float(f.get_meta("tempo", 1.0))
		f.play("idle")

# A feje fölötti pont képernyő-koordinátában (kamerával is).
var valasz_x := 14.0      # a választék bal széle
var valasz_y := 8.0
func fej(f: Node2D) -> Vector2:
	var v := get_viewport().get_canvas_transform() * (f.position + Vector2(0, -float(f.get_meta("mag", 0.0))))
	return v + Vector2(f.get_meta("buborek_x", 0.0), -3)   # oldalra tolható, hogy ne takarja a másikat

# Közelítés minőségromlás nélkül (Virág, 2026-12-27): a kamera csak egész nagyításra ugrik, így minden képpont egyforma marad;
# az ugrást az előző kép áttűnése takarja el.
func ugrik(kam: Camera2D, z: float, p: Vector2, ido := 0.4) -> void:
	var l := CanvasLayer.new()
	l.layer = 9
	var k := TextureRect.new()
	k.texture = ImageTexture.create_from_image(get_viewport().get_texture().get_image()) if DisplayServer.get_name() != "headless" else null
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.size = Vector2(480, 270)
	k.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	l.add_child(k)
	add_child(l)
	var fel := Vector2(240, 135) / z
	kam.zoom = Vector2(z, z)
	kam.position = p.clamp(fel, Vector2(480, 270) - fel).round()
	# előbb elsötétül, aztán nyílik: két különböző nagyítás sosem látszik egymáson (2026-12-29, a „kettős expozíció” után)
	var tw := l.create_tween()
	tw.tween_property(k, "modulate", Color(0.03, 0.03, 0.05), minf(0.2, ido * 0.4))
	tw.tween_callback(func(): k.texture = null)
	tw.tween_callback(func():
		var f := ColorRect.new()
		f.color = Color(0.03, 0.03, 0.05)
		f.size = Vector2(480, 270)
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_child(f)
		create_tween().tween_property(f, "color:a", 0.0, ido * 0.6))
	tw.tween_interval(ido * 0.6 + 0.05)
	tw.tween_callback(l.queue_free)

func kepernyo(v: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * v

func vilag(v: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform().affine_inverse() * v

# --- kamera: közelebb, a követett figurával együtt mozog ---
var kamera: Camera2D
var kovet: Node2D
var _kam_y := 135.0
var _kam_kit: Node2D
var _kam_ut := 0.0
var _kam_ido := 9.0
func kamerat(zoom: float, y: float, kit: Node2D, w := 480) -> void:
	kamera = Camera2D.new()
	kamera.zoom = Vector2(zoom, zoom)
	kamera.limit_left = 0
	kamera.limit_right = w
	kamera.limit_top = 0
	kamera.limit_bottom = 270
	kamera.position_smoothing_enabled = true
	kamera.position_smoothing_speed = 4.0
	_kam_y = y
	kovet = kit
	kamera.position = Vector2(kit.position.x, y)
	add_child(kamera)
	kamera.make_current()
	kamera.reset_smoothing()

func mond_szoveg(f: Node2D, szoveg: String, opt := {}) -> void:
	var b := Buborek.new()
	ui.add_child(b)
	await b.mond(szoveg, fej(f) if f else opt.get("hol", Vector2(240, 60)), opt)

func _oldalrol(nev: String, x: float, db: float) -> void:
	var p := AudioStreamPlayer2D.new()
	p.stream = Beall.hangja(nev)
	p.volume_db = db + AnyuSorok.db(nev)
	p.max_distance = 4000.0
	p.attenuation = 0.5
	p.panning_strength = 1.4
	add_child(p)
	p.global_position = get_viewport().get_canvas_transform().affine_inverse() * Vector2(x, 135)
	p.finished.connect(p.queue_free)
	p.play()

func _terben(nev: String, f: Node2D, messze: float, db: float) -> void:
	var p := AudioStreamPlayer2D.new()
	p.stream = Beall.hangja(nev)
	p.volume_db = db + AnyuSorok.db(nev)
	p.max_distance = messze
	p.attenuation = 1.3
	f.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

# Ami anyu körül szól (tools/otthonzaj_hang.py). Amíg beszél, közelebb jön: ott áll mellette.
var _anyuzaj: AudioStreamPlayer
var _anyudb := -20.0
func anyuzaj(nev: String, db: float) -> void:
	_anyudb = db
	_anyuzaj = Beall.hurok(self, nev, randf() * 20.0)
	create_tween().tween_property(_anyuzaj, "volume_db", db, 1.5)

func _anyu_szol(ido: float) -> void:
	if _anyuzaj == null:
		return
	var tw := create_tween()
	tw.tween_property(_anyuzaj, "volume_db", _anyudb + 6.0, 0.3)
	tw.tween_interval(ido)
	tw.tween_property(_anyuzaj, "volume_db", _anyudb, 1.6)

func mond(f: Node2D, kulcs: String, opt := {}) -> void:
	if fules and f != null and f != jatekos and Beall.fulesben:      # hozzá szólnak: leveszi
		fules.vesz(false)
	var b := Buborek.new()
	ui.add_child(b)
	if f and f.has_meta("buborek_x"):
		opt = opt.merged({"tolt": f.get_meta("buborek_x")})
	if Beall.felolvasva(kulcs):      # a buborék megvárja a végét
		if f == null or f == get("anyu") or f == get("_anyu"):
			_anyu_szol(Beall.hossz(Beall.sorhang(kulcs)))
		if f == null and opt.has("hol"):      # aki nem látszik, onnan hallatszik, ahol a buboréka van
			_oldalrol(Beall.sorhang(kulcs), opt.hol.x, opt.get("db", -5.0))
		elif opt.has("messze") and f != null:      # a világban a helye: ahogy Bluem távolodik, halkul (a szám: hol nem hallani már)
			_terben(Beall.sorhang(kulcs), f, opt.messze, opt.get("db", -5.0))
		else:
			Beall.szol(self, Beall.sorhang(kulcs), opt.get("db", -5.0))
		opt = opt.merged({"neman": true, "auto": maxf(opt.get("auto", 1.0), Beall.hossz(Beall.sorhang(kulcs)) - Beall.t(kulcs).length() / Beall.betutempo())}, true)
	await b.mond(Beall.t(kulcs), fej(f) if f else opt.get("hol", Vector2(240, 60)), opt)

# Odasétál: nekilendül, lassít, és összezárt lábbal áll meg (a lépéshossz az útra igazodik).
func setal(f: AnimatedSprite2D, x: float, seb := 32.0, hangos := true) -> void:
	var tav: float = abs(x - f.position.x)
	if tav < 1.0:
		return
	if seb >= 30.0 and seb <= 60.0:
		seb *= 1.33
	var alap: float = f.get_meta("kor_alap")
	f.set_meta("kor", tav / maxf(0.5, roundf(tav / alap * 2.0) / 2.0))
	f.set_meta("faz", ALLO)
	var regi: float = f.get_meta("hang", -18.0)
	if not hangos:
		f.set_meta("hang", -80.0)
	var ir := signf(x - f.position.x)
	f.flip_h = ir < 0.0
	f.play("walk")
	var v := 10.0
	while is_instance_valid(f):
		await get_tree().process_frame
		if not is_inside_tree() or not is_instance_valid(f):
			return
		if get_tree().paused:
			continue
		var dt := minf(get_process_delta_time(), 0.05)
		var maradt: float = abs(x - f.position.x)
		v = minf(minf(v + 240.0 * dt, seb), maxf(sqrt(2.0 * 240.0 * maradt), minf(seb, 12.0)))
		if maradt <= v * dt:
			f.position.x = x
			break
		f.position.x += ir * v * dt
	await get_tree().process_frame
	if is_instance_valid(f):
		f.set_meta("kor", alap)
		f.set_meta("hang", regi)
		allj(f)

# --- súgó: halvány sor a kép alján, a saját betűkkel ---
var _sugo_kulcs := ""
func _ujra_sugo() -> void:
	if _sugo_kulcs != "":
		_sugo_szoveg = Beall.sugo(_sugo_kulcs)
		_sugo.queue_redraw()

func sugo(kulcs: String) -> void:
	_sugo_kulcs = kulcs
	_sugo_szoveg = Beall.sugo(kulcs) if kulcs != "" else ""
	_sugo_t = 0.0
	if _sugo:      # ha az előző sor még látszik, helyben cserélődik
		_sugo.queue_redraw()

# Ami az egér gombja is egyben, az mindig ott van. A többi egyszer látszik néhány másodpercig, utána csak akkor jön vissza, ha a játékos elakadt.
var _sugo_t := 0.0
func _sugo_lep(dt: float) -> void:
	_sugo_t += dt
	var cel := 0.0
	if _sugo_kulcs != "" and _sugo_szoveg != "":
		var ismeri: bool = Beall.sugott.has(_sugo_kulcs)
		if (_sugo_kulcs in ITT and Beall.eger) or _sugo_kulcs in SUGO_MARAD or (not ismeri and _sugo_t < 6.0) or minf(Beall.tetlen, _sugo_t) > (11.0 if ismeri else 9.0):
			cel = 1.0
		if _sugo_t > 6.0:
			Beall.sugott[_sugo_kulcs] = true
	if _sugo_a != cel:
		_sugo_a = move_toward(_sugo_a, cel, dt * 2.0)
		_sugo.queue_redraw()

func _sugo_rajz() -> void:
	if _sugo_szoveg == "" or _sugo_a <= 0.0:
		return
	if _sugo_kulcs == "sug_kinal":      # a világos fólia fölött is olvasható
		var w := Iras.sugo_szeles(_sugo_szoveg)
		_sugo.draw_rect(Rect2(480 - w - 13, 250, w + 13, 17), Color(0.05, 0.04, 0.08, 0.75 * _sugo_a))
	Iras.sugosor(_sugo, _sugo_szoveg, 472, 255, _sugo_a)

# --- játékos-irányítás ---
func iranyit(f: AnimatedSprite2D, xmin: float, xmax: float, seb := 40.0) -> void:
	jatekos = f
	_xmin = xmin
	_xmax = xmax
	_seb = seb * (1.8 if seb >= 40.0 else 1.55)      # a szándékosan lassú séta marad lassú
	_futam = 0.45 if _seb > 60.0 else 0.0
	_lendul = 0.0
	_cel = -1.0
	_terhang(f)
	if fules == null and f.sprite_frames.resource_path.ends_with("/bluem_felnott.tres") and not get_script().resource_path.get_file() in ["lakas.gd", "kor_lakas.gd", "utca.gd", "hivas.gd", "panel.gd", "seta.gd"]:
		fules = Fules.ad(self)
var fules: Fules

func elenged() -> void:
	if jatekos:
		allj(jatekos)
	jatekos = null
	_v = 0.0

var _kam_elore := 0.0
# Forduláskor és lendületből megálláskor egy kis por száll fel a lába alól.
var _labporok := []
var _labpor_rajz: Node2D
func _labpor(ir: float) -> void:
	if _labpor_rajz == null:
		_labpor_rajz = Node2D.new()
		_labpor_rajz.z_index = 6
		_labpor_rajz.draw.connect(func():
			for p in _labporok:
				_labpor_rajz.draw_rect(Rect2((p[0] as Vector2).round(), Vector2(p[3], 1)), Color(0.86, 0.84, 0.88, 0.42 * (1.0 - p[2]))))
		add_child(_labpor_rajz)
	for i in 5:
		_labporok.append([jatekos.position + Vector2(randf_range(-3, 3), -1), Vector2(ir * randf_range(6, 26), randf_range(-13, -3)), 0.0, 1 + i % 2])

# ha megáll, és nem figyel oda, kicsit összeesik; aztán eszébe jut, és kihúzza magát
var _osszeesik := 0.0
func _kihuz(dt: float) -> void:
	if not Beall.itelet or jatekos == null or not jatekos is AnimatedSprite2D or jatekos.has_meta("mag"):
		return
	var all: bool = jatekos.animation != "walk"
	if not jatekos.has_meta("off"):
		jatekos.set_meta("off", jatekos.offset.y)
	_osszeesik = _osszeesik + dt if all else 0.0
	jatekos.offset.y = jatekos.get_meta("off") + (1.0 if _osszeesik > 2.4 and _osszeesik < 4.2 else 0.0)
	if _osszeesik > 4.2 and _osszeesik - dt <= 4.2:
		Beall.hang("nesz_dzseki1", -20.0, 1.3)

func _process(delta: float) -> void:
	_leptet()
	_kihuz(delta)
	if not _labporok.is_empty():
		for p in _labporok:
			p[0] += p[1] * delta
			p[1] *= 1.0 - 2.5 * delta
			p[2] += delta * 2.2
		_labporok = _labporok.filter(func(p): return p[2] < 1.0)
		_labpor_rajz.queue_redraw()
	_melyseg()
	if kamera and kovet:
		# menet közben kicsit előrenéz, arra, amerre Bluem tart
		# ha megáll, a kép is ott marad: nem csúszik vissza utána magától
		if absf(_v) > 20.0:
			_kam_elore = move_toward(_kam_elore, 34.0 * signf(_v), delta * 46.0)
		elif _foglalt:
			_kam_elore = move_toward(_kam_elore, 0.0, delta * 9.0)
		# ha mást kezd követni, lassan indul és lassan ér oda, nem rántja át a képet
		if kovet != _kam_kit:
			if _kam_kit != null:
				_kam_ut = kamera.position.x - _kam_elore - kovet.position.x
				_kam_ido = 0.0
			_kam_kit = kovet
		_kam_ido += delta
		var ut := _kam_ut * (1.0 - smoothstep(0.0, 0.7 + minf(0.9, absf(_kam_ut) / 260.0), _kam_ido))
		kamera.position = Vector2(kovet.position.x + _kam_elore + ut, _kam_y)
	if jatekos == null or _foglalt:
		_v = 0.0
		return
	var irany := Input.get_axis("balra", "jobbra")
	# nyomva tartott gomb: akkor is követi az egeret, ha a lenyomás óta Bluem megállt vagy megnézett valamit
	if _nyomva < 0.0 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_nyomott += delta
		if _nyomott > 0.3:
			_nyomva = 0.0
			_nyomas_hely = Vector2(-999, -999)
	else:
		_nyomott = 0.0
	if _nyomva >= 0.0:
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_nyomva = -1.0
		elif get_viewport().get_mouse_position().distance_to(_nyomas_hely) > 10.0 or (_cel < 0.0 and _celhely.is_empty()):
			var mx: float = vilag(get_viewport().get_mouse_position()).x
			_celhely = {}
			_cel = clamp(mx, _xmin, _xmax)
	if abs(irany) > 0.1:
		_cel = -1.0
		_celhely = {}
	elif _cel >= 0.0:
		irany = sign(_cel - jatekos.position.x)
		if abs(_cel - jatekos.position.x) < maxf(2.0, _seb * delta * 0.75):      # lassú gépen nagyobbat lép: ne járjon ide-oda a cél körül
			if absf(_cel - jatekos.position.x) >= 2.0:
				jatekos.position.x = _cel
			_cel = -1.0
			irany = 0.0
			if not _celhely.is_empty():
				_hely(_celhely)
				return
	if irany != 0.0:
		if _v * irany < 0.0:
			_labpor(signf(_v))
			_v = 0.0
			_lendul = 0.0
		# hosszabb úton, vagy ha nyomva tartják, belelendül (a szándékosan lassú séta marad lassú)
		_lendul = minf(_lendul + delta, 1.0)
		var gyors := 1.0 + (_futam * smoothstep(0.25, 0.7, _lendul) if _futam > 0.0 and (_cel < 0.0 or absf(_cel - jatekos.position.x) > 30.0) else 0.0)
		_v = move_toward(_v, irany * _seb * gyors, 700.0 * delta)
		_megy(delta)
	elif _v != 0.0:
		if _lendul > 0.75:
			_labpor(signf(_v))
		# befejezi a lépést: összezárt lábbal áll meg, nem félúton
		var hatra: float = fposmod(ALLO - float(jatekos.get_meta("faz")), 0.5) * float(jatekos.get_meta("kor"))
		_lendul = 0.0
		_v = move_toward(_v, signf(_v) * 45.0, 900.0 * delta)
		if hatra > 5.0 or hatra < absf(_v) * delta * 1.5:
			_v = 0.0
			allj(jatekos)
		else:
			_megy(delta)
	elif jatekos.animation == "walk":
		allj(jatekos)
	# érintésre induló helyek
	for h in helyek:
		if h.erint and not h.volt and jatekos.position.x >= h.x0 and jatekos.position.x <= h.x1:
			_hely(h)
			return

func _megy(delta: float) -> void:
	var x: float = clamp(jatekos.position.x + _v * delta, _xmin, _xmax)
	if x == jatekos.position.x:
		_v = 0.0
		allj(jatekos)
		return
	jatekos.position.x = x
	jatekos.flip_h = _v < 0.0
	if jatekos.animation != "walk":
		jatekos.play("walk")

func _unhandled_input(e: InputEvent) -> void:
	if jatekos == null or _foglalt:
		if jatekos != null and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
			_puffer = e
			_puffer_ido = Time.get_ticks_msec()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		# kattintás egy helyre: odasétál, és ott magától megnézi; lenyomva tartva követi az egeret
		var x: float = vilag(e.position).x
		_celhely = hely_itt(vilag(e.position))
		if not _celhely.is_empty() and (_celhely.klikk.has_area() or _celhely.ter.has_area()):
			x = clampf(x, _celhely.x0 + 3.0, _celhely.x1 - 3.0)
		_nyomva = 0.0
		_nyomas_hely = e.position
		if not _celhely.is_empty() and jatekos.position.x >= _celhely.x0 and jatekos.position.x <= _celhely.x1:
			_hely(_celhely)
			return
		_cel = clamp(x, _xmin, _xmax)
		return
	if e.is_action_pressed("ok"):
		var h := hely_kozel()
		if not h.is_empty():
			get_viewport().set_input_as_handled()
			_hely(h)

# Ha a játékos sokáig nem nyúl hozzá: Bluem magától odamegy a következő dologhoz, végül a kijárathoz. Igaz, ha volt mit csinálnia.
func magatol() -> bool:
	for sz in [self, ui]:
		for c in sz.get_children():
			if c is not Jelenet and c.has_method("magatol") and not c.is_queued_for_deletion():
				return c.magatol()
	if jatekos == null or _foglalt:
		return false
	if _cel >= 0.0:
		return true
	var jo := {}
	var pont := 1e9
	for h in helyek:
		if h.has("rejtett") or h.volt:
			continue
		var x: float = clampf((h.x0 + h.x1) / 2.0, _xmin, _xmax)
		var q := absf(x - jatekos.position.x) + (4000.0 if h.apro and not h.fo else 2000.0 if h.erint else 0.0)
		if q < pont:
			pont = q
			jo = h
	if jo.is_empty():
		return false
	if jatekos.position.x >= jo.x0 and jatekos.position.x <= jo.x1:
		_hely(jo)
		return true
	_celhely = {} if jo.erint else jo
	_cel = clampf((jo.x0 + jo.x1) / 2.0, _xmin, _xmax)
	return true

var _celhely := {}
var _nyomva := -1.0
var _nyomott := 0.0
var _nyomas_hely := Vector2.ZERO
func hely_itt(v: Vector2) -> Dictionary:
	for h in helyek:      # a rejtett dolgok csak akkor, ha tényleg rájuk kattint
		if h.ter.has_area() and not h.erint and not (h.egyszer and h.volt) and h.ter.has_point(v):
			return h
	for h in helyek:
		if h.klikk.has_area() and not h.erint and not (h.egyszer and h.volt) and h.klikk.has_point(v):
			return h
	for h in helyek:
		if not h.apro and not h.ter.has_area() and not h.erint and not (h.egyszer and h.volt) and v.x >= h.x0 and v.x <= h.x1:
			return h
	return {}

# Amihez elég a szeme és a szája, attól nem áll meg: a „menet” jelű helyeknél közben tovább lehet sétálni.
var _menetben := false
var _menetkov := {}
func _hely(h: Dictionary) -> void:
	if h.has("menet"):
		_menetkov = h      # ha még az előzőnél tart, ez jön utána
		if _menetben:
			return
		_menetben = true
		while not _menetkov.is_empty():
			var m := _menetkov
			_menetkov = {}
			m.volt = true
			await m.fn.call()
			if not is_inside_tree() or jatekos == null:
				_menetkov = {}
		_menetben = false
		return
	_foglalt = true
	_cel = -1.0
	_celhely = {}
	_nyomva = -1.0
	h.volt = true
	if h.has("mit"):
		Beall.cimkek += 1
	allj(jatekos)
	_puffer = null
	await h.fn.call()
	_foglalt = false
	# a kattintás nem vész el: ha a végén kattintott tovább, rögtön indul
	if _puffer is InputEventMouseButton and Time.get_ticks_msec() - _puffer_ido < 700 and jatekos != null and is_inside_tree():
		_unhandled_input(_puffer)
	_puffer = null

# jel: erre a pontra kerül a fénypont (világkoordináta)
var jelek: Array = []      # nyilak olyan jelenetben, ahol Bluem nem sétál (képernyő-koordináta)
func hely(x0: float, x1: float, fn: Callable, erint := false, egyszer := false, jel := Vector2.ZERO) -> void:
	helyek.append({"jel": jel if jel != Vector2.ZERO else Vector2((x0 + x1) / 2.0, 140.0), "x0": x0, "x1": x1, "fn": fn, "erint": erint, "egyszer": egyszer, "volt": false, "ter": Rect2(), "klikk": Rect2(), "apro": false, "fo": not erint})      # fo: ez viszi tovább a történetet, meleg fényű (jelzo.gd)

# Ami nem hat a történetre, azt semmi nem jelzi (Virág, 2026-12-27: a megnézendők felét kivenni). Ha valaki magától rákattint, megmozdul.
func diszlet(x0: float, x1: float, fn: Callable, klikk: Rect2, jel := Vector2.ZERO, egyszer := false) -> void:
	targy(x0, x1, fn, klikk, jel, egyszer)
	helyek[-1]["rejtett"] = true

# Megpiszkálható apróság (Mutatvany): közelről csillan meg rajta a fénypont; egérrel a klikk területre kell kattintani.
func targy(x0: float, x1: float, fn: Callable, klikk: Rect2, jel := Vector2.ZERO, egyszer := false) -> void:
	hely(x0, x1, fn, false, egyszer, jel if jel != Vector2.ZERO else klikk.get_center())
	helyek[-1].klikk = klikk
	helyek[-1].apro = true
	helyek[-1].fo = false

# amit a Space most megfogna: a legközelebbi közepű hely, amelyikben Bluem áll (a rejtettek is, de azokat semmi nem jelzi)
func hely_kozel() -> Dictionary:
	var jo := {}
	var d := 999.0
	if jatekos == null:
		return jo
	var x := jatekos.position.x
	for h in helyek:
		if h.erint or h.has("rejtett") or (h.egyszer and h.volt) or x < h.x0 or x > h.x1:
			continue
		var q := absf(x - (h.x0 + h.x1) / 2.0)
		if q < d:
			d = q
			jo = h
	if jo.is_empty():      # egy lépésnyi ráhagyás: nem kell képpontra odaállni
		for h in helyek:
			if h.erint or h.has("rejtett") or h.ter.has_area() or (h.egyszer and h.volt):
				continue
			var q := maxf(h.x0 - x, x - h.x1)
			if q < 9.0 and q < d:
				d = q
				jo = h
	if jo.is_empty():      # végül a jelöletlen apróságok: billentyűvel is megmozdulnak, ha épp ott áll (Virág, 2026-12-30)
		for h in helyek:
			if h.has("rejtett") and not (h.egyszer and h.volt) and x >= h.x0 and x <= h.x1:
				return h
	return jo

# Rejtett lehetőség: nincs nyíl, nincs súgó, nincs gomb Bluem feje fölött (Virág, 2026-12-25: „csomó minden ne legyen obvious”).
# ter: a tárgy helye a képen; fölötte az egér kézre vált, billentyűvel ott állva a Space működik.
func rejtett(x0: float, x1: float, fn: Callable, ter: Rect2, egyszer := false) -> void:
	hely(x0, x1, fn, false, egyszer)
	helyek[-1].ter = ter

# Várakozás egy gombnyomásra (Space / A / kattintás).
signal _nyomas
var _var_nyomas := false
func var_nyomas() -> void:
	_var_nyomas = true
	await _nyomas

var bemenet := Callable()   # az időzített pillanat figyelője

# Egérrel a jobb alsó súgósor gomb is: ami ott „Itt: …”, az jobb kattintásnak számít.
# A jobb felső két vonal a szünet.
const SUGO_MARAD := ["sug_kiad", "sug_parna", "sug_kinal", "sug_szo", "sug_ruha", "sug_kosar", "sug_krampi"]      # aki ezt nem tudja, nem jut ki belőle
const ITT := ["sug_uborka", "sug_krem", "sug_para", "sug_vitrin"]
const SZUNET_HELY := Rect2(458, 0, 22, 20)
var jobb := false      # jobb kattintás volt
func _input(e: InputEvent) -> void:
	if e.is_pressed() and not e.is_echo() and not e.has_meta("magatol"):
		Beall.tetlen = 0.0      # a közelképek elnyelik a gombot, mielőtt a Beall látná; enélkül 35 mp után a játékos keze alól is továbblépne
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_RIGHT:
			jobb = true
			if _sugo_kulcs == "sug_para":
				get_viewport().set_input_as_handled()      # hátradől; ne nyíljon meg a szünet
		elif e.button_index == MOUSE_BUTTON_LEFT and SZUNET_HELY.has_point(e.position):
			get_viewport().set_input_as_handled()
			var sz := InputEventAction.new()
			sz.action = "szunet"
			sz.pressed = true
			Input.parse_input_event(sz)
			return
		elif e.button_index == MOUSE_BUTTON_LEFT and _sugo_a > 0.5 and _sugo_szoveg != "" and Iras.sugo_talal(_sugo_szoveg, 472, 255, e.position) > 0:
			get_viewport().set_input_as_handled()
			for le in [true, false]:
				var b := InputEventKey.new()
				b.physical_keycode = Iras.sugo_talal(_sugo_szoveg, 472, 255, e.position) as Key
				b.keycode = b.physical_keycode
				b.pressed = le
				Input.parse_input_event(b)
			return
		elif e.button_index == MOUSE_BUTTON_LEFT and _sugo_kulcs in ITT and e.position.y > 250.0 and e.position.x > 474.0 - Iras.szeles(_sugo_szoveg):
			get_viewport().set_input_as_handled()
			var j := InputEventMouseButton.new()
			j.button_index = MOUSE_BUTTON_RIGHT
			j.pressed = true
			j.position = get_viewport().get_screen_transform() * e.position
			j.global_position = j.position
			Input.parse_input_event(j)
			var fel := j.duplicate()
			fel.pressed = false
			Input.parse_input_event(fel)
			return
	if bemenet.is_valid():
		bemenet.call(e)
		if e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed):
			get_viewport().set_input_as_handled()
		return
	if _var_nyomas and (e.is_action_pressed("ok") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)):
		_var_nyomas = false
		get_viewport().set_input_as_handled()
		_nyomas.emit()
