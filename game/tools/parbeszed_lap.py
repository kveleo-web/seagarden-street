"""A szerkeszthető párbeszédlap adatai (artifact): jelenetenként a játék szövegei két nyelven. Futtatás a game/ mappából: python3 tools/parbeszed_lap.py <ki.json>"""
import json, re, sys
forras = open('scripts/szovegek.gd').read()
T = {k: [json.loads('"%s"' % x) for x in (a, b)] for k, a, b in re.findall(r'^\s*"([\w]+)":\s*\["((?:[^"\\]|\\.)*)",\s*"((?:[^"\\]|\\.)*)"\]', forras, re.M)}
JEL = [('Kantin', 'most, 42 évesen', ['kantin', 'reklam']), ('Autó', '1988', ['hatul', 'auto']), ('FLIDA', '1988', ['flida', 'vitrin']), ('Az ovi előtt', 'másnap reggel', ['ovi_kint']), ('Ovi', '1988', ['ovi']), ('Séta az ovi után', 'kislányból felnőtt', ['seta']),
 ('A hívás', 'most', ['hivas']), ('A könyv', 'Gudrun Flibs: Mentális test', ['konyv', 'snitt']), ('Konyha', '1988', ['otthon']), ('A régi gép', '10 évesen', ['gep', 'varazslo', 'rajzprog']), ('Két app', 'most', ['delelott', 'ketapp']), ('A ház', '5 évesen, péntek', ['haz']), ('Kamaszszoba', '12–16', ['szobam', 'tini_tukor']),
 ('A robogós fiú', '15 évesen', ['robogo']), ('Hazalátogatás', '30, 37, 41 évesen', ['hazateres']), ('Este otthon', 'most', ['lakas', 'telefon']),
 ('Folyosó és lift', 'a demó után', ['jelen', 'folyoso', 'lift', 'halasbode', 'homokvar', 'nemet', 'asztal']), ('BOMIDO', 'a demó után', ['bolt', 'krem']), ('Nyaraló és puszta', 'a demó után', ['nyaralo', 'puszta', 'kozeli']), ('Vendégségben, tábor, szóló', 'a demó után', ['vendeg', 'tabor', 'szolo', 'ora', 'level', 'level_olvas']),
 ('Berlin és vonat', 'a demó után', ['berlin', 'berlin_utca', 'vonat']), ('Terrence szülei', 'a demó után', ['panel', 'csaladi']), ('A windowsos gép', '18 évesen, a demó után', ['pc', 'sziget', 'kvak']), ('A hétfők köre', 'a demó után', ['utca', 'lepcsohaz', 'kor_lakas', 'kor_lift', 'kert', 'oktatas'])]
KI = {'a': 'Gyerek', 'b': 'Gyerek', 'c': 'Gyerek', 'kf': 'Kolléga', 'anyu': 'Anyu', 'apu': 'Apu', 'papa': 'Papa', 'nagyi': 'Nagyi', 'neni': 'Néni', 'ovono': 'Óvónő', 'bluem': 'Bluem', '_bl': 'Bluem', '_bluem': 'Bluem', '_anyu': 'Anyu', '_apu': 'Apu', '_nagyi': 'Nagyi', '_terr': 'Terrence', 'terrence': 'Terrence', 'or': 'Őr', '_or': 'Őr', 'orno': 'Őr', 'eladó': 'Eladó', 'elado': 'Eladó'}
# Amit csak hallani: [cím, forrásfájl magyarul, angolul, A neve, B neve]. Itt a változtatáshoz új felvétel kell.
HALLOTT = {'Kantin': [('A szomszéd asztal', 'iroda/duo', 'iroda/duo_en', 'Nő', 'Apuka'), ('Ebédlő, később', 'iroda/duo3', 'iroda/duo3_en_uj', '', ''), ('Zsoltiról', 'iroda/zsolti2', 'iroda/zsolti2_en', '', '')],
 'FLIDA': [('Két nő a polcnál', 'flida_nok', None, '', '')], 'A hívás': [('A sarok mögött', 'iroda/taps', 'iroda/taps_en', '', ''), ('Vezetők', 'iroda/vezeto', 'iroda/vezeto_en', '', '')],
 'Folyosó és lift': [('Lift: kiárusítás', 'iroda/duo4', 'iroda/duo4_en', '', ''), ('Ki hova költözött', 'iroda/telepules', 'iroda/telepules_en', '', ''), ('Szerverek', 'iroda/szerver', 'iroda/szerver_en', '', ''), ('Bluem asztala mögött', 'iroda/lap', 'iroda/lap_en', '', ''), ('Szekunder', 'iroda/szekunder', 'iroda/szekunder_en', '', '')],
 'BOMIDO': [('Az őr és az eladó', 'bolt/tinder', 'bolt/tinder_en', '', '')], 'Berlin és vonat': [('A két néni', 'iroda/vonat', 'iroda/vonat_en', '', '')], 'A hétfők köre': [('A két szomszéd', 'iroda/lepcso', 'iroda/lepcso_en', '', '')],
 'Este otthon': [('Hangjáték a rádióban', 'radio/harmadik', 'radio/harmadik_en', '', '')]}
def sejt(k):
    if m := re.match(r'[a-z]+_(anyu|papa|apu|nagyi|bluem|terr)\d*$', k): return {'terr': 'Terrence'}.get(m[1], m[1].capitalize())
    if m := re.match(r'uj_(\d+)', k): return 'Nő' if int(m[1]) % 2 else 'Férfi'
    if re.match(r'[vswx]_', k): return 'Bluem, félmondat'
    return {'kv': 'Könyv', 'kj': 'Kijelző', 'sn': 'Felirat', 'nn_b': 'Bluem'}.get(k.split('_')[0], '')
def olvas(f):
    sok = 12 if f and '/duo3' in f else 999      # a duo3 többi sora nem szól a játékban, helyette a zsolti2
    if not f: return []
    return [(m[1], m[2]) if (m := re.match(r'(\w{1,12}):\s*(.*)', s)) else ('', s) for s in open(f'tools/forras/{f}.txt').read().split('\n') if s.strip()][:sok]
volt, ki = set(), []
for nev, mikor, scr in JEL:
    sorok = []
    for s in scr:
        try: kod = open(f'scripts/{s}.gd').read()
        except FileNotFoundError: continue
        for m in re.finditer(r'"([\w%]+)"', kod):
            k = m[1]
            ks = [k] if k in T and '_' in k else sorted((x for x in T if re.fullmatch(k.replace('%d', r'\d+').replace('%s', r'\w+'), x)), key=lambda x: [int(y) if y.isdigit() else y for y in re.split(r'(\d+)', x)]) if k.find('%') > 2 else []
            if len(ks) > 40: continue
            for x in ks:
                if x in volt or not T[x][0].strip() or x.startswith('sug_'): continue
                volt.add(x); elott = kod[max(0, m.start() - 40):m.start()]; b = re.search(r'mond\("?(\w+)"?, $', elott)
                sorok.append([x, (KI.get(b[1], '') if b else '') or sejt(x), *T[x]])
    hal = []
    for cim, h, e, a, b in HALLOTT.get(nev, []):
        H, E = olvas(h), olvas(e)
        nevek = {'A': a or 'A', 'B': b or 'B'}
        hal.append({'cim': cim, 'sorok': [[f"{h.replace('/', '-')}-{i + 1}", nevek.get((H[i] if i < len(H) else E[i])[0], (H[i] if i < len(H) else E[i])[0]), H[i][1] if i < len(H) else '', E[i][1] if i < len(E) else ''] for i in range(max(len(H), len(E)))]})
    if sorok: ki.append({'nev': nev, 'mikor': mikor, 'sorok': sorok, 'hallott': hal})
for x in T:
    if x.startswith('pc_') and x not in volt:
        volt.add(x); next(j for j in ki if j['nev'].startswith('A windowsos'))['sorok'].append([x, '', *T[x]])
mar = [x for x in T if x not in volt and T[x][0].strip() and not x.startswith('sug_')]
ki.append({'nev': 'Többi szöveg', 'mikor': 'menü, tárgyak, feliratok', 'sorok': [[x, '', *T[x]] for x in mar]})
json.dump(ki, open(sys.argv[1], 'w'), ensure_ascii=False, separators=(',', ':'))
print(len(T), [(j['nev'], len(j['sorok'])) for j in ki])
