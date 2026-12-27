"""Kitalált dal (ElevenLabs Music, kreditbe kerül): python3 tools/dal.py <ki.mp3> <másodperc> <leírás.txt>
A leírásban nincs valódi előadó, dalcím vagy dalszöveg."""
import sys, json, urllib.request
ki, mp, le = sys.argv[1:4]
r = urllib.request.Request('https://api.elevenlabs.io/v1/music?output_format=mp3_44100_128', json.dumps({'prompt': open(le, encoding='utf-8').read(), 'music_length_ms': int(float(mp) * 1000), 'model_id': 'music_v1'}).encode(), {'xi-api-key': 'kornyezet', 'content-type': 'application/json'})
try: v = urllib.request.urlopen(r, timeout=115)
except urllib.error.HTTPError as e: sys.exit(f'{e.code} {e.read()[:500]}')
open(ki, 'wb').write(v.read()); print(ki, 'kredit', v.headers.get('character-cost'), {k: w for k, w in v.headers.items() if 'cost' in k.lower()})
