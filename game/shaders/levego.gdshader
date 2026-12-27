shader_type canvas_item;
// Egy réteg két irányba (Virág, 2026-12-27). feny: ahol a nyugatiak vannak, melegebb, élénkebb, világosabb; elmennek: kissé szürke (feny < 0).
// melyseg: a koromsötét fokozat: kúszó sötét, szellemkép, és néha neonköd szivárog be valahonnan (Virág, 2026-12-27: saját jelenség, forma nélkül):
// ahol átúszik, ott a tárgyak színe kialszik, csak a fények maradnak meg. A feliratok fölötte vannak.
uniform sampler2D kep : hint_screen_texture, filter_nearest, repeat_disable;
uniform float feny = 0.0;
uniform float melyseg = 0.0;
uniform float ido = 0.0;
uniform float crt = 0.0;       // az emlékek csíkozása
uniform float rebb = 0.0;      // egy-egy rebbenés
uniform float szuk = 0.0;      // ahányszor visszajön, annyival szűkebb
uniform vec3 bluem = vec3(240.0, 150.0, 170.0);      // hol van a képen, és mekkora körben marad meg a szín
uniform vec3 res = vec3(240.0, 120.0, 0.0);      // honnan szivárog, és mennyire (0–1)
uniform vec3 neon : source_color = vec3(0.62, 0.3, 1.0);
const vec2 M = vec2(480.0, 270.0);
const float B4[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
float v(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 9173.7); }
float felho(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(v(i), v(i + vec2(1, 0)), f.x), mix(v(i + vec2(0, 1)), v(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = floor(SCREEN_UV * M);
	float b = (B4[(int(p.y) & 3) * 4 + (int(p.x) & 3)] + 0.5) / 16.0;
	vec2 q = p;
	float kod = 0.0;
	if (res.z > 0.0) {      // hosszan elnyúló, hajladozó, pászmák; a szélük szemcsésen esik szét
		vec2 d = (p - res.xy) / vec2(230.0, 74.0);
		vec2 w = p / vec2(96.0, 30.0) + vec2(ido * 0.16, ido * 0.05);
		w += 1.6 * vec2(felho(p / vec2(120.0, 52.0) - ido * 0.09), felho(p / vec2(70.0, 40.0) + ido * 0.11));
		float n = felho(w) * 0.62 + felho(w * 2.3 + 7.0) * 0.38;
		kod = smoothstep(0.0, 0.62, n * 1.4 - 0.12 - dot(d, d) * 0.5 + (res.z - 1.0) * 1.1);
		q.x += floor(kod * 2.0 * sin(ido * 1.3 + p.y * 0.06) + 0.5);
	}
	vec3 c = texture(kep, (q + 0.5) / M).rgb;
	if (melyseg > 0.0) {
		vec3 m = texture(kep, (vec2(clamp(q.x + floor(3.0 + 2.0 * sin(ido * 0.7)), 0.0, 479.0), q.y) + 0.5) / M).rgb;
		c = mix(c, max(c, m * vec3(0.35, 0.8, 0.85)), 0.4 * melyseg);
		// A sötét nem egyformán ül rá a képre (Virág, 2026-12-27): a szélekről és a homályos részekből kúszik elő, hullámzó nyelvekben.
		// Ami világít, az maga körül visszatartja, és Bluem körül is megmarad a szín.
		float fenyes = 0.0;
		for (int i = 0; i < 14; i++) {
			float r = i < 5 ? 7.0 : i < 9 ? 17.0 : 32.0, w = float(i) * 2.4 + b;
			vec3 t = texture(kep, (clamp(p + vec2(cos(w), sin(w) * 0.8) * r, vec2(0.0), M - 1.0) + 0.5) / M).rgb;
			fenyes += smoothstep(0.62, 0.95, max(t.r, max(t.g, t.b))) * (r > 20.0 ? 0.6 : 1.0);
		}
		fenyes = min(1.0, fenyes / 5.0);
		vec2 g = (p - bluem.xy) / vec2(bluem.z, bluem.z * 0.8);
		float hull = felho(p / vec2(46.0, 34.0) + vec2(ido * 0.07, -ido * 0.05)) * 0.6 + felho(p / vec2(19.0, 15.0) - ido * 0.06) * 0.4;
		float szel = length((p - vec2(240.0, 140.0)) / vec2(290.0, 175.0));
		float s = smoothstep(0.35, 1.05, length(g) * 0.5 + szel * 0.55 + (hull - 0.5) * 0.7 - fenyes * 0.75);
		s = floor(s * 4.0 + b) / 4.0 * melyseg;      // ez a szemcsés szétesés maradjon (Virág, 2026-12-27)
		float l = dot(c, vec3(0.3, 0.55, 0.15));
		c = mix(c, (mix(vec3(l), c, 0.45) * vec3(0.5, 0.56, 0.78)) * 0.62, s);
		float fok = floor(kod * 4.0 + b) / 4.0;
		float l3 = dot(c, vec3(0.3, 0.55, 0.15));
		float marad = smoothstep(0.5, 0.72, max(c.r, max(c.g, c.b)));      // a lámpa, a képernyő, az ablak átlátszik rajta
		c = mix(c, vec3(l3 * 0.72) + neon * (0.2 + 0.5 * l3), fok * (1.0 - 0.8 * marad) * 0.82);
	}
	float sq = length((p - vec2(240.0, 130.0)) / vec2(270.0, 165.0));
	c *= 1.0 - 0.3 * szuk * step(b, smoothstep(0.7, 1.35, sq));
	float f = max(feny, 0.0);
	float l2 = dot(c, vec3(0.3, 0.55, 0.15));
	// Csak finoman (Virág, 2026-12-27: „pixelartnak kell maradnia”): ugyanaz a szín mindenhol ugyanazzá válik, a világos foltok
	// és a sötét vonalak a helyükön maradnak, semmi nem ég ki és nem olvad össze.
	float kozep = 4.0 * l2 * (1.0 - l2);
	c = mix(vec3(l2), c, 1.0 + (0.1 * f + 0.25 * min(feny, 0.0)) * kozep);
	c += vec3(0.03, 0.018, 0.0) * f * kozep;
	c *= 1.0 + 0.06 * min(feny, 0.0);
	if (crt > 0.0) {
		float gord = smoothstep(0.86, 1.0, sin(p.y * 0.0116 - ido * 0.5));      // lassan végiggördülő világosabb sáv
		c *= 1.0 - 0.055 * step(1.5, mod(p.y, 3.0)) + 0.03 * gord - 0.1 * rebb;
	}
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
