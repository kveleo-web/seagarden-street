# Zörej az ElevenLabsszel: python3 tools/zorej.py <kimenet.mp3> <másodperc> "<leírás angolul>"  (kreditbe kerül, a kulcsot a környezet adja)
import sys, json, urllib.request, urllib.error
ki, mp, le = sys.argv[1:4]
k = urllib.request.Request('https://api.elevenlabs.io/v1/sound-generation?output_format=mp3_44100_128', json.dumps({'text': le, 'duration_seconds': float(mp), 'prompt_influence': 0.6}).encode(), {'Content-Type': 'application/json', 'xi-api-key': 'kornyezet'})
try: v = urllib.request.urlopen(k, timeout=50); open(ki, 'wb').write(v.read())
except urllib.error.HTTPError as e: sys.exit(f'{ki} {e.code} {e.read()[:300]}')
print(ki.split('/')[-1], 'kredit', v.headers.get('character-cost'))
