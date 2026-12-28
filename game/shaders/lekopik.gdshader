shader_type canvas_item;
// Lekopik: a kép szabálytalan foltokban, puha széllel adja át a helyét annak, ami alatta van (színházteremből tornaterem, ora.gd).
uniform float k = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float zaj(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	float n = zaj(p / vec2(46.0, 30.0)) * 0.65 + zaj(p / 13.0) * 0.35;      // nagy foltok, apró szélekkel
	COLOR.a *= smoothstep(k * 1.3 - 0.2, k * 1.3 - 0.06, n);
}
