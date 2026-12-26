shader_type canvas_item;
// Közös légkör: a fénytől távol pöttyösen sötétedik a kép, a talaj fölött lassú köd úszik, a fényben por száll.
// Egész pixeleken dolgozik; semmi nem villog.
uniform vec2 feny = vec2(240.0, 140.0);
uniform vec2 sugar = vec2(260.0, 170.0);
uniform float sotet = 0.5;                 // a szélek sötétsége
uniform vec4 szin : source_color = vec4(0.035, 0.035, 0.09, 1.0);
uniform vec2 kod = vec2(180.0, 215.0);     // a köd sávja, fentről lefelé
uniform float kod_ero = 0.0;
uniform vec4 kod_szin : source_color = vec4(0.62, 0.68, 0.82, 1.0);
uniform float por = 0.0;
uniform vec4 por_szin : source_color = vec4(1.0, 0.92, 0.76, 1.0);
uniform float bal = -999.0;                // ettől balra kialudtak a lámpák
varying vec2 hol;
const float B4[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float zaj(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { hol = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec2 p = floor(hol);
	ivec2 q = ivec2(p);
	float k = (B4[(q.y & 3) * 4 + (q.x & 3)] + 0.5) / 16.0;
	vec4 ki = vec4(0.0);
	float s = smoothstep(0.55, 1.35, length((p - feny) / sugar)) * sotet;
	s = max(s, (1.0 - smoothstep(bal - 50.0, bal, p.x)) * 0.8);
	if (s > k * 0.999) ki = vec4(szin.rgb, mix(0.13, 0.42, smoothstep(0.06, 0.42, s)));      // a ritka pötty halvány, hogy a figurán ne üssön át
	if (kod_ero > 0.0) {
		float m = smoothstep(kod.x, mix(kod.x, kod.y, 0.6), p.y) * (1.0 - smoothstep(kod.y, kod.y + 14.0, p.y));
		float n = zaj(vec2(p.x / 46.0 - TIME * 0.09, p.y / 9.0 + TIME * 0.03)) * 0.65 + zaj(vec2(p.x / 17.0 + TIME * 0.06, p.y / 5.0)) * 0.35;
		float e = m * smoothstep(0.32, 0.85, n) * kod_ero;
		if (e > k) ki = vec4(kod_szin.rgb, 0.3);
	}
	if (por > 0.0) {
		vec2 c = floor(p / 26.0);
		float t = TIME * (0.12 + 0.1 * h(c + 7.0)) + h(c) * 6.28;
		vec2 o = c * 26.0 + 13.0 + floor(vec2(sin(t) * 9.0, cos(t * 0.7) * 10.0));
		float a = por * smoothstep(1.0, 0.3, length((p - feny) / sugar)) * step(0.55, h(c + 3.0)) * (0.5 + 0.5 * sin(t * 2.3));
		if (p == o && a > 0.05) ki = vec4(por_szin.rgb, a);
	}
	COLOR = ki;
}
