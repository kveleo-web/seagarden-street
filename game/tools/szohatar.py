"""Egy párbeszéd-felvétel sorhatárai szóra pontosan (ElevenLabs Scribe): a parbeszed.py idejei pontatlanok, és a rossz határ a másik szájába adja a szót.
Futtatás a game/ mappából: python3 tools/szohatar.py <felvétel.mp3> [nyelv]   -> <felvétel.mp3>.hatar.json = [[ki, első szó kezdete, utolsó szó vége, szöveg], ...]"""
import sys, json, re, subprocess, difflib
f = sys.argv[1]; ny = sys.argv[2] if len(sys.argv) > 2 else 'hu'
sor = json.load(open(f + '.json'))
v = json.loads(subprocess.run(['curl', '-s', '--max-time', '55', 'https://api.elevenlabs.io/v1/speech-to-text', '-H', 'xi-api-key: kornyezet', '-F', 'model_id=scribe_v2', '-F', 'language_code=' + ny, '-F', 'timestamps_granularity=word', '-F', 'tag_audio_events=false', '-F', 'file=@' + f], capture_output=True, check=True).stdout)
if 'words' not in v: sys.exit(str(v)[:300])
norm = lambda s: re.sub(r'[^\wáéíóöőúüű]', '', s.lower())
hall = [(norm(w['text']), w['start'], w['end']) for w in v['words'] if w['type'] == 'word' and norm(w['text'])]
irt = [(norm(w), i) for i, (_, _, _, t) in enumerate(sor) for w in re.sub(r'\[.*?\]', '', t).replace('-', ' ').split() if norm(w)]
# a felismert szavakat betűnként illeszti a szöveghez, így az elütés és a számjegy sem csúsztatja el
hb = [(c, k) for k, (w, _, _) in enumerate(hall) for c in w]; ib = [(c, i) for w, i in irt for c in w]
szav = [{} for _ in hall]
for a, b, n in difflib.SequenceMatcher(None, [c for c, _ in hb], [c for c, _ in ib], False).get_matching_blocks():
    for q in range(n): d = szav[hb[a + q][1]]; d[ib[b + q][1]] = d.get(ib[b + q][1], 0) + 1
s = [max(d, key=d.get) if d else None for d in szav]
for k in range(len(s)):      # ismeretlen szó: az előzőhöz tartozik; a sorok csak előre mehetnek
    e = s[k - 1] if k else 0
    if s[k] is None or s[k] < e: s[k] = e
o = []
for i, (w, _, _, t) in enumerate(sor):
    x = [hall[k] for k in range(len(s)) if s[k] == i]; o.append([w, x[0][1], x[-1][2], t] if x else [w, None, None, t])
json.dump(o, open(f + '.hatar.json', 'w'), ensure_ascii=False)
print(f, 'hiányzó sor:', [i for i, x in enumerate(o) if x[1] is None], '| legnagyobb eltérés:', round(max(abs(x[1] - y[1]) for x, y in zip(o, sor) if x[1] is not None), 2), 'mp')
