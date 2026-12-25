extends Node
# Beállítások és közös szolgáltatások (autoload: Beall).
# Nyelv, hangerő, szövegtempó, teljes képernyő; mentés a user:// mappába.
# Itt jönnek létre az irányítás akciói is (billentyű, egér, kontroller), és itt szólnak a hangok.

signal valtozott

const FAJL := "user://beallitasok.cfg"
const TEMPOK := [14.0, 24.0, 40.0]   # betű / mp: lassú, közepes, gyors

var nyelv := "hu"
var hangero := 7        # 0..10
var tempo := 1          # 0..2
var teljes := false
var pad := false        # az utolsó bemenet kontrollerről jött-e (a súgók ehhez igazodnak)

var _hangok := {}
var _egyszeri: Array[AudioStreamPlayer] = []
var _hatter: AudioStreamPlayer
var _hatter2: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_akciok()
	_betolt()
	for n in ["betu", "lepes", "harsanas", "eso", "ora", "zsongas", "motor", "csepp", "plaza", "kattan", "csippan", "ding"]:
		_hangok[n] = load("res://hang/%s.wav" % n)
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_egyszeri.append(p)
	_hatter = AudioStreamPlayer.new(); add_child(_hatter)
	_hatter2 = AudioStreamPlayer.new(); add_child(_hatter2)
	alkalmaz()

func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and abs(e.axis_value) > 0.5):
		pad = true
	elif e is InputEventKey or e is InputEventMouseButton:
		pad = false

# súgó a megfelelő eszközhöz: kulcs_k / kulcs_p
func sugo(kulcs: String) -> String:
	return t(kulcs + ("_p" if pad else "_k"))

# --- irányítás ---
func _akciok() -> void:
	var def := {
		"balra": [KEY_LEFT, KEY_A, [JOY_BUTTON_DPAD_LEFT], [JOY_AXIS_LEFT_X, -1.0]],
		"jobbra": [KEY_RIGHT, KEY_D, [JOY_BUTTON_DPAD_RIGHT], [JOY_AXIS_LEFT_X, 1.0]],
		"fel": [KEY_UP, KEY_W, [JOY_BUTTON_DPAD_UP], [JOY_AXIS_LEFT_Y, -1.0]],
		"le": [KEY_DOWN, KEY_S, [JOY_BUTTON_DPAD_DOWN], [JOY_AXIS_LEFT_Y, 1.0]],
		"ok": [KEY_SPACE, KEY_ENTER, KEY_E, KEY_KP_ENTER, [JOY_BUTTON_A]],
		"vissza": [KEY_ESCAPE, KEY_BACKSPACE, [JOY_BUTTON_B], [JOY_BUTTON_START]],
		"szunet": [KEY_ESCAPE, [JOY_BUTTON_START]],
		"megse": [KEY_BACKSPACE, KEY_X, [JOY_BUTTON_B]],
	}
	for a in def:
		if not InputMap.has_action(a):
			InputMap.add_action(a, 0.45)
		for e in def[a]:
			var ev: InputEvent
			if e is int:
				ev = InputEventKey.new(); ev.physical_keycode = e
			elif e.size() == 1:
				ev = InputEventJoypadButton.new(); ev.button_index = e[0]
			else:
				ev = InputEventJoypadMotion.new(); ev.axis = e[0]; ev.axis_value = e[1]
			InputMap.action_add_event(a, ev)

# --- beállítások ---
func _betolt() -> void:
	var c := ConfigFile.new()
	if c.load(FAJL) != OK:
		return
	nyelv = c.get_value("b", "nyelv", nyelv)
	hangero = c.get_value("b", "hangero", hangero)
	tempo = c.get_value("b", "tempo", tempo)
	teljes = c.get_value("b", "teljes", teljes)

func ment() -> void:
	var c := ConfigFile.new()
	c.set_value("b", "nyelv", nyelv)
	c.set_value("b", "hangero", hangero)
	c.set_value("b", "tempo", tempo)
	c.set_value("b", "teljes", teljes)
	c.save(FAJL)

func alkalmaz() -> void:
	AudioServer.set_bus_mute(0, hangero == 0)
	AudioServer.set_bus_volume_db(0, linear_to_db(max(hangero, 1) / 10.0))
	var mod := DisplayServer.WINDOW_MODE_FULLSCREEN if teljes else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mod and not (OS.has_feature("web") and not teljes and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED):
		DisplayServer.window_set_mode(mod)
	valtozott.emit()

func betutempo() -> float:
	return TEMPOK[tempo]

func t(kulcs: String) -> String:
	return Sz.t(kulcs, nyelv)

# --- hangok ---
func hang(nev: String, db := 0.0, pitch := 1.0) -> void:
	for p in _egyszeri:
		if not p.playing:
			p.stream = _hangok[nev]
			p.volume_db = db
			p.pitch_scale = pitch
			p.play()
			return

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
	var s: AudioStreamWAV = _hangok[nev]
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = int(s.get_length() * s.mix_rate)
	p.stream = s
	p.volume_db = -40.0
	p.play()
	_hatter_tw[p] = create_tween()
	_hatter_tw[p].tween_property(p, "volume_db", db, 1.0)

func csend() -> void:
	hatterhang("")
	hatterhang("", 0, true)
