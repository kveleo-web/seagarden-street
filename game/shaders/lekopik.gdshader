shader_type canvas_item;
// Lekopik: a kép szabálytalan foltokban, pöttyös széllel adja át a helyét annak, ami alatta van (színházteremből tornaterem, ora.gd).
uniform float k = 0.0;
const mat4 B = mat4(vec4(0., 8., 2., 10.), vec4(12., 4., 14., 6.), vec4(3., 11., 1., 9.), vec4(15., 7., 13., 5.));
float h(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }
float zaj(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	float b = (B[int(mod(p.x, 4.0))][int(mod(p.y, 4.0))] + 0.5) / 16.0;
	float n = zaj(p / vec2(46.0, 30.0)) * 0.65 + zaj(p / 13.0) * 0.35;      // nagy foltok, apró szélekkel
	COLOR.a *= step(k * 1.25 - 0.12 + (b - 0.5) * 0.14, n);
}
