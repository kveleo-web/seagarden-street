"""A sarki néni pletykája a séta közben (Virág, 2026-12-30): szemtől szembe kedves volt, most egy ismerősének mondja, mi pedig csak halljuk. Felirat nincs hozzá.
python3 tools/pletyka_hang.py felvesz | kever   -> hang/pletyka_hu.ogg, pletyka_en.ogg. A kulcsot a környezet teszi a kérésre."""
import base64, json, os, subprocess, sys, urllib.request
F = 'tools/forras/csalad/pletyka'
H = {'hu': ('6nzWVLaMJ6ggJVvvtJdE', 'E8fGKK3OUNrGTdmkyRdt'), 'en': ('InPfT8SCsBWmxrEUIkkQ', 'XrExE9yKIg1WjnnlVkGX')}      # Vica és Réka, mint a vonaton
S = {'hu': [(0, '[lowering her voice, confiding] Az anyja mindig is ilyen volt, te. Olyan lelkes. Lehetetlen.'), (1, 'És az ura?'),
  (0, '[sighs] Az meg élhetetlen, szegény. Hát én nem csodálnám, ha nem lenne pénzük egy krémre odaát.'), (1, 'Pedig tud németül, nem?'),
  (0, 'Tud, persze. Úgy tud, hogy egy kipróbálósat se talál meg vele.'), (1, '[chuckles] És a kislányod?'),
  (0, '[brightening] Hát ő már kint él, az osztrák férjével! És az a két stramm kis unokám… Jaj, küldik a képeket. Gyönyörűek! Hát nem lehet velük betelni.'), (1, 'Na, azok aztán jól sikerültek.'),
  (0, 'Nem győzöm csodálni őket.'), (1, 'És mekkorák már?'), (0, '[hesitates] Hát… a képen ekkorák.')],
 'en': [(0, "[lowering her voice, confiding] Her mother's always been like that, you know. So eager. Impossible woman."), (1, 'And the husband?'),
  (0, "[sighs] Oh, he's hopeless, poor man. I wouldn't be surprised if they couldn't afford one jar of cream over there."), (1, "But she speaks German, doesn't she?"),
  (0, "Oh, she does. Just not enough to find a tester with it."), (1, '[chuckles] And your little girl?'),
  (0, "[brightening] Well, she lives over there now, with her Austrian husband! And those two strapping little grandkids of mine… Oh, they send pictures. Gorgeous! I just can't get enough of them."), (1, 'Well, those two turned out nicely.'),
  (0, "I could look at them all day."), (1, 'How big are they now?'), (0, "[hesitates] Well… in the picture they're about this big.")]}
for ny in S:
    m = f'{F}_{ny}.mp3'
    if sys.argv[1] == 'felvesz':
        if os.path.exists(m): continue
        q = {'model_id': 'eleven_v3', 'language_code': ny, 'settings': {'stability': .5}, 'inputs': [{'text': t, 'voice_id': H[ny][k]} for k, t in S[ny]]}
        v = urllib.request.urlopen(urllib.request.Request('https://api.elevenlabs.io/v1/text-to-dialogue?output_format=mp3_44100_128', json.dumps(q).encode(), {'xi-api-key': 'kornyezet', 'content-type': 'application/json'}), timeout=110)
        open(m, 'wb').write(v.read()); print(ny, 'kredit', v.headers.get('character-cost'))
    else:
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', m, '-af', ('rubberband=pitch=.95:formant=preserved,' if ny == 'hu' else '') + 'highpass=f=110,lowpass=f=7500,acompressor=threshold=0.08:ratio=3:attack=8:release=160,loudnorm=I=-18:TP=-2', '-ac', '1', '-ar', '32000', '-c:a', 'libvorbis', '-q:a', '3', f'hang/pletyka_{ny}.ogg'], check=True)
