// A játék összes emberalakja, egy közös, emberi mércével (docs/kepi-irany.md, „Emberforma”), mindenki a saját alkatával.
// Minden méret a felnőtt 84 egységes magasságához van megadva; kicsiben (64-es cella) 2/3, nagyban (96-os cella) 1/1 a lépték.
// 0-15 séta (a talpon lévő láb áll), 16-17 áll, 18-23 nyúl, 24-27 mosogat (anyu_nagy). Az „ul” alak három képe a kantiné.
// Futtatás a game/ mappából: node tools/figurak.js /tmp/f.json && python3 tools/figura_lapok.py /tmp/f.json
const PAL = {'rozsa.0': '4a1a34', 'rozsa.1': '7a2652', 'rozsa.2': 'a8386e', 'rozsa.3': 'c85690', 'viz.2': '286e82', 'viz.3': '358a98', 'viz.4': '4aa4aa', 'viz.5': '6cbcb8', 'lomb.0': '2c4a3c', 'lomb.1': '3e5e44', 'lomb.2': '56744c', 'lomb.3': '7a8c5a', 'eg.0': '7a9c9a', 'eg.1': '93b2ae', 'eg.2': 'aec6c0', 'eg.3': 'c8dad2', 'ut.0': '2e4a4e', 'ut.1': '3c5c5e', 'ut.2': '4c6e6e', 'sovany.1': '1c3832', 'sovany.2': '26483e', 'sovany.3': '34584a', 'sovany.4': '4a6c5a', 'fek.1': 'a8202e', 'belso.0': '141618', 'belso.1': '1e2224', 'belso.2': '2a3032', 'belso.3': '383f40', 'kod.0': '8e9c98', 'kod.1': 'a1ada6', 'kod.2': 'b2bcb3', 'kod.4': 'd2d7cc', 'osz.0': '6e6450', 'osz.1': '86775a', 'osz.2': '9c8962', 'osz.3': 'b09c70', 'terem.0': '1c2224', 'terem.5': '5b6764', 'bkabat.0': '221e30', 'bkabat.1': '302a44', 'bkabat.2': '403858', 'bkabat.3': '52486c', 'kruha.0': '6e1a2c', 'kruha.1': '9c2438', 'kruha.2': 'c23446', 'kruha.3': 'dc5660', 'khaj.0': '8c7a52', 'khaj.1': 'b8a172', 'khaj.2': 'd8c596', 'khaj.3': 'ecdeb8', 'kbor.0': '9a644c', 'kbor.1': 'c08666', 'kbor.2': 'daa07c', 'kbor.3': 'e8b896', 'kcipo.0': '22283e', 'kcipo.1': '363f60', 'adzs.0': '2e4452', 'adzs.1': '3e5a6a', 'adzs.2': '527484', 'adzs.3': '6c8e9a', 'farmer.0': '222a3e', 'farmer.1': '2e3a54', 'farmer.2': '3e4c6a', 'farmer.3': '52628a', 'orz.0': '2a2a2c', 'orz.1': '3a3a3c', 'orz.2': '4c4b4a', 'orz.3': '625f5a', 'ohaj.0': '2c241e', 'ohaj.1': '43362a', 'ohaj.2': '5a4938', 'ules.0': '2e1e16', 'ules.1': '4a2e1e', 'ules.2': '6a4026', 'ules.3': '8a5632', 'ules.4': 'a46c3e', 'ap.0': '0d0b17', 'ap.1': '161328', 'am.0': '1e1520', 'am.1': '2e1f2c', 'am.2': '45303e', 'am.3': '644656', 'lsky.0': '1f3a5a', 'lsky.1': '2f5677', 'lsky.2': '4c7490', 'lsky.3': '7d8fa6', 'lbor.1': '4e3440', 'pg.0': '4a4e62', 'pg.1': '7c8094', 'pg.2': 'b2b2bc', 'pp.0': '2a2a30', 'pp.1': '3e3c40', 'pp.2': '58524e', 'sarga.0': '3a2e26', 'sarga.1': '5e4a36', 'sarga.2': '82684a', 'okabat.1': '33382a', 'okabat.2': '474e3a', 'okabat.3': '5e664c', 'okabat.4': '78805e', 'vhaj.0': '3a1610', 'vhaj.1': '5c2018', 'vhaj.2': '802c1e', 'vhaj.3': 'a44228', 'csizma.0': '16121a', 'csizma.1': '26222e', 'csizma.2': '38333f'};
// DUPLA=1: ugyanezek kétszeres méretben megrajzolva, a közeli nézethez (tools/figura_dupla.py): nem felnagyított kép
const DUPLA = process.env.DUPLA === '1', CSAK = (process.env.CSAK || '').split(',').filter(Boolean);
const PI = Math.PI, mix = (a, b, t) => a + (b - a) * t, cl = (v, a, b) => Math.max(a, Math.min(b, v));
const R = (n, ...i) => i.map(k => { const c = PAL[n + '.' + k]; if (!c) throw Error(n + '.' + k); return c; });
let BOR = R('kbor', 0, 1, 2, 3); const FEHERBOR = BOR, KREOL = ['5c3424', '86502f', 'aa6c40', 'c98a58'], SOT = '804640';      // bor: egy alak saját bőrszíne
const SZOKE = ['6e5c3c', ...R('khaj', 0, 1, 2)], BARNA = [...R('ohaj', 0, 1, 2), '6e5c46'], VOROS = R('vhaj', 0, 1, 2, 3), SZURKE = [...R('pg', 0, 1, 2), 'd0d0d6'], LILA = R('am', 0, 1, 2, 3), OSZT = R('ules', 0, 1, 2, 3);
// v, d, c: törzs szélessége vállnál, deréknál, csípőnél · t: végtagok vastagsága · mag: testmagasság · gorny: hajlott hát ·
// has: pocak · alja: a ruha alja (egység a földtől) · bo: a ruha aljának bősége · rov: rövid ujj · csupasz: csupasz lábszár · lepes: karlendítés
const FN = R('farmer', 0, 1, 2, 3), FARMER = FN;
const ALAK = {
  anyu:   { haj: 'bob', h: SZOKE, k: R('adzs', 0, 1, 2, 3), n: FARMER, c: R('kod', 0, 2, 4), v: 11.6, d: 9.6, c_: 12, alja: 37, cipzar: 1 },
  ovono:  { haj: 'konty', h: BARNA, k: R('kod', 0, 1, 2, 4), n: R('am', 0, 1, 2, 3), c: R('belso', 0, 2, 3), v: 11.8, d: 9.8, c_: 12.6, alja: 26, bo: 1, gomb: 1, mag: 1.02 },
  or:     { haj: 'sapka', h: BARNA, sap: R('orz', 0, 1, 2, 3), k: R('orz', 0, 1, 2, 3), n: R('belso', 0, 1, 2, 3), c: R('belso', 0, 0, 2), v: 15, d: 14, c_: 13, t: 1.16, has: 3, alja: 41, ov: 1, bajusz: 1, mag: 1.02, terpesz: 1.2 },
  // uj: 1 – a teljes testet érintő, enyhén háromnegyedes felépítés (2026-12-29): külön mellkas, derék, medence; a váll a lépéssel ellentétesen fordul
  bluem_felnott: { uj: 1, haj: 'derekig', h: VOROS, k: R('okabat', 1, 2, 3, 4), n: FARMER, c: R('csizma', 0, 1, 2), v: 14.8, d: 11, c_: 13.8, t: 1.08, alja: 34.5, bo: .7, lepes: .9 },
  vevo_a: { haj: 'kalap', h: SZURKE, sap: R('ules', 0, 1, 2, 3), k: R('ules', 1, 2, 3, 4), n: R('orz', 0, 1, 2, 3), c: R('ules', 0, 1, 2), v: 13.6, d: 12.4, c_: 12.6, alja: 28, gomb: 1, gorny: 2.4, has: 1, mag: .98 },
  vevo_b: { haj: 'bob', h: LILA, k: R('sovany', 1, 2, 3, 4), n: R('am', 0, 1, 2, 3), c: R('ules', 0, 2, 3), v: 11, d: 9, c_: 11.4, alja: 35, cipzar: 1, t: .93, mag: .96 },
  neni:   { haj: 'goendor', h: SZURKE, k: R('bkabat', 0, 1, 2, 3), n: R('am', 0, 1, 2, 3), c: R('ules', 0, 1, 2), v: 12.6, d: 13, c_: 14.4, alja: 24, bo: 1.2, gomb: 1, gorny: 6.5, mag: .92, rogy: 1.6, lepes: .6 },
  elado:  { haj: 'konty', h: LILA, k: ['161328', ...R('pp', 0, 1, 2)], n: R('belso', 0, 0, 1, 2), c: R('belso', 0, 0, 2), v: 11, d: 8.4, c_: 11, alja: 38, hajtoka: 1, t: .92, mag: 1 },
  kollega:{ haj: 'bozont', h: BARNA, k: R('osz', 0, 1, 2, 3), n: FN, c: R('belso', 0, 2, 3), v: 13.4, d: 11.6, c_: 11.6, alja: 38, mag: 1.03, gorny: 2.6 },
  apu_nyar:{ haj: 'fiu', h: BARNA, k: R('eg', 0, 1, 2, 3), n: R('sarga', 0, 0, 1, 2), c: R('ules', 0, 1, 2), v: 14, d: 12.2, c_: 12, alja: 39, rov: 1, mag: 1.04, t: 1.06 },
  papa_nyar:{ haj: 'kalap', h: SZURKE, sap: R('ules', 0, 1, 2, 3), k: R('khaj', 0, 1, 2, 3), n: R('ut', 0, 0, 1, 2), c: R('ules', 0, 1, 2), v: 13.2, d: 13.4, c_: 12.4, has: 3, alja: 39, rov: 1, gorny: 3.4, mag: .97, rogy: 1 },
  nagyi_nyar:{ haj: 'goendor', h: SZURKE, k: R('lsky', 0, 1, 2, 3), n: [SOT, ...R('kbor', 0, 1, 2)], c: R('ules', 0, 1, 2), v: 14.8, d: 16.4, c_: 17.4, alja: 18, bo: 1.2, rov: 1, gorny: 4, mag: .92, has: 2.8, t: 1.06, rogy: 1.2 },
  anyu_nyar:{ haj: 'bob', h: SZOKE, k: R('viz', 2, 3, 4, 5), n: [SOT, ...R('kbor', 0, 1, 2)], c: R('kod', 0, 2, 4), v: 11.4, d: 9, c_: 12, alja: 23, bo: 1.6, rov: 1 },
  bluem_ovis:{ kid: 1, maszik: 1, haj: 'copf', h: SZOKE, k: R('kruha', 0, 1, 2, 3), n: FARMER, c: R('kcipo', 0, 1, 1), v: 8.6, d: 8.8, c_: 9 },
  ovis_a: { kid: 1, haj: 'fiu', h: BARNA, k: R('lomb', 0, 1, 2, 3), n: FN, c: R('ules', 0, 2, 3), v: 9.6, d: 9.6, c_: 9, t: 1.08, mag: 1.03 },
  ovis_b: { kid: 1, haj: 'copf', h: BARNA, k: R('farmer', 0, 1, 2, 3), n: R('ules', 0, 1, 2, 3), c: ['1e2224', '383f40', '5b6764'], v: 8.2, d: 8, c_: 8.4, t: .93, mag: .97 },
  ovis_c: { kid: 1, haj: 'bozont', h: OSZT, k: R('osz', 0, 1, 2, 3), n: R('bkabat', 0, 1, 2, 3), c: R('ules', 0, 1, 3), v: 8.8, d: 9, c_: 8.8, mag: 1.06 },
};
// a strandon mindenki fürdőruhában van, a halasbódénál is (Virág, 2026-12-25). gatya: rövidnadrág; dressz: egyrészes; csupasz kar, láb, talp
const BR = [SOT, ...R('kbor', 0, 1, 2)], TALPA = R('kbor', 0, 1, 2), CS = { rov: 1, csupa: 1, gomb: 0, cipzar: 0, bo: 0, n: BR, c: TALPA };
ALAK.apu_strand = { ...ALAK.apu_nyar, ...CS, k: BR, gatya: R('lsky', 0, 1, 2), alja: 41 };
ALAK.papa_strand = { ...ALAK.papa_nyar, ...CS, k: BR, gatya: R('ules', 0, 2, 4), alja: 41 };
ALAK.nagyi_strand = { ...ALAK.nagyi_nyar, ...CS, k: R('rozsa', 0, 1, 2, 3), dressz: 1, alja: 37 };
ALAK.anyu_strand = { ...ALAK.anyu_nyar, ...CS, k: R('viz', 2, 3, 4, 5), dressz: 1, alja: 40 };
ALAK.bluem_strand = { ...ALAK.bluem_ovis, ...CS, maszik: 0, k: R('kruha', 0, 1, 2, 3), dressz: 1, alja: 21.5 };
ALAK.anyu_nagy = { ...ALAK.anyu, nagy: 1, k: ['26384a', ...R('adzs', 0, 1, 2)], cipzar: 0, pulover: 1 };
ALAK.bluem_nagy = { ...ALAK.bluem_ovis, nagy: 1, maszik: 0 };
// 2. fejezet, a nyaraló: a német család és Bluem nyári ruhában, illetve a hosszú fehér pólóban
const LAB = [SOT, ...R('kbor', 0, 1, 2)], FEHER = [...R('pg', 1, 2), ...R('khaj', 3), 'fffbe6'], SZANDAL = R('osz', 0, 1, 2);
ALAK.anyu_nyar_nagy = { ...ALAK.anyu_nyar, nagy: 1 };
ALAK.ingrid_nagy = { nagy: 1, haj: 'hossz', h: ['8a6a34', 'b8924a', 'dcbc74', 'f4e2a8'], k: FEHER, n: LAB, c: SZANDAL, v: 11.6, d: 9.8, c_: 11.6, alja: 27, bo: 1.5, rov: 1, mag: .86, t: .82, minta: 'smiley' };
ALAK.heidi_nagy = { nagy: 1, haj: 'copf', h: ['6e2a1c', '9c4224', 'c8643a', 'e8965e'], k: FEHER, n: LAB, c: SZANDAL, v: 11.2, d: 9.8, c_: 11.6, alja: 25, bo: 1.6, rov: 1, mag: .78, t: .8, minta: 'csillag' };
ALAK.ute_nagy = { nagy: 1, haj: 'francia', h: VOROS, k: R('kruha', 0, 1, 2, 3), n: LAB, c: SZANDAL, v: 12.6, d: 11, c_: 13.4, alja: 22, bo: 2, rov: 1, mag: .98 };
ALAK.uwe_nagy = { nagy: 1, haj: 'bozont', h: ['17110f', '2a1d18', '40291f', '5e3e2c'], bor: KREOL, k: FEHER, n: R('farmer', 0, 1, 2, 3), c: SZANDAL, v: 16.4, d: 11.8, c_: 11.4, alja: 40, rov: 1, mag: 1.07, gugg: 1, t: 1.1 };      // magas, sportos, jó svádájú (Virág, 2026-12-27)
ALAK.bluem_nyar_nagy = { ...ALAK.bluem_nagy, k: R('kruha', 0, 1, 2, 3), n: LAB, c: R('kod', 0, 2, 4), alja: 14, c_: 10.6, rov: 1, mag: 1.12 };
ALAK.bluem_polo_nagy = { ...ALAK.bluem_nyar_nagy, k: FEHER, v: 11.4, d: 12, c_: 12.6, alja: 9.5, minta: 'smiley' };
ALAK.kollega_de = { haj: 'fiu', h: SZOKE, k: R('lsky', 0, 1, 2, 3), n: R('orz', 0, 1, 2, 3), c: R('ules', 0, 1, 2), v: 12.6, d: 10.8, c_: 12, alja: 37, gomb: 1, mag: 1.01, telefon: 1 };
// a FLIDA nyugodt, jól öltözött vevői és a pénztárosnő (Virág, 2026-12-27)
ALAK.flida_nola = { haj: 'bob', h: SZURKE, k: ['8a5a1c', 'b87a24', 'dca03a', 'f0c468'], n: R('viz', 2, 2, 3, 4), c: R('kruha', 0, 1, 2), v: 11.8, d: 10, c_: 12.4, alja: 27, bo: 1.4, gomb: 1, mag: 1 };
ALAK.flida_ur = { haj: 'kalap', h: SZURKE, sap: R('khaj', 0, 1, 2, 3), k: ['1c5a68', '286e82', '358a98', '6cbcb8'], n: R('khaj', 0, 0, 1, 2), c: R('ules', 0, 1, 2), v: 13.4, d: 12, c_: 12.6, alja: 27, gomb: 1, mag: 1 };
ALAK.flida_voros = { haj: 'konty', h: VOROS, k: ['8a2c58', 'b8447a', 'dc6a9c', 'f0a0c0'], n: R('khaj', 1, 1, 2, 3), c: R('ules', 0, 1, 2), v: 11.2, d: 9.2, c_: 12, alja: 34, cipzar: 0, bo: .6, mag: .98 };
ALAK.flida_penz = { haj: 'goendor', h: SZOKE, k: FEHER, n: R('belso', 0, 1, 2, 3), c: R('ules', 0, 1, 2), v: 12, d: 11.4, c_: 13, alja: 30, bo: .6, gomb: 1, mag: .97 };
// a határőr árnyalakja: 0-15 séta, 16-27 összehúzódik emberré (dem: 1 → 0); a kontúrján vékony fény fut
const ARNY = ['07080f', '0b0c15', '0d0f19', '46557c'];
ALAK.or_arny = { ...ALAK.or, dem: 1, k: ARNY, n: ['07080f', '090a12', '0b0c15', '2c3653'], c: ARNY, h: ARNY, sap: ARNY, ov: 0, bajusz: 0 };
// ugyanő közelről, az oldalablakban (scripts/hatul.gd): csak a felső része látszik, a karma maga előtt; tools/szorny_kozel.py teszi lapra
ALAK.or_arny_oriasi = { ...ALAK.or_arny, orias: 1 };
// apu a halasbódénál, a szemből sütő napban: ugyanaz az átalakulás, sapka nélkül
ALAK.apu_arny = { ...ALAK.apu_nyar, dem: 1, has: 0, k: ARNY, n: ['07080f', '090a12', '0b0c15', '2c3653'], c: ARNY, h: ARNY };
ALAK.ul = { ...ALAK.bluem_felnott, ul: 1, lep: .81 };      // akkora, mint a háttérben ülők
// a ház: a család a tévé előtt ülve (art/haz/ul_*.png), és Bluem tizenévesen, szőkésbarnán
for (const n of ['anyu', 'apu_nyar', 'papa_nyar', 'nagyi_nyar', 'bluem_ovis']) ALAK[n + '_ul'] = { ...ALAK[n], ul: 1, maszik: 0 };
ALAK.nagyi_nyar_ul.n = R('bkabat', 0, 1, 2, 3);      // ülve hosszú, sötét szoknya
ALAK.papa_nyar_ul.haj = 'fiu'; ALAK.papa_nyar_ul.sap = 0;      // bent nincs rajta kalap
ALAK.bluem_kamasz = { ...ALAK.bluem_felnott, h: ['4e3e2e', '6e5c3c', ...R('khaj', 0, 1)], k: R('viz', 2, 3, 4, 5), v: 13, d: 9.8, c_: 12, t: 1, mag: .95 };
ALAK.bluem_tini = { ...ALAK.bluem_kamasz, haj: 'oldalcopf', k: R('kruha', 0, 1, 2, 3), v: 12.4, c_: 13.4, alja: 29, cipzar: 0, gomb: 1, pattanas: 1, gorny: 2, mag: .97 };      // tizennégy: hosszú, oldalra csúszott copf, frufru nélkül, apu kockás inge, pattanások (Virág, 2026-12-27)
Object.assign(ALAK.bluem_ovis_ul, { ules: 18, comb: 12.5 });      // a samlin: gyerekláb, nem felnőtt székhez
// rózsaszín napszemüveg (Virág, 2026-12-28): a robogós nyáron, és felnőttként, ha mentoráltnak érzi magát, fölveheti
const NAPSZ = ['8a2a58', 'e0609a', 'ffb4d0'];
ALAK.bluem_top = { ...ALAK.bluem_kamasz, csupa: 1, top: 1, cipzar: 0, vallpatt: 1, pattanas: 1, alja: 35, v: 12.4, d: 8.4, c_: 11.8 };      // nyári top, csupasz, pattanásos váll
ALAK.bluem_napsz = { ...ALAK.bluem_top, napszemuveg: NAPSZ };
ALAK.bluem_felnott_napsz = { ...ALAK.bluem_felnott, frufru: 3, napszemuveg: NAPSZ };
ALAK.bluem_kamasz_ul = { ...ALAK.bluem_kamasz, ul: 1 };
// évtizedekkel később, otthon (scripts/hazateres.gd): Bluem 30, 37 és 41 évesen, az idősödő szülők, nagyi járókerettel
ALAK.bluem_30 = { ...ALAK.bluem_felnott, frufru: 4, h: ['16121a', '1e1a22', '2a2630', '3e3a4a'], k: R('kruha', 0, 0, 1, 2) };
ALAK.bluem_37 = { ...ALAK.bluem_felnott, frufru: 2, h: ['2e1610', '4a2218', '6a3220', '8a4a2c'], k: R('lsky', 0, 1, 2, 3) };
ALAK.bluem_39 = { ...ALAK.bluem_felnott, frufru: 5, h: ['6e5c3c', '9a8250', 'c4a866', 'e6cf90'], k: ['4a2a3c', '6e3e56', '925670', 'b87c90'] };      // a szőke év
// szatyorral: a teher lehúzza a közeli vállát, a karja alig lendül; a tenyér helyét a KEZ=1 írja ki (scripts/asztal.gd)
ALAK.bluem_visz = { ...ALAK.bluem_felnott, visz: 1, gorny: -.6 };
ALAK.bluem_felnott_ul = { ...ALAK.bluem_felnott, ul: 1 };
for (const [n, m] of [['bluem_30', 'bluem_30'], ['bluem_37', 'bluem_37'], ['bluem_samli', 'bluem_felnott']]) ALAK[n + '_ul'] = { ...ALAK[m], ul: 1, ules: 19.5, terd: 5, comb: 16 };      // alacsony samli: a térd magasabban, mint a csípő
ALAK.anyu_oreg_ul = { ...ALAK.anyu_ul, h: SZURKE, k: R('am', 0, 1, 2, 3), gorny: 4.5, mag: .95, has: 1.6, v: 12.4, d: 12 };
ALAK.apu_oreg = { ...ALAK.apu_nyar, h: SZURKE, k: R('ut', 0, 0, 1, 2), rov: 0, gorny: 4.6, mag: .99, has: 3, d: 13.6 };
ALAK.apu_dzseki = { ...ALAK.apu_nyar, k: R('ut', 0, 0, 1, 2), rov: 0, gorny: 1.6, has: 1.5 };
ALAK.apu_nagy = { ...ALAK.apu_dzseki, nagy: 1, mag: 1 };      // 1988, a konyhában (otthon.gd)
ALAK.apu_oreg_ul = { ...ALAK.apu_oreg, ul: 1 };
// a nyitott iroda (scripts/asztal.gd)
ALAK.bluem_int_ul = { ...ALAK.bluem_felnott_ul, int: 1 };      // ülve integet a lámpának
ALAK.kollega_nagy = { ...ALAK.kollega, nagy: 1, mag: .99 };      // a kantinban, akkora, mint Bluem
ALAK.kollega_ul = { ...ALAK.kollega, ul: 1 };
ALAK.gondnok = { haj: 'fiu', h: SZURKE, k: R('lsky', 0, 1, 2, 3), n: R('lsky', 0, 0, 1, 2), c: R('csizma', 0, 1, 2), v: 13.6, d: 12.8, c_: 12.4, has: 2.4, alja: 38, bajusz: 1, gorny: 2 };
ALAK.vezeto = { haj: 'bob', h: BARNA, k: R('kod', 0, 1, 2, 4), n: R('belso', 0, 0, 1, 2), c: R('kruha', 0, 1, 2), v: 11.4, d: 9, c_: 11.6, alja: 37, t: .94, mag: 1.01 };
// a pesti ház szomszédai (scripts/lepcsohaz.gd): otthonkás néni, mellényes bácsi, és a csöndes fiú a harmadikról
ALAK.szomszed_a = { haj: 'konty', h: SZURKE, k: R('rozsa', 0, 1, 2, 3), n: [SOT, ...R('kbor', 0, 1, 2)], c: R('kruha', 0, 1, 2), v: 13, d: 13.6, c_: 14.6, alja: 20, bo: 1.4, gomb: 1, gorny: 3, has: 1.6, mag: .93, rogy: 1 };
ALAK.szomszed_b = { haj: 'fiu', h: SZURKE, k: R('sovany', 1, 2, 3, 4), n: R('osz', 0, 0, 1, 2), c: R('ules', 0, 1, 2), v: 13.6, d: 13, c_: 12.8, has: 3, alja: 37, gomb: 1, bajusz: 1, gorny: 3.4, mag: .98 };
ALAK.szomszed_fiu = { haj: 'bozont', h: BARNA, k: R('adzs', 0, 1, 2, 3), n: FN, c: R('kod', 0, 2, 4), v: 12.4, d: 10.2, c_: 11.2, alja: 36, cipzar: 1, gorny: 3.2, mag: 1.01 };
// a vonatút (scripts/vonat.gd) és Terrence, aki Bluem 31 éves korától vele jön
ALAK.bluem_26 = { ...ALAK.bluem_felnott, h: ['3a1c1c', '5a2622', '783326', '92442e'], k: R('bkabat', 0, 1, 2, 3) };
ALAK.bluem_26_ul = { ...ALAK.bluem_26, ul: 1 };
// Berlin (scripts/berlin.gd): Bluem huszonnégy évesen, majdnem fekete hajjal, frissen vágott frufruval, vasalt blúzban, kint kabátban; két idősebb helyi kolléga mackóban; a nagydarab fiú
ALAK.bluem_24 = { ...ALAK.bluem_felnott, frufru: 1, h: ['140e12', '2a1a1c', '422a28', '624238'], k: ['a89a94', 'd0c6be', 'ece4da', 'fffaf0'], n: ['1a1c2e', '26283e', '34364e', '44466a'], cipzar: 0, gomb: 1, alja: 38, bo: 0 };
ALAK.bluem_24_kabat = { ...ALAK.bluem_felnott, frufru: 1, h: ['140e12', '2a1a1c', '422a28', '624238'], k: R('rozsa', 0, 1, 2, 3), n: ['1a1c2e', '26283e', '34364e', '44466a'], alja: 26, bo: 1, cipzar: 0, gomb: 1 };
ALAK.berlini_neni = { haj: 'bozont', h: SZURKE, k: ['5a3a62', '7a5284', '9a70a4', 'be96c4'], n: ['5a3a62', '6a4674', '7a5284', '9a70a4'], c: ['8a8e98', 'c4c8d0', 'eceef2'], v: 12.8, d: 13.4, c_: 14.4, has: 1.6, alja: 37, cipzar: 1, gorny: 2.6, mag: .95 };
ALAK.berlini_neni_ul = { ...ALAK.berlini_neni, ul: 1 };
ALAK.berlini_bacsi = { haj: 'bozont', h: ['7a7c86', 'a0a2ac', 'c8cad2', 'e8eaf0'], k: ['1c5a68', '286e82', '358a98', '6cbcb8'], n: ['1a4c5a', '1c5a68', '286e82', '358a98'], c: ['4a3a34', '6e5646', '92765e'], v: 14, d: 14.2, c_: 13.4, has: 3, alja: 38, cipzar: 1, gorny: 3, bajusz: 1, mag: .99 };
ALAK.nagydarab = { haj: 'fiu', h: BARNA, k: ['23422e', '335c3e', '487a50', '6a9c68'], n: FN, c: R('kod', 0, 2, 4), v: 18.6, d: 18.8, c_: 16.6, t: 1.3, has: 4.4, alja: 37, terpesz: 1.2, mag: 1.07 };
ALAK.kalauz = { haj: 'sapka', h: SZURKE, sap: R('farmer', 0, 1, 2, 3), k: R('farmer', 0, 1, 2, 3), n: R('belso', 0, 1, 2, 3), c: R('csizma', 0, 1, 2), v: 14, d: 13, c_: 12.6, has: 2.6, alja: 38, gomb: 1, bajusz: 1, gorny: 1.4 };
// nagyobb alkatú, szakállas férfi (Virág, 2026-12-26); a fonatai vállig érnek
ALAK.terrence = { fejd: .02, haj: 'raszta', fon: .48, h: R('ohaj', 0, 0, 1, 2), k: ['16151c', '24222c', '34323e', '4c4a58'], rov: 1, n: R('orz', 0, 1, 2, 3), c: R('ules', 0, 1, 3), v: 14.2, d: 12, c_: 12.4, t: .99, has: .9, alja: 37, szakall: 1, terpesz: 1.05, mag: 1.05 };
for (const n of ['neni', 'vevo_a', 'vevo_b', 'terrence']) ALAK[n + '_ul'] = { ...ALAK[n], ul: 1, gorny: Math.min(ALAK[n].gorny || 0, 3) };
ALAK.nagyi_keret = { ...ALAK.nagyi_nyar, rov: 0, k: R('bkabat', 0, 1, 2, 3), n: R('am', 0, 0, 1, 2), alja: 16, gorny: 8, rogy: 2, mag: .89, keret: 1 };

// a lift: közelről, saját méretben rajzolva (nem nagyítva)
for (const n of ['kollega', 'kollega_de', 'elado', 'vevo_a', 'vevo_b', 'ovono', 'neni', 'bluem_felnott']) ALAK[n + '_kozel'] = { ...ALAK[n], kozel: 1 };

// A nyúlás 12 kockája: a 18-23. közé hat köztes kerül, a lap végére rajzolva (Virág, 2026-12-28: „simítsd az animációkon”)
let utolso = null, NYUL = null; const KOZTES = [.04, .23, .5, .75, .92, .99];
function kep(A, F) {
  if (A.tart) A = { ...A, ...A.tart[F] };      // saját tartás kockánként: gorny (hát), fejd (fej), kp és kf (közeli, távoli kar)
  const VALT = A.orias ? 40 : 12;
  const D = A.dem ? (F < 16 ? 1 : 1 - (F - 16) / (VALT - 1)) : 0;
  if (D) A = { ...A, v: A.v + 3 * D, d: A.d - 1.5 * D, has: A.has * (1 - D), gorny: 17 * D, alja: A.alja - 22 * D, bo: 1.6 * D, t: A.t - .34 * D, rogy: 4 * D };
  const O = A.orias, kid = A.kid, s = O ? mix(4, 3.6, D) : A.dem ? mix(2 / 3, 1.36, D) : A.kozel ? 1.6 : A.lep || (A.nagy ? 1 : DUPLA ? 4 / 3 : 2 / 3), W = O ? 400 : DUPLA && !A.nagy ? (kid ? 96 : 128) : A.dem || A.kozel ? 160 : A.nagy ? 96 : kid ? 48 : 64, TALP = O ? 384 : DUPLA && !A.nagy ? (kid ? 91 : 121) : A.dem || A.kozel ? 150 : A.nagy ? 90 : kid ? 45 : 60, CX = O ? 110 : W / 2 - .5, M = A.mag || 1, th = A.t || 1;
  const px = new Map(), walk = F < 16 && !A.ul, p = F / 16, kis = s < 1;
  const put = (x, y, c) => { x = Math.round(x); y = Math.round(y); if (c && x >= 0 && y >= 0 && x < W && y <= (O ? 190 : TALP)) px.set(x + ',' + y, c); };
  const get = (x, y) => px.get(Math.round(x) + ',' + Math.round(y));
  // a test magasságai: áll, váll, derék, csípő; a lábszár és a kar hossza
  const m = kid ? { all: 41, sh: 38, der: 29, hip: 24, th: 10.4, sha: 10.4, st: 9.6, up: 7.6, fo: 6.4, kez: 3.2, boka: 3.4 }
                : { all: 71.4, sh: 66.5, der: 53, hip: 43.4, th: 19.6, sha: 19.4, st: 14.4, up: 13.6, fo: 11.6, kez: 4.6, boka: 4.4 };
  if (A.keret) m.st *= .45;       // tipegő lépések: egy kör 14,4 képpont
  if (D) { m.up *= 1 + .22 * D; m.fo *= 1 + .3 * D; }
  const SULY = A.all && F >= 24 ? [.5, 1, 1][F - 24] : 0;      // állva a másik lábára teszi a súlyát; a talpa marad
  const by = -(SULY * (A.uj ? .1 : .5)) - (A.gugg || 0) + (A.ul ? 0 : walk ? -.7 + 1.1 * Math.cos(4 * PI * (p - .3)) * (kid ? .7 : 1) : (F == 17 || (A.all && F == 26) ? (A.uj ? -.15 : -.8) : 0) - (A.rogy || 0) - (kid || A.dem || A.rogy ? 0 : A.uj ? .1 : .7));      // állva a térd nincs kifeszítve
  // a hajlott hát a csípőtől fölfelé előre viszi a testet
  const g = (A.gorny || 0) * (kid ? .6 : 1) + (walk ? .8 : 0), dol = h => { const q = Math.max(0, h - m.hip) / (m.all - m.hip); return g * Math.pow(q, 1.5); };
  const hipY = A.ul ? A.ules || 27 : 0, SX = A.ul ? -4 : SULY * (kid ? 1 : 1.5);                       // ülve a csípő lejjebb és hátrébb van
  const H = h => (h > m.hip ? m.hip + (h - m.hip) * M : h * M) + by - (A.ul ? m.hip * M - hipY : 0);
  const P = ([x, h]) => [CX + (x + dol(h) + SX) * s, TALP + .45 - H(h) * s];     // testpont → képpont
  const L = ([x, h]) => [CX + x * s, TALP + .45 - h * s];                        // talajhoz mért pont
  const sp = Q => { const o = [], n = Q.length; for (let i = 0; i < n; i++) { const e = q => Q[(q + n) % n], a = e(i - 1), b = e(i), c = e(i + 1), d = e(i + 2); for (let j = 0; j < 6; j++) { const t = j / 6, u = t * t, v = u * t; o.push([0, 1].map(k => .5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * u + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * v))); } } return o; };
  // kitöltött, sima szélű folt; „csak”: csak ezekre a színekre fest, így nem lóg át más felületre
  const folt = (Q, c, csak) => { Q = sp(Q); const ys = Q.map(q => q[1]); for (let y = Math.floor(Math.min(...ys)); y <= Math.max(...ys); y++) { const S = []; for (let i = 0; i < Q.length; i++) { const a = Q[i], b = Q[(i + 1) % Q.length], yy = y + .01; if ((a[1] <= yy) !== (b[1] <= yy)) S.push(a[0] + (yy - a[1]) / (b[1] - a[1]) * (b[0] - a[0])); } S.sort((a, b) => a - b); for (let i = 0; i + 1 < S.length; i += 2) for (let x = Math.round(S[i]); x <= Math.round(S[i + 1] - .3); x++) if (!csak || csak.includes(get(x, y))) put(x, y, typeof c === 'function' ? c(x, y, S[i], S[i + 1]) : c); } };
  // végtag: vonal mentén változó vastagság, elöl fény, hátul árnyék
  const tm = O ? 22 : 7, tag = (Q, w, C, csak) => { w = w.map(q => q * s * (kis ? 1.06 : 1)); const xs = Q.map(q => q[0]), ys = Q.map(q => q[1]); for (let y = Math.floor(Math.min(...ys) - tm); y <= Math.max(...ys) + tm; y++) for (let x = Math.floor(Math.min(...xs) - tm); x <= Math.max(...xs) + tm; x++) { let best = 9, sd = 0; for (let i = 0; i + 1 < Q.length; i++) { const [ax, ay] = Q[i], dx = Q[i + 1][0] - ax, dy = Q[i + 1][1] - ay, l = dx * dx + dy * dy || 1, t = cl(((x - ax) * dx + (y - ay) * dy) / l, 0, 1), qx = x - ax - dx * t, qy = y - ay - dy * t, r = mix(w[i], w[i + 1], t) / 2, d = Math.hypot(qx, qy) - r; if (d < best) { best = d; sd = (qx * dy - qy * dx) / Math.sqrt(l) / r; } } if (best <= .08 && (!csak || csak.includes(get(x, y)))) put(x, y, sd > .5 ? C[2] : sd > -.45 ? C[1] : C[0]); } };
  const ik = (hx, hy, ax, ay, a, b) => { let dx = ax - hx, dy = ay - hy, d = Math.hypot(dx, dy); const X = a + b - .1; if (d > X) { dx *= X / d; dy *= X / d; d = X; } const q = (a * a - b * b + d * d) / (2 * d), h = Math.sqrt(Math.max(0, a * a - q * q)); return [[hx, hy], [hx + dx / d * q - dy / d * h, hy + dy / d * q + dx / d * h], [hx + dx, hy + dy]]; };
  const lab = q => { q = (q + 1) % 1; if (q < .6) { const t = q / .6, e = cl((t - .7) / .3, 0, 1); return [mix(m.st, -m.st, t), e * e * (kid ? 2.6 : 5.5), t < .1 ? -.35 : e * .7]; } const t = (q - .6) / .4, z = t * t * (3 - 2 * t); return [mix(-m.st, m.st, z), Math.sin(PI * Math.min(1, t * 1.08)) * (kid ? 4 : 6.5) + (1 - t) * (1 - t) * (kid ? 2.6 : 5.5), mix(.7, -.35, z)]; };
  const labk = q => { const [a, b, c] = lab(q); return A.keret ? [a, b * .35, c * .35] : [a, b, c]; };
  const lt = (A.n === FN || !A.csupasz) ? 1 : .9, skin = A.n[0] === SOT, lw = (kid ? [6.6, 5.6, 5.2] : skin ? [8.6, 6, 4.4] : [9.2, 7.4, 6.6]).map(q => q * th), ter = A.terpesz || 1;
  if (F >= 24 && A.maszik) return maszo();
  // Bluem hátulról, a létrán: 24-31 egy kör (10 képpontot emelkedik), 32-33 fent kinéz. A fokok 5 képpontonként vannak;
  // a kéz és az átellenes láb a kör felében a fokon marad (a képen lefelé megy), a másik felében fölnyúl a következőért.
  function maszo() {
    const q = (F - 24) / 8, ki = F >= 32, u = ki ? 0 : q, X = 23.5, k = A.k, Z = A.h;
    const ut = r => { r = (r + 1) % 1; if (r < .5) return [r * 10, 0]; const t = (r - .5) * 2, z = t * t * (3 - 2 * t); return [5 - 5 * z, Math.sin(PI * t)]; };
    const him = Math.sin(2 * PI * u) * .5, hip = 29.6, sh = 20.8, w = q2 => q2 * 1.5;       // w: a tag() képpontos vastagsághoz
    for (const [ol, r] of [[-1, u + .5], [1, u]]) {       // lábak: a térd kifelé hajlik
      const [y, e] = ut(r), hx = X + ol * 1.9 + him, ax = X + ol * 2.6 + ol * e * .6, ay = 40 + y - 1.2, J = ik(hx, hip, ax, ay, 6.9, 7.2);
      if ((J[1][0] - hx) * ol < 0) { const m1 = [(hx + ax) / 2, (hip + ay) / 2]; J[1] = [2 * m1[0] - J[1][0], 2 * m1[1] - J[1][1]]; }
      J[1][0] = cl(J[1][0], X - 4.9, X + 4.9);
      tag(J, [w(4.3), w(3.8), w(3.3)], ol < 0 ? [A.n[0], A.n[1], A.n[2]] : [A.n[1], A.n[2], A.n[3]]);
      for (let b = 0; b < 3; b++) for (let a = -2; a < 2; a++) put(ax + a + .5, ay - .6 + b, b === 2 ? A.c[0] : a > 0 ? A.c[2] : A.c[1]);
    }
    for (const [ol, r] of [[-1, u], [1, u + .5]]) {      // karok: a könyök kifelé
      let [y, e] = ut(r), hx = X + ol * 5 + ol * e * .7, hy = 10.4 + y, S = [X + ol * 2.7 + him, sh], J;
      if (ki && ol > 0) J = [S, [X + 7.6, sh - 1.6 - (F === 33 ? 1 : 0)], [X + 12, sh - 3.6 - (F === 33 ? 1.6 : 0)]];
      else { J = ik(S[0], S[1], hx, hy, 5.8, 5.8); if ((J[1][0] - (S[0] + hx) / 2) * ol < 0) J[1] = [S[0] + hx - J[1][0], S[1] + hy - J[1][1]]; }
      const V = J[2], n = Math.hypot(V[0] - J[1][0], V[1] - J[1][1]) || 1, d = [(V[0] - J[1][0]) / n, (V[1] - J[1][1]) / n];
      tag([[V[0] - d[0], V[1] - d[1]], [V[0] + d[0] * 1.4, V[1] + d[1] * 1.4]], [w(2.3), w(2.6)], [BOR[1], BOR[2], BOR[3]]);
      tag(J, [w(3.6), w(3.1), w(2.7)], ol < 0 ? [k[0], k[1], k[2]] : [k[1], k[2], k[3]]);
    }
    const T = Q => Q.map(([a, b]) => [X + a + him, b]);
    folt(T([[-1.6, 18.6], [1.6, 18.6], [3.5, 20], [4, 23], [3.7, 27.4], [4.1, 31.6], [-4.1, 31.6], [-3.7, 27.4], [-4, 23], [-3.5, 20]]), (x, y, a, b) => { const r = (x - a) / (b - a + .01); return y > 30.6 ? k[1] : r < .26 ? k[1] : r < .8 ? k[2] : k[3]; });
    folt(T([[-3, 19], [3, 19], [2.6, 22.6], [0, 24], [-2.6, 22.6]]), k[1], [k[1], k[2], k[3]]);       // csuklya
    const f0 = 14.2, fej = Q => Q.map(([a, b]) => [X + him * .6 + a * .8, f0 + b * .8]);
    if (ki) {      // oldalra néz: arc jobbra, a copf balra hátul
      folt(fej([[-3, -5], [1, -5.4], [3.2, -3.2], [3.6, -.4], [3.2, 2.6], [1.4, 4.8], [-1, 5.4], [-2.6, 3]]), (x, y, a, b) => x > b - 1.4 ? BOR[3] : x < a + 2 ? BOR[1] : BOR[2]);
      folt(fej([[3, -3.2], [2.2, -5.4], [-.6, -6.2], [-3.4, -5], [-4.4, -2], [-4.2, 1.6], [-2.8, 3.2], [-1.6, 1.4], [-1.2, -1.2], [.8, -2.6]]), (x, y, a) => x < a + 1.6 ? Z[1] : y < f0 - 4 ? Z[3] : Z[2]);
      folt(fej([[-3.6, -1], [-6.2, -.6], [-7.4, 2.4], [-6.6, 5.6], [-5.2, 5], [-4.8, 2.4], [-3.4, 1.4]]), (x, y, a) => x < a + 1.2 ? Z[1] : Z[2]);
      for (let b = 0; b < 2; b++) put(X - 4 + him, f0 - .4 + b, PAL['kruha.2']);
    } else {
      folt(fej([[-1.8, 3], [1.8, 3], [1.8, 7], [-1.8, 7]]), BOR[0]);
      folt(fej([[-3.6, -3.6], [0, -6.2], [3.6, -3.6], [4.2, 0], [3.4, 3.4], [1.6, 4.8], [-1.6, 4.8], [-3.4, 3.4], [-4.2, 0]]), (x, y, a, b) => { const r = (x - a) / (b - a + .01); return r < .28 ? Z[1] : r > .55 && r < .85 && y < f0 - 1.5 ? Z[3] : Z[2]; });
      const l = Math.sin(2 * PI * u) * 1.1;
      folt(fej([[-1.3, -.6], [1.3, -.6], [2 + l * .3, 3], [1.6 + l, 7.6], [.2 + l * 1.3, 9.6], [-1.4 + l, 7.4], [-1.8 + l * .3, 3]]), (x, y, a, b) => x < a + 1.3 ? Z[1] : x > b - 1.2 ? Z[3] : Z[2]);
      for (let a = -1; a < 2; a++) put(X + a + him * .6, f0 - 1, PAL['kruha.2']);
    }
    return Object.fromEntries(px);
  }
  // a váll és a medence ellentétes fordulása; a haj és a szegély késve követi
  const U1 = A.uj && !A.ul, tw = A.uj ? (walk ? Math.cos(2 * PI * (p - .02)) : A.ul ? 0 : -.25) : 0;
  const labak = [];
  const leg = (q, far) => {
    const cs = (far ? 1 : -1) * (kid ? 1.5 : 2.2), bk = m.boka; let J, ang = 0;
    if (A.ul) J = [[SX + cs * .4, hipY + .5], [SX + (A.comb || 17), hipY + (A.terd || 1.5)], [SX + (A.comb || 17) + .5 + (far ? 2 : 0), bk]];
    else { const f = walk ? labk(q) : [U1 ? (far ? (A.laza ? 6.6 : 5) + SULY : A.laza ? -2.4 : -1.6) : cs * (kid ? 1.35 : A.dem ? 1.15 : 1.5) * ter, 0, 0]; ang = f[2]; J = ik(cs + SX, m.hip * M + by, (U1 && !walk ? 0 : cs * (walk ? .5 : 1)) + f[0], bk + f[1], m.th * M, m.sha * M); }
    labak.push(J);
    const n = A.n, C = far ? [n[0], n[0], A.uj || kid ? n[0] : n[1]] : [n[1], n[2], A.uj || kid ? n[2] : n[3]], Q = J.map(L), [ax, ay] = Q[2], c = Math.cos(ang), z = Math.sin(ang), B = far ? [A.c[0], A.c[0], A.c[1]] : A.c;
    // cipő: sarok, orr, talp; a nadrág szára ráül
    const el = (kid ? 5.6 : 7.8) * s * Math.sqrt(th), ha = (kid ? 2.6 : 3.2) * s, bo = bk * s;
    for (let y = -14; y < 14; y++) for (let x = -14; x < 16; x++) { const u = x * c + y * z, v = -x * z + y * c, top = u < 1.5 * s ? -1.6 * s : mix(-1 * s, bo - 2.4 * s, cl((u - 1.5 * s) / (el - 3 * s), 0, 1)); if (u >= -ha && u <= el && v >= top && v <= bo + .1) put(ax + x, ay + y, v > bo - (kis ? .75 : 1.3) ? B[0] : u > 1 && v < top + 1.1 ? B[2] : B[1]); }
    if (skin) { const lk = i => mix(Q[1][i], Q[2][i], .36); tag([Q[0], Q[1], [lk(0), lk(1)], Q[2]], (kid ? [6.8, 5.1, 5.5, 4.2] : [9.2, 5.6, 6.6, 3.9]).map(q => q * th), C); if (A.gatya) { const g = A.gatya; tag([Q[0], [mix(Q[0][0], Q[1][0], .8), mix(Q[0][1], Q[1][1], .8)]], [lw[0] + 2, lw[1] + 3.4], far ? [g[0], g[0], g[1]] : g); } return; }
    if (kid) tag([Q[0], Q[1], [mix(Q[1][0], Q[2][0], .4) - .3 * s, mix(Q[1][1], Q[2][1], .4)], [Q[2][0], Q[2][1] - .8 * s]], [7, 5.4, 5.7, 4.7].map(q => q * th), C);
    else if (A.dem || A.ul) tag([Q[0], Q[1], [Q[2][0], Q[2][1] - .8 * s]], lw, C);
    else tag([Q[0], Q[1], [mix(Q[1][0], Q[2][0], .36) - .3 * s, mix(Q[1][1], Q[2][1], .36)], [Q[2][0], Q[2][1] - .8 * s]], (U1 ? [10.8, 6.7, 7.2, 4.9] : [10, 6.9, 7.1, 5.8]).map(q => q * th), C);      // comb, térd, vádli, boka
    if (!kis && !kid && !A.uj) { const [kx, ky] = Q[1]; if (get(kx - 1, ky + 1) === C[1]) for (let i = 0; i < 3; i++) if ([C[1]].includes(get(kx - 2 + i, ky + 2 - i * .4))) put(kx - 2 + i, ky + 2 - i * .4, C[0]); }
  };
  // mindkét kar a vállból, a törzs oldalának közepéről lóg (Virág, 2026-12-26): a közeli a törzs előtt, a túlsó mögötte
  const vall = far => { const v = A.v / 2; return A.uj ? (far ? [v * .5 + tw * 1.1, m.sh - 2.8] : [-v * .34 - tw * (A.visz ? .5 : 1.3), m.sh - 2.9 - (A.visz ? 1.4 : 0)]) : D ? (far ? [v - .4, m.sh - 1] : [-v + (O ? 3.6 : .6), m.sh - (O ? 3.4 : .8)]) : far ? [v * .22, m.sh - (kid ? 2.2 : 3)] : [-v * .2, m.sh - (kid ? 2.2 : 2.8)]; };
  const kw = (kid ? [5, 4.4, 4] : A.uj ? [7.2, 5.9, 5] : [6.6, 5.6, 4.8]).map(q => q * th);
  let kez = null;
  const arm = (sw, far, po) => {
    const S = P(vall(far)), a = po ? po[0] : sw, b = po ? po[1] : A.uj ? sw + .18 + Math.max(0, sw) * .6 : sw + .16 + Math.max(0, sw) * .45, U = m.up * M * s, V = m.fo * M * s;
    const E = [S[0] + Math.sin(a) * U, S[1] + Math.cos(a) * U], w = [E[0] + Math.sin(b) * V, E[1] + Math.cos(b) * V], u = [Math.sin(b), Math.cos(b)], k = A.k;
    const C = far ? [k[0], k[0], A.uj || kid ? k[0] : k[1]] : A.kar || [k[1], k[2], k[2]], B = A.dem ? [ARNY[0], ARNY[1], ARNY[2]] : far ? (A.bor ? [SOT, BOR[0], BOR[1]] : [SOT, '9a5a4a', 'b47258']) : [BOR[0], BOR[2], BOR[3]], hz = m.kez * s;
    // a kar árnyéka a ruhán, csak a ruhára esik
    if (!far) tag([[S[0] + (A.uj ? 1 : 1.5) * s, S[1] + 5 * s], [E[0] + (A.uj ? 1.1 : 1.7) * s, E[1]], [w[0] + (A.uj ? 1 : 1.6) * s, w[1]]], kw, A.uj ? [k[1], k[1], k[1]] : [k[0], k[0], k[0]], [k[1], k[2], k[3]]);
    // az árnyalak hosszú ujjai a tenyérből nőnek ki, és az átalakuláskor visszahúzódnak
    if (D) for (const [e, h] of (O ? [[-.62, .9], [-.24, 1.2], [.12, 1.25], [.46, 1]] : [[-.42, .85], [-.05, 1.1], [.3, .95]])) { const q = b + e, x = w[0] + u[0] * hz * .5, y = w[1] + u[1] * hz * .5, r = 13 * D * h * s, z = q - (O ? .75 : .35); tag([[x, y], [x + Math.sin(q) * r * .55, y + Math.cos(q) * r * .55], [x + Math.sin(q) * r * .55 + Math.sin(z) * r * .5, y + Math.cos(q) * r * .55 + Math.cos(z) * r * .5]], [3, 2.2, 1], C); }
    // a kéz a kar vége: csukló, tenyér, hüvelykujj egy foltban
    tag([[w[0] - u[0] * 2 * s, w[1] - u[1] * 2 * s], [w[0] + u[0] * hz, w[1] + u[1] * hz]], kid ? [3, 3.6] : [3.6, 4.6], B);
    if (!far) kez = w;
    if (!kis) tag([[w[0] + u[0] * hz * .3, w[1] + u[1] * hz * .3], [w[0] + u[0] * hz * .85 + u[1] * 2, w[1] + u[1] * hz * .85 - u[0] * 2]], [1.9, 1.5], B);
    if (A.csupa) tag([S, E, w], kw.map(q => q * .84), B);
    if (A.vallpatt && !far) for (const [x, y] of [[-.6, .8], [1, 2.4], [-1, 4.4], [.6, 6.4]]) put(Math.round(S[0] + x * s), Math.round(S[1] + y * s), 'c0604c');
    if (A.csupa) ; else if (A.rov) { tag([E, w], [kw[1] * .8, kw[2] * .82], B); tag([S, [mix(S[0], E[0], .95), mix(S[1], E[1], .95)]], [kw[0], kw[1] * 1.12], C); }
    else { tag([S, E, w], kw, C); if (!kis && !A.uj) { const h = [w[0] - u[0] * 1.2, w[1] - u[1] * 1.2]; tag([h, w], [kw[2] + .4, kw[2] + .2], [C[0], C[0], C[1]], C); } }
  };
  const lend = (A.lepes || 1) * .4, sw = walk ? -Math.cos(2 * PI * (p - .02)) * lend : 0;
  let po = null, pf = null;
  if (!walk && !A.ul) { po = A.uj ? [-.2, .22] : [-.05, .08]; pf = A.uj ? [.02, .5] : [0, .1]; }
  if (F >= 18 && F < 24 && !A.ul && !A.dem) { const r = NYUL ?? [.12, .36, .63, .85, .97, 1][F - 18]; po = A.lenyul ? [mix(-.05, .36, r), mix(.08, .5, r)] : [mix(A.uj ? -.2 : -.05, 1.05, r), mix(A.uj ? .22 : .08, 1.45, r)]; }      // lenyúl: a kutyához
  if (A.all && F >= 24) { po = A.uj ? [-.2 - .14 * SULY, .22 + .3 * SULY] : [-.05 - .1 * SULY, .08 + .02 * SULY]; pf = [.08 * SULY, .1 + .14 * SULY]; }
  else if (F >= 24 && !A.dem) { const t = (F - 24) / 4 * 2 * PI; po = [.42 + .07 * Math.sin(t), 1.28 + .16 * Math.cos(t)]; pf = [.3 - .06 * Math.sin(t), 1.2 - .12 * Math.cos(t)]; }
  if (A.ul) { pf = [.4, 1.5]; po = (A.int ? [[2.3, 2.75], [2.35, 3.05], [2.3, 3.35]] : [[.35, 1.45], [.5, 2.05], [.75, 2.75]])[F]; }
  if (A.uj && A.ferfi && !walk && !A.ul && F !== 25 && F !== 26 && !(F >= 18 && F < 24)) po = [-.12, .3];
  if (A.visz && !(F >= 18 && F < 24)) { const a = walk ? .02 - .09 * Math.cos(2 * PI * (p - .06)) : .02; po = [a - .03, a + .05]; }
  if (A.kp) po = A.kp; if (A.kf) pf = A.kf;
  if (A.telefon && (F < 18 || F > 23)) po = A.uj ? [.95, 3.25] : [.5, 2.75];      // a fülén a telefon
  if (A.keret) { po = [.42, 1.15]; pf = [.6, 1.3]; }      // mindkét keze a kereten
  if (O && D) { const z = q => walk ? Math.sin(2 * PI * (p + q)) : 0, e = (q, a, b) => [mix(-.05, a + .16 * z(q), D), mix(.08, b + .2 * z(q + .12), D)]; po = e(0, .62, 2.25); pf = e(.5, .95, 1.95); }      // a karmait maga előtt tartja
  leg(p + .5, 1); leg(p, 0);
  // a ruha alatt nincs mit látni a lábból: ami a szegély fölött van, azt a ruha adja
  if (!A.ul) { const hem = P([0, (kid ? A.alja || 19.5 : A.alja)])[1] - 1.5; for (const q of [...px.keys()]) if (+q.split(',')[1] < hem - 22 * D) px.delete(q); }
  const lb = [...px], lbm = new Map(px); px.clear(); arm(-sw, 1, pf); for (const [q, c] of lb) px.set(q, c);      // a távoli kar a lábak mögött van
  // nyak, benne az áll árnyéka; lefut a gallér alá
  const k = A.k, nw = O ? mix(2.8, 4, D) : (kid ? 1.9 : A.v > 13 ? 3 : 2.5), a0 = m.all;
  folt([[-nw, a0 + 3], [nw - .2, a0 + 3], [nw, a0], [nw + .4, a0 - 4], [-nw - .8, a0 - 4], [-nw - .1, a0]].map(P), (x, y) => A.dem ? ARNY[1] : y < P([0, a0 - (kis ? 1.6 : 1.2)])[1] ? BOR[0] : BOR[1]);
  // törzs: váll, derék, csípő, a ruha alja; hosszú ruha a térddel együtt mozog
  const v = A.v / 2, d = A.d / 2, c = A.c_ / 2, has = A.has || 0, alja = kid ? A.alja || 19.5 : A.alja, bo = A.bo || 0;
  let bal = -c - bo, jobb = c + bo;
  if (!A.ul && !kid && alja < 34) for (const J of labak) for (let i = 0; i < 2; i++) for (let t = 0; t <= 1; t += .1) { const h = mix(J[i][1], J[i + 1][1], t), x = mix(J[i][0], J[i + 1][0], t); if (h > alja * M && h < alja * M + 9) { bal = Math.min(bal, x - lw[1] / 2 - .6); jobb = Math.max(jobb, x + lw[1] / 2 + .4); } }
  const ru = A.uj || kid ? (x, y, a, b) => { const q = (x - a) / (b - a + .01); if (!A.kar) return q < .24 ? k[1] : q > .86 && y < P([0, m.der + 2])[1] ? k[3] : k[2];
    const u = (y - P([0, m.sh])[1]) / (P([0, A.ul ? m.hip : alja])[1] - P([0, m.sh])[1]), hat = .16 + .13 * cl((u - .5) * 2, 0, 1) * (A.hosz || 1), el = u < .5 ? .84 : .9;
    return q < hat ? k[1] : q > el ? k[3] : k[2]; } : A.dem ? (x, y, a, b) => x > b - (D > .3 ? 1.6 : 1) ? k[3] : k[1 + (y % 3 === 0 && x < a + 3 ? 1 : 0)] : (x, y, a, b) => { const r = (x - a) / (b - a + .01); return r < .2 ? k[1] : r < .8 ? k[2] : k[3]; };
  const sh = m.sh, dr = m.der, hp = m.hip, al = A.ul ? (kid ? hp - 3 : 40) : alja;      // gyereknél a felnőtt ülőmagasság kifordította a törzset
  if (A.ul) { bal = -c; jobb = c + 2; }
  const no = A.c_ > A.v - 1.2, far0 = no ? 1 : .5;
  const lg = walk ? Math.sin(4 * PI * (p - .12)) * .9 : 0;      // a szegély késve lendül
  if (U1) { bal -= 0; jobb -= .6; }
  const FH = (a, b) => A.ferfi ? b : a;
  const tor = A.uj ? [[-nw - .8, a0 - 1.6], [nw + .2, a0 - 2.4], [v - 2 + tw * .7, sh - .6], [v - .5 + tw * .7, sh - 4], [v + FH(A.top ? .6 : 1.1, 0) + tw * .4 + has * .3, mix(sh, dr, .42)], [v + FH(.7, -.2) + tw * .3 + has * .5, mix(sh, dr, .66)], [d + FH(1.2, .9) + has * .8, dr + 3], [d + .1 + has, dr - .6], [Math.max(c - .3, d + has * .8), hp + 3], ...(A.ul ? [[c + 3.4, hp + 2.8], [c + 5, hp - .6], [c + 2.4, al + .4], [-c + 1, al], [-c - 1, hp - .6]] : [[mix(c + .2, jobb, .5), mix(hp, al, .45)], [jobb + lg, al + .4], [bal + lg, al - .3], [-c - FH(1.2, .3), hp - 1.2]]), [-c - FH(.5, 0), hp + 3], [-d + FH(1.5, .5), dr + .6], [-v + FH(1.6, .8) - tw * .5, mix(sh, dr, .55)], [-v + FH(.9, .1) - tw * .7, sh - 4.6], [-v + 1.7 - tw * .7, sh - .6]]
    : kid ? [[-nw - .4, a0 - 2], [nw, a0 - 2.2], [v - 1.5, sh - .2], [v - .4, sh - 3.4], [d + 1.7, dr + .2], [c + .9, hp + .6], [c, al], [-c, al], [-c - .8, hp - .4], [-d + .8, dr + .6], [-v - .2, sh - 3.8], [-v + 1.3, sh - .2]]      // gyerek: kis pocak, homorú derék
    : !A.dem && !A.ul ? [[-nw - .6, a0 - 1.8], [nw, a0 - 2.4], [v - 1.6, sh + .2], [v - .1, sh - 4], [v + (no ? 1 : .4) + has * .5, mix(sh, dr, .55)], [d - .4 + has, dr - 1], [Math.max(c - .4, d + has * .7), hp + 1], [mix(c, jobb, .6), mix(hp, al, .5)], [jobb, al], [bal, al], [mix(-c - far0, bal, .6), mix(hp, al, .5)], [-c - far0, hp + 1], [-d + 1, dr + .4], [-v + .1, mix(sh, dr, .5)], [-v - .3, sh - 4.4], [-v + 1.6, sh + .2]]      // mell, homorú derék, fenék
    : [[-nw - .6, a0 - 1.8], [nw, a0 - 2.4], [v - 1.6, sh + .4], [v + .2, sh - 4], [v - .3 + has * .5, mix(sh, dr, .6)], [d + has, dr - 1], [Math.max(c, d + has * .7), hp + 1], [mix(c, jobb, .6), mix(hp, al, .5)], [jobb, al], [bal, al], [mix(-c, bal, .6), mix(hp, al, .5)], [-c, hp + 1], [-d, dr], [-v + .6, mix(sh, dr, .6)], [-v - .2, sh - 4], [-v + 1.4, sh + .5]];
  const torzs = new Set(); folt(tor.map(P), (x, y, a, b) => { torzs.add(x + ',' + y); return ru(x, y, a, b); });
  // rövidnadrág dereka, illetve az egyrészes fürdőruha pántja: fölötte bőr van
  if (A.gatya || A.dressz) { const yd = P([0, 47])[1], ym = P([0, sh - (kid ? 4 : 7)])[1], g = A.gatya, pant = CX + (dol(sh) + (kid ? .6 : 1)) * s; for (const [q, c0] of [...px]) { const [x, y] = q.split(',').map(Number), i = k.indexOf(c0); if (i < 1 || !torzs.has(q)) continue; if (g && y > yd) px.set(q, g[Math.min(2, i - 1)]); if (A.dressz && y < ym && Math.abs(x - pant) > .8) px.set(q, BOR[i]); } }
  // a ruha alja (szegély) és a nagy ráncok: a ruhán belül maradnak
  const ks = [k[1], k[2], k[3], ...(A.kar || [])], sor = (h, col, x0 = -99, x1 = 99) => { const y = Math.round(P([0, h])[1]), cs = CX + (dol(h) + SX) * s; for (let x = 0; x < W; x++) if (x >= cs + x0 * s && x <= cs + x1 * s && ks.includes(get(x, y))) put(x, y, typeof col === 'function' ? col(x) : col); };
  const vonal = (a, b, col) => { const A1 = P(a), B1 = P(b), n = Math.ceil(Math.hypot(B1[0] - A1[0], B1[1] - A1[1])) || 1; for (let i = 0; i <= n; i++) { const x = mix(A1[0], B1[0], i / n), y = mix(A1[1], B1[1], i / n); if (ks.includes(get(x, y))) put(x, y, col); } };
  if (D > .2) for (let x = 0; x < W; x++) {      // a kabát alja tépett: a szegélyből háromszögek hiányoznak
    const y1 = Math.round(P([0, al])[1]) + 2, z = [9, 13, 8, 12, 10]; let q = x + 3, i = 0; while (q >= z[i % 5]) q -= z[i++ % 5];
    const zz = z[i % 5], h = Math.abs(q / zz - .5) * 2 * (8 + (i * 5) % 7) * D + 1; for (let y = y1; y > y1 - h; y--) if ([k[1], k[2], k[3]].includes(get(x, y))) { const l = lbm.get(x + ',' + y); if (l) put(x, y, l); else px.delete(x + ',' + y); }
  }
  if (!A.ul && !A.dem && !A.uj && !kid) sor(al + (kis ? 1.2 : .8), k[1]);
  if (A.pulover) sor(al + 2.4, k[1]);
  if (A.cipzar && !A.uj) vonal([1.6, a0 - 4], [1.6, al + 2], k[1]);
  if (A.gomb && !A.uj) { vonal([1.8, a0 - 4], [2, al + 1], k[1]); for (let h = sh - 6; h > hp - 2; h -= 6) { const [x, y] = P([3.4, h]); if (ks.includes(get(x, y))) put(x, y, k[0]); } }
  if (A.hajtoka) { folt([[-.4, a0 - 1], [3, a0 - 1], [1.8, sh - 8]].map(P), PAL['kod.4'], ks); vonal([1.8, sh - 8], [2, al + 1], k[0]); }
  if (A.ov) { sor(al + 2.6, PAL['belso.0']); const [x, y] = P([3, al + 2.6]); put(x, y, PAL['pg.1']); const [bx, bY] = P([4, sh - 6]); put(bx, bY, PAL['pg.2']); }
  if (!kid && !A.uj && !A.hajtoka && !A.dem) vonal([d - 1, dr + 1], [d - 4.5, dr - 1.6], k[1]);
  // minta a póló elején: csak a ruhára esik
  if (A.minta) { const [mx, my] = P([kid ? 1.4 : 2, mix(sh, dr, .55)]), f = (x, y, col) => { if (ks.includes(get(mx + x, my + y))) put(mx + x, my + y, col); };
    if (A.minta === 'smiley') { const r = kid ? 3.4 : 4.4; for (let y = -5; y <= 5; y++) for (let x = -5; x <= 5; x++) if (Math.hypot(x, y) <= r) f(x, y, x > 1.5 && y > 0 ? 'e08a2a' : 'f2c14e'); f(-1, -1, '2a2a30'); f(-1, -2, '2a2a30'); f(2, -1, '2a2a30'); f(2, -2, '2a2a30'); for (const [x, y] of [[-2, 1], [-1, 2], [0, 2], [1, 2], [2, 2], [3, 1]]) f(x, y, '2a2a30'); f(-2, 5, 'f2c14e'); f(-2, 6, 'f2c14e'); f(1, 5, 'e08a2a'); }
    else { for (const [x, y, w] of [[0, -4, 1], [-1, -3, 3], [-4, -2, 9], [-3, -1, 7], [-2, 0, 5], [-2, 1, 5], [-3, 2, 2], [2, 2, 2]]) for (let i = 0; i < w; i++) f(x + i, y, PAL['kruha.2']); for (const [x, y] of [[-3, 5], [-2, 5], [-1, 6], [0, 5], [1, 5], [2, 6], [3, 5]]) f(x, y, PAL['viz.4']); } }
  // top: a mellkas felső része és a váll csupasz, a pánt a ruha színe; csak a ruhára esik
  // trikó: kerek, kis kivágás a nyak tövében; a váll és a kar csupasz (a kar foltja adja)
  if (A.top) folt([[-1.6, a0 + 1], [v - 2.6, a0 + 1], [v - 2.4, sh - .2], [1.2, sh - 1.4], [-.8, sh - .4]].map(P), (x, y, a, b) => BOR[2], ks);
  // gallér
  if (!A.hajtoka && !A.csupa) folt((kid ? [[-nw - 1, a0 - 1.4], [0, a0 - 2.6], [nw + .8, a0 - 2], [nw + .6, a0 - 4], [0, a0 - 4.6], [-nw - 1, a0 - 3.6]] : [[-nw - 1.2, a0 - .6], [0, a0 - 2.8], [nw + 1, a0 - 2], [nw + 1, a0 - 4.6], [0, a0 - 5.4], [-nw - 1.6, a0 - 3.6]]).map(P), A.dem ? k[1] : A.rov && !kid ? k[1] : k[3]);

  if (A.galler) { folt([[-1.6, a0 - 1], [1.4, a0 - 2], [v - 1.6 + tw * .7, sh - .4], [v - .6 + tw * .6, sh - 5], [v - 2.2 + tw * .5, sh - 7.4], [v - 3.6 + tw * .4, sh - 3.6], [-2.2, sh - 1]].map(P), k[3], ks); vonal([v - 3.6, sh - 4.6], [v - 2.4, sh - 8], k[1]); if (!A.ul) sor(al + 2.6, k[1]); }
  if (A.zseb && !A.ul) { const z = hp - 1.2; vonal([1, z + 2], [4, z + 2.4], k[1]); }
  // fej: egy tömör folt, elöl fény; a haj ráfekszik. A fej egysége: áll = 0, fejtető kb. 12,4
  // egyenes profil gömbfej helyett (Virág, 2026-12-28): a homlok, az orr és az áll egy vonalban, laposabb tető és tarkó
  const LAPOS = !A.dem && !A.orias;
  // a fej dőlése (+ előre): alapból egy hajszálnyi, állva néha fölpillant
  const fd = !A.uj ? 0 : (A.fejd ?? .06) + (walk ? .03 * Math.sin(4 * PI * (p - .1)) : (F === 25 || F === 26) && !A.tart ? -.1 : 0);
  const q = kid ? .79 : A.uj ? .86 : 1, hx = dol(a0 + 3) + (kid ? .3 : .4), fj = Q => Q.map(([a, b]) => { if (LAPOS) { if (a < 0) a *= .9; if (b < -2 && !kid) b *= 1.16; if (b > 9.6) b = 9.6 + (b - 9.6) * .8; } if (fd) { const c = Math.cos(fd), z = Math.sin(fd), b1 = b - 2; [a, b] = [a * c + b1 * z, b1 * c - a * z + 2]; } const [x, y] = P([0, a0]); return [x + (a * q + hx - dol(a0)) * s, y - b * q * s]; });
  folt(fj(A.uj || kid ? [[-3.8, 9.6], [0, 11.6], [3.9, 11], [4.4, 8.6], [4.6, 6], [4.6, 3.6], [4.5, 1.6], [4.1, -.2], [2.9, -.9], [1.2, .3], [-.8, 1.6], [-2.4, 3], [-3.6, 5]] : LAPOS ? [[-3.8, 9.6], [0, 11.6], [4, 11], [4.6, 8.6], [4.7, 6], [4.75, 4.4], [4.6, 2.6], [4.4, .2], [3.2, -.7], [1, -.3], [-1.6, 1], [-3.4, 3.4]] : [[-3.8, 9.6], [0, 11.6], [3.6, 10.2], [4.7, 7], [5.1, 4.6], [4.5, 2], [2.4, .2], [-.4, .2], [-3.4, 3]]), (x, y, a, b) => { const r = (x - a) / (b - a + .01); return A.dem ? (r > .84 ? ARNY[3] : ARNY[1]) : A.uj || kid ? (r < .42 ? BOR[1] : BOR[2]) : r < .34 ? BOR[1] : r < .82 ? BOR[2] : BOR[3]; });
  const Z = A.h, lib = walk ? Math.sin(4 * PI * p) * .6 : 0, haj = (Q, col, cs) => folt(fj(Q), col, cs), fh = A.haj;
  // rövid haj: a közös alap; a többi erre épül
  const alap = [[4.3, 9.2], [3.6, 12], [.4, 13.3], [-3.6, 12.2], [-5.5, 8.6], [-5.2, 5], [-3.8, 3.4], [-2.4, 4.6], [-2, 7.6], [-.4, 9.4], [2.2, 9.8]];
  const feny = () => A.uj && !A.rov && fh === 'derekig' ? haj([[1, 12.6], [3, 11.6], [1.6, 10.8], [-1, 11.4]], Z[3], Z) : haj([[.6, 12.8], [3.2, 11.4], [1.6, 10.2], [-1.6, 10.6], [-2.8, 11.8]], Z[3], Z);
  if (fh === 'bob') { haj([[4.4, 9.4], [3.4, 12.2], [0, 13.4], [-4, 12.2], [-6, 8.4], [-6.4, 3.4], [-6 + lib * .4, -.6], [-3.8, -2], [-2.2, -.4], [-2, 4], [-1.2, 8], [2, 10]], Z[2]); haj([[-3.4, 12], [-6.2, 8], [-6.6, 3], [-6, -1], [-4.4, -1.4], [-4.6, 5]], Z[1], Z); feny(); }
  if (fh === 'oldalcopf') {      // hátrafogott haj, oldalra csúszott hajgumi, hosszú copf a háta közepéig; frufru nincs (Virág, 2026-12-29)
    const w = h => walk ? Math.sin(4 * PI * (p - .06 - h * .2)) * 1.3 * h : 0;
    haj([[-4.4, 11.4], [-7, 11.6], [-8.8, 8.8], [-9.2 + w(.2), 3], [-9.6 + w(.5), -4], [-9.4 + w(.8), -11], [-8 + w(1), -16.4], [-6.4 + w(1), -13], [-5.4 + w(.6), -6], [-5, 1], [-4.2, 6]], Z[2]);
    haj([[-7, 11.2], [-8.8, 8.6], [-9.2 + w(.2), 3], [-9.6 + w(.5), -4], [-9.4 + w(.8), -11], [-8.2 + w(1), -15.6], [-7.8 + w(.6), -7], [-7.4, 2]], Z[1], Z);
    haj([[4.3, 9.4], [3.4, 12.2], [.2, 13.4], [-3.6, 12.4], [-5.6, 8.8], [-5.2, 5], [-3.8, 3], [-2.4, 4.4], [-1.8, 7.8], [.2, 9.8], [2.6, 10.4]], Z[2]); haj([[-3.4, 12], [-5.6, 8.6], [-5.2, 4.8], [-3.8, 3.2], [-4, 8]], Z[1], Z); feny();
    haj([[-4.6, 12], [-6.6, 12], [-6.8, 9.4], [-4.8, 9.2]], 'c85690');
  }
  if (fh === 'francia') {      // vállig érő, laza, frufruval (Ute, Virág, 2026-12-27)
    haj([[4.9, 9], [4.2, 12.2], [.6, 13.8], [-3.8, 12.6], [-6.4, 8.8], [-7.2, 3.6], [-7.4 + lib * .4, -1.4], [-6.4 + lib * .7, -4.6], [-4.6 + lib * .6, -3.6], [-3, -4.4], [-1.8, -1.6], [-1.6, 3], [-1, 7.2], [1.6, 8.6]], Z[2]);
    haj([[-3.6, 12.2], [-6.5, 8], [-7.3, 2.6], [-7.2 + lib * .4, -2], [-6 + lib * .6, -4], [-5, -1.6], [-4.8, 5]], Z[1], Z);
    haj([[1, 12.6], [4.6, 11.4], [5.6, 8.8], [5, 7.2], [3.6, 8], [2.4, 7], [.4, 7.4], [-.8, 9.6]], Z[2]); haj([[2.6, 12], [4.8, 10.8], [5.2, 9.2], [3.6, 9.6]], Z[3], Z); feny();
  }
  if (fh === 'hossz') { haj([[4.4, 9.4], [3.4, 12.4], [0, 13.6], [-4, 12.4], [-6.2, 8], [-7, 1], [-7.6 + lib * .6, -8], [-6.4 + lib, -13.4], [-4 + lib, -11], [-2.6, -5], [-2.2, 2], [-1.2, 8], [2, 10]], Z[2]); haj([[-3.4, 12], [-6.4, 7], [-7.2, -1], [-7.4 + lib, -10], [-6 + lib, -12.6], [-5.2, -4], [-4.8, 5]], Z[1], Z); haj([[-3.6, 3], [-3, 0], [-3.4, -6], [-4.2 + lib, -9], [-4.4, -2]], Z[3], Z); feny(); }
  // Bluem haja: a derekáig ér, a hátán fekszik, a vége lépésenként egy kicsit leng
  if (A.pattanas && A.kozel) for (const [x, y] of [[2.8, 3], [.4, 1.8], [1.4, 5.4]]) { const [X, Y] = fj([[x, y]])[0]; put(Math.round(X), Math.round(Y), 'bc5a48'); }
  // a haj a koponyát követi, a tarkónál behúzódik, a vállnál megvastagszik; a vége egy ütemmel késik (Virág, 2026-12-28: a háta közepéig)
  const hv = (h, a = 1) => walk ? (Math.sin(4 * PI * (p - .06 - h * .2)) * 1.3 - .5) * h * a : (F === 17 || F === 25 ? -.3 * h : 0);
  if (fh === 'derekig' && A.uj) {
    haj([[4.3, 9.4], [3.2, 12.3], [.2, 13.5], [-3.6, 12.6], [-6, 9], [-6.3, 5], [-6, 1.6], [-7.2 + hv(.2), -3], [-8.7 + hv(.5), -9], [-9 + hv(.8), -14], [-7.6 + hv(1), -18.4], [-6.2 + hv(1), -16.6], [-4.6 + hv(1.1), -17.6], [-3.4 + hv(.7), -12], [-2.4 + hv(.3), -6], [-1.9, 0], [-2.2, 4], [-1.4, 8], [2, 10]], Z[2]);
    haj([[-3.4, 12.2], [-6, 8.6], [-6.2, 3], [-6.2, .4], [-7.8 + hv(.3), -5], [-9 + hv(.8), -13], [-7.8 + hv(1), -18], [-6.8 + hv(1), -13], [-5.8 + hv(.4), -6], [-4.4, 1], [-4.6, 7]], Z[1], Z);
    feny();
  } else if (fh === 'derekig') { const l = lib * 1.3; haj([[4.4, 9.4], [3.4, 12.4], [0, 13.6], [-4, 12.4], [-6.4, 8], [-7.4, 1], [-8.6, -8], [-9 + lib, -16], [-8 + l, -22.5], [-6.4 + l, -20.5], [-4.8 + l, -22], [-3.6 + lib, -14], [-2.8, -5], [-2.2, 2], [-1.2, 8], [2, 10]], Z[2]); haj([[-3.4, 12], [-6.6, 7], [-7.6, -1], [-9 + lib * .5, -11], [-8.4 + l, -21], [-7 + l, -20], [-6.4, -8], [-5, 5]], Z[1], Z); haj([[-3.6, 3], [-3, 0], [-3.6, -8], [-4.6 + lib, -17], [-5 + lib, -10], [-4.4, -2]], Z[3], Z); feny(); }
  if (A.frufru > 1) {      // 2013 óta mindig van frufruja, és mindig másképp áll rosszul (Virág, 2026-12-28)
    const F = { 2: [[[.6, 12.8], [4, 12], [5.8, 10.4], [6, 8], [5.2, 6.4], [4.6, 8.8], [3.6, 9.6], [2.2, 8], [.6, 8.8]], [[1.2, 9.6], [2.6, 8.8], [3, 5.4], [1.8, 4.6], [.6, 6.4]]],      // szétvált: az egyik fele előreáll, a másik a fülére csúszott
      3: [[[-.4, 13], [2.4, 12.8], [4.3, 11.4], [4.9, 9.4], [4.8, 7.2], [4, 7.8], [3.4, 6.6], [2.4, 7.8], [1.6, 6.2], [.6, 8.2]], [[1.6, 12.2], [3.8, 11.8], [5, 9.8], [3.4, 9.8]]],      // forgója van, fölcsapódik
      4: [[[.4, 12.8], [4.4, 11.8], [5.5, 10.6], [5.2, 9.2], [4.2, 9.9], [3.2, 8.9], [2.2, 9.8], [.8, 8.8]], [[2.2, 11.6], [4.4, 11], [4.8, 10.2], [3, 10.2]]],      // túl rövid, ferdén vágva
      5: [[[.8, 12.6], [4.4, 11.6], [5.4, 9], [5.4, 5], [4.6, 3.8], [4, 6.6], [3.2, 4.6], [2.4, 7], [1.4, 5.2], [.4, 8.6]], [[2.4, 11.2], [4.2, 10.4], [4.5, 8.4], [3.2, 9]]] }[A.frufru].map(q => q.map(([a, b]) => [Math.min(a, A.kar ? 3.9 : 4.3), b]));      // a homlokra simul, sosem áll el (Virág, 2026-12-29)
         // letapadt, tincsekben
    haj(F[0], Z[2]); haj(F[1], A.frufru === 2 ? Z[1] : Z[3], Z);
  } else if (A.frufru) { haj([[1.2, 12.6], [3.8, 11.4], [4.4, 9.2], [4.4, 6.6], [3.6, 6.8], [2.8, 6.2], [1.6, 6.8], [.2, 8.6]], Z[2]); haj([[2.2, 11.4], [3.8, 10.4], [4.1, 9], [3, 9.4]], Z[3], Z); }      // egyenesre vágott frufru
  // raszta: vastag, külön fonatok a fejtetőről a hátra, a végük lépésenként leng
  if (fh === 'raszta') { haj(A.kar ? [[4.5, 9.2], [3.8, 12.6], [.4, 14.2], [-4, 13.2], [-7, 9.4], [-7.6, 5.6], [-9.2, 2.4], [-9, -1.4], [-6, -2], [-2.6, 1], [-1.8, 8], [2, 10]] : [[4.5, 9.2], [3.8, 12.4], [.4, 13.9], [-3.8, 12.8], [-6.2, 9], [-6.8, 4], [-2.6, 3], [-1.8, 8], [2, 10]], Z[1]);
    for (const [x0, x1, h0, c] of [[-6.6, -10.4, -11, 2], [-4.6, -7, -15, 3], [-2.6, -3.6, -12, 2]]) for (const h of [h0 * (A.fon || 1)]) haj([[x0 - .9, 9], [x0 + .9, 9], [x1 + 1.1 + lib, h + 3], [x1 + .5 + lib * 1.3, h], [x1 - .8 + lib * 1.3, h], [x1 - 1.1 + lib, h + 3]], Z[c]);
    haj([[3.6, 11.6], [.6, 13.4], [-3, 12.4], [-4.6, 9.6], [-1.6, 10.8]], Z[2], Z); haj([[1.8, 12.4], [-.6, 12.8], [-2.4, 11.6], [.2, 11.4]], Z[3], Z); }
  if (fh === 'fiu') { haj(alap, Z[2]); haj([[-3.4, 12], [-5.6, 8.6], [-5.2, 4.8], [-3.8, 3.4], [-4, 8]], Z[1], Z); feny(); }
  if (fh === 'bozont') { haj([[4.8, 9], [4.6, 12.4], [1.6, 13.4], [.2, 14.4], [-2.6, 13.4], [-5.4, 12.4], [-6.6, 8.6], [-6.2, 4.6], [-4.4, 2.4], [-2.6, 4], [-2, 7], [-.2, 9], [2.6, 9.2]], Z[2]); haj([[-3.8, 12.6], [-6.4, 8.8], [-6, 4.4], [-4.4, 2.6], [-4.4, 8]], Z[1], Z); feny(); }
  if (fh === 'konty') { haj([[-5, 11.4], [-7.4, 11.8], [-9, 9.6], [-8, 7.2], [-5.4, 7.2]], Z[1]); haj([[-6, 11], [-7.6, 10.8], [-8, 9.4], [-6.4, 9]], Z[2], Z); haj(alap, Z[2]); haj([[-3.4, 12], [-5.6, 8.6], [-5.2, 4.8], [-3.8, 3.4], [-4, 8]], Z[1], Z); feny(); }
  if (fh === 'goendor') { haj([[4.6, 9], [4.8, 11.6], [2.4, 13.2], [-.6, 13.8], [-3.6, 13], [-6, 11.2], [-6.8, 8], [-6.2, 4.6], [-4.8, 2.6], [-2.6, 3.6], [-2, 6.6], [-.4, 9], [2.4, 9.4]], Z[1]); haj([[4.2, 10], [3, 12.4], [-.6, 13], [-2, 11.4], [.8, 10]], Z[2], Z); haj([[-3, 12], [-5.4, 10], [-4.6, 8], [-2.6, 9]], Z[2], Z); haj([[-3.4, 7], [-5.4, 6.4], [-4.6, 4], [-3, 5]], Z[2], Z); if (!kis) haj([[1.6, 12.6], [3.2, 11.6], [1.2, 11.2]], Z[3], Z); }
  if (fh === 'copf') { haj([[-4.6, 6.4], [-7.6, 6.8], [-9.4 + lib, 3.4], [-8.8 + lib * 1.4, -1.4], [-7 + lib * 1.4, -1.6], [-6.4 + lib, 2], [-4.4, 4]], Z[2]); haj([[-7.6, 6.4], [-9.4 + lib, 3.4], [-8.8 + lib * 1.4, -1.2], [-8, 2.6]], Z[1], Z); haj(alap, Z[2]); haj([[-3.4, 12], [-5.6, 8.6], [-5.2, 4.8], [-3.8, 3.4], [-4, 8]], Z[1], Z); feny(); haj([[-5.2, 7], [-7, 7.2], [-7.2, 5], [-5.2, 4.8]], PAL['kruha.2']); }
  if (D > .45) haj([[4.6, 8.6], [3.4, 11.6], [0, 12.6], [-3.8, 11.4], [-5, 8], [-4.4, 4], [-2, 4]], ARNY[1]);
  else if (fh === 'sapka' || fh === 'kalap') {
    haj([[-1.6, 9], [-4, 9.4], [-5.2, 7.4], [-5, 4.4], [-3.6, 3], [-2.4, 4.6]], Z[1]);
    const S = A.sap; haj([[-2, 9.6], [5, 9.4], [5, 7.8], [1, 8], [-2, 7.6]], BOR[0], BOR);           // a karima árnyéka
    if (fh === 'sapka') { haj([[5, 9.4], [4.6, 12.2], [1, 13.9], [-3.4, 13], [-5.6, 10.4], [-5.4, 8.6], [0, 9]], S[2]); haj([[-3, 12.8], [-5.6, 10.4], [-5.4, 8.6], [-3, 9]], S[1], S); haj([[1.4, 13.2], [3.8, 12.2], [2.6, 11], [0, 11.6]], S[3], S); haj([[2.6, 10], [6, 9.8], [8.2, 8.4], [7.6, 7.8], [4.4, 8.4], [2, 8.4]], S[0]); }
    else { haj([[4.6, 9.6], [4.4, 12.4], [2.4, 14], [.4, 13.4], [-2.4, 14], [-4.8, 12.4], [-5.2, 9.6], [0, 9]], S[2]); haj([[-2.6, 13.6], [-4.8, 12.4], [-5.2, 9.6], [-3, 9.6]], S[1], S); haj([[4.8, 10.8], [4.8, 9.6], [0, 9.4], [-5.2, 9.6], [-5.2, 10.8], [0, 10.6]], S[0], S); haj([[8.4, 9], [4, 9.8], [-4, 9.8], [-8, 8.8], [-7.2, 7.8], [0, 8.6], [7.4, 8]].map(([a, b]) => A.uj ? [a * .84, b] : [a, b]), S[1]); }
  }
  if (D > .04) {
    // szarv: a sapkából nő ki, hátrafelé ível
    // bikaszarv: oldalra indul, fölfelé kanyarodik, a hegye elvékonyodik; mindkettő a koponyából nő
    const G = Math.min(1, D * 1.05), iv = (Q, w) => O ? [sp(Q).slice(0, 25), Array.from({ length: 25 }, (_, i) => mix(w[Math.min(4, i / 6 | 0)], w[Math.min(4, (i / 6 | 0) + 1)], i / 6 % 1))] : [Q, w], sz = (x0, ki, l, vk) => tag(...iv(fj([[x0, 9.6], [x0 + ki * 5.5 * G, 10.6 + l * .12], [x0 + ki * 9 * G, 11.5 + l * .42], [x0 + ki * 9.4 * G, 12 + l * .75], [x0 + ki * 7 * G, 12 + l]]), [4.6 * vk, 4.2 * vk, 3.2 * vk, 2 * vk, .9].map(q => q * mix(.5, 1, G))), [ARNY[0], ARNY[1], ARNY[3]]);
    sz(-1.6, -1, 17 * G, 1); sz(2.4, .72, 15 * G, .86);
    folt(fj([[-3.8, 9.6], [0, 11.6], [3.6, 10.2], [4.7, 7], [5.1, 4.6], [4.5, 2], [2.4, .2], [-.4, .2], [-3.4, 3]]), (x, y, a, b) => x > b - 1.2 ? ARNY[3] : ARNY[1]);
    if (D > .3) { const e = (x, y) => { const [X, Y] = fj([[x, y]])[0]; put(X, Y, 'd8c07a'); if (D > .6) put(X + 1, Y, 'd8c07a'); if (O) for (let i = 0; i < 4; i++) { put(X + i - 1, Y, 'd8c07a'); if (i < 3 && D > .4) put(X + i, Y + 1, 'a87820'); } }; e(1, 6.6); e(3.6, 6.4); }
  }
  if (A.szakall && A.kar) haj([[-3, 5.6], [2, 4.6], [5, 4.6], [5.4, 1.6], [4.8, -2.4], [2.6, -4.6], [-.4, -3.2], [-3, 1]], Z[1]); if (A.szakall) { haj([[-2.4, 5.4], [-.6, 4.2], [2, 4.3], [4.9, 4.4], [5.4, 2.2], [4.8, -1.4], [2.4, -2.8], [-.6, -1.4], [-2.8, 2]], Z[1]); haj([[2.6, 3.2], [4.8, 3], [4.6, .2], [3, -1.4], [2, .4]], Z[2], Z); if (!A.uj) haj([[2.6, 3.3], [4.6, 3.3], [4.6, 2.7], [2.6, 2.7]], BOR[1], Z); }
  if (A.bajusz) haj([[2.4, 4.2], [4.9, 4.2], [4.9, 3.5], [2.4, 3.5]], BARNA[2], BOR);
  if (A.napszemuveg) {      // szár a fülig, lencse a szem előtt; az orr vonalán nem lóg túl
    const L = A.napszemuveg; vonal(...fj([[-.8, 7.4], [2.6, 7.6]]), L[0]); haj([[2, 8.2], [4.8, 8.2], [4.8, 6], [4, 5.2], [2.6, 5.4]], L[1]); haj([[2, 8.4], [4.8, 8.4], [4.8, 7.8], [2, 7.8]], L[0]); { const [x, y] = fj([[3.4, 7]])[0]; put(x, y, L[2]); }
  }
  if (A.fules) {      // nagy, fület elfedő fejhallgató: pánt a haj fölött, kagyló a fülön
    const L = A.fules; haj([[-3.2, 6], [-4.4, 10.6], [-2.6, 13.6], [.4, 14.6], [1.6, 14.2], [.6, 13.4], [-1.8, 12.4], [-3, 10], [-1.8, 6]], L[1]);
    haj([[-3.6, 8.6], [-.6, 9.2], [1.2, 7.4], [1.2, 4], [-.4, 2.2], [-3.2, 2.6], [-4.4, 4.6], [-4.4, 7.2]], (x, y, a, b) => x < a + 1.2 ? L[0] : x > b - 1.4 ? L[2] : L[1]);
  }
  arm(sw, 0, po);
  if (A.hosszu) [[-5.6, 1], [-3.9, 2], [-2.3, 1], [-.9, 3]].forEach(([x, c], i) => { const y = [-7.6, -9.4, -8.4, -5][i]; haj([[x - .9, 7], [x + .9, 7], [x + .7, y], [x - .5, y + .6]], Z[c]); });      // külön fonatok a háta közepéig
  if (A.keret) {      // járókeret: két ferde láb, fogó a tenyérben, keresztrúd
    const x = Math.round(kez[0]) + 1, y = Math.round(kez[1]) + 1;
    for (let i = -2; i < 5; i++) put(x + i, y, '3e3c40');
    for (let j = y + 1; j <= TALP; j++) { const t = (j - y) / (TALP - y); put(x - 2 - Math.round(t * 1.4), j, j === TALP ? '2a2a30' : '7c8094'); put(x + 4 + Math.round(t * 2), j, j === TALP ? '2a2a30' : 'b2b2bc'); }
    const q = Math.round(mix(y, TALP, .5)); for (let i = -2; i < 5; i++) put(x + i, q, '7c8094');
  }
  if (fh === 'derekig' && A.uj && A.kar) {
    const Q = [[-3.6, 9], [-6.4, 6.4], [-6.2, 2.6], [-7, -.6], [-7.6 + hv(.2), -4], [-9.8 + hv(.4), -7.6], [-9.2 + hv(.6), -11], [-11 + hv(.9), -15], [-10 + hv(1), -18.6], [-7.8 + hv(1), -17.6], [-6 + hv(1), -18.6], [-4.4 + hv(.8), -14.4], [-3.6 + hv(.6), -10], [-2.6 + hv(.3), -5.4], [-2.2, -1], [-1.4, 2.4], [-1.6, 6]];
    haj(Q.map(([a, b]) => [a + 1.3, b - 1]), A.kar[0], [k[2], k[3], ...A.kar]); haj(Q, (x, y, a, b) => x < a + 1.35 * s ? Z[1] : Z[2]);
    haj([[-4.4, -1.6], [-5.6, -5], [-6.6, -9], [-5.4, -9], [-4.4, -5]], Z[3], Z);
  } else if (fh === 'derekig') { const l = lib * 1.3; haj([[-5.4, 4], [-7.4, 1], [-9, -7], [-9.8 + lib, -14], [-8.8 + l, -19], [-7.4 + l, -17.4], [-6 + l, -18.6], [-5, -11], [-4.4, -3]], Z[1]); haj([[-5.2, 2], [-6.6, -5], [-7.2 + lib, -13], [-6.2 + l, -16], [-5.2, -9], [-4.6, -2]], Z[2], Z); }
  if (A.telefon && (F < 18 || F > 23)) { const [x, y] = P([A.uj ? 1.6 : 5.4, a0 + (A.uj ? 4 : 3)]); for (let j = -2; j < 3; j++) put(x, y + j, '161328'); put(x, y - 2, '7c8094'); }
  if (A.dem) {      // a széteső ujjhegyek magányos képpontjai nem maradhatnak a levegőben
    const mar = new Set(), reszek = []; for (const q of px.keys()) { if (mar.has(q)) continue; const r = [q]; mar.add(q); for (let i = 0; i < r.length; i++) { const [x, y] = r[i].split(',').map(Number); for (let a = -1; a < 2; a++) for (let b = -1; b < 2; b++) { const e = (x + a) + ',' + (y + b); if (px.has(e) && !mar.has(e)) { mar.add(e); r.push(e); } } } reszek.push(r); }
    reszek.sort((a, b) => b.length - a.length).slice(1).forEach(r => { if (r.length > 8 && !O) throw Error('levált rész'); r.forEach(q => px.delete(q)); });
  }
  if (kez) utolso = [Math.round(kez[0] - W / 2), Math.round(kez[1] + m.kez * s * .6 - TALP)];
  return Object.fromEntries(px);
}
// a nyaraló ágyának szélén ülve (scripts/nyaralo.gd)
for (const n of ['bluem_nyar', 'bluem_polo']) ALAK[n + '_ul'] = { ...ALAK[n + '_nagy'], ul: 1, ules: 18, comb: 12.5, gatya: ALAK[n + '_nagy'].k.slice(-3) };      // gyerekláb, alacsony ülés; ülve a ruha a combon térdig fekszik
// a padláson, a ferde tető alatt lehúzza a fejét, a szélénél már guggolva jár (scripts/haz.gd)
// a robogós fiú: olyasmi, mint Terrence, csak világosabb (Virág, 2026-12-28); és a haverja. Mindketten nyeregben ülnek.
ALAK.terianyu = { ...ALAK.neni, haj: 'goendor', h: ['8a5e2c', 'a8783c', 'd8ac5c', 'f4d68c'], k: ['6a2434', '923848', 'b85a62', 'd88880'], n: FARMER, c: R('osz', 0, 1, 2), v: 12.2, d: 11.6, c_: 13.4, alja: 28, gorny: 1.6, rogy: 0, lepes: .9, mag: .95, bo: .8, gomb: 0 };
ALAK.robogos_ul = { haj: 'raszta', hosszu: 1, fon: .48, h: ['3a2a20', '5a4028', '80603a', 'a88450'], k: ['16151c', '24222c', '34323e', '4c4a58'], rov: 1, n: FARMER, c: ['8e9c98', 'd2d7cc', 'fffbe6'], v: 12.2, d: 10, c_: 10.6, alja: 33, ul: 1, mag: 1.02 };
ALAK.haver_ul = { rov: 1, haj: 'sapka', h: BARNA, sap: R('osz', 0, 1, 2, 3), k: ['3a4a2c', '54663a', '76803e', '9a9c58'], n: ['2a2430', '3c3644', '504a58', '686070'], c: ['1c1a26', '34323e', '5a5060'], v: 12, d: 10.6, c_: 11.4, alja: 33, ul: 1 };
for (const n of ['bluem_ovis', 'bluem_kamasz', 'bluem_30', 'bluem_37', 'bluem_felnott', 'terrence']) {
  const kid = ALAK[n].kid, g = ALAK[n].gorny || 0;
  if (!kid) ALAK[n + '_g1'] = { ...ALAK[n], gugg: 8, gorny: g + 9 };
  ALAK[n + '_g2'] = { ...ALAK[n], maszik: 0, lenyul: !kid, gugg: kid ? 5 : n == 'bluem_kamasz' ? 13 : 18, gorny: g + (kid ? 6 : n == 'bluem_kamasz' ? 14 : 17) };
}
const FULES = [['6e6a62', 'b8b2a4', 'ece6d6'], ['162658', '264692', '4a7cd8'], ['5a1a3a', 'a8386e', 'e07aa8'], ['8a5a18', 'd09a34', 'f6d06a'], ['3a2a66', '6a4ea8', 'a88ad8']];      // Bluem fejhallgatói
FULES.forEach((f, i) => { ALAK['bluem_f' + i] = { ...ALAK.bluem_felnott, frufru: 5, fules: f }; ALAK['bluem_f' + i + '_ul'] = { ...ALAK.bluem_felnott, frufru: 5, ul: 1, fules: f }; });
ALAK.ul_f = { ...ALAK.ul, fules: FULES[1] };      // az étkezőben, amíg a dal szól
// a kantin hátsó asztalai (tools/kantin_vendegek.py): öt ember, öt tartás. Mesél · hátradől és nevet · a tányérja fölé hajol · az állát támasztja · a telefonját nézi
const VT = (a, l) => ({ ...a, ul: 1, lep: .86, ules: 22, nh: 0, tart: l });
ALAK.vendeg_a_ul = VT({ ...ALAK.kollega, k: R('adzs', 0, 1, 2, 3), n: R('ut', 0, 0, 1, 2), mag: 1.03, v: 14 }, [{ gorny: 4, fejd: -.05, kp: [.5, 1.5], kf: [.6, 1.5] }, { gorny: 5, fejd: 0, kp: [.7, 2], kf: [.6, 1.5] }, { gorny: 5, fejd: -.08, kp: [.9, 1.7], kf: [.7, 1.9] }]);
ALAK.vendeg_b_ul = VT({ ...ALAK.anyu, haj: 'hossz', k: R('bkabat', 1, 2, 3, 3), n: R('am', 0, 0, 1, 2), mag: .96, v: 11, d: 10 }, [{ gorny: -3, fejd: 0, kp: [.15, 1.75], kf: [.3, 1.6] }, { gorny: -4, fejd: -.22, kp: [.1, 1.8], kf: [.3, 1.6] }, { gorny: -2, fejd: .1, kp: [.2, 1.7], kf: [.3, 1.6] }]);
ALAK.vendeg_c_ul = VT({ ...ALAK.apu_nyar, rov: 0, h: ['1c141c', '2e1f2c', '45303e', '5a4050'], k: ['5a4e50', '6f5e60', '9a8279', 'b09a8e'], n: R('ut', 0, 1, 2, 2), v: 15.4, d: 14.6, has: 2.6, mag: .97 }, [{ gorny: 7, fejd: .3, kp: [.5, 1.6], kf: [.6, 1.5] }, { gorny: 7, fejd: .25, kp: [.6, 2.1], kf: [.6, 1.5] }, { gorny: 8, fejd: .2, kp: [.7, 2.6], kf: [.6, 1.5] }]);
ALAK.vendeg_d_ul = VT({ ...ALAK.anyu, haj: 'konty', h: BARNA, k: ['5a4e50', '6f5e60', '9a8279', 'b09a8e'], n: R('ut', 0, 1, 2, 2), mag: .93, v: 11.4 }, [{ gorny: 5, fejd: .12, kp: [.85, 2.75], kf: [.7, 1.6] }, { gorny: 5, fejd: .2, kp: [.85, 2.75], kf: [.7, 1.6] }, { gorny: 5, fejd: .12, kp: [.85, 2.75], kf: [.8, 1.3] }]);
ALAK.vendeg_e_ul = VT({ ...ALAK.anyu, haj: 'bob', h: ['141014', '26201e', '3c3230', '544642'], k: R('am', 1, 2, 3, 3), n: R('am', 0, 0, 1, 2), mag: .98, v: 11 }, [{ gorny: 2, fejd: .38, kp: [.3, 2], kf: [.35, 1.9] }, { gorny: 2, fejd: .34, kp: [.3, 2.06], kf: [.35, 1.9] }, { gorny: 1, fejd: -.05, kp: [.3, 1.8], kf: [.35, 1.7] }]);
// a többi felnőtt is a tömegesebb, enyhén háromnegyedes testet kapja (Virág, 2026-12-29); a férfiaké szögletesebb
for (const n in ALAK) { const a = ALAK[n]; if (a.kid) { a.v *= 1.12; a.t = (a.t || 1) * 1.07; } if (a.uj || a.kid || a.dem || a.orias) continue; a.uj = 1; if (!/^(anyu|ovono|vevo_b|neni|elado|nagyi|vendeg_[bde]|ute|flida_(nola|voros|penz)|vezeto|szomszed_a|berlini_neni|terianyu)/.test(n)) a.ferfi = 1; a.v *= a.ferfi ? 1.14 : 1.2; a.d *= 1.06; a.t = (a.t || 1) * 1.05; a.lepes = (a.lepes || 1) * .92; }
for (const n in ALAK) { const a = ALAK[n]; a.all = !(a.orias || a.ul || a.dem || a.keret || a.gugg || a.maszik || n === 'anyu_nagy') ? 1 : 0; }
ALAK.ul_f = { ...ALAK.ul, frufru: 5, fules: FULES[1] };      // a kantinban, fülessel
for (const n in ALAK) if (!ALAK[n].frufru && /^(ul$|bluem_(felnott|samli|int|visz))/.test(n)) ALAK[n].frufru = 3;      // a mai Bluem
// Kinek hogyan áll a teste, amikor nem történik vele semmi (Virág, 2026-12-29: „a személyiségnélküliség rajzi hiba”). [nyugalom, átmenet, ritka mozdulat]
// a mai Bluem: egyik keze zsebben, a másikkal fogja a könyökét, a feje előrebillen, mint aki már másra gondol; néha a frufruját igazítja
const ALL = {
  bluem: [{ kp: [-.52, .62], kf: [-.5, .5], fejd: .1, laza: 1 }, { kp: [-.2, 1.7], kf: [-.5, .5], fejd: .13, laza: 1 }, { kp: [.34, 2.86], kf: [-.5, .5], fejd: .2, laza: 1 }],
  kamasz: [{ kp: [-.46, 1.66], kf: [-.66, 1.1], fejd: .2, gorny: 2.4, laza: 1 }, { kp: [-.46, 1.5], kf: [-.66, 1.1], fejd: .12, gorny: 1.8, laza: 1 }, { kp: [-.42, 1.2], kf: [-.66, 1.1], fejd: -.04, gorny: 1, laza: 1 }],
  gyerek: [{ kp: [-.3, -.62], kf: [-.3, -.3], fejd: -.06 }, { kp: [-.2, -.2], kf: [-.2, .2], fejd: 0 }, { kp: [-.2, 1], kf: [-.2, 1], fejd: .1 }],
  terrence: [{ kp: [-.42, .5], kf: [-.14, .2], fejd: .06, gorny: 1.6, laza: 1 }, { kp: [-.3, 1.2], kf: [-.14, .2], fejd: .02, gorny: 1.2, laza: 1 }, { kp: [.1, 2.7], kf: [-.14, .2], fejd: -.02, gorny: .6, laza: 1 }],
  anyu: [{ kp: [-.72, .78], kf: [-.3, .2], fejd: 0 }, { kp: [-.6, 1], kf: [-.3, .2], fejd: .02 }, { kp: [-.4, 1.5], kf: [-.3, .2], fejd: -.04 }],
  apu: [{ kp: [-.44, -.1], kf: [-.3, -.1], fejd: .02 }, { kp: [-.42, -.05], kf: [-.3, -.1], fejd: .04 }, { kp: [-.46, -.16], kf: [-.3, -.1], fejd: .16, gorny: 1.8 }],
  nagyi: [{ kp: [-.3, 1.1], kf: [-.5, .86], fejd: .12 }, { kp: [-.3, 1.2], kf: [-.5, .86], fejd: .08 }, { kp: [-.2, 1.5], kf: [-.5, .86], fejd: 0 }],
};
for (const n in ALAK) { const a = ALAK[n]; if (!a.all || a.tart || a.telefon || a.visz || a.csupa || a.keret) continue;
  const t = ALL[/^bluem_(kamasz|tini|top)/.test(n) ? 'kamasz' : /^bluem/.test(n) && a.kid ? 'gyerek' : /^bluem_(samli|int)/.test(n) ? 0 : /^bluem/.test(n) ? 'bluem' : /^terrence/.test(n) ? 'terrence' : /^anyu/.test(n) ? 'anyu' : /^apu/.test(n) ? 'apu' : /^(nagyi|neni)/.test(n) ? 'nagyi' : 0];
  if (t) a.tart = { 16: t[0], 17: { ...t[0], fejd: t[0].fejd + .03 }, 24: t[1], 25: t[2], 26: { ...t[2], fejd: t[2].fejd + .04 } }; }
// a tévé előtt sem egyforma sor: anyu előrehajol, apu hátradől, papa besüpped, nagyi a kezére néz (Virág, 2026-12-29)
const ULT = { anyu: [4, .1, [.05, 1.35], [-.06, 1.2]], apu: [-5, -.06, [-.62, .7], [-.1, .9]], papa: [8, .24, [0, .9], [-.1, .9]], nagyi: [2.5, .3, [-.3, 1.75], [-.2, 1.5]], bluem: [4.5, .16, [.06, 1.35], [.2, 1.3]], kamasz: [7, .28, [.4, 2.75], [.1, 1.3]], kicsi: [-1, -.12, [.12, 1.2], [.3, 1.3]] };
for (const n in ALAK) { const a = ALAK[n]; if (!/_ul$/.test(n) || a.tart || a.dem || /^(robogos|haver)/.test(n)) continue;
  const u = ULT[/^bluem_ovis/.test(n) ? 'kicsi' : /^bluem_kamasz/.test(n) ? 'kamasz' : (n.match(/^(anyu|apu|papa|nagyi|bluem)/) || [])[1]]; if (!u) continue;
  const g = /oreg|lev/.test(n) ? 3 : 0; a.tart = [0, 1, 2].map(i => ({ gorny: u[0] + g, fejd: u[1] * (i ? .3 : 1), kf: u[3], ...(i ? {} : { kp: u[2] }) })); }
// Színes árnyékok (Virág, 2026-12-29): az árnyék színt vált (a zöldé kékeszöld, a pirosé bordó, a kéké ultramarin), nem csak sötétedik;
// a közelebbi kar egy árnyalattal világosabb a törzsnél (kar). A fő alakok színsora kézzel van megadva, a többié a saját színéből jön.
const HSL = c => { const [r, g, b] = [0, 2, 4].map(i => parseInt(c.slice(i, i + 2), 16) / 255), M = Math.max(r, g, b), m = Math.min(r, g, b), d = M - m, l = (M + m) / 2; return [d ? (M === r ? (g - b) / d + (g < b ? 6 : 0) : M === g ? (b - r) / d + 2 : (r - g) / d + 4) * 60 : 250, d ? d / (1 - Math.abs(2 * l - 1)) : 0, l]; };
const HEX = (h, s1, l) => { const f = n => { const k = (n + h / 30) % 12, a = s1 * Math.min(l, 1 - l); return Math.round(255 * cl(l - a * Math.max(-1, Math.min(k - 3, 9 - k, 1)), 0, 1)).toString(16).padStart(2, '0'); }; return f(0) + f(8) + f(4); };
const tolt = (c, cel, t, ds = 0, dl = 0) => { let [h, s1, l] = HSL(c); if (s1 < .06) { h = cel === 250 ? 248 : h; ds += cel === 250 ? .05 : 0; } else { const e = ((cel - h + 540) % 360) - 180; h += e * ((h > 22 && h < 70) || s1 < .16 ? t * .35 : t); } return HEX((h + 360) % 360, cl(s1 + ds, 0, 1), cl(l + dl, 0, 1)); };
const sorra = k => [tolt(k[0], 250, .3, .04), tolt(k[1], 250, .2, .03), tolt(k[2], 250, 0, .03, .01), tolt(k[3], 55, .1, .02)];
const FP = ['27254a', '36426a', '4a6088', '7088a8'];
const KEZI = new Map([
  [R('okabat', 1, 2, 3, 4), [['28403e', '3e5a48', '66754c', '8a9458'], ['4a6248', '7a8652', '7a8652']]],
  [R('kruha', 0, 1, 2, 3), [['5c1a42', '94264e', 'c83446', 'de5852'], ['a62a4a', 'd84a4e', 'd84a4e']]],
  [ALAK.terrence.k, [['14122a', '1f1c3a', '34314a', '4e465e'], ['29263f', '454058', '454058']]],
  [R('lsky', 0, 1, 2, 3), [['1e2a5c', '2a4a82', '4a7aa0', '6c9eaa'], ['38648c', '6496ae', '6496ae']]],
].map(([a, b]) => [a.join(), b]));
const HAJ = new Map([[VOROS, ['3e1428', '6a1e28', '963424', 'b64e2c']], [SZOKE, ['7a5650', 'a8885a', 'd4b87c', 'eedca4']], [SZURKE, ['6e6a8c', '9a98b2', 'cccad6', 'f2eee8']], [ALAK.terrence.h, ['241a22', '38292a', '523f30', '6e563c']]].map(([a, b]) => [a.join(), b]));
for (const n in ALAK) {
  const a = ALAK[n]; if (a.dem || a.orias) continue;
  const mk = KEZI.get(a.k.join());
  if (a.k[0] !== SOT) { const o = a.k; a.k = mk ? mk[0] : sorra(o); a.kar = mk ? mk[1] : (q => [tolt(o[1], 250, .1, .02, .02), q, q])(tolt(o[2], 55, .04, .01, HSL(o[2])[2] > .8 ? .02 : .04)); }
  if (a.n[0] !== SOT) a.n = a.n.join() === FARMER.join() ? FP : sorra(a.n);
  a.h = HAJ.get(a.h.join()) || [tolt(a.h[0], 250, .12, .02), tolt(a.h[1], 250, .08, .02), a.h[2], a.h[3]];
  if (a.sap) a.sap = sorra(a.sap);
  if (/^terrence/.test(n)) { a.v = 17.2; a.d = 14.2; }
  if (/^bluem_(ovis|nagy)/.test(n)) { a.v = 10.5; a.d = 10.2; }
  if (/^(ul|ul_f|bluem_.*)$/.test(n) && a.haj === 'derekig' && !a.csupa && !/^bluem_(kamasz|24(_ul)?$)/.test(n)) { a.galler = a.zseb = 1; a.bo = Math.max(a.bo || 0, 1.5); }      // kabátos Bluem: gallér, zseb, szegély
  if (/^nagyi_nyar/.test(n)) { a.hosz = 1.3; a.bo = 1.7; }
}
const ki = {}; for (const n in ALAK) if (!CSAK.length || CSAK.includes(n)) {
  const a = ALAK[n], db = a.orias ? 150 : a.ul ? 3 : n === 'bluem_ovis' ? 34 : n === 'anyu_nagy' || a.dem ? 28 : a.all ? 27 : 24; BOR = a.bor || FEHERBOR;
  ki[n] = Array.from({ length: db }, (_, F) => { const q = kep(a, a.orias ? F / 3 : F); if (process.env.KEZ && a.visz) console.log(F, utolso); return q; });      // az óriás háromszor annyi képkockából: 0-47 séta, 48-149 összehúzódik
  if (!a.orias && !a.ul && !a.dem) for (const r of KOZTES) { NYUL = r; ki[n].push(kep(a, 18)); NYUL = null; }
}
require('fs').writeFileSync(process.argv[2], JSON.stringify(ki));
