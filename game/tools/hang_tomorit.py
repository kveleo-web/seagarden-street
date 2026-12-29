#!/usr/bin/env python3
# A hosszú háttérhangok ogg-ként férnek el a webes csomagban (2026-12-28). A hangkészítő scriptek wav-ot írnak: utánuk ezt kell futtatni.
# Minden itt felsorolt wav-ból ogg lesz, a wav pedig törlődik. A kód bármelyiket betölti (beall.gd: hangut, koros).
import glob, os, subprocess
H = os.path.join(os.path.dirname(__file__), '..', 'hang')
# Minden kimondott mondat is (2026-12-28): beszédnek q4 elég, és kisebb, mint a Godot saját tömörítése.
BESZED = [os.path.basename(f)[:-4] for f in sorted(glob.glob(os.path.join(H, 'sz_*.wav')))]
for n in 'varos varos_t flida_duft flida_radio cd_alter cd_metal torna vizallas feszultseg iroda_moraj anyu_konyha anyu_szoba babak tavasz alom'.split() + BESZED:
    w, o = os.path.join(H, n + '.wav'), os.path.join(H, n + '.ogg')
    if os.path.exists(w):
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', w, '-c:a', 'libvorbis', '-q:a', '4' if n in BESZED else '5', o], check=True)
        print(n, os.path.getsize(w), '->', os.path.getsize(o))
        os.remove(w)
        if os.path.exists(w + '.import'): os.remove(w + '.import')
