#!/usr/bin/env python3
"""Külső átnézéshez csomag a demo_naplo.gd kimenetéből: időbélyeges képlapok, áttekintő, teljes képek, idővonal.
python3 tools/atnezo_csomag.py <nézelődő mappa> <tétlen mappa> <cél mappa>"""
import csv, os, shutil, sys
from PIL import Image, ImageDraw, ImageFont
A, T, C = sys.argv[1:4]
NEV = {"kantin": "Kantin (jelen, hétfő)", "uvegen_at": "Átcsúszás a múltba", "hatul": "Autó hátsó ülése (4 éves)", "hatar": "Határ", "flida": "FLIDA áruház",
 "ovi_kint": "Óvoda, udvar", "ovi": "Óvoda, bent", "otthon": "Otthon, konyha", "gep": "Számítógép (10 éves)", "auto": "Út a határon át", "szobam": "Bluem szobája a házban", "haz": "Családi ház", "haz2": "Családi ház, az évek (10–18)", "robogo": "A robogós fiú",
 "hazateres": "Hazalátogatások (30–41 éves)", "lakas": "Saját lakás, este (42 éves)", "kepeslap": "Képeslap: a demó vége", "atmenet": "átmenet"}
f = lambda n: ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", n)
mp = lambda t: "%d:%02d" % (t // 60, t % 60)

def olvas(m):
    n = _olvas(m)      # három másodpercnél hosszabb „átmenet”: a ház, amikor a játék nem jelezte vissza (irányítás nem mérve)
    i = 0
    while i < len(n):
        j = i
        while j < len(n) and n[j][1] == n[i][1]: j += 1
        if n[i][1] == "atmenet" and n[j - 1][0] - n[i][0] > 5:
            for k in range(i, j): n[k] = (n[k][0], "haz2", -1, 0, 0)
        i = j
    return n

def _olvas(m):
    return [(float(r["mp"]), r["jelenet"], int(r["iranyit"]), int(r["buborek"]), int(r["mondatvalasztas"])) for r in csv.DictReader(open(m + "/naplo.csv"))]

def szakaszok(n):
    ki = []
    for i, r in enumerate(n):
        dt = (n[i + 1][0] if i + 1 < len(n) else r[0] + .25) - r[0]
        if not ki or ki[-1]["nev"] != r[1]:
            ki.append(dict(nev=r[1], tol=r[0], hossz=0, ir=0, bub=0, nez=0, maxnez=0, buborekok=0, _b=0))
        q = ki[-1]; q["hossz"] += dt; q["ir"] += dt * r[2]; q["mert"] = r[2] >= 0; q["bub"] += dt * r[3]
        q["buborekok"] += r[3] > q["_b"]; q["_b"] = r[3]
        q["nez"] = 0 if r[2] else q["nez"] + dt; q["maxnez"] = max(q["maxnez"], q["nez"])
    return ki

def tabla(n):
    s = "| Kezdet | Jelenet | Hossz | A játékos irányít | Leghosszabb szakasz irányítás nélkül | Beszédbuborék |\n|---|---|---:|---:|---:|---:|\n"
    for q in szakaszok(n):
        if q["nev"] == "atmenet" and q["hossz"] < 3: continue
        if not q["mert"]:
            s += "| %s | %s | %s | nem mérve | nem mérve | nem mérve |\n" % (mp(q["tol"]), NEV[q["nev"]], mp(q["hossz"])); continue
        s += "| %s | %s | %s | %d%% | %d mp | %d |\n" % (mp(q["tol"]), NEV.get(q["nev"], q["nev"]), mp(q["hossz"]), 100 * q["ir"] / q["hossz"], q["maxnez"], q["buborekok"])
    return s

shutil.rmtree(C, ignore_errors=True)
for d in ("1-attekinto", "2-idovonal", "3-kepek", "4-mozgas"): os.makedirs(C + "/" + d)
na, nt = olvas(A), olvas(T)
hol = lambda t: min(na, key=lambda r: abs(r[0] - t))
kepek = sorted(k for k in os.listdir(A) if k.endswith(".jpg"))

def lap(lista, cel, oszlop, w):
    h = w * 9 // 16; sor = -(-len(lista) // oszlop)
    l = Image.new("RGB", (oszlop * (w + 8) + 8, sor * (h + 30) + 8), "#202024"); d = ImageDraw.Draw(l)
    for i, (k, cim) in enumerate(lista):
        x, y = 8 + i % oszlop * (w + 8), 8 + i // oszlop * (h + 30)
        l.paste(Image.open(A + "/" + k).convert("RGB").resize((w, h), Image.LANCZOS), (x, y)); d.text((x, y + h + 3), cim, font=f(15), fill="#e8e4da")
    l.save(cel, quality=88)

for i in range(0, len(kepek), 30):
    r = []
    for k in kepek[i:i + 30]:
        t = int(k[:-4]); a = hol(t); r.append((k, "%s  %s  %s" % (mp(t), a[1], "" if a[2] < 0 else "irányít" if a[2] else "néz")))
    lap(r, "%s/2-idovonal/%02d_%s.jpg" % (C, i // 30 + 1, mp(int(kepek[i][:-4])).replace(":", "-")), 6, 384)

# jelenetenként négy kép: egyenletesen, a sötét átmenetek nélkül
fo = []
for n in dict.fromkeys(r[1] for r in na):
    if n == "atmenet": continue
    ks = [k for k in kepek if hol(int(k[:-4]))[1] == n]
    ks = [k for k in ks if sum(Image.open(A + "/" + k).convert("L").resize((16, 9)).getdata()) / 144 > 12] or ks
    if not ks: continue
    v = list(dict.fromkeys(ks[int((j + .5) * len(ks) / 4)] for j in range(4)))
    for k in v: shutil.copy(A + "/" + k, "%s/3-kepek/%s_%s.jpg" % (C, n, k[:-4]))
    fo += [(k, "%s  %s" % (NEV.get(n, n), mp(int(k[:-4])))) for k in v[1:3]]
lap(fo, C + "/1-attekinto/minden-helyszin.jpg", 4, 480)
open(C + "/idovonal.md", "w").write("""# Idővonal

Két gépi végigjátszásból készült, a játék saját idejében mérve.

- **Nézelődő robot:** minden megfogható dolgot egyszer megnéz, aztán továbbmegy. Nem ember: nem gondolkodik és nem olvas, viszont olyat is megnéz, amit egy ember kihagyna.
- **Tétlen:** senki nem nyúl a játékhoz, a jelenetek legfeljebb 35 másodperc után maguktól lépnek. Ez azt mutatja, mennyi magától is lemegy.

Az „irányít” azt jelenti, hogy a játék ekkor fogad beavatkozást; becslés a jelenetek belső állapotából. A buborékban megjelenő mondatokat számolja, a csak hallható beszédet nem.

## Nézelődő robot, összesen %s

%s
## Tétlen, összesen %s

%s""" % (mp(na[-1][0]), tabla(na), mp(nt[-1][0]), tabla(nt)))
print(tabla(na))
