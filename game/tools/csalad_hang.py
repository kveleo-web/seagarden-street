"""A konyha és a ház beszéde, 2. változat (Virág, 2026-12-28: „sokkal jobb voiceover a konyhában és otthon”).
A mondatok párbeszédként készülnek, hogy egymásnak feleljenek; mindenki a saját, Virág választotta hangján szól. Angolul amerikai hangok.
A mélyítés a hang jellegét megtartja (formáns), a szoba csak lehelet, 32 kHz. A sorok közti hangerőkülönbség megmarad.
python3 tools/csalad_hang.py felvesz [név eleje]   (kreditbe kerül; ami megvan, azt nem veszi újra)
python3 tools/csalad_hang.py vag"""
import sys, os, re, json, base64, subprocess, wave, urllib.request, numpy as np
from concurrent.futures import ThreadPoolExecutor
from scipy.signal import butter, sosfilt
F = 'tools/forras/csalad/'; R = 32000
T = {k: (h, e) for k, h, e in re.findall(r'"(\w+)": \["((?:[^"\\]|\\.)*)", "((?:[^"\\]|\\.)*)"\]', open('scripts/szovegek.gd').read())}
HANG = {'hu': {'y': 'xjlfQQ3ynqiEyRpArrT8', 'a': 'hKhfFLXtMF0fNNwqR5iD', 'p': 'zqSgQYLgidMI4Wt9Eiri', 'n': 'GR7sEEuYK7zwbszBt9zK', 't': 'WNxHBFUm0NC5fojx98kr', 'l': 'FjP9B4mLkNfFrNuqoeIk', 'f': 'TumdjBNWanlT3ysvclWh', 'g': 'So1xYhVoPuU9ivXmy9r8', 'e': '3w3wekuD5gl2p2VY6XPZ', 'o': 'aHxQFXyVkyzQf4jXRhs3', 'm': 'Dme3o25EiC1DfrBQd73f'},
        'en': {'y': 'MnUw1cSnpiLoLhpd3Hqp', 'a': 'IXa3pM2v3YjF2UVeGPGR', 'p': 'pqHfZKP75CvOlQylNhV4', 'n': '5u41aNhyCU6hXOcjPPv0', 't': 'kdnRe2koJdOK4Ovxn2DI', 'l': 'gOkFV1JMCt0G0n9xmBwV', 'f': '9zLFHNGnMvMZLsvkq9sl', 'g': 'Hnpxw7UVU42zyEQIcdkL', 'e': '3w3wekuD5gl2p2VY6XPZ', 'o': 'aHxQFXyVkyzQf4jXRhs3', 'm': 'O4cGUVdAocn0z4EpQ9yF'}}
MAG = {'y': .92, 'a': 1, 'p': 1, 'n': 1, 't': 1, 'l': 1, 'f': 1, 'g': 1, 'e': 1, 'o': 1, 'm': 1}      # f: a robogós fiú, g: a haverja, y: anyu, a: apu, p: papa, n: nagyi, t: Terrence anyukája, l: Pista az alattuk lévő teraszon, e: a BOMIDO eladója, o: az őre, m: a nő a motoron
KIEJT = {'lecsó': 'letcho', 'Lecsó': 'Letcho', 'Pista': 'Pishta'}      # az angol hangnak
KI, HA, SO = '[calling to the next room] ', '[quietly] ', '[sighs] '
HANG['hu']['k'] = 'ofztPf325OLi8Mfyj9XY'; HANG['en']['k'] = 'TX3LPaxmHKxFdv7VOQHJ'; MAG['k'] = 1      # k: a tévé kommentátora (tools/teve_hang.py)
# (terem, sorok): ki, kulcs, játékmód
J = {
 'konyha1': ('konyha', [('y', 'h_neni'), ('y', 'h_1'), ('y', 'h_3'), ('y', 'h_5', HA), ('y', 'h_jo3', HA), ('y', 'h_r1', HA), ('y', 'h_r2', HA), ('y', 'h_r1_d', HA)]),
 'konyha4': ('konyha', [('y', 'h_1a')]),      # 2026-12-29
 'utca_par': ('utca', [('e' if i % 2 else 'o', f'uj_{i}') for i in range(1, 11)]),      # a két árnyék a lángosnál (seta.gd), Virág jóváhagyta, 2026-12-29
 'cickok': ('utca', [('e', 'uj_1', '[confiding, amused] ')]),      # az utca_par első sora, új szöveggel (Virág, 2026-12-29)
 'motoros': ('utca', [('m', 'mt_1', '[shouting over the engine, laughing] '), ('m', 'mt_2', '[shouting, giggling] '), ('m', 'mt_3', '[shouting, thrilled] '), ('m', 'mt_4', '[shouting, cracking up] ')]),      # menet közben kiabál hátra (ceger.gd, seta.gd)
 # nyelvi lektorálás (Virág, 2026-12-29): csak magyarul, az eredeti csoportokban ezek a sorok már nem érvényesek
 'apu_v4': ('utca', [('a', 'i_v4', '[mumbling] ')]), 'lekt_masanya': ('konyha', [('y', 'hr_masanya')]), 'lekt_k6': ('haz', [('y', 'haz_k6')]), 'lekt_uj3': ('utca', [('e', 'uj_3')]),
 'konyha2': ('konyha', [('y', 'h_puszta2'), ('y', 'hp_na'), ('y', 'hp_v_lovak'), ('y', 'hp_v_lanyok'), ('y', 'hp_v_milyen'), ('y', 'hp_v_sose'), ('y', 'hp_v_nemtetszik'), ('y', 'hp_v_messze'), ('y', 'hp_v_semmi'), ('y', 'hp_majd', SO), ('y', 'h_puszta2_d'), ('y', 'hp_majd_d')]),
 'konyha3': ('konyha', [('y', 'hr_honnan'), ('y', 'hr_v_johetek'), ('y', 'hr_v_kerdezzem'), ('y', 'hr_v_szeretnem'), ('y', 'hr_v_semmit'), ('y', 'hr_v_semmi'), ('y', 'hr_tilt'), ('y', 'hr_masanya'), ('y', 'hr_v_nemmegyek'), ('y', 'hr_tilt_d')]),
 'haz_rud': ('haz', [('a', 'haz_be1', SO), ('y', 'haz_be2', KI), ('a', 'haz_fent1', KI), ('p', 'haz_fent2', KI), ('y', 'haz_fent3', KI), ('n', 'haz_fent4', KI), ('n', 'haz_lent1'), ('a', 'haz_lent2', KI), ('p', 'haz_lent3', KI), ('y', 'haz_lent4', KI), ('a', 'haz_jaj')]),
 'haz_egy': ('haz', [('y', 'haz_egy1'), ('p', 'haz_egy2'), ('n', 'haz_egy3', KI), ('y', 'haz_fogmosas', KI)]),
 'haz_sor': ('haz', [('y', 'haz_s1'), ('a', 'haz_s2'), ('y', 'haz_s3'), ('y', 'haz_k1'), ('a', 'haz_k2'), ('y', 'haz_k3'), ('a', 'haz_k4'), ('y', 'haz_k5'), ('y', 'haz_k6'), ('y', 'haz_k6_d')]),
 'haz_film': ('haz', [('n', 'haz_g1'), ('p', 'haz_g2'), ('n', 'haz_g3'), ('p', 'haz_g4'), ('p', 'haz_h3'), ('n', 'haz_h4'), ('a', 'haz_h1'), ('y', 'haz_h2')]),
 'haz_hiv': ('haz', [('n', 'haz_hiv1', KI), ('a', 'haz_hiv2', KI), ('n', 'haz_hiv3', KI), ('a', 'haz_hiv4', KI)]),
 'haz_hetv': ('haz', [('a', 'haz_f1'), ('y', 'haz_f2'), ('a', 'haz_f3'), ('p', 'haz_v1'), ('n', 'haz_v2', HA), ('p', 'haz_v3')]),      # a haz_v1 innen már nem érvényes: haz_teesz után nem vágjuk újra
 'haz_teesz': ('haz', [('p', 'haz_v1')]),      # a tanácselnökből volt téeszelnök lett (Virág, 2026-12-28)
 'haz_baba': ('haz', [('y', 'haz_b1', KI), ('y', 'szob_haz'), ('y', 'haz_b2'), ('y', 'haz_b2_d', HA), ('y', 'haz_b4', '[softly, tired] '), ('a', 'haz_b5'), ('y', 'haz_b6', HA), ('n', 'haz_b3')]),
 # a panelterasz: elsőre lelkes, másodszorra már röviden, harmadszorra csak a dolgát mondja. Bluem itt is néma, mint felnőttként mindenhol.
 'terasz1': ('terasz', [('t', 'pn_1', '[cheerful] '), ('t', 'pn_a1', '[enthusiastic] '), ('t', 'pn_a2'), ('t', 'pn_a3'), ('t', 'pn_a4'), ('t', 'pn_a5'), ('t', 'pn_a7'), ('t', 'pn_h2', '[delighted] '), ('t', 'pn_h3'), ('t', 'pn_h4'), ('t', 'pn_m2', '[brushing it off] '), ('t', 'pn_d1')]),
 'terasz2': ('terasz', [('t', 'pn_b1'), ('t', 'pn_b2'), ('t', 'pn_b3'), ('t', 'pn_b4'), ('t', 'pn_b5', '[kindly] ')]),
 'terasz3': ('terasz', [('t', 'pn_c1', '[trailing off] '), ('t', 'pn_c2'), ('t', 'pn_c3'), ('t', 'pn_c4')]),
 # szárazabb, önironikus változat (Virág, 2026-12-28: „árnyaltabb és szarkasztikusabb a maga egyszerű módján”)
 'teraszb1': ('terasz', [('t', 'pn_1', '[cheerful] '), ('t', 'pn_a1', '[deadpan] '), ('t', 'pn_a2', '[dry] '), ('t', 'pn_a3', '[deadpan] '), ('t', 'pn_a5', '[wry] '), ('t', 'pn_a7', '[knowingly] '), ('t', 'pn_h4', '[deadpan] '), ('t', 'pn_m2', '[dry] ')]),
 'teraszb2': ('terasz', [('t', 'pn_b3', '[conspiratorial] '), ('t', 'pn_b4', '[wry] '), ('t', 'pn_c3', '[quietly, warm] ')]),
 # a robogós fiú (Virág jóváhagyta, 2026-12-29). Csak viccel, nem gonosz. Bluem néma.
 'robogos_ut': ('utca', [('f', 'rb_f1', '[calling out, amused] '), ('g', 'rb_f2', '[casual] '), ('f', 'rb_f3', '[shrugging it off] ')]),
 'robogos_tel': ('telefon', [('f', 'rb_h1', '[cheeky, holding back a laugh] '), ('g', 'rb_h2', '[whispering, giggling] '), ('f', 'rb_h3', '[playful] '), ('f', 'rb_h4', '[cheerful] ')]),
 'robogos_haz': ('haz', [('y', 'rb_i1', '[calling to the next room, excited] '), ('y', 'rb_a1', '[eager] '), ('y', 'rb_a2', '[delighted] '), ('y', 'rb_a3', '[knowingly] '), ('a', 'rb_p1', '[dry] '), ('y', 'rb_a4', '[warm] '), ('y', 'rb_a5', '[cheerful] ')]),
 'robogos_kapu': ('utca', [('y', 'rb_a7', '[eager] '), ('y', 'rb_a8', '[reassuring] ')]),
 # apu újra, magában (Virág, 2026-12-29: ne színészkedjen; kishitű kisvárosi tesitanár). A többi csoportban a régi hangja van, onnan már nem vágjuk.
 'baba_en': ('haz', [('y', 'haz_b2_d', HA), ('y', 'haz_b4', '[softly, tired] '), ('y', 'haz_b6', HA), ('n', 'haz_b3')]),      # csak angolul: a haz_baba magyarul már megvan
 'apu_haz': ('haz', [('a', 'haz_be1', '[quietly, tired] '), ('a', 'haz_s2', '[mumbling, matter-of-fact] '), ('a', 'haz_k2'), ('a', 'haz_k4', HA), ('a', 'haz_h1', '[mumbling] '), ('a', 'haz_b5', '[hesitant, quietly] '), ('a', 'rb_p1', '[unsure] ')]),
 'apu_tev': ('haz', [('a', 'haz_f1', '[quietly, to himself] '), ('a', 'haz_f3', '[mumbling, content] '), ('a', 'haz_hiv2', KI), ('a', 'haz_hiv4', KI)]),
 'apu_rud': ('haz', [('a', 'haz_fent1', KI), ('a', 'haz_lent2', KI), ('a', 'haz_jaj', SO)]),
 'terasz_lent': ('lent', [('l', 'pn_l1', '[calling up] ')]),
 'terasz_le': ('terasz', [('t', 'pn_l2', '[calling down, cheerful] ')]),
}
J |= {'dallas': ('haz', [('y', 'haz_s3', '[gossiping, matter-of-fact] ')]), 'foci': ('haz', [('y', 'haz_ff1'), ('p', 'haz_ff3', '[content] ')]),
 'apu_foci': ('haz', [('a', 'haz_ff2', '[quietly, resigned] '), ('a', 'haz_hivf1', KI), ('a', 'haz_hivf2', KI)]),
 'teve_f': ('haz', [('k', 'tv_f1', '[excited sports commentator, shouting over engines] '), ('k', 'tv_f2', '[sports commentator] ')]),
 'teve_g': ('haz', [('k', 'tv_g1', '[sports commentator, tension rising] '), ('k', 'tv_g2', '[sports commentator, screaming, ecstatic] ')])}      # 2026-12-30
# 2026-12-30: a motoros nő (q) és a cickós nő (c) mélyebb, rekedtebb, fiúsabb hangon, színészkedés nélkül; a baba a 121-ben (b) mindig egyforma, kedves; Y: anyu idősen
for ny_, d_ in (('hu', dict(q='3w3wekuD5gl2p2VY6XPZ', c='6nzWVLaMJ6ggJVvvtJdE', b='LHd1o0sXDSOHnsdcjLbM', Y=HANG['hu']['y'])), ('en', dict(q='U8IgIt6wJwcg8P18O4tl', c='VWH2c3eNaWZMOIq4VMUS', b='xGUHhh2nTjMT9ipYdJSa', Y=HANG['en']['y'], o=HANG['en']['g']))): HANG[ny_] |= d_
MAG |= dict(q=.92, c=.85, b=1, Y=.86); RE = '[hoarse, low voice, casual] '
J |= {'motoros2': ('utca', [('q', f'mt_{i}', '[hoarse, low voice, calling back over an engine] ') for i in range(1, 5)]),
 'utca2': ('utca', [('c' if i % 2 else 'o', f'uj_{i}', RE if i % 2 else '') for i in range(1, 11)]),
 'baba121': ('haz', [('b', f'bb_{i}', '[calm, pleasant, even tone] ') for i in range(1, 9)]),
 'motoros3': ('utca', [('q', 'mt_1', '[hoarse, low voice, calling back over an engine] ')]),      # magyarul a „hell nah” kiejtése miatt újra
 'terr_anyu': ('haz', [('Y', f'ht_tz{i}', '[friendly, matter-of-fact] ') for i in (1, 4, 5, 7)])}
# a tetkós, vapelős nő magyarul Virág választotta hangon (2026-12-30); csak az ő sorai, a barátnőé marad az utca2-ből
HANG['hu']['L'] = 'LHd1o0sXDSOHnsdcjLbM'; HANG['en']['L'] = HANG['en']['c']; MAG['L'] = .85
J |= {'utca3': ('utca', [('L', f'uj_{i}', RE) for i in range(1, 11, 2)])}
# a sarki néni szemtől szembe kedves (Virág, 2026-12-30); a pletykája: tools/pletyka_hang.py, ugyanezzel a hanggal
HANG['hu']['N'] = '6nzWVLaMJ6ggJVvvtJdE'; HANG['en']['N'] = 'InPfT8SCsBWmxrEUIkkQ'; MAG['N'] = .93
J |= {'sarki1': ('utca', [('N', 'nn_0', '[warm] '), ('y', 'nn_0b'), ('N', 'nn_1', '[warm] '), ('N', 'nn_2'), ('y', 'nn_3'), ('N', 'nn_4', '[warm, sympathetic] '), ('N', 'nn_5'), ('y', 'nn_6')]),
 'sarki2': ('utca', [('N', 'nn_7', '[warm] '), ('y', 'nn_8'), ('N', 'nn_9', '[warm] '), ('N', 'nn_10'), ('y', 'nn_11'), ('N', 'nn_12', '[warm] ')])}
# Bluem és Terrence otthon (Virág, 2026-12-30). B: a „mikorra tervezitek” nőhöz és az ebédlőbeli nőhöz hasonló, picit mélyebb az előbbinél, nem modoros; T: fiatal férfi, nem bemondó, nem színész
HANG['hu'] |= {'B': 'Dme3o25EiC1DfrBQd73f', 'T': '3DRcczmb3qwp5aVD9M9E'}; HANG['en'] |= {'B': 'az2Mp58wQOuqO5SHlCwL', 'T': 'LOo9Bth4vwKVICRwk2QF'}; MAG |= {'B': 1.13, 'T': 1.09}
for k_, m_ in [('fi_a', 'fi_a'), ('va_a', 'va_a')] + [(f'lm{i}_{x}', f'lm{i}_{x}') for i in range(3) for x in 'ab']:
    for n_ in '12': T[f'{k_}{n_}h'] = tuple(f'{T[k_][l]} {T[m_ + n_][l]}' for l in (0, 1))      # az összerakott mondatok egyben
OT = '[casual, talking at home, relaxed] '; HU_ = '[deadpan, playful] '
J |= {'lakas_ny': ('haz', [('T', 'lk_ny', '[calling out from inside] ')]), 'lakas_be': ('haz', [('T', 'lk_t0', OT), ('T', 'lk_t3'), ('T', 'lk_t1'), ('T', 'pk_t', OT), ('T', 'ge_t'), ('T', 'cs_t1', OT), ('B', 'cs_b1', OT), ('T', 'cs_t2')]),
 'lakas_rim': ('haz', [(w, f'kb{i}_{w.lower()}', HU_ if i in (1, 4) else '') for i in range(1, 7) for w in 'TB'] + [('T', 'kb_v1', OT), ('B', 'kb_v2', OT)]),
 'lakas_film': ('haz', [('T', 'fi_t1', '[casually quoting a movie] '), ('B', 'fi_a1h', OT), ('T', 'fi_r1', OT), ('B', 'fi_b1'), ('T', 'fi_t3'), ('T', 'fi_t4'), ('B', 'fi_b2', OT), ('B', 'fi_a2h'), ('T', 'fi_r2', OT)]),
 'lakas_tel': ('haz', [('B', 'tn_1', OT), ('T', 'tn_2', OT), ('B', 'tn_3'), ('T', 'tn_4', '[quietly] '), ('B', 'tn_5', '[quietly] '), ('T', 'ej_1', '[quietly, deadpan] '), ('T', 'ej_1b', '[quietly, deadpan] '), ('B', 'ej_2', '[quietly, holding back a laugh] ')]),
 'lakas_kathe': ('haz', [('T', 'kt_p1', OT), ('B', 'kt_p2', OT), ('T', 'kt_p3'), ('T', 'kt_d1', OT), ('B', 'kt_d2', OT), ('T', 'kt_d3'), ('B', 'kt_d4'), ('T', 'kt_o1', OT), ('B', 'kt_o2', OT)])}
J |= {f'lakas_m{i}': ('haz', [('T', f'lm{i}_t1', OT)] + [('B', f'lm{i}_{x}h', OT) for x in ('a1', 'a2', 'b1', 'b2')] + [('T', f'lm{i}_t2', OT), ('B', f'lm{i}_v1'), ('B' if i == 1 else 'T', f'lm{i}_k1'), ('T' if i == 1 else 'B', f'lm{i}_k2')]) for i in range(3)}
BS = [x for n in J if n.startswith('lakas_') for x in J[n][1] if x[0] == 'B']      # angolul Bluem külön, egy mélyebb hangon (az első túl magas volt); a párbeszédekből a sorai ezért kimaradnak
J |= {f'lakasb{i}': ('haz', BS[i::2]) for i in (0, 1)}
J |= {'ujra_be': ('haz', [('T', 'lk_ny', OT)])}      # amit elsőre nem lehetett érteni
# Otthon direkt rosszul beszélnek németül, elváltoztatott hangon, és nyávognak egymásnak (Virág, 2026-12-30). TORZ: a vágáskor ennyivel csúszik a hang, a formánssal együtt
KOM = {'T': ['[silly high squeaky voice] ', '[goofy pompous deep voice] ', '[silly nasal voice] ', '[whispering dramatically] ', '[silly high squeaky voice] ', '[goofy pompous deep voice] '],
 'B': ['[silly deep growly voice] ', '[silly squeaky voice, trying not to laugh] ', '[fake crying, silly] ', '[goofy deep voice] ', '[silly growly voice] ', '[silly squeaky voice, trying not to laugh] ']}
J |= {'torz_rim': ('haz', [(w, f'kb{i}_{w.lower()}', KOM[w][i - 1]) for i in range(1, 7) for w in 'TB']),
 'torz_mi': ('haz', [('B', 'mi_1', '[imitating a cat, questioning meow] '), ('T', 'mi_2', '[imitating a grumpy cat, short meow] '), ('T', 'mi_3', '[purring like a cat] '), ('B', 'mi_4', '[tiny quiet cat meow] '), ('T', 'mi_5', '[tiny quiet cat meow] '),
  ('B', 'mi_6', '[imitating a cat, long demanding meow] '), ('T', 'mi_7', '[imitating an offended cat, long yowl] '), ('B', 'mi_8', '[tiny hopeful cat meow] '), ('T', 'mi_9', '[deadpan] ')])}
# vacsora: mi volt ma; és a második doboz (Virág, 2026-12-30)
J |= {'este_baba': ('haz', [('T', 'va_t1', OT), ('B', 'va_a1h', OT), ('T', 'va_1t1'), ('B', 'va_1b1', OT), ('T', 'va_1t2'), ('B', 'va_1b2', '[dry, matter-of-fact] '), ('T', 'va_1t3', '[warm, quiet] ')]),
 'este_hivas': ('haz', [('B', 'va_a2h', OT), ('T', 'va_2t1', '[amused] '), ('B', 'va_2b1', '[dry] '), ('T', 'va_2t2'), ('B', 'va_2b2', '[dry, holding back a laugh] ')]),
 'este_kek': ('haz', [('T', 'va_t2', OT), ('B', 'va_b2', OT), ('T', 'va_t3', '[amused] '), ('T', 'va_t4', OT), ('B', 'va_b4', '[dry, evasive] ')]),
 'este_doboz': ('haz', [('T', 'db_t1', OT), ('B', 'db_b1', '[honest, a little puzzled] ')])}
TORZ = {'kb1_t': 1.22, 'kb1_b': .8, 'kb2_t': .84, 'kb2_b': 1.2, 'kb3_t': 1.12, 'kb3_b': .86, 'kb5_t': 1.25, 'kb5_b': .8, 'kb6_t': .82, 'kb6_b': 1.22, 'mi_1': 1.12, 'mi_4': 1.2, 'mi_5': 1.25, 'mi_8': 1.2}
TEREM = {'utca': ([], 11000), 'telefon': ([], 3300), 'terasz': ([(5, .12), (8, .08)], 10500), 'lent': ([(12, .2), (23, .12)], 2600), 'konyha': ([(7, .13), (11, .1), (17, .07)], 11500), 'haz': ([(9, .1), (15, .07)], 9500)}
os.makedirs(F, exist_ok=True)
# Terrence angolul (Virág, 2026-12-30: az első „túl mély, túl színészes”): új hang, játékmód nélkül, minden angol sora külön; a nyávogása marad
HANG['en']['T'] = 'QCOsaFukRxK1IUh7WVlM'; CICA = ('mi_2', 'mi_3', 'mi_5', 'mi_7')
TS = [('T', x[1], '[calling out] ' if x[1] == 'lk_ny' else '[quietly] ' if x[1] in ('tn_4', 'ej_1', 'ej_1b') else '') for n in J if n.startswith(('lakas_', 'este_', 'torz_mi')) for x in J[n][1] if x[0] == 'T' and x[1] not in CICA and not re.match(r'kb\d', x[1])]
# Anyu magyarul és németül (Virág, 2026-12-30: „legyen ez anyué mindenhol”): minden sora itt, egyszer. V: fiatalon, a hang a maga magasságán; W: idősen, mélyebben. A may_proba és a mayde_p a jóváhagyott próba.
HANG['hu'] |= dict(V='MwUMLXurEzSN7bIfIdXF', W='MwUMLXurEzSN7bIfIdXF'); MAG |= dict(V=1, W=.88)
TEREM |= {'auto': ([(3, .2), (5, .16), (8, .1)], 6500), 'bolt': ([(13, .12), (21, .09)], 9500)}
MJ = {x[1]: x[2] for n in J for x in J[n][1] if x[0] in 'yY' and len(x) > 2} | {'f_hivas': '[calling out] ', 'vd_indulunk': KI, 'ht_a1': KI, 'haz_fogmosas': KI, 'haz_b2_d': HA}
MG = {'may_ovi': ('konyha', 'h_1a h_3 h_5 h_jo3 h_r1 h_r2'), 'may_puszta': ('konyha', 'h_puszta2 hp_na hp_v_lovak hp_v_lanyok hp_v_milyen hp_v_sose hp_v_nemtetszik hp_v_messze hp_v_semmi hp_majd'),
 'may_kerdez': ('konyha', 'hr_honnan hr_v_johetek hr_v_kerdezzem hr_v_szeretnem hr_v_semmit hr_v_semmi hr_masanya hr_v_nemmegyek'), 'may_haz': ('haz', 'haz_be2 haz_fent3 haz_lent4 haz_egy1 haz_fogmosas haz_f2 haz_h2 haz_ff1'),
 'may_sor': ('haz', 'haz_s1 haz_k1 haz_k3 haz_k5 haz_b2 haz_b4 haz_b6'), 'may_szoba': ('haz', 'szob_v1 szob_v4 szob_ej szob_haz szob_mita vd_menjunk vd_indulunk vd_utolso'),
 'may_gep': ('haz', 'pc_szamla pc_kit2 pc_level pc_elromlott pc_vissza'), 'may_fiu': ('haz', 'rb_i1 rb_a1 rb_a2 rb_a3 rb_a4 rb_a5'), 'may_kapu': ('utca', 'rb_a7 rb_a8 nn_0b nn_3 nn_6 nn_8 nn_11 i_v9 i_v6 i_h2 i_h3'),
 'may_flida': ('bolt', 'f_a1b f_a2 f_a3 f_a3b f_a3c f_hivas'), 'may_nyar1': ('haz', 'n_a0 n_a5 n_a1 n_a2 n_a3 n_a5c n_a5n'), 'may_nyar2': ('haz', 'n_r0 n_r1 n_r2 n_r3 n_r4'),
 'may_ido1': ('haz', 'ht_a1 ht_t1 ht_b2 ht_c0 ht_c2 ht_a6 ht_a7 ht_b4 ht_c4'), 'may_ido2': ('haz', 'ht_a2 ht_a3 ht_a5 ht_k1 ht_jo2 ht_szep ht_tz1 ht_tz4 ht_tz5 ht_tz7'),
 'may_sot1': ('haz', 'h_r1_d h_puszta2_d hp_majd_d hr_tilt_d szob_v1_d szob_haz_d haz_b2_d haz_k6_d'), 'may_sot2': ('haz', 'n_a5_d n_a1_d n_a3_d n_r0_d n_r3_d n_r4_d ht_a7_d ht_k4_d'),
 'may_szoval': ('haz', 'n_r0 haz_fogmosas'), 'may_proba': ('haz', 'h_1 haz_b1 haz_s3 hr_tilt haz_k6 f_a1 ht_c1 ht_k4'), 'mayde': ('auto', 'n_g1 n_g2 n_g3 a_anyu2 f_a4 f_a5'), 'mayde_p': ('auto', 'a_anyu1')}
J |= {n: (h, [('W' if k.startswith('ht_') else 'V', k, '[slight Hungarian accent] ' if n.startswith('mayde') else HA if k.endswith('_d') else MJ.get(k, '')) for k in q.split()]) for n, (h, q) in MG.items()}
# Az otthoni állatnyelvük (Virág, 2026-12-30: „hülyébben nyávogunk… speciális fejhangú állatnyelv”): csúcsra vitt fejhang, vidéki papagáj módjára. A dorombolás (mi_3) a régi
FEJ, FEJH = '[absurdly high falsetto, silly talking parrot voice] ', '[tiny high falsetto, whispering, silly parrot voice] '
J |= {'torz_fej': ('haz', [('B', 'mi_1', FEJ), ('T', 'mi_2', FEJ), ('B', 'mi_6', FEJ), ('T', 'mi_7', FEJ), ('B', 'mi_10', '[ridiculous high-pitched cat meowing] '), ('T', 'mi_11', '[ridiculous high-pitched cat meowing] '), ('B', 'mi_8', FEJ), ('T', 'mi_9', '[deadpan] '), ('B', 'mi_4', FEJH), ('T', 'mi_5', FEJH)])}
TORZ |= {'mi_1': 1.22, 'mi_2': 1.5, 'mi_4': 1.22, 'mi_5': 1.45, 'mi_6': 1.25, 'mi_7': 1.5, 'mi_8': 1.22, 'mi_10': 1.25, 'mi_11': 1.5}
# Terrence magyarul jákópapagájként, vidékiesen (Virág, 2026-12-30); eleven_v3, stability 0
PAPF = '[in a shrill, squeaky falsetto, imitating a talking parrot, rural village accent] '
J |= {'torz_pap': ('haz', [('T', 'mi_2', PAPF), ('T', 'mi_7', PAPF), ('T', 'mi_5', PAPF), ('T', 'mi_11', PAPF)])}
PAP = {'mi_2': 1.5, 'mi_7': 1.35, 'mi_5': 1.8, 'mi_11': 1.15}
MOND = {'mi_1': 'Húsikááá?', 'mi_2': 'Mingyá jön Mónikaaa!', 'mi_7': 'Jön má Mónikaaa!', 'mi_5': 'Mónika má alszik.', 'mi_11': 'Mraúúú! Mraú! Mraúúú!', 'mi_4': '…húsika?', 'mi_6': 'Húsikááááá!'}      # így ejtik magyarul
# nagyi magyarul (Virág választása, 2026-12-30; előtte „Fake Nagyi”, Virág saját hangja): minden magyar sora külön, a halasbódé asztala is
HANG['hu']['n'] = 'SAOUP5N5SWWofScPAMW1'
NM = list({x[1]: x for n in J if n != 'baba_en' for x in J[n][1] if x[0] == 'n'}.values())
J |= {'magn_haz': ('haz', NM), 'magn_asztal': ('utca', [('n', k) for k in ('i_n1', 'i_n2', 'i_n3', 'i_s2', 'i_h4')])}
# Bluem magyarul (Virág, 2026-12-30: „ez hasonlít a leginkább az én hangomra”): minden magyar sora külön, a vacsora a próbafelvételből; emelés nélkül kb. 208 Hz
HANG['hu']['B'] = 'RjgBjNgGkuZd49zyCxIq'; MAG['B'] = 1
BE = [x for n in ('este_baba', 'este_hivas', 'este_kek', 'este_doboz') for x in J[n][1] if x[0] == 'B']
BM = [x for n in J if n.startswith('lakas_') for x in J[n][1] if x[0] == 'B' and not re.match(r'kb\d', x[1])]
J |= {f'magb{i}': ('haz', BM[i::4]) for i in range(4)} | {'magb_este': ('haz', BE), 'magb_u': ('haz', [('B', k, '[calm, clearly spoken] ') for k in ('tn_1', 'tn_3')]), 'torz_magb': ('haz', [x for x in J['torz_rim'][1] + J['torz_mi'][1] if x[0] == 'B'])}
J |= {f'angt{i}': ('haz', TS[i::4]) for i in range(4)} | {'torz_angt': ('haz', [x for x in J['torz_rim'][1] if x[0] == 'T'])}
munka = [(n, ny) for n in J for ny in ('hu', 'en') if (len(sys.argv) < 3 or n.startswith(sys.argv[2])) and (n, ny) not in (('baba_en', 'hu'), ('torz_pap', 'en'), ('utca3', 'en'), ('torz_angt', 'hu'), *((f'angt{i}', 'hu') for i in range(4)), ('lakasb0', 'hu'), ('lakasb1', 'hu')) and not (('magb' in n or 'magn' in n or n.startswith('may')) and ny == 'en') and not (n.startswith(('lekt_', 'apu_v4', 'motoros3')) and ny == 'en')]
def kiejt(x): return re.sub('|'.join(KIEJT), lambda m: KIEJT[m[0]], x)
def felvesz(q):
    n, ny = q; ki = f'{F}{n}_{ny}.mp3'
    if os.path.exists(ki): return n, ny, 'megvan'
    inp = [{'text': (s[2] if len(s) > 2 else '') + (kiejt(T[s[1]][1]) if ny == 'en' else MOND.get(s[1], T[s[1]][0]).replace('Hell nah', 'Hel ná')), 'voice_id': HANG[ny][s[0]]} for s in J[n][1]]
    r = urllib.request.Request('https://api.elevenlabs.io/v1/text-to-dialogue/with-timestamps?output_format=mp3_44100_128', json.dumps({'model_id': 'eleven_v3', 'language_code': 'de' if n.startswith('mayde') else ny, 'settings': {'stability': 1.0 if n in ('motoros2', 'motoros3', 'utca2', 'baba121') else .5}, 'inputs': inp}).encode(), {'xi-api-key': 'kornyezet', 'content-type': 'application/json'})
    try: v = urllib.request.urlopen(r, timeout=110)
    except urllib.error.HTTPError as e: return n, ny, e.code, e.read()[:300]
    kr = v.headers.get('character-cost'); d = json.load(v); open(ki, 'wb').write(base64.b64decode(d['audio_base64']))
    json.dump([[s['dialogue_input_index'], s['start_time_seconds'], s['end_time_seconds']] for s in d['voice_segments']], open(ki + '.json', 'w'))
    return n, ny, 'kredit', kr
ZAJ = 'afftdn=nr=24:nf=-34:tn=1,agate=threshold=0.022:ratio=4:range=0.04:attack=4:release=140'      # apu angol hangja mögött alapzaj van: vágás és keverés előtt kiszűrjük
def zajos(ki): return 'apu_' in ki and ki.endswith('_en.mp3')
def hatarok(ki, sz, betuk):
    """Hol ér véget egy mondat. A kapott időbélyegek fokozatosan lemaradnak a hangtól, ezért a vágás mindig valódi csendbe kerül:
    azt a csendsort választja, ahol a lemaradás egyenletes, a csend hosszú, és a mondatok hossza arányos a szövegükkel."""
    n = len(betuk)
    if n == 1: return [(0, 99)]
    o = subprocess.run(['ffmpeg', '-i', ki, '-af', (ZAJ + ',silencedetect=-38dB:0.1') if zajos(ki) else 'silencedetect=-38dB:0.1', '-f', 'null', '-'], capture_output=True, text=True).stderr
    m = re.search(r'Duration: 00:(\d+):([\d.]+)', o); L = int(m[1]) * 60 + float(m[2])
    K = [float(x) for x in re.findall(r'silence_start: (-?[\d.]+)', o)]; V = [float(x) for x in re.findall(r'silence_end: ([\d.]+)', o)] + [L]
    cs = [(max(a, 0), b) for a, b in zip(K, V)]
    e = cs[0][1] if cs[0][0] < .05 else 0; v = cs[-1][0] if cs[-1][1] > L - .06 else L; cs = [c for c in cs if c[0] > e and c[1] < v]
    seb = sum(betuk) / (v - e - sum(b - a for a, b in cs)); t = [(max(q[2] for q in sz if q[0] == i) + min(q[1] for q in sz if q[0] == i + 1)) / 2 for i in range(n - 1)]
    def ido(a, b): return max(.05, b - a - sum(max(0, min(b, y) - max(a, x)) for x, y in cs))
    def hossz(i, a, b): return 1.2 * abs(np.log(ido(a, b) * seb / betuk[i]))
    J_ = {(-1, 0.0): (0, [])}
    for i in range(n - 1):
        uj = {}
        for k, (a, b) in enumerate(cs):
            cs_d = max(0, a - t[i]) if t[i] < a else min(0, b - t[i])
            for (k0, d0), (ar, ut) in J_.items():
                if k <= k0: continue
                w = ar + hossz(i, cs[k0][1] if k0 >= 0 else e, a) + 1.5 * abs(cs_d - d0) - min(.8, b - a) * 1.2
                if (k, cs_d) not in uj or w < uj[k, cs_d][0]: uj[k, cs_d] = (w, ut + [k])
        J_ = uj
    ut = min(((ar + hossz(n - 1, cs[k][1], v), u) for (k, d), (ar, u) in J_.items()))[1]
    H = [e] + [x for k in ut for x in cs[k]] + [v]; return [(H[2 * i], H[2 * i + 1]) for i in range(n)]
def vag(q):
    n, ny = q; ki = f'{F}{n}_{ny}.mp3'; terem, sor = J[n]
    if not os.path.exists(ki): return n, ny, 'nincs felvétel'
    sz = json.load(open(ki + '.json')); h = [(x[1], x[2]) for x in json.load(open(ki + '.hatar.json'))] if os.path.exists(ki + '.hatar.json') else hatarok(ki, sz, [len(re.sub(r'\W', '', T[x[1]][ny == 'en'])) for x in sor]); sz = [[i, a, b] for i, (a, b) in enumerate(h)]
    def be(m): return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', ki] + ((['-af', ZAJ] if zajos(ki) else []) if m == 1 else ['-af', f'rubberband=pitch={m}:formant=preserved:pitchq=quality']) + ['-ac', '1', '-ar', str(R), '-f', 's16le', '-'], capture_output=True, check=True).stdout, '<i2') / 32768
    hang = {m: be(m) for m in {MAG[s[0]] if ny == 'hu' else 1 for s in sor}}; e0 = []
    ref = {}      # beszélőnként egy hangerő
    for i, s in enumerate(sor):
        x = hang[MAG[s[0]] if ny == 'hu' else 1]; ref.setdefault(s[0], []).append(x[int(min(q[1] for q in sz if q[0] == i) * R):int(max(q[2] for q in sz if q[0] == i) * R)])
    ref = {k: np.sqrt(np.mean(np.concatenate(v)[abs(np.concatenate(v)) > .02] ** 2)) for k, v in ref.items()}
    for i, s in enumerate(sor):
        if n == 'torz_fej' and ny == 'hu' and s[0] == 'T' and s[1] != 'mi_9': continue
        if n not in ('torz_fej', 'torz_pap') and (((s[0] in 'yY' and ny == 'hu') or (s[0] == 'a' and not n.startswith('apu_')) or (s[0] == 'B' and ny == 'en' and n.startswith('lakas_')) or (n == 'lakas_rim' and i < 12) or (s[0] == 'n' and ny == 'hu' and 'magn' not in n) or (s[0] == 'B' and ny == 'hu' and 'magb' not in n) or (n.startswith('magb') and n != 'magb_u' and s[1] == 'tn_1') or (n == 'magb_u' and s[1] == 'tn_3') or (s[0] == 'T' and ny == 'en' and 'angt' not in n and s[1] not in CICA)) or (s[1].startswith('mi_') and s[1] != 'mi_3')): continue
        x = hang[MAG[s[0]] if ny == 'hu' else 1]; a, b = min(q[1] for q in sz if q[0] == i), max(q[2] for q in sz if q[0] == i)
        el = max([q[2] for q in sz if q[0] < i], default=0); ko = min([q[1] for q in sz if q[0] > i], default=len(x) / R)
        x = x[int(max((el + a) / 2, a - .12) * R):int(min((ko + b) / 2, b + .3) * R)].copy()
        x = sosfilt(butter(2, [80, 13500], 'band', fs=R, output='sos'), x); g = 1
        if zajos(ki): g = np.clip(ref[s[0]] / np.sqrt(np.mean(x[abs(x) > .01] ** 2)), 1, 5) ** .7      # az elmotyogott sorai is hallatszanak
        if 'angt' in n: g = {'tn_4': 3.0, 'ej_1b': 1.7}.get(s[1], 1)      # a két legsuttogottabb sora
        if n.startswith('magn'): g = np.clip(ref['n'] / np.sqrt(np.mean(x[abs(x) > .01] ** 2)), .7, 6) ** .8      # a kiabálása mellett a csendes sorai is hallatszanak
        if n.startswith('may'): g = np.clip(ref[s[0]] / np.sqrt(np.mean(x[abs(x) > .01] ** 2)), .7, 5) ** .75
        x = np.tanh(x * g / ref[s[0]] * .17)
        ir, hz = TEREM[terem]; y = np.concatenate([x, np.zeros(1200)])
        for ms, v in ir: d = int(ms * R / 1000); y[d:d + len(x)] += sosfilt(butter(1, 3800, fs=R, output='sos'), x) * v
        y = sosfilt(butter(1, hz, fs=R, output='sos'), y)
        if terem == 'telefon': y = sosfilt(butter(4, [320, 3300], 'band', fs=R, output='sos'), y) * 1.25      # a kagylóból szól
        z = np.flatnonzero(np.sqrt(np.convolve(y ** 2, np.ones(640) / 640, 'same')) > .009); y = y[max(0, z[0] - 900):z[-1] + 3000]
        y[:300] *= np.linspace(0, 1, 300); y[-1800:] *= np.linspace(1, 0, 1800); y *= min(1, .85 / abs(y).max())
        if n.startswith('torz_') and s[1] in TORZ: y = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-f', 's16le', '-ar', str(R), '-ac', '1', '-i', '-', '-af', f'rubberband=pitch={PAP[s[1]] if n == "torz_pap" else TORZ[s[1]]}', '-f', 's16le', '-'], input=(y * 32767).astype('<i2').tobytes(), capture_output=True, check=True).stdout, '<i2') / 32768
        nev = s[1]; e0.append(round(len(y) / R, 1))
        with wave.open(f'hang/sz_{nev}{"_en" if ny == "en" else ""}.wav', 'w') as w: w.setparams((1, 2, R, len(y), 'NONE', '')); w.writeframes((y * 32767).astype('<i2').tobytes())
    return n, ny, e0
if __name__ == '__main__':
    with ThreadPoolExecutor(3) as p:
        for x in p.map(felvesz if sys.argv[1] == 'felvesz' else vag, munka): print(*x, flush=True)
