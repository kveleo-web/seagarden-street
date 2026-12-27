"""Párbeszéd egyben felvéve (ElevenLabs v3): a szereplők egymásnak felelnek, rendezői utasítás nélkül, így kevésbé színészkednek.
Futtatás a game/ mappából: python3 tools/parbeszed.py <ki.mp3> <szöveg.txt> <A hang-id> <B hang-id> [stabilitás] [nyelv]   (a szöveg sorai: "A: ..." / "B: ...")
Mellé írja a sorok idejét: <ki.mp3>.json = [[ki, kezdet, vég, szöveg], ...]. A kulcsot a hálózati proxy teszi a kérésbe."""
import sys, json, base64, urllib.request
ki, sz, a, b = sys.argv[1:5]; st = float(sys.argv[5]) if len(sys.argv) > 5 else .5
sor = [l.strip().split(': ', 1) for l in open(sz, encoding='utf-8') if l.strip()]
q = {'model_id': 'eleven_v3', 'language_code': sys.argv[6] if len(sys.argv) > 6 else 'hu', 'settings': {'stability': st}, 'inputs': [{'text': t, 'voice_id': {'A': a, 'B': b}[k]} for k, t in sor]}
r = urllib.request.Request('https://api.elevenlabs.io/v1/text-to-dialogue/with-timestamps?output_format=mp3_44100_128', json.dumps(q).encode(), {'xi-api-key': 'kornyezet', 'content-type': 'application/json'})
try: v = urllib.request.urlopen(r, timeout=110)
except urllib.error.HTTPError as e: sys.exit(f'{e.code} {e.read()[:400]}')
kr = v.headers.get('character-cost'); d = json.load(v); open(ki, 'wb').write(base64.b64decode(d['audio_base64']))
o = [[sor[s['dialogue_input_index']][0], s['start_time_seconds'], s['end_time_seconds'], sor[s['dialogue_input_index']][1]] for s in d['voice_segments']]
json.dump(o, open(ki + '.json', 'w'), ensure_ascii=False); print(ki, 'kredit', kr, 'vége', o[-1][2])
