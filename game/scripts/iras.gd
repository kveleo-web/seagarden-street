class_name Iras
extends RefCounted
# Szöveg rajzolása a saját pixelbetűkkel bármelyik CanvasItem _draw()-jából.

# s: egy sor; pos: bal felső sarok (a nagybetű teteje); visszaadja a szélességet.
static func rajzol(ci: CanvasItem, s: String, pos: Vector2, szin: Color, meret := 1, arnyek := Color(0, 0, 0, 0), max_betu := -1) -> int:
	var x := 0
	var n := 0
	for ch in s:
		if max_betu >= 0 and n >= max_betu:
			break
		n += 1
		if ch == " ":
			x += (Betuk.SZOKOZ + Betuk.KOZ) * meret
			continue
		var b: Array = Betuk.betu(ch)
		if arnyek.a > 0.0:
			for p in b[0]:
				ci.draw_rect(Rect2(pos.x + x + p.x * meret + meret, pos.y + p.y * meret + meret, meret, meret), arnyek)
		for p in b[0]:
			ci.draw_rect(Rect2(pos.x + x + p.x * meret, pos.y + p.y * meret, meret, meret), szin)
		x += (int(b[1]) + Betuk.KOZ) * meret
	return x

static func szeles(s: String, meret := 1) -> int:
	return Betuk.szelesseg(s) * meret
