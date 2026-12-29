extends "res://scripts/lift.gd"
# Hétfő reggel, megint a lift, abban, amit fölvett. Mindenki kedves, és mindenbe beleszól: bók, aggódás vagy jó tanács, sosem nyíltan (Virág, 2026-12-28).
# Akihez közel megy, elhúzódik; hogy mennyire, az a holmin múlik. A régi zöldben észre sem veszik, és rászorulnak.
# Amit gyerekként kimondott vagy lenyelt, itt látszik: a köszönése elhangzik, vagy cetli marad.

var veg := ""                # "" a kör közepe, "kert": az oviban örült, "letesz": este letette a telefont
var visel := "zold"
var friss := false          # először van rajta: aznap senki nem húzódik el
const TAV := {"zold": 21.0, "kabat": 44.0, "csizma": 40.0, "parfum": 62.0}
var _otthon := {}            # ki hol állna
var _melle: AnimatedSprite2D      # aki mellette marad

func _bent() -> void:
	super._bent()
	_emberek[4].play("idle")
	bluem.sprite_frames = Ruha.frames(ALAK["bluem_felnott_kozel"][0], visel)
	bluem.play("idle")
	_emberek[4].position.x = 196
	_emberek[4].flip_h = true
	for f in _emberek + _mogott:
		_otthon[f] = f.position.x

func _doboz_rajz(_r: Rajz) -> void:
	pass

func _goz_rajz() -> void:
	pass

var _utolso := 0.0
var _all := false
func _process(dt: float) -> void:
	super._process(dt)
	if _otthon.is_empty() or _all:
		return
	for f in _otthon:
		if f == _melle:
			continue
		var hatul: bool = f in _mogott
		var t: float = (24.0 if friss else TAV[visel]) * (0.8 if hatul else 1.0) + (26.0 if f == _emberek[3] or f == _emberek[1] else 0.0)
		var h: float = _otthon[f]
		var ir := 1.0 if h > 300.0 else -1.0
		var cel := h
		if visel == "zold":      # nem látják, és rátolakodnak
			cel = h - ir * (0.0 if hatul else 24.0)
		if (cel - bluem.position.x) * ir < t:
			cel = bluem.position.x + ir * t
		var d: float = clampf(cel, -6.0, 486.0) - f.position.x
		if absf(d) > 1.5:
			f.position.x += signf(d) * minf(absf(d), dt * (54.0 if absf(d) > 24.0 else 24.0))
			if f.animation != "walk":
				f.play("walk")
				f.speed_scale = 0.5
		elif f.animation == "walk":
			allj(f)
	if visel == "csizma" and absf(bluem.position.x - _utolso) > 15.0:      # minden lépése hallatszik, és odanéznek
		_utolso = bluem.position.x
		Beall.hang("koppan", -7.0, 1.25)
		for f in _emberek:
			if f != _melle:
				f.flip_h = f.position.x > bluem.position.x

func _beszol(f: AnimatedSprite2D, k: String) -> void:
	f.flip_h = f.position.x > bluem.position.x
	create_tween().tween_property(f, "modulate", Color(1.02, 1.0, 1.0), 0.4)
	await mond(f, k, {"auto": 1.5, "vazlat": false})
	create_tween().tween_property(f, "modulate", Color(0.92, 0.92, 0.98), 0.8)
	await var_(0.5)
	if visel != "zold" and f != _melle:
		f.flip_h = not f.flip_h

# --- köszönés ---
var _koszont := false
var _szolhat := true
var _cetli := -1.0
func _nyelos() -> bool:
	var ny := 0
	for k in Beall.szavak:
		ny += 1 if Beall.szavak[k] == "nyelt" else -1
	return ny > 0

func _koszon() -> void:
	if _koszont:
		return
	_koszont = true
	helyek.clear()
	sugo("")
	while not _szolhat:
		await get_tree().process_frame
	_szolhat = false
	if _nyelos():      # a szó feljön, és visszacsúszik a zsebébe
		_cetli = 0.0
		Beall.hang("nesz_papir", -10.0, 1.2)
		await var_(3.4)
		await _beszol(_emberek[2], "kl_csend")
	else:
		await mond(bluem, "kl_jo", {"auto": 0.8, "vazlat": false})
		if Beall.koszont:      # aki gyerekként köszönt a néninek
			var o: AnimatedSprite2D = _mogott[0]
			o.flip_h = false
			create_tween().tween_property(o, "modulate", Color(0.95, 0.95, 0.98), 0.5)
			await mond(o, "kl_oreg", {"auto": 0.9, "vazlat": false})
		await _beszol(_emberek[4], "kl_hiv")
	_szolhat = true

func _fut() -> void:
	_kozel = Node2D.new()
	ui.add_child(_kozel)
	Beall.hatterhang("zsongas", -24.0)
	create_tween().tween_property(self, "_emel", 210.0, 1.4)
	_neszek()
	Rajz.uj(ui, 3, func(r: Rajz):
		if _cetli < 0.0 or _cetli > 3.4:
			return
		_cetli += r.dt
		var u := clampf(_cetli / 0.5, 0, 1) - smoothstep(1.5, 3.2, _cetli)
		var w := Iras.szeles(Beall.t("szo_jo")) + 11.0
		Szo.fecni(r, "jo", Vector2(clampf(bluem.position.x - w / 2.0, 4, 400), 262.0 - 84.0 * u).round(), clampf(u * 3.0, 0, 1)))
	if visel == "parfum":
		var regi: int = Beall.illat
		Beall.illat = 4
		illatos(bluem, 1.9)
		Beall.illat = regi
	await var_(0.9)
	iranyit(bluem, 250, 372, 34)
	if veg != "":
		await _vegen()
		return
	hely(250, 372, _koszon)
	sugo("sug_szolj")
	await var_(2.0)
	if friss:      # az első nap tényleg jó
		create_tween().tween_property(_meleg, "color", _meleg.color * Color(1.12, 1.05, 0.94), 2.0)
	for q in [[_emberek[2], "kl_%s1" % visel]] if friss else [[_emberek[2], "kl_%s1" % visel], [_emberek[4], "kl_%s2" % visel]]:
		while not _szolhat:
			await get_tree().process_frame
		_szolhat = false
		await _beszol(q[0], q[1])
		_szolhat = true
		await get_tree().create_timer(3.2, false).timeout
	while not _szolhat:
		await get_tree().process_frame
	_koszont = true
	await _atcsuszik()
	vege.emit(null)

# ugyanaz a tágra nyíló hely körülötte, mint az oviban
func _atcsuszik() -> void:
	elenged()
	helyek.clear()
	sugo("")
	for f in _otthon:
		_otthon[f] += -46.0 if _otthon[f] < 300.0 else 46.0
	var tw := create_tween().set_parallel()
	tw.tween_property(_meleg, "color", Color(0.5, 0.52, 0.66), 2.2)
	tw.tween_property(self, "_emel", 0.0, 2.2)
	Beall.hatterhang("eso", -20.0)
	await get_tree().create_timer(2.4, false).timeout

# --- a vége: ugyanaz a lift, ugyanazok az emberek ---
var _pa := 0.0
var _var := -1.0
const VAR := [[0, 26, 34, 1], [2, 26, 1, -12], [2, 14, 7, 1], [9, 14, 1, 6], [9, 20, 5, 1], [14, 20, 1, -12], [14, 8, 7, 1], [21, 8, 1, 12], [21, 20, 5, 1], [26, 20, 1, -6], [26, 14, 6, 1], [32, 14, 1, 12], [17, 8, 1, -8], [18, 0, 5, 1], [18, 1, 3, 1], [18, 2, 2, 1]]
func _tukor_rajz(r: Rajz) -> void:
	if _var >= 0.0:
		_var += r.dt
	for y in range(50, 106):
		for x in range(168, 312, 2):
			var su := _pa * 1.05 - Vector2((x - 240) / 90.0, (y - 78) / 40.0).length() * 0.5
			if su > 0.0:
				r.p(x, y, 2, 1, Color(0.8, 0.88, 0.86, 0.6 * minf(1.0, su)))
	if _var < 0.0:
		return
	var o := Vector2(226, 66)
	var kesz := _var * 34.0
	for v in VAR:      # ujjal, egy vonallal
		var h := maxf(absf(v[2]), absf(v[3]))
		var n := int(clampf(kesz, 0.0, h))
		kesz -= h
		for i in n:
			var p := o + Vector2(v[0] + (signf(v[2]) * i if absf(v[2]) > 1 else 0.0), v[1] + (signf(v[3]) * i if absf(v[3]) > 1 else 0.0)) * Vector2(1.4, 1.2)
			r.p(p.x, p.y, 2, 2, Color("1f566c"))

func _vegen() -> void:
	if veg == "kert":
		Rajz.uj(self, -8, _tukor_rajz)
		create_tween().tween_property(self, "_pa", 1.0, 5.0)
		targy(250, 330, _rajzol, Rect2(166, 48, 148, 60), Vector2(240, 60))
		await var_(1.2)
		await _beszol(_emberek[2], "kl_%s1" % visel)
		var t := 0.0
		while t < 24.0 and _var < 0.0:
			await get_tree().process_frame
			t += get_process_delta_time()
		while _var >= 0.0 and _var < 6.5:
			await get_tree().process_frame
	else:
		await var_(1.0)
		await _beszol(_emberek[2], "kl_%s2" % visel)
		if Beall.zsolti or Beall.kati == 2:
			var f: AnimatedSprite2D
			if Beall.zsolti:      # Zsolti beáll mellé, a kezében a doboz
				f = figura("kollega_kozel", 500, 290, true)
				_melle = f
				Rajz.uj(self, 3, func(r: Rajz):
					var p := f.position + Vector2(-24, -64)
					r.p(p.x, p.y, 24, 11, Color("8fb4c8"))
					r.p(p.x + 1, p.y + 3, 22, 6, Color("c8542a"))
					r.p(p.x + 1, p.y + 3, 22, 2, Color("ecd9a0"))
					r.p(p.x - 1, p.y - 2, 26, 3, Color("2f6f8f"))
					r.p(p.x - 1, p.y - 2, 26, 1, Color("5f9fbf"))
					r.p(p.x + 17, p.y + 8, 7, 5, Color("daa07c")))
			else:
				f = _mogott[3]
				_melle = f
				f.z_index = 1
				create_tween().tween_property(f, "modulate", Color(0.96, 0.95, 0.98), 0.8)
			for g in [_emberek[2], _emberek[3]]:      # az övé marad a hely
				_otthon[g] += 60.0
			elenged()
			await setal(f, bluem.position.x + 42.0, 34)
			f.flip_h = true
			bluem.flip_h = false
			iranyit(bluem, 250, 372, 34)
			await mond(f, "kl_zsolti" if Beall.zsolti else "kl_apuka", {"auto": 1.2, "vazlat": false})
		else:
			Beall.hang("harmonika", -20.0)
		await get_tree().create_timer(5.0, false).timeout
	elenged()
	sugo("")
	Beall.hang("ding", -14.0)
	await var_(0.9)
	vege.emit(null)

func _rajzol() -> void:
	helyek.clear()
	bluem.flip_h = true
	bluem.play("nyul")
	_var = 0.0
	Beall.hang("krem", -20.0, 1.4)
	await get_tree().create_timer(4.6, false).timeout
	allj(bluem)
