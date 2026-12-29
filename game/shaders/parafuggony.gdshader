shader_type canvas_item;
// Esőpára két hely között (Virág, 2026-12-29: „ne legyen éles határvonal”). A közepén teljesen elfedi a két kép találkozását,
// kifelé hosszan, simán fogy el: előbb csak a szín közeledik, aztán a formák is elvesznek. Raszter nincs benne.
uniform vec2 meret = vec2(480.0, 270.0);
uniform vec3 fent : source_color;
uniform vec3 kozep : source_color;
uniform vec3 lent : source_color;
uniform float ero = 1.0;
uniform float mag = 0.12;      // a félszélesség ekkora részén teljes a takarás
uniform float ido = 0.0;
float zaj(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(12.9, 78.2)), dot(i + vec2(1, 0), vec2(12.9, 78.2)), dot(i + vec2(0, 1), vec2(12.9, 78.2)), dot(i + vec2(1, 1), vec2(12.9, 78.2)))) * 43758.5);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}
void fragment() {
	vec2 p = floor(UV * meret);
	float n = zaj(p * vec2(0.012, 0.03) + vec2(ido * 0.07, -ido * 0.03)) * 0.65 + zaj(p * vec2(0.03, 0.07) + vec2(-ido * 0.1, ido * 0.05)) * 0.35;
	float d = abs(p.x / meret.x - 0.5) * 2.0;
	float a = 1.0 - smoothstep(mag, 1.0, d + (n - 0.5) * 0.3 * smoothstep(mag * 0.7, mag * 2.2, d));
	float y = p.y / meret.y;
	vec3 c = y < 0.62 ? mix(fent, kozep, smoothstep(0.0, 0.62, y)) : mix(kozep, lent, smoothstep(0.62, 0.95, y));
	c *= 0.94 + 0.12 * n;
	COLOR = vec4(c, a * ero);
}
