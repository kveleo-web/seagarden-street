extends Node
# A demó gyökere: címkép, menü, szünet, és az 1. fejezet sorrendje.
# kantin -> átcsúszás -> hátul az autóban -> a határ -> FLIDA -> az ovi előtt -> ovi -> otthon -> ma, a plázában (és a boltban)
# -> intermezzo: lift, halasbódé 1987 (a végén a homokvár), folyosó
# -> 2. fejezet: német telefon, nyaraló, puszta, a hívás -> a ház (1988) -> 3. fejezet: a levél, az óra, a fiús ház, az otthoni gép, a tábor, a szóló, a betárcsázós gép, az évek -> vége.
# Esc / B: szünetmenü. „Vissza a címképhez”: újratölti a jelenetet.

const KANTIN := preload("res://scenes/kantin_01.tscn")
const ATCSUSZAS := preload("res://scenes/atcsuszas_01.tscn")

var _szin: Node
var _sotet: ColorRect
var _menu: Menu
var _cim: Node2D
var _fut := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_szin = Node.new()
	_szin.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_szin)
	var l := CanvasLayer.new(); l.layer = 20; add_child(l)
	_sotet = ColorRect.new()
	_sotet.color = Color(0.03, 0.03, 0.05)
	_sotet.size = Vector2(480, 270)
	_sotet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Átmenet: a sötét nem egyszerre halványul, hanem pöttyönként nyílik ki középről, mint a szem (dither).
	var arny := Shader.new()
	arny.code = """shader_type canvas_item;
float bayer(ivec2 p) { int x = p.x ^ p.y; return float(((x & 1) << 5) | ((p.y & 1) << 4) | ((x & 2) << 2) | ((p.y & 2) << 1) | ((x & 4) >> 1) | ((p.y & 4) >> 2)) / 64.0; }
void fragment() {
	vec2 p = floor(UV * vec2(480.0, 270.0));
	float t = length((p - vec2(240.0, 150.0)) / vec2(290.0, 205.0));
	float k = COLOR.a * 1.75 - 0.75 + 0.75 * clamp(t, 0.0, 1.0);
	COLOR.a = COLOR.a >= 0.999 ? 1.0 : step(bayer(ivec2(p)) + 0.008, k);
}"""
	var anyag := ShaderMaterial.new(); anyag.shader = arny
	_sotet.material = anyag
	l.add_child(_sotet)
	var ml := CanvasLayer.new(); ml.layer = 30; add_child(ml)
	_menu = Menu.new()
	ml.add_child(_menu)
	_menu.inditas.connect(_indit)
	_menu.folytatas.connect(_folytat)
	_menu.fomenu.connect(func(): get_tree().paused = false; get_tree().reload_current_scene())
	# tesztelésre: index.html#otthon=3 közvetlenül egy jelenettel indul (a játékos nem látja)
	if OS.has_feature("web"):
		var h := str(JavaScriptBridge.eval("location.hash")).trim_prefix("#")
		if h != "":
			var p := h.split("=")
			_fut = true
			_menu.visible = false
			if p[0] == "tanc":
				await _tanc()
				get_tree().reload_current_scene()
				return
			if p[0] in ["kozjatek", "masodik"]:
				if p[0] == "kozjatek":
					await _kozjatek()
				await _nyaralo()
				get_tree().reload_current_scene()
				return
			if p[-1] in ["allattal", "allatnelkul"]:      # próbához: megsimogatta-e a kutyát
				Beall.allat = p[-1] == "allattal"
				Beall.patko = Beall.allat
				p.resize(p.size() - 1)
			var n = _uj(p[0])
			if p.size() > 1:
				if p[1] == "csendes":
					n.csendes = true
				elif p[1] == "nemkoszont":
					n.koszont = false
				elif p[1] in ["fogat", "vissza", "gyorsan", "evek", "patkos", "tuzes", "halas", "nappal", "osszeall", "indul", "ejjel", "masodik", "harmadik", "babaval", "hatul", "allomas", "bent", "targyalo", "este"]:
					n.set(p[1], true)
				elif p[1] in ["naplok", "lama", "macska", "ora"]:
					n.lap = p[1]
				elif p[1] == "homok":
					n.csak_homok = true
				elif p[1] == "szenya":
					n.szenya = true
				elif "szavak" in n:
					n.szavak = Array(p[1].split(","))
				else:
					n.feloldas = int(p[1])
			await _jelenet(n)
			get_tree().reload_current_scene()
			return
	_cimkep()

func _cimkep() -> void:
	_cim = Node2D.new()
	_szin.add_child(_cim)
	var t := Sprite2D.new(); t.texture = load("res://art/auto/hatar.png"); t.centered = false; _cim.add_child(t)
	Ablak.hataror(_cim, 0)
	var k := Sprite2D.new(); k.texture = load("res://art/auto/franchia.png"); k.centered = false; k.position = Vector2(168, 156); k.modulate = Color(0.86, 0.84, 0.94); _cim.add_child(k)
	var r := ColorRect.new(); r.color = Color(0.03, 0.03, 0.06, 0.35); r.size = Vector2(480, 270); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; _cim.add_child(r)
	_cim.add_child(Ceger.new())
	_menu.nyit("cim")
	Beall.hatterhang("motor", -18.0)
	await _vilagosit(1.2)

func _unhandled_input(e: InputEvent) -> void:
	if _fut and (e.is_action_pressed("szunet") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT)) and not get_tree().paused:
		get_tree().paused = true
		_menu.nyit("szunet")
		get_viewport().set_input_as_handled()

func _folytat() -> void:
	_menu.visible = false
	get_tree().paused = false

func _sotetit(t := 0.8) -> void:
	var tw := create_tween()
	tw.tween_property(_sotet, "color:a", 1.0, t)
	await tw.finished

func _vilagosit(t := 0.8) -> void:
	var tw := create_tween()
	tw.tween_property(_sotet, "color:a", 0.0, t)
	await tw.finished

# az elején, sötétben: hanggal érdemes. Bármelyik gombbal továbbléphető.
func _hangsor() -> void:
	var n := Node2D.new()
	_menu.get_parent().add_child(n)
	n.draw.connect(func():
		for i in 2:
			var s := Beall.t(["hang_sor", "hang_sor2"][i])
			Iras.rajzol(n, s, Vector2(240 - Iras.szeles(s) / 2, 122 + i * 20), Color("efe6d0") if i == 0 else Color("8e887c")))
	n.modulate.a = 0.0
	create_tween().tween_property(n, "modulate:a", 1.0, 0.5)
	var ido := 0.0
	while ido < 2.2 and not (ido > 0.6 and Input.is_action_just_pressed("ok")):
		await get_tree().process_frame
		ido += get_process_delta_time()
	var tw := create_tween()
	tw.tween_property(n, "modulate:a", 0.0, 0.4)
	await tw.finished
	n.queue_free()

func _indit() -> void:
	_menu.visible = false
	_fut = true
	Beall.fulesben = false
	Beall.csend()
	await _sotetit(0.6)
	_cim.queue_free()
	await _hangsor()
	match _menu.honnan:      # fejezetválasztó a címképen
		2:
			await _nyaralo()
			await _jelenet(_uj("haz"))
			await _tanc()
			_vege()
		4:
			await _jelenet(_uj("haz"))
			await _tanc()
			_vege()
		8:
			await _jelenet(_uj("hivas"))
			await _este()
			_vege()
		9:
			await _este()
			_vege()
		7:
			await _jelenet(_uj("vonat"))
			await _jelenet(_uj("hazateres"))
			await _jelenet(_uj("asztal"))
			await _jelenet(_uj("hivas"))
			await _este()
			_vege()
		6:
			await _jelenet(_uj("asztal"))
			await _jelenet(_uj("hivas"))
			await _este()
			_vege()
		5:
			await _jelenet(_uj("hazateres"))
			await _jelenet(_uj("asztal"))
			await _jelenet(_uj("hivas"))
			await _este()
			_vege()
		3:
			await _tanc(_menu.jelenet)
			_vege()
		_:
			await _fejezet()

# Időfelirat a jelenet elején: a jelenben mindig ugyanaz a hétfő. Ahol nem tudni, mikor vagyunk, ott nincs (a tábornál szándékosan).
const MIKOR := {"kantin": "hetfo", "auto": "1988", "ovi_kint": "masnap", "jelen": "hetfo", "nemet": "hetfo", "nyaralo": "nyar", "haz": "pentek", "level": "hetfo", "asztal": "hetfo", "hivas": "hetfo", "lepcsohaz": "hetfo"}
var _mikor: Sprite2D
func _idofelirat(n: Node) -> void:
	var nev: String = n.get_script().resource_path.get_file().get_basename()
	if not MIKOR.has(nev):
		return
	var f: String = "res://art/cim/%s.png" % MIKOR[nev]
	if not ResourceLoader.exists(f):
		f = "res://art/cim/%s_%s.png" % [MIKOR[nev], Beall.nyelv]
	if is_instance_valid(_mikor):
		_mikor.queue_free()
	var s := Sprite2D.new()
	_mikor = s
	s.texture = load(f)
	s.centered = false
	s.position = Vector2(20, 20)
	_menu.get_parent().add_child(s)
	s.modulate.a = 0.0
	var tw := s.create_tween()
	tw.tween_property(s, "modulate:a", 1.0, 0.5)
	tw.tween_interval(2.4)
	tw.tween_property(s, "modulate:a", 0.0, 0.9)
	tw.tween_callback(s.queue_free)

func _jelenet(n: Node) -> Variant:
	_szin.add_child(n)
	_idofelirat(n)
	await _vilagosit(0.9)
	var e = await n.vege
	await _sotetit(0.9)
	Beall.csend()
	n.queue_free()
	await get_tree().create_timer(0.4, false).timeout
	return e

func _fejezet() -> void:
	# kantin és átcsúszás
	Beall.hatterhang("zsongas", -10.0)
	var k := KANTIN.instantiate()
	_szin.add_child(k)
	_idofelirat(k)
	await _vilagosit(1.2)
	await k.vege
	Beall.hang("harsanas", -2.0)
	Beall.hatterhang("", 0)
	var a = _uj("uvegen_at")
	a.kantin = k
	_szin.add_child(a)
	await a.vege
	# ugyanaz a kép megy tovább, elsötétülés nélkül
	var hatul = _uj("hatul")
	hatul.szel = a.szel
	_szin.add_child(hatul)
	a.queue_free()
	k.queue_free()
	await hatul.vege
	await _sotetit(0.3)
	var szenya: bool = not hatul.evett
	hatul.queue_free()
	Beall.csend()
	await _jelenet(_uj("auto"))
	var szavak: Array = await _jelenet(_uj("flida"))
	var feloldas := 1
	var koszont: bool = await _jelenet(_uj("ovi_kint"))
	var o = _uj("ovi")
	o.szavak = szavak
	var ovi = await _jelenet(o)
	var h = _uj("otthon")
	h.szavak = szavak
	h.koszont = koszont
	h.szenya = szenya
	h.csendes = ovi == "jo"
	var otthon = await _jelenet(h)
	if ovi != "jo":
		feloldas = 2 if otthon == "jo" else 3
	var j = _uj("jelen")
	j.feloldas = feloldas
	if await _jelenet(j):
		var b = _uj("bolt")
		b.feloldas = feloldas
		await _jelenet(b)
	await _kozjatek()
	await _nyaralo()
	await _jelenet(_uj("haz"))
	await _tanc()
	_vege()

# 1987: lift, halasbódé, folyosó
func _kozjatek() -> void:
	var li = _uj("lift")
	_szin.add_child(li)
	await _vilagosit(0.9)
	await li.vege
	# a hal képe átér a következő jelenetbe, elsötétülés nélkül
	var hb = _uj("halasbode")
	hb.halrol = true
	_szin.add_child(hb)
	li.queue_free()
	await hb.vege
	await _sotetit(0.9)
	Beall.csend()
	hb.queue_free()
	await get_tree().create_timer(0.4, false).timeout
	await _jelenet(_uj("folyoso"))

# 2. fejezet: német telefon a folyosón -> nyaraló, anyu kérdése -> póni, fogat vagy marad -> a hívás a jelenben
func _nyaralo() -> void:
	Tuske.van = false
	await _jelenet(_uj("nemet"))
	var hova: String = await _jelenet(_uj("nyaralo"))
	if hova != "marad":
		var p = _uj("puszta")
		p.fogat = hova == "fogat"
		await _jelenet(p)
	var n = _uj("nemet")
	n.vissza = true
	await _jelenet(n)

# 3. fejezet: a levél -> az óra -> a fiús ház -> az otthoni gép -> a tábori mozi -> a szóló -> a betárcsázós gép (docs/fejezetek/05-tancora.md)
func _tanc(innen := 0) -> void:
	if innen == 0:
		var l = _uj("level")
		_szin.add_child(l)
		_idofelirat(l)
		await _vilagosit(0.9)
		await l.vege
		# a kollégák feje átér a következő jelenetbe, elsötétülés nélkül
		var o = _uj("ora")
		_szin.add_child(o)
		l.queue_free()
		await o.vege
		await _sotetit(0.3)
		Beall.csend()
		o.queue_free()
	elif innen == 1:
		await _jelenet(_uj("ora"))
	if innen <= 2:
		await _jelenet(_uj("vendeg"))
	if innen <= 3:
		await _jelenet(_uj("gep"))
	if innen <= 4:
		await _jelenet(_uj("tabor"))
	if innen <= 5:
		await _jelenet(_uj("szolo"))
	await _jelenet(_uj("pc"))
	var ev = _uj("ora")
	ev.evek = true
	await _jelenet(ev)
	await _jelenet(_uj("vonat"))
	await _jelenet(_uj("hazateres"))
	await _jelenet(_uj("asztal"))
	await _jelenet(_uj("hivas"))
	await _este()

# hétfő este: a gangos ház udvarán át haza
func _este() -> void:
	await _jelenet(_uj("utca"))      # gyalog a villamosig: nincs autója
	await _jelenet(_uj("lepcsohaz"))
	await _jelenet(_uj("lakas"))

func _uj(nev: String) -> Node:
	var n := Node2D.new()
	n.set_script(load("res://scripts/%s.gd" % nev))
	return n

func _vege() -> void:
	_fut = false
	var v := Node2D.new()
	v.draw.connect(func():
		v.draw_rect(Rect2(0, 0, 480, 270), Color(0.03, 0.03, 0.05))
		# amit a játékos az otthoni gépen rajzolt
		if Beall.rajz.size() == RajzProg.W * RajzProg.H:
			v.draw_rect(Rect2(182, 20, 116, 68), Color("38333f"))
			for y in RajzProg.H:
				for x in RajzProg.W:
					v.draw_rect(Rect2(184 + x * 2, 22 + y * 2, 2, 2), RajzProg.SZINEK[Beall.rajz[y * RajzProg.W + x]])
		v.draw_texture_rect_region(Ceger.KEP, Rect2(240 - Ceger.KEP.get_width() / 2, 74, Ceger.KEP.get_width(), Ceger.H), Rect2(0, Ceger.H, Ceger.KEP.get_width(), Ceger.H))
		var s2 := Beall.t("vege1")
		Iras.rajzol(v, s2, Vector2(240 - Iras.szeles(s2) / 2, 148), Color("a8a090"))
		var s3 := Beall.sugo("sug_tovabb")
		Iras.rajzol(v, s3, Vector2(240 - Iras.szeles(s3) / 2, 230), Color("6e6874")))
	_szin.add_child(v)
	await _vilagosit(1.2)
	await get_tree().create_timer(1.0, false).timeout
	while true:
		await get_tree().process_frame
		if Input.is_action_just_pressed("ok") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			break
	await _sotetit(0.8)
	get_tree().reload_current_scene()
