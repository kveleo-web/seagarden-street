// A nagyobb figurák az új képi irányhoz (docs/kepi-irany.md): arc nélkül, sima szélű foltokból, egy fénycsíkkal.
// Cella 96x96, talp a 90. sorban. 0-15 séta (a talpon lévő láb áll), 16-17 áll, 18-23 nyúl, 24-27 mosogat (csak anyu).
// Futtatás a game/ mappából: node tools/figurak_nagy.js /tmp/n.json && python3 tools/figura_nagy_lapok.py /tmp/n.json
const PI = Math.PI, W = 96, TALP = 90, mix = (a, b, t) => a + (b - a) * t, cl = (v, a, b) => Math.max(a, Math.min(b, v));
const H = s => s.split(' ');
const BOR = H('7a4a3c 9a644c c08666 daa07c e8b896');
const ALAK = {
  anyu: { mag: 84, kor: 48, ruha: H('26384a 2e4452 3e5a6a 527484 6c8e9a'), nad: H('1a2032 222a3e 2e3a54 3e4c6a'), cipo: H('5b6764 8e9c98 b2bcb3'), haj: H('6e5c3c 8c7a52 b8a172 d8c596 ecdeb8'), noi: 1 },
  bluem: { mag: 52, kor: 32, ruha: H('4a1420 6e1a2c 9c2438 c23446 dc5660'), nad: H('1a2032 222a3e 2e3a54 3e4c6a'), cipo: H('16121a 22283e 363f60'), haj: H('6e5c3c 8c7a52 b8a172 d8c596 ecdeb8'), kid: 1 },
};
function kep(A, F) {
  const px = new Map(), set = (x, y, c) => { x = Math.round(x); y = Math.round(y); if (c && x >= 0 && y >= 0 && x < W && y < W) px.set(x + ',' + y, c); };
  const kid = A.kid, X = 46, walk = F < 16, p = F / 16;
  // csontváz: csípő, váll, végtaghosszak
  const m = kid ? { hip: 21, sh: 34.5, th: 9.3, sha: 9.6, st: 9.6, up: 7, fo: 6.6, nyak: 36.5 } : { hip: 41, sh: 65.5, th: 18.6, sha: 18.6, st: 14.4, up: 13, fo: 12, nyak: 68 };
  const by = walk ? .7 - 1.0 * Math.cos(4 * PI * (p - .3)) * (kid ? .7 : 1) : (F % 2 && F < 18 ? .5 : 0);
  const Y = h => TALP - h + by;
  const sp = P => { const o = [], L = P.length; for (let i = 0; i < L; i++) { const g = q => P[(q + L) % L], a = g(i - 1), b = g(i), e = g(i + 1), d = g(i + 2); for (let s = 0; s < 6; s++) { const t = s / 6, u = t * t, v = u * t; o.push([0, 1].map(k => .5 * (2 * b[k] + (e[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * e[k] - d[k]) * u + (3 * b[k] - a[k] - 3 * e[k] + d[k]) * v))); } } return o; };
  const T = (P, c, csak) => { P = sp(P); const ys = P.map(q => q[1]); for (let y = Math.floor(Math.min(...ys)); y <= Math.max(...ys); y++) { const S = []; for (let i = 0; i < P.length; i++) { const a = P[i], b = P[(i + 1) % P.length], yy = y + .01; if ((a[1] <= yy) !== (b[1] <= yy)) S.push(a[0] + (yy - a[1]) / (b[1] - a[1]) * (b[0] - a[0])); } S.sort((a, b) => a - b); for (let i = 0; i + 1 < S.length; i += 2) for (let x = Math.round(S[i]); x <= Math.round(S[i + 1]); x++) if (!csak || csak.includes(px.get(x + ',' + y))) set(x, y, typeof c === 'function' ? c(x, y, S[i], S[i + 1]) : c); } };
  const tag = (P, w, R) => { const xs = P.map(q => q[0]), ys = P.map(q => q[1]); for (let y = Math.floor(Math.min(...ys) - 6); y <= Math.max(...ys) + 6; y++) for (let x = Math.floor(Math.min(...xs) - 6); x <= Math.max(...xs) + 6; x++) { let best = 9, sd = 0; for (let i = 0; i + 1 < P.length; i++) { const [ax, ay] = P[i], dx = P[i + 1][0] - ax, dy = P[i + 1][1] - ay, L = dx * dx + dy * dy || 1, t = cl(((x - ax) * dx + (y - ay) * dy) / L, 0, 1), qx = x - ax - dx * t, qy = y - ay - dy * t, r = mix(w[i], w[i + 1], t) / 2, d = Math.hypot(qx, qy) - r; if (d < best) { best = d; sd = (qx * dy - qy * dx) / Math.sqrt(L) / r; } } if (best <= .1) set(x, y, sd < -.62 ? R[2] : sd < .3 ? R[1] : R[0]); } };
  const ik = (hx, hy, ax, ay, a, b) => { let dx = ax - hx, dy = ay - hy, d = Math.hypot(dx, dy); const M = a + b - .1; if (d > M) { dx *= M / d; dy *= M / d; d = M; } const q = (a * a - b * b + d * d) / (2 * d), h = Math.sqrt(Math.max(0, a * a - q * q)); return [[hx, hy], [hx + dx / d * q + dy / d * h, hy + dy / d * q - dx / d * h], [hx + dx, hy + dy]]; };
  const lab = q => { q = (q + 1) % 1; if (q < .6) { const t = q / .6, e = cl((t - .7) / .3, 0, 1); return [mix(m.st, -m.st, t), e * e * (kid ? 2.6 : 5.5), t < .1 ? -.35 : e * .7]; } const t = (q - .6) / .4, s = t * t * (3 - 2 * t); return [mix(-m.st, m.st, s), Math.sin(PI * Math.min(1, t * 1.08)) * (kid ? 4 : 6.5) + (1 - t) * (1 - t) * (kid ? 2.6 : 5.5), mix(.7, -.35, s)]; };
  const boka = kid ? 3.4 : 4.6;
  const leg = (q, far) => {
    const f = walk ? lab(q) : [far ? 2.6 : -1.2, 0, 0], ax = X + f[0], ay = TALP - boka - f[1];
    const J = ik(X - .4, Y(m.hip), ax, ay, m.th, m.sha), R = far ? [A.nad[0], A.nad[0], A.nad[1]] : [A.nad[1], A.nad[2], A.nad[3]];
    tag(J, kid ? [7.2, 5.6, 4.8] : [10, 7.4, 5.4], R);
    const c = Math.cos(f[2]), n = Math.sin(f[2]), L = kid ? 6.4 : 8.2, B = far ? [A.cipo[0], A.cipo[0], A.cipo[0]] : A.cipo, [jx, jy] = J[2];
    for (let y = -14; y < 14; y++) for (let x = -14; x < 16; x++) { const u = x * c + y * n, v = -x * n + y * c, top = u < 2 ? -2.2 : mix(-1.2, boka - 2.6, cl((u - 2) / (L - 3.4), 0, 1)); if (u >= -3.2 && u <= L && v >= top && v <= boka && jy + y <= TALP + .4) set(jx + x, jy + y, v > boka - 1.2 ? B[0] : v < top + 1 ? B[2] : B[1]); }
  };
  const arm = (sw, far, po) => {
    const s = [X - .6 + (far ? 1.4 : 0), Y(m.sh - 2.5)], a = po ? po[0] : sw, b = po ? po[1] : sw + .24 + Math.max(0, sw) * .5;
    const e = [s[0] + Math.sin(a) * m.up, s[1] + Math.cos(a) * m.up], w = [e[0] + Math.sin(b) * m.fo, e[1] + Math.cos(b) * m.fo];
    const R = far ? [A.ruha[0], A.ruha[1], A.ruha[1]] : [A.ruha[1], A.ruha[2], A.ruha[4]], B = far ? [BOR[0], BOR[1], BOR[1]] : [BOR[1], BOR[2], BOR[3]];
    // a kéz a mandzsettából jön ki: alkar végén csukló, tenyér, hüvelykujj egy foltban
    const u = [Math.sin(b), Math.cos(b)], h = kid ? 3.4 : 4.8;
    tag([[w[0] - u[0] * 2, w[1] - u[1] * 2], [w[0] + u[0] * h, w[1] + u[1] * h]], kid ? [2.6, 3.2] : [3.4, 4.4], B);
    if (!kid) tag([[w[0] + u[0] * 1.5, w[1] + u[1] * 1.5], [w[0] + u[0] * 4 + u[1] * 1.8, w[1] + u[1] * 4 - u[0] * 1.8]], [1.8, 1.4], B);
    if (!far && !po) tag([[s[0] + 1.6, s[1] + 3], [e[0] + 1.8, e[1]], [w[0] + 1.4, w[1] - 1]], kid ? [4, 3.6, 3] : [6, 5.4, 4.4], [A.ruha[1], A.ruha[1], A.ruha[1]]);
    tag([s, e, w], kid ? [5.6, 4.8, 4.2] : [7.6, 6.2, 5], R);
  };
  const sw = walk ? -Math.cos(2 * PI * (p - .02)) * .48 : .04;
  let po = null, pf = null;
  if (F >= 18 && F < 24) { const r = [.12, .4, .72, .95, 1, 1][F - 18]; po = [mix(0, 1.2, r), mix(.2, 1.5, r)]; }
  if (F >= 24) { const t = (F - 24) / 4 * 2 * PI; po = [.42 + .07 * Math.sin(t), 1.28 + .16 * Math.cos(t)]; pf = [.6 - .06 * Math.sin(t), 1.36 - .12 * Math.cos(t)]; }
  arm(-sw, 1, pf); leg(p + .5, 1); leg(p, 0);
  const ru = (x, y, a, b) => { const r = (x - a) / (b - a + .01); return r < .2 ? A.ruha[1] : r < .86 ? A.ruha[2] : A.ruha[4]; };
  // nyak, benne az áll árnyéka
  const N = m.nyak, nz = kid ? 2.2 : 3;
  T(kid ? [[X - 2.6, Y(N + 5)], [X + 2, Y(N + 5)], [X + 2, Y(N)], [X + 3, Y(N - 3)], [X - 3.4, Y(N - 3)], [X - 2.8, Y(N)]] : [[X - 3.4, Y(N + 6)], [X + 2.4, Y(N + 6)], [X + 2.4, Y(N + 1)], [X + 3.6, Y(N - 4)], [X - 4.4, Y(N - 4)], [X - 3.6, Y(N + 1)]], (x, y) => y < Y(N + 1) ? BOR[1] : BOR[2]);
  if (kid) T([[X - 3, Y(36)], [X + 2.4, Y(35.6)], [X + 5, Y(32)], [X + 5.4, Y(26)], [X + 5, Y(19)], [X - 5.4, Y(19)], [X - 5.8, Y(26)], [X - 5.6, Y(32)]], ru);
  else T([[X - 4, Y(68)], [X + 2.8, Y(67)], [X + 5.6, Y(62)], [X + 7.6, Y(56)], [X + 6, Y(50)], [X + 5, Y(46)], [X + 6.4, Y(40)], [X + 6.6, Y(35)], [X - 7.8, Y(35)], [X - 7.6, Y(41)], [X - 5.4, Y(48)], [X - 6.8, Y(56)], [X - 7, Y(63)]], ru);
  // pulóver alja, gallér
  const a0 = kid ? 20 : 36.5; T([[X - (kid ? 5.2 : 7.6), Y(a0 + 1)], [X + (kid ? 4.8 : 6.4), Y(a0 + 1)], [X + (kid ? 4.8 : 6.4), Y(a0 - 1)], [X - (kid ? 5.2 : 7.6), Y(a0 - 1)]], A.ruha[1], A.ruha);
  T(kid ? [[X - 3.6, Y(36.6)], [X, Y(35.4)], [X + 3, Y(35.8)], [X + 3, Y(33.8)], [X, Y(33.4)], [X - 3.8, Y(34.6)]] : [[X - 4.6, Y(68.6)], [X, Y(66.4)], [X + 3.6, Y(66.6)], [X + 3.6, Y(64.2)], [X, Y(63.8)], [X - 5, Y(66)]], A.ruha[3]);
  // fej: egy világos folt, alig jelzett orral; a haj ráfekszik
  const q = kid ? .94 : 1, hx = X + (kid ? .6 : .8), hy = Y(kid ? 44.6 : 76.6), h = P => P.map(([a, b]) => [hx + a * q, hy + b * q]);
  T(h([[-4.8, -5], [0, -7.4], [4.2, -5.8], [5.6, -2], [kid ? 5.8 : 6.4, .8], [5.6, 2.6], [5.4, 5], [3.4, 7.2], [.2, 6.6], [-3, 4]]), (x, y) => x > hx + 4 * q ? BOR[4] : x > hx - .6 && y < hy + 4.6 * q ? BOR[3] : BOR[2]);
  const HJ = A.haj, lib = walk ? Math.sin(4 * PI * p) * .7 : 0, haj = (P, c, cs) => T(h(P), c, cs);
  if (kid) {
    // két copf közül az innenső látszik, piros gumival
    haj([[-7, 1], [-10 + lib, 2.6], [-11.4 + lib, 7], [-10 + lib * 1.6, 12.4], [-8 + lib * 1.6, 11], [-7.4 + lib, 6], [-5, 3]], HJ[2]); haj([[-10 + lib, 3], [-11.4 + lib, 7], [-10 + lib * 1.6, 12], [-9.6 + lib, 7]], HJ[1], HJ);
    haj([[4.8, -4.6], [2.6, -8], [-2, -9], [-6.4, -7], [-8.2, -2], [-7, 2.4], [-4, 4], [-1.8, 2], [-1.6, -1], [1.4, -3.4]], HJ[2]);
    haj([[-4, -6.4], [-7.6, -4], [-8.2, 0], [-6.6, 2.6], [-4.4, 3.6], [-5.4, -1]], HJ[1], HJ); haj([[-1, -8.4], [3, -7], [1, -5.4], [-3, -5.4], [-4.4, -7]], HJ[3], HJ); haj([[-6.8, .6], [-8.6, 1.6], [-8.4, 3.8], [-6.4, 3.2]], 'c23446');
  } else {
    haj([[5.2, -4.4], [3.6, -8], [-1, -9.6], [-6, -8.4], [-9, -4], [-9.6, 2], [-10.4, 7], [-9 + lib * .6, 12], [-6, 13.4], [-3.4, 11.6], [-2.2, 7], [-1.4, 2], [-.6, -1.4], [2.2, -3.4]], HJ[2]);
    haj([[-5, -7.6], [-8.6, -4], [-9.6, 2], [-10.4, 7], [-9, 12], [-6, 13.4], [-7, 7], [-6.2, 1]], HJ[1], HJ); haj([[-.4, -9], [3.4, -7], [1.6, -5], [-3, -5], [-5.4, -7.2]], HJ[3], HJ); haj([[-4.6, -1], [-3.2, 1], [-4, 6], [-3.8, 10], [-5.2, 8], [-5.4, 2]], HJ[3], HJ);
  }
  arm(sw, 0, po);
  return Object.fromEntries(px);
}
const ki = {}; for (const n in ALAK) ki[n] = Array.from({ length: ALAK[n].kid ? 24 : 28 }, (_, F) => kep(ALAK[n], F));
require('fs').writeFileSync(process.argv[2], JSON.stringify(ki));
