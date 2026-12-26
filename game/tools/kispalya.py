#!/usr/bin/env python3
"""Bejárhatók-e a kis játék pályái (scripts/kisjatek.gd)? Szélességi keresés ugyanazzal a mozgással, mint a játékban."""
import re, math, sys
from collections import deque
s = open(sys.path[0] + '/../scripts/kisjatek.gd').read()
sorok = re.findall(r'"([#.\^LPSTEGab]{20})"', s.split('const T :=')[0])
P = [sorok[i:i + 13] for i in range(0, len(sorok), 13)]
DT = 1 / 60; fl = math.floor

def fut(p, i):
    def jel(o, r): return p[r][o] if 0 <= o < 20 and 0 <= r < 13 else '#'
    def utk(x, y, ny):
        return any(jel(o, r) in '#L' or (jel(o, r) == 'G' and not ny)
                   for r in range(fl(y / 4), fl((y + 5.99) / 4) + 1) for o in range(fl(x / 4), fl((x + 2.99) / 4) + 1))
    def ko(r, t): return r * 4 + 5.5 + 5.5 * math.sin(t * DT * math.tau / 2.4)
    Ps = [(o, r) for r in range(13) for o in range(20) if p[r][o] == 'P']
    def baj(x, y, t):
        for r in range(fl(y / 4), fl((y + 5.9) / 4) + 1):
            for o in range(fl((x + .5) / 4), fl((x + 2.5) / 4) + 1):
                if jel(o, r) == '^' and y + 6 > r * 4 + 1.5: return True
        return any(x + 2.5 > o * 4 and x + .5 < o * 4 + 4 and y + 5.5 > ko(r, t) and y + .5 < ko(r, t) + 4 for o, r in Ps)
    st = next((o * 4.0, r * 4 - 2.0) for r in range(13) for o in range(20) if p[r][o] == 'S')
    # a társas pályán a társ az „a” kövön áll: a rács nyitva
    q = deque([(st[0], st[1], 0.0, 0, 0)]); volt = set(); b = i != 2
    while q:
        x, y, vy, f, t = q.popleft()
        if t > 60 * 40: continue
        for ir in (1, 0, -1):
            for ug in ((False, True) if f < 5 else (False,)):
                X, Y, V, F, TT, el = x, y, vy, f, t, True
                for n in range(4):
                    nx = X + ir * 24 * DT
                    if ir:
                        X = nx if not utk(nx, Y, True) else round(X)
                    if ug and n == 0 and F < 5: V = -52.0; F = 9
                    V = min(V + 150 * DT, 90); nyy = Y + V * DT
                    if not utk(X, nyy, True): Y = nyy; F = min(F + 1, 9)
                    else:
                        if V > 0: Y = fl((nyy + 5.99) / 4) * 4 - 6.0; F = 0
                        else: Y = math.ceil(nyy / 4) * 4
                        V = 0.0
                    TT += 1
                    if baj(X, Y, TT): el = False; break
                    c = jel(fl((X + 1.5) / 4), fl((Y + 5) / 4))
                    if c == 'b' and not b: return 'a rács túlsó köve elérhető, %.1f mp' % (TT * DT)
                    if c == 'E' and b: return 'bejárható, %.1f mp' % (TT * DT)
                if not el: continue
                k = (round(X * 2), round(Y * 2), round(V / 6), F, TT // 12 % 12 if Ps else 0)
                if k in volt: continue
                volt.add(k); q.append((X, Y, V, F, TT))
    return 'NEM JÁRHATÓ BE'
for i, p in enumerate(P):
    assert len(p) == 13
    print(i + 1, fut(p, i))
