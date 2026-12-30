"""A család kimondott mondatai (Virág választásai, 2026-12-27: anyu Vera, papa Miklós, apu Pál (2026-12-30), nagyi „Fake Nagyi”) -> tools/forras/anyu/*.mp3, hang/sz_*.wav.
python3 tools/anyu_hang.py felvesz [név eleje, pl. asztal]   (kreditbe kerül; ami már megvan, azt nem veszi föl újra)
python3 tools/anyu_hang.py vag       (mondatokra vágja; a hang magassága és hangereje itt áll)"""
import re, sys, os, json, subprocess, wave, numpy as np
from scipy.signal import butter, sosfilt
R = 22050; HANG = {'hu': 'xjlfQQ3ynqiEyRpArrT8', 'de': 'xjlfQQ3ynqiEyRpArrT8', 'en': 'MnUw1cSnpiLoLhpd3Hqp'}; F = 'tools/forras/anyu/'      # angolul amerikai hang, akcentus nélkül (Virág, 2026-12-27)
T = {k: (h, e) for k, h, e in re.findall(r'"(\w+)": \["((?:[^"\\]|\\.)*)", "((?:[^"\\]|\\.)*)"\]', open('scripts/szovegek.gd').read())}
CS = {      # egy felvétel egy hangulat; a szám a hangmagasság (idősebb anyu mélyebb)
 'flida': (.9, 'f_a1 f_a1b f_hivas f_a3'), 'nyar': (.9, 'n_a0 n_a5 n_a1 n_a2 n_a3 n_r0 n_r1 n_r2 n_r3 n_r4'),
 'otthon': (.9, 'h_1 h_3 h_5 h_jo3 h_neni hp_majd hp_v_semmi h_r1 h_r2'), 'haz': (.9, 'haz_fent3 haz_lent4 haz_egy1 haz_f2 haz_h2 haz_s1 haz_s3 haz_be2 haz_fogmosas haz_b1 haz_b2'),
 'szoba': (.9, 'szob_v1 szob_v4 szob_ej szob_haz szob_mit pc_szamla pc_kit2 pc_level pc_elromlott pc_vissza vd_menjunk vd_indulunk vd_utolso'),
 'oreg': (.84, 'ht_a1 ht_c1 ht_t1 ht_b2 ht_c0 ht_c2 ht_a6 ht_a7 ht_b4 ht_a2 ht_a3 ht_a5 ht_k1 ht_k4 ht_jo2 ht_c4'),
 'konyha': (.9, 'hr_honnan hr_v_johetek hr_v_kerdezzem hr_v_szeretnem hr_v_semmit hr_v_semmi hr_tilt hr_masanya hr_v_nemmegyek hp_na hp_v_lovak hp_v_lanyok hp_v_milyen hp_v_sose hp_v_nemtetszik hp_v_messze h_puszta2 n_a5c n_a5n'),
 'dallas': (.9, 'haz_k1 haz_k3 haz_k5 haz_k6 ht_szep'),
 'sotet': (.9, 'n_a5_d n_a1_d n_a3_d n_r0_d n_r3_d n_r4_d h_puszta2_d hp_majd_d hr_tilt_d szob_v1_d szob_haz_d haz_b2_d haz_k6_d ht_a7_d ht_k4_d h_r1_d'),
 'nemet': (.9, 'n_g1 n_g2 n_g3 a_anyu1 a_anyu2 f_a4 f_a5')}
# a halasbódé asztala, mindenki a saját hangján, mélyítés nélkül; angolul még nincs hozzájuk amerikai hang
CS |= {'libibest': (.84, 'ht_a2')}      # Budapest neve Huntáziában (Virág, 2026-12-30); az 'oreg' után áll. Az angolt „Libby-best” alakban kell kérni, különben elmosódik
CS |= {'vettuk': (.84, 'ht_k4')}      # újra fölvéve (Virág, 2026-12-29); az 'oreg' után áll, hogy vágáskor ez maradjon meg
CS |= {'asztal_anyu': (.9, 'i_v9 i_v6 i_h2 i_h3'), 'asztal_apu': (1, 'i_v1 i_v3 i_v4 i_v8 i_v5 i_v7'), 'asztal_papa': (1, 'i_p1 i_p2 i_s1 i_s3 i_h5'), 'asztal_nagyi': (1, 'i_n1 i_n2 i_n3 i_s2 i_h4')}
# anyu németje egy leheletnyivel magyarosabb (Virág, 2026-12-30), és nyugodtabban mondja; a 'nemet' után áll
CS |= {'dnemet_a': (.9, 'n_g1 n_g2 n_g3 a_anyu1 a_anyu2'), 'dnemet_b': (.9, 'f_a4 f_a5')}
KIE = {'asztal_apu': 'hKhfFLXtMF0fNNwqR5iD', 'asztal_papa': 'zqSgQYLgidMI4Wt9Eiri', 'asztal_nagyi': 'GR7sEEuYK7zwbszBt9zK'}      # nagyi: „Fake Nagyi”, Virág saját hangja (2026-12-27)
ELO = {'i_v1': '[quietly, hesitant] ', 'i_v3': '[mumbling] ', 'i_v8': '[quietly] ', 'i_v5': '[tired, apologetic] ', 'i_v7': '[quietly, unsure] '}
# Hol áll, miközben mondja: [a szoba első visszaverődései (ms, erő), tompítás Hz]. Lecsengő visszhang nincs, a terek tele vannak holmival.
CSEMPE, SZOBA, AUTO, BOLT = [((7, .34), (11, .3), (17, .24), (23, .18), (31, .12)), 8500], [((9, .26), (15, .2), (26, .12)), 5200], [((3, .42), (5, .36), (8, .28)), 3600], [((13, .24), (21, .2), (34, .16), (43, .1)), 6500]
HOL = {'flida': BOLT, 'nyar': SZOBA, 'otthon': CSEMPE, 'haz': CSEMPE, 'szoba': SZOBA, 'oreg': CSEMPE, 'vettuk': CSEMPE, 'libibest': CSEMPE, 'konyha': CSEMPE, 'dallas': SZOBA, 'sotet': CSEMPE, 'nemet': AUTO, 'dnemet_a': AUTO, 'dnemet_b': BOLT}
MAGYAROS = '[slight Hungarian accent] '
def terben(a, hol):
    ki = a.copy()
    for ms, v in hol[0]: d = int(ms * R / 1000); ki[d:] += sosfilt(butter(1, 2600 + 14000 / ms, fs=R, output='sos'), a)[:-d] * v
    return sosfilt(butter(1, hol[1], fs=R, output='sos'), ki) / (1 + .5 * sum(v for _, v in hol[0]))
def lista():
    for nev, (m, k) in CS.items():
        if len(sys.argv) > 2 and not nev.startswith(sys.argv[2]): continue
        for ny in (['de'] if 'nemet' in nev else ['hu'] if nev in KIE or nev == 'asztal_anyu' else ['hu', 'en']): yield nev, m, k.split(), ny
os.makedirs(F, exist_ok=True)
if sys.argv[1] == 'felvesz':
    from concurrent.futures import ThreadPoolExecutor
    def f(a):
        nev, _, k, ny = a; ki = f'{F}{nev}_{ny}.mp3'
        if os.path.exists(ki): return ki, 'megvan'
        if not KIE.get(nev, 'x'): return nev, 'nincs hozzá hang'
        r = subprocess.run([sys.executable, 'tools/beszed.py', KIE.get(nev, HANG[ny]), ki, '\n'.join((MAGYAROS if nev.startswith('dnemet') else ELO.get(x, '')) + T[x][ny == 'en'] for x in k), 'eleven_v3', ny, '0.5' if nev in KIE or nev.startswith('dnemet') else '0.0'], capture_output=True, text=True)
        return ki, (r.stdout + r.stderr).strip().split('\n')[-1]
    with ThreadPoolExecutor(3) as p:
        for x in p.map(f, lista()): print(*x, flush=True)
else:
    for nev, mag, k, ny in lista():
        p = f'{F}{nev}_{ny}.mp3'
        if not os.path.exists(p): print('nincs még felvéve:', nev, ny); continue
        a = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', p, '-af', f'rubberband=pitch={mag if ny != "en" else mag + .08}', '-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
        a = sosfilt(butter(2, [90, 9500], 'band', fs=R, output='sos'), a); a = np.tanh(a / np.sqrt(np.mean(a[abs(a) > .02] ** 2)) * .19 * 1.1) / 1.1
        a = terben(a, HOL[nev]) if nev in HOL else a
        j = json.load(open(p + '.json')); c = j['characters']; kt, vt = j['character_start_times_seconds'], j['character_end_times_seconds']
        e = np.sqrt(np.convolve(a ** 2, np.ones(660) / 660, 'same')); hatar = [0]
        for i, ch in enumerate(c):
            if ch == '\n':      # a sorok közti legcsendesebb pont, a jelzett határ körül
                q0, q1 = int((vt[i - 1] - .12) * R), int((kt[min(i + 1, len(c) - 1)] + .12) * R); s = e[q0:q1]
                cs = np.flatnonzero(s <= max(s.min() * 1.5, .004)); hatar.append(q0 + int(np.median(cs)))
        hatar.append(len(a)); assert len(hatar) == len(k) + 1, (nev, ny, len(hatar), len(k))
        for n, x0, x1 in zip(k, hatar, hatar[1:]):
            x = a[x0:x1]; b = np.flatnonzero(e[x0:x1] > .012); x = x[max(0, b[0] - 1300):b[-1] + 2600].copy(); x[:200] *= np.linspace(0, 1, 200); x[-900:] *= np.linspace(1, 0, 900)
            with wave.open(f'hang/sz_{dict(szob_mit="szob_mita").get(n, n)}{"_en" if ny == "en" else ""}.wav', 'w') as w: w.setparams((1, 2, R, len(x), 'NONE', '')); w.writeframes((x / max(1, abs(x).max() / .85) * 32767).astype('<i2').tobytes())
        print(nev, ny, [round((y - x) / R, 1) for x, y in zip(hatar, hatar[1:])])
