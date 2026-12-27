"""A játék összes hangja egy szerkeszthető csomagban, beszélő magyar nevekkel; a zenék sávokra bontva is.
A sávok a zene-scriptekből készülnek: ugyanaz a futás, csak egy hangszer szól, a teljes szám hangerejével (összeadva a kész zenét adják).
Futtatás a game/ mappából: python3 tools/hanggyujtemeny.py <célmappa>"""
import numpy as np, wave, shutil, sys, os, tempfile, re
CEL = sys.argv[1]; os.makedirs(CEL, exist_ok=True)
HANG = {
    'kn_1': 'ebédlő - önrész', 'kn_2': 'ebédlő - tízes Apgar', 'kn_3': 'ebédlő - a húgom lakása', 'kn_4': 'ebédlő - három évig otthon', 'kn_5': 'ebédlő - Kati hogy van', 'kn_6': 'ebédlő - Kati jól van', 'kn_7': 'ebédlő - vagy kertes ház', 'kn_8': 'ebédlő - vagy keressen mást', 'kn_9': 'ebédlő - igen', 'kn_10': 'ebédlő - futok tízet', 'kn_11': 'ebédlő - ott állok az építkezésen', 'kn_12': 'ebédlő - éjjel nem kelek', 'kn_13': 'ebédlő - konyhasziget', 'kn_14': 'ebédlő - kétszer', 'kn_15': 'ebédlő - kétszer 2', 'kn_16': 'ebédlő - a motor', 'kn_17': 'ebédlő - távol - Gyál', 'kn_18': 'ebédlő - távol - a másodikat mikorra', 'kn_19': 'ebédlő - távol - fél hatkor elindul', 'kn_20': 'ebédlő - távol - ikrek', 'kn_21': 'ebédlő - távol - grill', 'kn_22': 'ebédlő - távol - két perc kávé', 'flida_nok': 'FLIDA - két nő a szomszédokról', 'flida_penz1': 'FLIDA - Wie immer, nő', 'flida_penz2': 'FLIDA - Wie immer, férfi', 'iroda_moraj': 'háttér - irodai duma (körbeér)', 'kantin_moraj': 'háttér - ebédlői moraj (körbeér)', 'sz_d_1': 'német kolléga - d_1', 'sz_d_10': 'német kolléga - d_10', 'sz_d_11': 'német kolléga - d_11', 'sz_d_2': 'német kolléga - d_2', 'sz_d_3': 'német kolléga - d_3', 'sz_d_4': 'német kolléga - d_4', 'sz_d_5': 'német kolléga - d_5', 'sz_d_6': 'német kolléga - d_6', 'sz_d_7': 'német kolléga - d_7', 'sz_d_8': 'német kolléga - d_8', 'sz_d_9': 'német kolléga - d_9', 'sz_d_h1': 'német hívás - d_h1', 'sz_d_h1b': 'német hívás - d_h1b', 'sz_d_h2': 'német hívás - d_h2', 'sz_d_h2b': 'német hívás - d_h2b', 'sz_d_h3': 'német hívás - d_h3', 'sz_d_h3b': 'német hívás - d_h3b', 'sz_d_h4': 'német hívás - d_h4',
    'havas': 'háttér - havas tévé (körbeér)', 'valcer': 'zene - a gróf keringője (körbeér)', 'sorozat': 'zene - esti sorozat (körbeér)', 'vidra': 'zene - vidramese (körbeér)',
    'pinty': 'effekt - pinty', 'kerek': 'háttér - kocsikerék vizes úton (körbeér)', 'ertesites': 'effekt - megrendelve', 'cica': 'effekt - cica földet ér', 'kutya_nyusz': 'effekt - kutya nyüszít örömében', 'kutya_orul': 'effekt - kutya örül', 'szendvics': 'effekt - szendvicsevés', 'hal': 'effekt - sült hal', 'sor': 'effekt - korty sör', 'salata': 'effekt - uborkasaláta', 'uborka': 'effekt - uborka', 'as': 'effekt - lapát a homokban', 'omlik': 'effekt - omlik a vár', 'vodor': 'effekt - vödör', 'tegely_le': 'effekt - krémes tégely, lecsavarja', 'tegely_ra': 'effekt - krémes tégely, visszacsavarja', 'krem': 'effekt - krém (körbeér)', 'eroter': 'háttér - erőtér a szörnyalakok alatt (körbeér)', 'uveg': 'effekt - ujj a párás ablakon (körbeér)', 'flida_bolt': 'háttér - FLIDA, alapzaj', 'flida_radio': 'zene - FLIDA, a bolti rádió', 'var_kulcs': 'varázsló - kulcs', 'var_szorny': 'varázsló - szörny', 'var_elmerul': 'varázsló - elmerül', 'var_kapu': 'varázsló - kapu', 'kvak': 'gép - KVAK üzenet', 'dorom': 'effekt - dorombolás', 'koppan': 'effekt - seprűnyél a mennyezeten',
    'betu': 'effekt - betű, gépelés', 'csepp': 'háttér - csöpögés', 'csippan': 'effekt - csippanás', 'ding': 'effekt - csengő',
    'dobban': 'effekt - öt lány dobbant', 'eso': 'háttér - eső (körbeér)', 'harsanas': 'effekt - uborkaharsanás', 'kattan': 'effekt - kattanás',
    'lepes': 'effekt - lépés', 'meghajto': 'gép - lemezmeghajtó', 'modem': 'gép - betárcsázás', 'morajlas': 'gép - a varázsló elmerül',
    'motor': 'háttér - régi kocsi motorja (körbeér)', 'ora': 'háttér - falióra (körbeér)', 'plaza': 'háttér - pláza (körbeér)',
    'radio': 'háttér - távoli rádiómormolás (körbeér)', 'vo_p1': 'bemondó - pályaudvar, késik', 'vo_p2': 'bemondó - pályaudvar, másik vágány', 'vo_h1': 'bemondó - kocsi, átszállás', 'vo_h2': 'bemondó - kocsi, a késés oka', 'vo_h3': 'bemondó - kocsi, szétkapcsolás', 'vo_h4': 'bemondó - kocsi, Seagarden', 'vo_h5': 'bemondó - kocsi, gyógyfürdő', 'vizallas': 'háttér - vízállásjelentés az autórádióban (körbeér)', 'uzenet': 'gép - üzenet érkezik', 'zsongas': 'háttér - irodai zsongás (körbeér)',
    'torna': 'zene - tornaóra 112bpm', 'szolo': 'zene - a szóló', 'cd_alter': 'zene - postán jött CD, első szám 104bpm', 'cd_metal': 'zene - postán jött CD, metál 168bpm'}
be = {f[:-4] for f in os.listdir('hang') if f.endswith('.wav')}
assert be == set(HANG), f'nincs neve: {be ^ set(HANG)}'
for f in sorted(os.listdir('hang')):      # a több mondatos foszlányok
    if f.endswith('.ogg'): shutil.copy('hang/' + f, f'{CEL}/foszlány - {f}')
def olvas(p):
    with wave.open(p) as w: return np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(float)
for k, n in HANG.items(): shutil.copy(f'hang/{k}.wav', f'{CEL}/{n}.wav')

nulla = lambda y: y * 0
def szuro(fn, jo): return lambda *a, **k: (lambda y: y if jo(*a, **k) else nulla(y))(fn(*a, **k))   # a kihagyott hang is lefut, így a véletlen zaj ugyanaz marad
def futtat(script, sav, csucs):
    """sav: {függvénynév: melyik hívása szóljon}; csucs: a teljes keverék csúcsai számonként, vagy None az első futásnál"""
    src = open(f'tools/{script}.py').read(); ki = tempfile.mkdtemp(); g = {'__name__': 'x'}; g['_max'] = []
    def oszto(x): g['_max'].append(np.abs(x).max()); return csucs[len(g['_max']) - 1] if csucs else g['_max'][-1]
    g['_oszto'] = oszto
    src = src.replace('np.abs(x).max()', '_oszto(x)').replace("'hang/", "'" + ki + '/')
    # a szűrőt közvetlenül az első használat elé kell tenni: minden def után
    for nev in sav:
        g['_jo_' + nev] = sav[nev]; g['_szuro'] = szuro
        m = re.search(rf'^def {nev}\(.*\n(?:[ \t]+.*\n)*', src, re.M)
        src = src[:m.end()] + f'{nev} = _szuro({nev}, _jo_{nev})\n' + src[m.end():]
    if script == 'torna_zene':      # ott a hívás hangereje árulja el a hangszert
        src = src.replace('def be(s, y, v):\n', 'def be(s, y, v):\n    y = y if _v(v) else y * 0\n'); g['_v'] = sav_v or (lambda v: True)
    exec(compile(src, script, 'exec'), g); return ki, g['_max']
igen, nem = (lambda *a, **k: True), (lambda *a, **k: False)
def bont(script, szamok, savok):
    global sav_v
    sav_v = None; ki, csucs = futtat(script, {}, None)
    for sz, _ in szamok: assert np.abs(olvas(f'{ki}/{sz}.wav') - olvas(f'hang/{sz}.wav')).max() <= 1, sz
    ossz = {sz: 0 for sz, _ in szamok}
    for nev, sav in savok:
        sav_v = sav if callable(sav) else None
        ki, _ = futtat(script, {} if callable(sav) else sav, csucs)
        for sz, cim in szamok:
            x = olvas(f'{ki}/{sz}.wav'); ossz[sz] = ossz[sz] + x
            if np.abs(x).max() > 60: assert np.abs(x).max() < 32767; shutil.copy(f'{ki}/{sz}.wav', f'{CEL}/sáv - {cim} - {nev}.wav')
    for sz, _ in szamok: print(sz, 'a sávok összege legfeljebb ennyivel tér el:', np.abs(ossz[sz] - olvas(f'hang/{sz}.wav')).max(), '/ 32767')
def csak(kell, mind): return {m: (kell[m] if m in kell else nem) for m in mind}
bont('torna_zene', [('torna', 'tornaóra 112bpm')], [('basszus', lambda v: v == .5), ('orgona', lambda v: v == .1), ('dallam', lambda v: v == .26), ('dob', lambda v: v not in (.5, .1, .26))])
F = ('parna', 'penget', 'harang'); bont('szolo_zene', [('szolo', 'a szóló')], [('párna', csak({'parna': igen}, F)), ('pengetés', csak({'penget': igen}, F)), ('dallam', csak({'harang': igen}, F))])
F = ('git', 'dob', 'penget', 'basszus'); bont('pc_hangok', [('cd_alter', 'postán jött CD, első szám 104bpm'), ('cd_metal', 'postán jött CD, metál 168bpm')],
    [('dob', csak({'dob': igen}, F)), ('basszus', csak({'basszus': igen}, F)), ('pengetés', csak({'penget': igen}, F)), ('gitár', csak({'git': lambda m, s, torz, nema=False: torz != 3}, F)), ('dallam', csak({'git': lambda m, s, torz, nema=False: torz == 3}, F))])
print(len(os.listdir(CEL)), 'fájl')
