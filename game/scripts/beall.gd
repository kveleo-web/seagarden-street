extends Node
# Beállítások és közös szolgáltatások (autoload: Beall).
# Nyelv, hangerő, szövegtempó, teljes képernyő; mentés a user:// mappába.
# Itt jönnek létre az irányítás akciói is (billentyű, egér, kontroller), és itt szólnak a hangok.

const ANYU := ["sz_hr_honnan", "sz_hr_honnan_en", "sz_hr_v_johetek", "sz_hr_v_johetek_en", "sz_hr_v_kerdezzem", "sz_hr_v_kerdezzem_en", "sz_hr_v_szeretnem", "sz_hr_v_szeretnem_en", "sz_hr_v_semmit", "sz_hr_v_semmit_en", "sz_hr_v_semmi", "sz_hr_v_semmi_en", "sz_hr_tilt", "sz_hr_tilt_en", "sz_hr_masanya", "sz_hr_masanya_en", "sz_hr_v_nemmegyek", "sz_hr_v_nemmegyek_en", "sz_hp_na", "sz_hp_na_en", "sz_hp_v_lovak", "sz_hp_v_lovak_en", "sz_hp_v_lanyok", "sz_hp_v_lanyok_en", "sz_hp_v_milyen", "sz_hp_v_milyen_en", "sz_hp_v_sose", "sz_hp_v_sose_en", "sz_hp_v_nemtetszik", "sz_hp_v_nemtetszik_en", "sz_hp_v_messze", "sz_hp_v_messze_en", "sz_n_a5c", "sz_n_a5c_en", "sz_n_a5n", "sz_n_a5n_en", "sz_haz_k1", "sz_haz_k1_en", "sz_haz_k3", "sz_haz_k3_en", "sz_haz_k5", "sz_haz_k5_en", "sz_haz_k6", "sz_haz_k6_en", "sz_ht_szep", "sz_ht_szep_en", "sz_n_a5_d", "sz_n_a5_d_en", "sz_n_a1_d", "sz_n_a1_d_en", "sz_n_a3_d", "sz_n_a3_d_en", "sz_n_r0_d", "sz_n_r0_d_en", "sz_n_r3_d", "sz_n_r3_d_en", "sz_n_r4_d", "sz_n_r4_d_en", "sz_h_puszta2_d", "sz_h_puszta2_d_en", "sz_hp_majd_d", "sz_hp_majd_d_en", "sz_hr_tilt_d", "sz_hr_tilt_d_en", "sz_szob_v1_d", "sz_szob_v1_d_en", "sz_szob_haz_d", "sz_szob_haz_d_en", "sz_haz_b2_d", "sz_haz_b2_d_en", "sz_haz_k6_d", "sz_haz_k6_d_en", "sz_ht_a7_d", "sz_ht_a7_d_en", "sz_ht_k4_d", "sz_ht_k4_d_en", "sz_h_r1_d", "sz_h_r1_d_en"]      # a felvételükre várnak; ami már megvan, az szól
const BESZED := ["sz_f_a1_en", "sz_f_a1b_en", "sz_f_hivas_en", "sz_f_a3_en", "sz_h_1", "sz_h_1_en", "sz_h_3", "sz_h_3_en", "sz_h_5", "sz_h_5_en", "sz_h_jo3", "sz_h_jo3_en", "sz_h_neni", "sz_h_neni_en", "sz_hp_majd", "sz_hp_majd_en", "sz_hp_v_semmi", "sz_hp_v_semmi_en", "sz_h_r1", "sz_h_r1_en", "sz_h_r2", "sz_h_r2_en", "sz_haz_fent3", "sz_haz_fent3_en", "sz_haz_lent4", "sz_haz_lent4_en", "sz_haz_egy1", "sz_haz_egy1_en", "sz_haz_f2", "sz_haz_f2_en", "sz_haz_h2", "sz_haz_h2_en", "sz_haz_s1", "sz_haz_s1_en", "sz_haz_s3", "sz_haz_s3_en", "sz_haz_be2", "sz_haz_be2_en", "sz_haz_fogmosas", "sz_haz_fogmosas_en", "sz_haz_b1", "sz_haz_b1_en", "sz_haz_b2", "sz_haz_b2_en", "sz_szob_v1", "sz_szob_v1_en", "sz_szob_v4", "sz_szob_v4_en", "sz_szob_ej", "sz_szob_ej_en", "sz_szob_haz", "sz_szob_haz_en", "sz_szob_mita", "sz_szob_mita_en", "sz_pc_szamla", "sz_pc_szamla_en", "sz_pc_kit2", "sz_pc_kit2_en", "sz_pc_level", "sz_pc_level_en", "sz_pc_elromlott", "sz_pc_elromlott_en", "sz_pc_vissza", "sz_pc_vissza_en", "sz_vd_menjunk", "sz_vd_menjunk_en", "sz_vd_indulunk", "sz_vd_indulunk_en", "sz_vd_utolso", "sz_vd_utolso_en", "sz_ht_a1", "sz_ht_a1_en", "sz_ht_c1", "sz_ht_c1_en", "sz_ht_t1", "sz_ht_t1_en", "sz_ht_b2", "sz_ht_b2_en", "sz_ht_c0", "sz_ht_c0_en", "sz_ht_c2", "sz_ht_c2_en", "sz_ht_a6", "sz_ht_a6_en", "sz_ht_a7", "sz_ht_a7_en", "sz_ht_b4", "sz_ht_b4_en", "sz_ht_a2", "sz_ht_a2_en", "sz_ht_a3", "sz_ht_a3_en", "sz_ht_a5", "sz_ht_a5_en", "sz_ht_k1", "sz_ht_k1_en", "sz_ht_k4", "sz_ht_k4_en", "sz_ht_jo2", "sz_ht_jo2_en", "sz_ht_c4", "sz_ht_c4_en", "sz_a_anyu1", "sz_a_anyu2", "sz_h_puszta2", "sz_h_puszta2_en", "sz_p_1", "sz_p_2", "sz_p_3", "sz_p_4", "sz_p_5", "sz_p_6", "sz_p_uwe", "sz_as_v1", "sz_as_v2", "sz_as_v3", "sz_as_v1_en", "sz_as_v2_en", "sz_as_v3_en", "sz_n_i1", "sz_n_i0", "sz_n_i2", "sz_n_i3", "sz_n_i4", "sz_n_i5", "sz_n_i6", "sz_n_h1", "sz_n_h2", "sz_n_h3", "sz_n_h4", "sz_n_h5", "sz_n_h6", "sz_n_h7", "sz_n_h8", "sz_n_h9", "sz_n_g1b", "sz_n_u1", "sz_n_u2", "sz_n_u3", "sz_n_u4", "sz_n_u5", "sz_n_w1", "sz_n_w2", "sz_n_g1", "sz_n_g2", "sz_n_g3", "sz_n_a0", "sz_n_a5", "sz_n_a1", "sz_n_a2", "sz_n_a3", "sz_n_r0", "sz_n_r1", "sz_n_r2", "sz_n_r3", "sz_n_r4", "sz_n_a0_en", "sz_n_a5_en", "sz_n_a1_en", "sz_n_a2_en", "sz_n_a3_en", "sz_n_r0_en", "sz_n_r1_en", "sz_n_r2_en", "sz_n_r3_en", "sz_n_r4_en", "sz_f_a1", "sz_f_a1b", "sz_f_hivas", "sz_f_a2", "sz_f_a3", "sz_f_a3b", "sz_f_a3c", "sz_f_a4", "sz_f_a5", "sz_f_o1", "sz_f_o2", "sz_f_o3", "flida_penz1", "flida_penz2", "flida_duft", "kn_17", "kn_18", "kn_19", "kn_20", "kn_21", "kn_22",
	"sz_d_1", "sz_d_2", "sz_d_3", "sz_d_4", "sz_d_5", "sz_d_6", "sz_d_7", "sz_d_8", "sz_d_9", "sz_d_10", "sz_d_11",
	"sz_d_h1", "sz_d_h1b", "sz_d_h2", "sz_d_h2b", "sz_d_h3", "sz_d_h3b", "sz_d_h4"]      # tools/iroda_hang.py
const FOSZLANY := ["duo_hu", "duo_en", "alfredo_hu", "alfredo_en", "lift_hu", "lift_en", "koltozes_hu", "koltozes_en", "folyoso_hu", "folyoso_en", "tinder_hu", "tinder_en", "csillam", "lap_hu", "lap_en", "taps_hu", "taps_en", "vonat_hu", "vonat_en", "lepcso_hu", "lepcso_en", "lepcso_fal_hu", "lepcso_fal_en"]      # hallott beszélgetések, egy-egy fájlban
signal valtozott
var lepcso_hol := -1.0      # hol tartanak a szomszédok, amikor Bluem becsukja az ajtót (lepcsohaz.gd → lakas.gd)
signal eszkoz            # billentyűről kontrollerre váltott, vagy vissza

const FAJL := "user://beallitasok.cfg"
const TEMPOK := [18.0, 33.0, 55.0]   # betű / mp: lassú, közepes, gyors

var nyelv := "hu"
var kantin_kor := 0      # hányadszor ül be az ebédlőbe: felváltva más beszélgetésbe csöppen
var hangero := 7        # 0..10
var tempo := 1          # 0..2
var valasz := 0         # 0: ráérős, 1: szoros idő a válaszokra
var teljes := false
# Hangulat (Virág, 2026-12-27): 0 világosabb (gyengébb szörnyek, alig csúszik a kép), 1 normál, 2 sötét (fakó, tompa, teljes erővel nyom)
var hangulat := 1
const NYOMAS := [0.35, 1.0, 2.0, 2.7]
var rajz := PackedByteArray()   # amit a játékos az otthoni gépen rajzolt (56×32 szín), a vége-képen visszajön
var rajza := 0         # a gyerekkori rajza: 1 megmutatta a vendégeknek (a szülei falán lóg), 2 megtartotta (a sajátján) (gep.gd)
var krampi := false    # anyu kérésére lerajzolta Krampuszt, amikor már nem volt meg (krampirajz.gd)
var kathe := false     # megtalálta nagyi dobozában Käthe levelét (hazateres.gd)
var robogo := false    # találkozott a robogós fiúval: onnantól jön a rossz érzés (jelek.gd)
var elrakta := 0       # Terrence hány dolgot rakott már el a lakásban (lakas.gd)
var felallt := false   # egyszer már fölállította Bluemet a gép mellől
var noveny := false     # Terrence anyukájától kapott növényt, elszáradt a krémek közt (panel.gd, noveny.gd)
var levele := 0        # Käthe levele: 1 Bluem hazavitte, 2 visszatette, 3 megmutatta anyunak (hazateres.gd, lakas.gd)
var greti := false     # megnyitotta apu gépén a greti.msg-ot (pc.gd); aki bármelyiket látta, Terrence telefonjára is odanéz (lakas.gd)
var kiallt := false    # megmondta, hogy nem Zsolti rontotta el (asztal.gd); este derül ki, mi lett belőle (lakas.gd)
var patko := false      # a pusztán szerezte; otthon ott van a falán
var nyelt := 0         # hány mondatot nyelt le (nyel.gd): minden következő nehezebb
var otthon := ""       # mit felelt a konyhában a Pusztafahrtra: "csend" vagy "nem"; anyu a nyaralóban ezt használja (Virág, 2026-12-27)
var itelet := false    # hallotta-e a tévé előtt, hogy őróla is mondanak valamit; felnőttként is kihúzza magát (haz.gd, jelenet.gd)
var jart := {}         # hányszor járt egy helyen: minden visszatéréskor egy hajszálnyit szűkebb (levego.gd)
var fules := 1         # melyik fejhallgatója van rajta (utca.gd): a színe
var fulesben := false      # mindenhová viszi magával (fules.gd)
var burok := 0.0       # 0–1: mennyire védi most
var dalhol := 0.0      # hol tart a dal
var kati := 0          # mit mondott a liftben az apukának: 1 a számot, 2 Kati felől kérdezett, 3 mellélőtt
var illat := 0          # hányszor fújta magára a tesztereket a BOMIDO-ban; négy fölött később is érzik (Virág, 2026-12-27)
var szavak := {}       # a gyerekkori szombaton hallott szavak sorsa: kinek mondta ki, vagy „nyelt” (szo.gd, haz.gd, hazateres.gd)

# Van-e bárki, akibe kapaszkodhat a hétfők közt. Hogy megtalálta Käthe levelét, az nem számít, csak ha meg is mutatta valakinek (külső átnézés, 2026-12-29).
func van_kivel() -> bool:
	return zsolti or kati == 2 or levele == 3

var ugyes := false     # a FLIDA-ban megkérdezte az őrt, vagy maga találta meg a tesztert (flida.gd); az oviban, a boltban és este is látszik
var koszont := false   # ovi_kint.gd: köszönt a sarki néninek; a liftben visszaköszönnek neki (kor_lift.gd)
var homok := 0         # hány homoksütit csinált az ovi előtt; a kertben ott vannak (kert.gd)
var zsolti := false    # Zsolti megköszönte (lakas.gd); a kör végén mellé áll
var kor := {}          # a hétfők köre (jatek.gd): {hol, van, visel, doboz, letett}
var orarc := false     # hatul.gd: letörölte a párát, és meglátta az őr arcát; a FLIDA-ban eszébe jut, hogy őt is meg lehet kérdezni (flida.gd)
var gondolat := 0      # szobam.gd: hány titkos gondolatot ért végig, mielőtt benyitottak; este kettőtől ég a füzér a galérián (lakas.gd)
var zseb := false      # szobam.gd: anyu egyszer sem látta meg a zseblámpát
var katyu := false     # robogo.gd: megnézte a kátyút, ami miatt a fiú lassít; a jelenben ritkábban jön rá a rossz érzés (jelek.gd)
var utcaapp := false   # ketapp.gd: végigvitte a saját kérését, nem a sablonnál hagyta abba
var allat := true       # megsimogatta-e a kutyát a FLIDA előtt; ha nem, otthon sosem lesznek állatok (Virág, 2026-12-27)
var vett: Array = []      # amit Bluem a telefonján megrendelt (telefon.gd)
var pad := false        # az utolsó bemenet kontrollerről jött-e (a súgók ehhez igazodnak)

var _hangok := {}
var _egyszeri: Array[AudioStreamPlayer] = []
var _hatter: AudioStreamPlayer
var _hatter2: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_akciok()
	for b in ["Vilag", "Fej"]:      # a fülhallgató a világot tompítja, a saját dalt nem
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
		AudioServer.set_bus_send(AudioServer.bus_count - 1, &"Master")
	_tompa = AudioEffectLowPassFilter.new()
	_tompa.cutoff_hz = 20000.0
	AudioServer.add_bus_effect(1, _tompa)
	AudioServer.set_bus_effect_enabled(1, 0, false)
	get_tree().node_added.connect(func(n: Node):
		if (n is AudioStreamPlayer or n is AudioStreamPlayer2D) and n.bus == &"Master":
			n.bus = &"Vilag")
	Input.joy_connection_changed.connect(func(_d, van): _eszkoz(van))
	_betolt()
	for n in ["tv_ole", "tv_gol_hu", "tv_gol_en", "harmonika", "hullam", "tucsok", "siraly", "arboc", "suttog", "only4you", "varos", "varos_t", "villamos", "villcseng", "szirena", "nesz_dzseki1", "nesz_dzseki2", "nesz_papir", "nesz_dobol", "nesz_sohaj", "nesz_taska", "betu", "taps", "lepes", "harsanas", "eso", "ora", "zsongas", "motor", "csepp", "plaza", "kattan", "csippan", "ding", "radio", "dobban", "meghajto", "morajlas", "uzenet", "koppan", "pinty", "dorom", "kerek", "ertesites", "cica", "kutya_nyusz", "kutya_orul", "szendvics", "hal", "sor", "salata", "uborka", "as", "omlik", "vodor", "tegely_le", "tegely_ra", "krem", "uveg", "babak", "eroter", "ero_bzz", "ero_brrt", "ero_shh", "robogo", "robogo_duda", "robogo_cseng", "flida_bolt", "flida_radio", "var_kulcs", "var_szorny", "var_elmerul", "kvak", "varo", "busz_el", "harang", "chopper", "tany_1", "tany_2", "tany_3", "tany_4", "tany_5", "var_kapu", "vo_p1", "vo_p2", "vo_h1", "vo_h2", "vo_h3", "vo_h4", "vo_h5", "kantin_moraj", "iroda_moraj", "anyu_konyha", "anyu_szoba", "feszultseg"] + BESZED + ANYU:
		if ResourceLoader.exists(hangut(n)):      # ami még nincs felvéve, kimarad
			_hangok[n] = hangut(n)
	for f in ResourceLoader.list_directory("res://hang"):      # minden kimondott mondat, ami fel van véve; kézi lista nem kell hozzá
		if f.begins_with("sz_") and f.get_extension() in ["wav", "ogg"] and not _hangok.has(f.get_basename()):
			_hangok[f.get_basename()] = "res://hang/" + f
	for n in FOSZLANY:
		_hangok[n] = "res://hang/%s.ogg" % n
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_egyszeri.append(p)
	_hatter = AudioStreamPlayer.new(); add_child(_hatter)
	_hatter2 = AudioStreamPlayer.new(); add_child(_hatter2)
	_hangulat_be()
	alkalmaz()
	_elore()

# Útmutató (Virág, 2026-12-27: „túl szájbarágós”): egy sor egyszer jelenik meg, aztán csak annak, aki elakadt.
var tetlen := 0.0      # mióta nem nyomott semmit
# Ha senki nem nyúl hozzá, a játék továbbviszi (Virág, 2026-12-29: „max. 35 mp idle után vidd tovább”). Az első után sűrűbben lép.
const MAGATOL := 35.0
# Azóta megfordult (Virág, 2026-12-31: „ne menjenek tovább a választós párbeszédek akciók nélkül”): a játék megvár. Senki nem dönt a játékos helyett, legföljebb a jelzés erősödik.
# A magától lépés csak a próbarobotoknak maradt (tools/tetlen_robot.gd): azzal látszik, hogy minden jelenet végigvihető.
var magatol_be := false
func elakadt(mp := MAGATOL) -> bool:
	return magatol_be and tetlen > mp
func kesobb(mp: float, fn: Callable) -> void:      # ennyi idő után magától, de csak a robotnak
	if magatol_be:
		get_tree().create_timer(mp, false).timeout.connect(fn)
# Rezgés a kontrollerben: csak ott, ahol a kézben előbb érezni valamit, mint ahogy látszana (közeledő léptek, a nyelven lévő mondat, az antenna, ahogy befog).
func rezeg(gyenge: float, eros: float, mp: float) -> void:
	if not pad or not rezges:
		return
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try{for(const g of navigator.getGamepads())if(g&&g.vibrationActuator)g.vibrationActuator.playEffect('dual-rumble',{duration:%d,weakMagnitude:%.2f,strongMagnitude:%.2f}).catch(()=>{})}catch(e){}" % [int(mp * 1000.0), gyenge, eros], true)
	else:
		for d in Input.get_connected_joypads():
			Input.start_joy_vibration(d, gyenge, eros, mp)
var rezges := true
func ravasz() -> float:      # amelyik ravaszt jobban húzza, 0–1
	var v := 0.0
	for d in Input.get_connected_joypads():
		v = maxf(v, maxf(Input.get_joy_axis(d, JOY_AXIS_TRIGGER_LEFT), Input.get_joy_axis(d, JOY_AXIS_TRIGGER_RIGHT)))
	return v if v > 0.08 else 0.0
var melo_este := 0      # hányadik munkáról szóló este jön Terrence-szel
var var_all := false      # felépült-e a homokvár apu nélkül
func _magatol() -> void:
	if not elakadt() or get_tree().paused or not is_instance_valid(_lev_j) or not _lev_j.is_inside_tree() or not _lev_j.is_visible_in_tree():
		return
	tetlen = MAGATOL - 7.0
	if _lev_j.magatol():
		return
	for le in [true, false]:
		var e := InputEventAction.new()
		e.action = "ok"
		e.pressed = le
		e.set_meta("magatol", true)
		Input.parse_input_event(e)
var sugott := {}       # melyik sort látta már
var cimkek := 0        # hány feliratos dolgot csinált meg; kettő után már tudja

func _input(e: InputEvent) -> void:
	if e.has_meta("magatol"):
		return
	if e.is_pressed() and not e.is_echo() or (e is InputEventJoypadMotion and abs(e.axis_value) > 0.5):
		tetlen = 0.0
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and abs(e.axis_value) > 0.5):
		_eszkoz(true)
	elif e is InputEventKey:
		_eszkoz(false)
	elif e is InputEventMouseButton or (e is InputEventMouseMotion and e.relative.length() > 2.0):
		_eszkoz(false, true)

var eger := false      # utoljára egérrel játszott
func _eszkoz(p: bool, m := false) -> void:
	if pad != p or eger != m:
		pad = p
		eger = m
		eszkoz.emit()

# A kar minden apró mozdulata külön esemény; ha ezek közvetlenül lépnének, a választás ugrálna.
# Ezért a kart itt olvassuk: egy kitérés egy lépés, sétánál és rajzolásnál pedig megmarad az ereje.
const KAR_BE := 0.5
const KAR_KI := 0.3
var _kar := {"balra": 0.0, "jobbra": 0.0, "fel": 0.0, "le": 0.0}

var _tompa: AudioEffectLowPassFilter
var uszas := 0.0      # a címképről induláskor és a végén a hang is elúszik: halkul és tompul (jatek.gd)

# --- vágás (Virág, 2026-12-29: az átúszás „gázos”, „mint egy slideshow”) ---
# Két hely között nincs áttűnés és elsötétülés: a régi kép egy pillanatig áll, alatta már a következő hely szól, aztán egyetlen kockában ott vagyunk.
const TART := 0.12
const PEREG := 0.7      # ennyi idő alatt pereg le az előző hely képe (shaders/atvalt.gdshader)
var atlep := false      # a játékos maga vitte át Bluemet (nyitott ajtó): várakozás nélkül, azonnal
var _allo: CanvasLayer
var _allo_n := 0
func allokep() -> bool:
	return is_instance_valid(_allo)

# ujra: a régi állókép helyére új készül. Csak akkor, ha valami épp eltakarja a régit (hajido.gd), különben önmagát fényképezné le.
func kimerevit(ujra := false) -> void:
	if (allokep() and not ujra) or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var im := get_tree().root.get_texture().get_image()
	if im == null or im.is_empty() or (allokep() and not ujra):
		return
	_elenged()
	_allo = CanvasLayer.new()
	_allo.layer = 25
	var k := TextureRect.new()
	k.texture = ImageTexture.create_from_image(im)
	k.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	k.size = Vector2(480, 270)
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.material = ShaderMaterial.new()
	k.material.shader = preload("res://shaders/atvalt.gdshader")
	_allo.add_child(k)
	add_child(_allo)
	_allo_n += 1
	var n := _allo_n
	get_tree().create_timer(4.0).timeout.connect(func():      # semmiképp ne ragadjon rajta
		if n == _allo_n:
			_elenged())

func _elenged() -> void:
	if allokep():
		_allo.queue_free()
	_allo = null

func elvag(tart := TART) -> void:
	if allokep():
		if atlep:
			await get_tree().process_frame      # az új hely első kockája
			await get_tree().process_frame
		else:
			await get_tree().create_timer(tart, false).timeout
		if allokep():      # lepereg, közben alatta már él az új hely
			var lap := _allo
			var tw := lap.create_tween()
			tw.tween_property(lap.get_child(0).material, "shader_parameter/u", 1.0, PEREG)
			tw.tween_callback(func():
				if is_instance_valid(lap):
					if lap == _allo:
						_allo = null
					lap.queue_free())
	atlep = false

# egy jeleneten belüli váltás: a fekete lap helyett is vágás
func takar(lap: ColorRect, be: bool) -> void:
	if be:
		await kimerevit()
		if is_instance_valid(lap):
			lap.color.a = 1.0
	else:
		if is_instance_valid(lap):
			lap.color.a = 0.0
		await elvag()

func _tompit() -> void:
	AudioServer.set_bus_volume_db(1, -17.0 * burok + linear_to_db(maxf(0.02, 1.0 - uszas)))
	var b := maxf(burok, uszas * 0.8)
	AudioServer.set_bus_effect_enabled(1, 0, b > 0.01)
	_tompa.cutoff_hz = lerpf(9000.0, 520.0, sqrt(b))

func _process(_dt: float) -> void:
	tetlen += _dt
	_magatol()
	_levego_fut(0.0 if get_tree().paused else _dt)
	if AudioServer.bus_count > 2:
		_tompit()
	var v := Vector2.ZERO
	for d in Input.get_connected_joypads():
		for t in [[JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y], [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]]:
			var u := Vector2(Input.get_joy_axis(d, t[0]), Input.get_joy_axis(d, t[1]))
			if u.length() > v.length():
				v = u
	var most := {"balra": -v.x, "jobbra": v.x, "fel": -v.y, "le": v.y}
	for a in most:
		var e: float = most[a]
		if _kar[a] == 0.0 and e > KAR_BE:
			_kar[a] = e
			_eszkoz(true)
			_kar_esemeny(a, true, e)
		elif _kar[a] > 0.0:
			if e < KAR_KI:
				_kar[a] = 0.0
				_kar_esemeny(a, false, 0.0)
			else:
				_kar[a] = e
				Input.action_press(a, minf(e, 1.0))

func _kar_esemeny(a: String, le: bool, ero: float) -> void:
	var ev := InputEventAction.new()
	ev.action = a
	ev.pressed = le
	ev.strength = ero
	Input.parse_input_event(ev)

# ennyivel telik lassabban az idő, amikor a játékosnak választania kell
func turelem() -> float:
	return 0.5 if valasz == 0 else 1.0

# súgó a megfelelő eszközhöz: kulcs_k / kulcs_p
func sugo(kulcs: String) -> String:
	return Sz.T[kulcs + ("_p" if pad else "_e" if eger else "_k")][0]      # ikon lesz belőle, ezért nyelvtől független (ikonok.gd)

# --- irányítás ---
func _akciok() -> void:
	var def := {
		"balra": [KEY_LEFT, KEY_A, [JOY_BUTTON_DPAD_LEFT]],
		"jobbra": [KEY_RIGHT, KEY_D, [JOY_BUTTON_DPAD_RIGHT]],
		"fel": [KEY_UP, KEY_W, [JOY_BUTTON_DPAD_UP]],
		"le": [KEY_DOWN, KEY_S, [JOY_BUTTON_DPAD_DOWN]],
		"ok": [KEY_SPACE, KEY_ENTER, KEY_E, KEY_KP_ENTER, [JOY_BUTTON_A], [JOY_BUTTON_X]],
		"vissza": [KEY_ESCAPE, KEY_BACKSPACE, [JOY_BUTTON_B], [JOY_BUTTON_START]],
		"nagyit": [KEY_Z, [JOY_BUTTON_LEFT_SHOULDER]],
		"szunet": [KEY_ESCAPE, [JOY_BUTTON_START]],
		"fules": [KEY_F, [JOY_BUTTON_RIGHT_SHOULDER]],
		"telefon": [KEY_Q, KEY_T, [JOY_BUTTON_Y]],
		"megse": [KEY_BACKSPACE, KEY_X, [JOY_BUTTON_B]],
	}
	for a in def:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.45)
		for e in def[a]:
			var ev: InputEvent
			if e is int:
				ev = InputEventKey.new(); ev.physical_keycode = e
			else:
				ev = InputEventJoypadButton.new(); ev.button_index = e[0]
				ev.device = -1
			InputMap.action_add_event(a, ev)

# --- beállítások ---
func _betolt() -> void:
	_masolatbol(FAJL)
	_masolatbol(ALLAS)
	_regi_allas()
	var c := ConfigFile.new()
	if c.load(FAJL) != OK:
		return
	nyelv = c.get_value("b", "nyelv", nyelv)
	hangero = c.get_value("b", "hangero", hangero)
	tempo = c.get_value("b", "tempo", tempo)
	valasz = c.get_value("b", "valasz", valasz)
	rezges = c.get_value("b", "rezges", rezges)
	teljes = c.get_value("b", "teljes", teljes)
	hangulat = clampi(c.get_value("b", "hangulat", hangulat), 0, 3)
	patko = c.get_value("b", "patko", patko)
	vett = c.get_value("b", "vett", vett)
	allat = c.get_value("b", "allat", allat)
	kantin_kor = c.get_value("b", "kantin_kor", kantin_kor)

# Hol tart a játék, és mit döntött eddig: minden jelenet elején elmenti, a címképről folytatható.
const ALLAS := "user://allas.cfg"
var DONTES := {	"var_all": false,
"melo_este": 0, "rajz": PackedByteArray(), "rajza": 0, "krampi": false, "kiallt": false, "kathe": false, "levele": 0, "noveny": false, "greti": false, "robogo": false, "elrakta": 0, "felallt": false, "patko": false, "nyelt": 0, "otthon": "", "itelet": false, "jart": {}, "kati": 0, "illat": 0, "allat": true, "vett": [], "szavak": {}, "koszont": false, "ugyes": false, "homok": 0, "zsolti": false, "kor": {}, "orarc": false, "gondolat": 0, "zseb": false, "katyu": false, "utcaapp": false}
func uj_jatek() -> void:
	for k in DONTES:
		var v = DONTES[k]
		set(k, v.duplicate(true) if v is Array or v is Dictionary else v.duplicate() if v is PackedByteArray else v)

var _hol := ""
var _hol_ut := {}
func allas_ki(hol: String, ut: Dictionary) -> void:
	_hol = hol
	_hol_ut = ut
	var c := ConfigFile.new()
	c.set_value("a", "hol", hol)
	c.set_value("a", "rend", REND)
	c.set_value("a", "ut", ut)
	c.set_value("a", "fules", fules)
	for k in DONTES:
		c.set_value("d", k, get(k))
	c.save(ALLAS)
	_masolat(ALLAS)

# Mentési pont egy hosszú jeleneten belül (haz, nyaralo, lift): a jelenet hányadik részénél jár.
func pont(k: int) -> void:
	if _hol != "":
		_hol_ut["resz"] = k
		allas_ki(_hol, _hol_ut)

# Böngészőben a localStorage-ban is ott van: az azonnal ír, a user:// csak a háttérben.
func _masolat(f: String) -> void:
	if OS.has_feature("web"):
		var b := Marshalls.raw_to_base64(FileAccess.get_file_as_bytes(f))
		JavaScriptBridge.eval("try{localStorage.setItem('seagarden:%s','%s')}catch(e){}" % [f.get_file(), b], true)

func _masolatbol(f: String) -> void:
	if OS.has_feature("web") and not FileAccess.file_exists(f):
		var b = JavaScriptBridge.eval("(()=>{try{return localStorage.getItem('seagarden:%s')||''}catch(e){return ''}})()" % f.get_file(), true)
		if b is String and b != "":
			var ki := FileAccess.open(f, FileAccess.WRITE)
			if ki:
				ki.store_buffer(Marshalls.base64_to_raw(b))

# Fejezetválasztás: innentől a jelenetek közbenső pontjai sem írnak a mentésbe.
func mentes_nelkul() -> void:
	_hol = ""

# Vissza a címképre. A jelenetet előbb teljesen felszabadítjuk: ha csak kikerül a fából, a benne várakozó
# ciklusok fa nélkül futnak tovább, és végtelen körbe esnek (Virág: „idefagytam”, 2026-12-29).
func cimre() -> void:
	_cimre.call_deferred()

func _cimre() -> void:
	var fa := get_tree()
	fa.paused = false
	fa.unload_current_scene()
	fa.change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))

# Az átrendezett demó előtti mentés rossz helyre vinne: félretesszük, és a címkép tiszta kezdést kínál.
const REND := 2
func _regi_allas() -> void:
	var c := ConfigFile.new()
	if van_allas() and c.load(ALLAS) == OK and c.get_value("a", "rend", 1) < REND:
		DirAccess.copy_absolute(ALLAS, ALLAS + ".regi")
		allas_torol()

func allas_felre() -> void:
	if van_allas():
		DirAccess.copy_absolute(ALLAS, ALLAS + ".hibas")

func van_allas() -> bool:
	return FileAccess.file_exists(ALLAS)

func allas_be() -> Dictionary:
	var c := ConfigFile.new()
	if c.load(ALLAS) != OK:
		return {}
	for k in DONTES:
		var alap = DONTES[k]
		set(k, c.get_value("d", k, alap.duplicate(true) if alap is Array or alap is Dictionary else alap))
	fules = c.get_value("a", "fules", fules)
	return {"hol": c.get_value("a", "hol", "auto"), "ut": c.get_value("a", "ut", {})}

func allas_torol() -> void:
	if van_allas():
		DirAccess.remove_absolute(ALLAS)
	_hol = ""
	if OS.has_feature("web"):
		JavaScriptBridge.eval("try{localStorage.removeItem('seagarden:allas.cfg')}catch(e){}", true)

func ment() -> void:
	var c := ConfigFile.new()
	c.set_value("b", "nyelv", nyelv)
	c.set_value("b", "hangero", hangero)
	c.set_value("b", "tempo", tempo)
	c.set_value("b", "valasz", valasz)
	c.set_value("b", "rezges", rezges)
	c.set_value("b", "teljes", teljes)
	c.set_value("b", "hangulat", hangulat)
	c.set_value("b", "patko", patko)
	c.set_value("b", "vett", vett)
	c.set_value("b", "allat", allat)
	c.set_value("b", "kantin_kor", kantin_kor)
	c.save(FAJL)
	_masolat(FAJL)

var _fakit: ColorRect
var _mely: AudioStreamPlayer      # sötétben végig ott morog valami a háttérben
func _hangulat_be() -> void:
	var l := CanvasLayer.new()
	l.layer = 6      # a jelenet és az erőtér fölött, a feliratok (10) alatt
	add_child(l)
	_fakit = ColorRect.new()
	_fakit.size = Vector2(480, 270)
	_fakit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fakit.material = ShaderMaterial.new()
	_fakit.material.shader = load("res://shaders/hangulat.gdshader")
	l.add_child(_fakit)
	_emlek = ColorRect.new()
	_emlek.size = Vector2(480, 270)
	_emlek.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_emlek.material = ShaderMaterial.new()
	_emlek.material.shader = load("res://shaders/emlek.gdshader")
	_emlek.visible = false
	l.add_child(_emlek)
	l.move_child(_emlek, 0)
	_mely = hurok(self, "eroter")
	_mely.pitch_scale = 0.7

# A levegő jelenetenként (Virág, 2026-12-29): [nosztalgia, álom]. Ami nincs itt, az a mostani, józan kép (hívás, étkező, BOMIDO, gép).
const LEVEGO := {"flida": [0.6, 0.0], "hazaut": [0.6, 0.2], "setalo": [0.35, 0.0], "ovi_kint": [0.7, 0.0], "ovi": [0.45, 0.3], "otthon": [0.9, 0.0], "nyaralo": [0.9, 0.0], "puszta": [0.8, 0.35],
	"halasbode": [1.0, 0.0], "homokvar": [1.0, 0.0], "haz": [0.75, 0.0], "ora": [0.55, 0.0], "vendeg": [0.7, 0.0], "tabor": [0.6, 0.4], "szolo": [0.3, 0.7], "robogo": [0.9, 0.0],
	"hatul": [0.35, 0.8], "folyoso": [0.0, 0.9], "nemet": [0.0, 0.7], "lift": [0.0, 0.6], "kor_lift": [0.0, 0.9], "kert": [0.4, 1.0], "berlin_utca": [0.0, 0.8],
	"vonat": [0.25, 0.7], "hazateres": [0.55, 0.0], "utca": [0.0, 0.6], "lepcsohaz": [0.0, 0.7], "lakas": [0.0, 0.5], "kor_lakas": [0.0, 0.6], "panel": [0.4, 0.0]}
# az általános derengés: ahol nincs megadva, 0,75; ahol a gép, a bolt vagy a cég világa van, ott józan fény (Virág, 2026-12-29)
const DERENG := {"hivas": 0.0, "konyv": 0.0, "gep": 0.0, "ketapp": 0.0, "cim": 0.0, "bolt": 0.0, "kantin": 0.0, "asztal": 0.0, "oktatas": 0.0, "pc": 0.0, "jelen": 0.0, "csocso": 0.0, "auto": 0.7, "flida": 0.8, "hazaut": 0.8,
	"szobam": 0.7, "este": 1.0, "seta": 1.0, "setalo": 0.3, "haza": 1.0, "haz": 0.9, "hazateres": 0.9}
var _der := 0.0
var _der_cel := 0.0
var _parna: AudioStreamPlayer      # az álom hangja: egy nagyon halk, lassan lélegző akkord
var _emlek: ColorRect
var _lev := Vector2.ZERO
var _lev_cel := Vector2.ZERO
var _lev_t := 0.0
var _lev_j: Node2D
var _lev_kulso: Array = []
func levegoje(j: Node2D, nev: String) -> void:
	# beágyazott jelenet: utána a külső visszakapja a magáét, akkor is, ha két beágyazott követi egymást
	var kulso: Array = []
	if is_instance_valid(_lev_j) and _lev_j != j:
		kulso = _lev_j.get_meta("kulso", []) if _lev_j.is_queued_for_deletion() or not _lev_j.is_inside_tree() else [weakref(_lev_j), _lev_cel, _der_cel]
	elif not is_instance_valid(_lev_j):
		kulso = _lev_kulso
	if not kulso.is_empty() and kulso[0].get_ref() and kulso[0].get_ref().is_inside_tree() and not kulso[0].get_ref().is_queued_for_deletion():
		_lev_kulso = kulso
		j.set_meta("kulso", kulso)
		j.tree_exiting.connect(func():
			if kulso[0].get_ref() and (not is_instance_valid(_lev_j) or _lev_j == j):
				_lev_j = kulso[0].get_ref()
				_lev_cel = kulso[1]
				_der_cel = kulso[2], CONNECT_ONE_SHOT)
	var q: Array = LEVEGO.get(nev, [0.0, 0.0])
	_lev_cel = Vector2(q[0], q[1])
	_der_cel = DERENG.get(nev, 0.75)
	_lev_j = j
	_lev_t = 0.0
	tetlen = minf(tetlen, MAGATOL - 16.0)      # új helyen mindig marad idő körülnézni, akkor is, ha az előzőben nem nyúlt semmihez

func nosztalgikus() -> bool:
	return _lev_cel.x >= 0.5

# hol van Bluem a képen; ha nincs, a kép közepe
func bluem_helye() -> Vector2:
	if is_instance_valid(_lev_j) and _lev_j.is_inside_tree():
		var b = _lev_j.get("jatekos")
		if not is_instance_valid(b):
			b = _lev_j.get("bluem")
		if is_instance_valid(b) and b is Node2D and b.is_inside_tree():
			var q: Vector2 = b.get_global_transform_with_canvas().origin - Vector2(0, 26)
			return q.clamp(Vector2(40, 40), Vector2(440, 230))
	return Vector2(240, 150)

func _levego_fut(dt: float) -> void:
	_lev = _lev.move_toward(_lev_cel, dt * 0.6)
	_lev_t += dt
	_der = move_toward(_der, _der_cel, dt * 0.25)
	if _parna == null and _der > 0.0 and DisplayServer.get_name() != "headless":
		_parna = hurok(self, "alom")
	if _parna:
		_parna.volume_db = linear_to_db(maxf(0.0001, _der * (0.055 + 0.035 * sin(_lev_t * 0.23))))
	# az álom jön és megy: nagyjából félpercenként egyszer, hét másodpercre; ha kérdés vagy közelkép van, nem indul
	var h := pow(maxf(0.0, sin(_lev_t * TAU / 27.0 - 0.9)), 2.0)
	var m: ShaderMaterial = _emlek.material
	_emlek.visible = _lev.x > 0.01 or _lev.y * h > 0.01 or _der > 0.01
	if _emlek.visible:
		m.set_shader_parameter("nosztalgia", _lev.x)
		m.set_shader_parameter("derenges", _der)
		m.set_shader_parameter("alom", _lev.y * h * [0.6, 1.0, 1.15, 1.3][hangulat])
		m.set_shader_parameter("ido", _lev_t)
		m.set_shader_parameter("kozep", bluem_helye())

func nyomas() -> float:
	return NYOMAS[hangulat]

func alkalmaz() -> void:
	RenderingServer.global_shader_parameter_set("demon_ero", [0.45, 1.0, 1.3, 1.6][hangulat])
	_fakit.visible = hangulat >= 2
	_mely.volume_db = [-80.0, -80.0, -29.0, -23.0][hangulat]
	AudioServer.set_bus_mute(0, hangero == 0)
	AudioServer.set_bus_volume_db(0, linear_to_db(max(hangero, 1) / 10.0))
	var mod := DisplayServer.WINDOW_MODE_FULLSCREEN if teljes else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mod and not (OS.has_feature("web") and not teljes and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED):
		DisplayServer.window_set_mode(mod)
	valtozott.emit()

func betutempo() -> float:
	return TEMPOK[tempo]

func t(kulcs: String) -> String:
	return Sz.t(sotetje(kulcs), nyelv)

# koromsötétben a mondat keményebb változata, ha van
func sotetje(kulcs: String) -> String:
	return kulcs + "_d" if hangulat == 3 and Sz.T.has(kulcs + "_d") else kulcs

# --- hangok ---
# a rövid zörejek a címkép alatt, képkockánként egy: játék közben ezekre se kelljen várni
func _elore() -> void:
	for n in _hangok.keys():
		if not n.begins_with("sz_") and _hangok[n] is String and _hangok[n].ends_with(".wav"):
			await get_tree().process_frame
			hangja(n)

# a hosszú háttérhangok ogg-ban vannak (tools/hang_tomorit.py), a rövidek wav-ban
func hangut(nev: String) -> String:
	var o := "res://hang/%s.ogg" % nev
	return o if ResourceLoader.exists(o) else "res://hang/%s.wav" % nev

# minden hang akkor töltődik be, amikor először kell: nyolcszáz egyszerre másodpercekre megállította az indulást (Virág, 2026-12-28: „ahol lefagy”)
func hangja(nev: String) -> AudioStream:
	if _hangok[nev] is String:
		_hangok[nev] = load(_hangok[nev])
	return _hangok[nev]

func hang(nev: String, db := 0.0, pitch := 1.0) -> void:
	for p in _egyszeri:
		if not p.playing:
			p.stream = hangja(nev)
			p.volume_db = db
			p.pitch_scale = pitch
			p.play()
			return

# a körbejáró változat külön példány: ha ugyanaz a fájl egyszer is megszólal valahol, az ne szóljon örökké
var _korosek := {}
func koros(nev: String) -> AudioStream:
	if not _korosek.has(nev):
		var s: AudioStream = load(hangut(nev)).duplicate()
		if s is AudioStreamWAV:
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
		else:
			s.loop = true
		_korosek[nev] = s
	return _korosek[nev]

# körbeérő hang egy jelenet saját lejátszójában: némán indul, a hangerejét a jelenet állítja
func hurok(hova: Node, nev: String, honnan := 0.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = koros(nev)
	p.volume_db = -60.0
	hova.add_child(p)
	p.play(honnan)
	return p

# egy mondat a jelenet saját lejátszójában; a végén magától eltűnik
func szol(hova: Node, nev: String, db := -6.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = hangja(nev)
	p.volume_db = db + AnyuSorok.db(nev)
	hova.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	return p

# van-e felolvasva a felirat (a magyarul mondott sorok angol felirattal némák)
func felolvasva(kulcs: String) -> bool:
	kulcs = sotetje(kulcs)
	return _hangok.has("sz_" + kulcs) and (nyelv == "hu" or _hangok.has("sz_%s_en" % kulcs) or not (kulcs.get_slice("_", 0) in ["haz", "szob", "ht", "pc", "vd", "i"] or kulcs in ["d_9", "d_10", "f_a1", "f_a1b", "f_hivas", "f_a2", "f_a3", "f_a3b", "f_a3c"]))

# a mondat hangja; ha van angolul is felvéve, angol felirattal az
func sorhang(kulcs: String) -> String:
	kulcs = sotetje(kulcs)
	return "sz_%s_en" % kulcs if nyelv == "en" and _hangok.has("sz_%s_en" % kulcs) else "sz_" + kulcs

# hosszabb, körbeérő zene (ogg) egy jelenet saját lejátszójában; ahol az óra tart, ott lép be, mintha addig is szólt volna
func zene(hova: Node, nev: String, db: float, elorol := false) -> AudioStreamPlayer:
	var s: AudioStreamOggVorbis = load("res://hang/%s.ogg" % nev).duplicate()
	s.loop = true
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = -50.0
	hova.add_child(p)
	p.play(0.0 if elorol else fmod(Time.get_ticks_msec() / 1000.0, s.get_length()))
	p.create_tween().tween_property(p, "volume_db", db, 1.2)
	return p

# Egy hallott beszélgetés, felirat nélkül, a játék nyelvén
func foszlany(hova: Node, nev: String, db: float) -> void:
	var n := nev + "_" + nyelv
	szol(hova, n, db).add_to_group("foszlany")
	await get_tree().create_timer(hossz(n), false).timeout

func hossz(nev: String) -> float:
	return hangja(nev).get_length()

var _hatter_tw := {}
func hatterhang(nev: String, db := -6.0, masodik := false) -> void:
	var p := _hatter2 if masodik else _hatter
	# az előző elhalkítás ne állítsa le az új hangot
	if _hatter_tw.has(p) and _hatter_tw[p].is_valid():
		_hatter_tw[p].kill()
	if nev == "":
		var tw := create_tween()
		tw.tween_property(p, "volume_db", -40.0, 0.8)
		tw.tween_callback(p.stop)
		_hatter_tw[p] = tw
		return
	p.stream = koros(nev)
	p.volume_db = -40.0
	p.play()
	_hatter_tw[p] = create_tween()
	_hatter_tw[p].tween_property(p, "volume_db", db, 0.25 if allokep() else 1.0)      # vágásnál a hang viszi át

func csend() -> void:
	hatterhang("")
	hatterhang("", 0, true)
