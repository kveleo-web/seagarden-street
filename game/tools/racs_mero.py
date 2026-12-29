"""Egy jelenet, egy képpontméret (Virág, 2026-12-29: „MIXEL!”): ellenőrzi, hogy a kocsi minden képe kétszeres képpontokból áll, a közös rácson.
Futtatás a game/ mappából: python3 tools/racs_mero.py"""
import sys
import numpy as np
from PIL import Image
rossz = 0
for n in ('szelvedo', 'szelvedo_eso', 'oldalablak', 'taj', 'alakok', 'papa_kozel', 'nagyi_kozel', 'hatar_or_kozel', 'szorny_kozel', 'or_szembol'):
    a = np.asarray(Image.open(f'art/auto/{n}.png').convert('RGBA')).astype(int); h, w = a.shape[0] // 2, a.shape[1] // 2
    b = a[:h * 2, :w * 2].reshape(h, 2, w, 2, 4); db = int(((b.max((1, 3)) - b.min((1, 3))).max(-1) > 0).sum()); rossz += db
    print(f'{n}: {db} vegyes kocka')
sys.exit(rossz > 0)
