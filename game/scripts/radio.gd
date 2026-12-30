class_name Radio
extends Node2D
# Régi rádió: minden nyomásra a következő adóra ugrik, az utolsó után kikapcsol (Virág, 2026-12-29: több adó).
# Az elsőn a vízállásjelentés szól (tools/vizallas_hang.py), ott a felirat a hanggal együtt vált; a többi: adok.gd.

const SOROK := ["r_1", "r_2", "r_3", "r_4", "r_5", "r_6", "r_7", "r_8"]
const KEZD := [1.4, 4.7, 7.4, 11.6, 15.37, 18.8, 23.14, 27.19]      # mikor kezdődik a sor a felvételen (mp)
const VEGE := 29.9

var be := false
var adok := [0, 1, 2, 3, 4]      # mit fog itt be (Adok.AUTO); az osztrák határon csak a nyelvleckét (Virág, 2026-12-30)
var _a := 0                      # ami épp szól
var ado := -1
var skala := Rect2()        # a világító skála
var hol := Vector2.ZERO     # a szöveg alsó közepe
var ero := -12.0
var zavar := 0.0           # 0..1: valami elnyomja az adást (hazaut.gd, a víztorony)
var _hang: AudioStreamPlayer
var _zaj: AudioStreamPlayer
var _s := ""
var _t := 0.0
var _mutato := 0.0

func _ready() -> void:
	_hang = AudioStreamPlayer.new()
	add_child(_hang)
	_zaj = Beall.hurok(self, "havas")
	_zaj.volume_db = -60.0

func kapcsol() -> void:
	Beall.hang("kattan", -10.0, 1.3)
	ado += 1
	be = ado < adok.size()
	_s = ""
	_t = 0.0
	if be:
		szoljon(adok[ado])
	else:
		ado = -1
		_hang.stop()
	queue_redraw()

func _hangero() -> float:
	return ero - (0.0 if _a in [0, 1, 5] else 5.0)

func szoljon(mi: int, honnan := 0.0) -> void:      # ezt az adót, innen
	_a = mi
	be = true
	ado = maxi(0, adok.find(mi))
	_s = ""
	_t = honnan
	_hang.stream = Beall.koros(Adok.AUTO[mi][0] if mi != 1 else "ado_lecke_en" if Beall.nyelv == "en" else "ado_lecke_hu")
	_hang.volume_db = -40.0
	_hang.play(honnan)
	create_tween().tween_property(_hang, "volume_db", _hangero(), 0.8)
	var tw := create_tween()      # a két adó között sistereg
	tw.tween_property(_zaj, "volume_db", -22.0, 0.08)
	tw.tween_property(_zaj, "volume_db", -60.0, 0.7).set_ease(Tween.EASE_IN)
	queue_redraw()

func ki() -> void:      # más kapcsolja ki
	ado = adok.size()
	kapcsol()

func _process(dt: float) -> void:
	if not be:
		return
	_t += dt      # saját óra: a böngészőben a hang helye nem kérdezhető le megbízhatóan
	if _t > 0.9:      # a bekapcsolás átmenete után
		_hang.volume_db = _hangero() - 16.0 * zavar
		_zaj.volume_db = lerpf(-60.0, -19.0, sqrt(zavar)) if zavar > 0.0 else -60.0
	_mutato = lerpf(_mutato, float(_a) / (Adok.AUTO.size() - 1), minf(1.0, dt * 7.0))
	_s = ""
	if _a == 0:
		var t := fmod(_t, _hang.stream.get_length())
		if t < VEGE:
			for k in KEZD.size():
				if t >= KEZD[k]:
					_s = SOROK[k]
	elif _a == 1:
		var t := fmod(_t, _hang.stream.get_length())
		var l: Array = Adok.LECKE["en" if Beall.nyelv == "en" else "hu"]
		if t < l[6]:
			for k in 6:
				if t >= l[k]:
					_s = Adok.AUTO[1][1][k]
	else:
		var a: Array = Adok.AUTO[_a]
		var i := Adok.sor(a[1], _t, a[2])
		_s = a[1][i] if i >= 0 else ""
	queue_redraw()

func _draw() -> void:
	if not be:
		return
	draw_rect(skala, Color(0.75, 1.0, 0.6, 0.3))
	draw_rect(Rect2(roundf(skala.position.x + 3.0 + _mutato * (skala.size.x - 8.0)), skala.position.y, 2, skala.size.y), Color("e0483a"))
	if _s != "":
		felirat(self, Beall.t(_s), hol)

# egy vagy két sorban, középre
static func felirat(ci: CanvasItem, s: String, also: Vector2, a := 1.0, szin := Color("d9e2a4")) -> void:
	var sorok := [""]
	for szo in s.split(" "):
		var u: String = (sorok[-1] + " " + szo).strip_edges()
		if Iras.szeles(u) > 250 and sorok[-1] != "":
			sorok.append(szo)
		else:
			sorok[-1] = u
	var w := 0
	for q in sorok:
		w = maxi(w, Iras.szeles(q))
	var x := clampf(roundf(also.x - w / 2.0), 8.0, 472.0 - w)
	var y := also.y - 12.0 * sorok.size() - 2.0
	ci.draw_rect(Rect2(x - 5, y, w + 10, 12 * sorok.size() + 2), Color(0.05, 0.05, 0.09, 0.82 * a))
	for i in sorok.size():
		Iras.rajzol(ci, sorok[i], Vector2(x, y + 3 + i * 12), Color(szin, a), 1)
