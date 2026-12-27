# Beszéd az ElevenLabsszel: python3 tools/beszed.py <hang-azonosító> <kimenet.mp3> <szöveg> [modell] [nyelv]
# Kreditbe kerül, minden futás újat generál. A kulcsot a felhős környezet teszi a kérésre, itt nincs kulcs.
# A betűk idejét <kimenet>.json-ba írja (sorok kezdete a feliratozáshoz).
import sys, json, base64, urllib.request, urllib.error
hang, ki, szoveg = sys.argv[1:4]; modell = sys.argv[4] if len(sys.argv) > 4 else 'eleven_v3'; nyelv = sys.argv[5] if len(sys.argv) > 5 else 'hu'
stab = float(sys.argv[6]) if len(sys.argv) > 6 else 0.5      # v3: 0.0 szenvedélyes, 0.5 természetes, 1.0 egyenletes
k = urllib.request.Request(f'https://api.elevenlabs.io/v1/text-to-speech/{hang}/with-timestamps?output_format=mp3_44100_128',
    json.dumps({'text': szoveg, 'model_id': modell, 'language_code': nyelv, 'voice_settings': {'stability': stab, 'similarity_boost': 0.75}}).encode(),
    {'Content-Type': 'application/json', 'xi-api-key': 'kornyezet'})
try:
    v = urllib.request.urlopen(k, timeout=55); d = json.load(v)
except urllib.error.HTTPError as e:
    sys.exit(f'{e.code} {e.read()[:400]}')
open(ki, 'wb').write(base64.b64decode(d['audio_base64']))
a = d['alignment']; json.dump(a, open(ki + '.json', 'w'), ensure_ascii=False)
s = 0
for sor in szoveg.split('\n'):
    if sor: print(round(a['character_start_times_seconds'][s], 2), sor)
    s += len(sor) + 1
print('vége', round(a['character_end_times_seconds'][-1], 2), 'kredit', v.headers.get('character-cost'))
