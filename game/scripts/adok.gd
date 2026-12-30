class_name Adok
# A rádióadók (Virág, 2026-12-29: „több adó legyen a szövegekkel”). Kitalált műsorok: hétköznapi, komoly arccal mondott mondatok, kikacsintás nélkül.
# [hang, a sorok kulcsai, egy sor ideje]. A szövegeik: szovegek.gd (ra_*). Alattuk saját zene (tools/adok_hang.py).
const AUTO := [["vizallas", [], 0.0], ["ado_lecke", ["ra_l1", "ra_l2", "ra_l3", "ra_l4", "ra_l5", "ra_l6"], 2.9], ["valcer", ["ra_k1", "ra_k2", "ra_k3", "ra_k4"], 3.3],
	["ado_landler", ["ra_o1", "ra_o2", "ra_o3", "ra_o4"], 3.2], ["ado_falu", ["ra_g1", "ra_g2", "ra_g3", "ra_g4"], 3.4],
	["dal86", [], 0.0]]      # az utolsó csak a hazaúton szól (Virág, 2026-12-30): kitalált magyar dal 1986-ból, a „Még egy kör”; a szövege: tools/forras/teve/dal86.json
const MAGNO := {"ado_ido": ["ra_i1", "ra_i2", "ra_i3", "ra_i4"], "ado_sziv": ["ra_s1", "ra_s2", "ra_s3", "ra_s4"],
	"ado_josno": ["ra_j1", "ra_j2", "ra_j3", "ra_j4", "ra_j5"], "ado_jatek": ["ra_q1", "ra_q2", "ra_q3", "ra_q4", "ra_q5"]}

const LECKE := {"hu": [0.9, 5.12, 7.71, 9.96, 12.54, 14.54, 18.4], "en": [0.9, 4.71, 7.22, 8.96, 11.36, 13.23, 16.7]}      # föl van mondva (tools/lecke_hang.py): mikor kezdődik a sor, és mikor van vége

# melyik sor szól t másodpercnél (-1: csak a zene); a kör végén két sornyi szünet
static func sor(sorok: Array, t: float, ido: float) -> int:
	if sorok.is_empty():
		return -1
	var i := int(fposmod(t - 0.8, (sorok.size() + 1.5) * ido) / ido)
	return i if t > 0.8 and i < sorok.size() and fposmod(t - 0.8, ido) < ido - 0.3 else -1
