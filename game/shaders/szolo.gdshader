shader_type canvas_item;
// A szóló fénye (szolo.gd): alacsony lámpa balról, éles jobb széllel. Három szerep:
// 0: sötét réteg a termen, 1: figura (a fényben színes, a sötétben csak a szélén csillan), 2: árnyék a falon.
uniform int mit = 0;
uniform float ero = 0.0;      // 0: ég a teremvilágítás, 1: sötét van
uniform float lampa = 0.0;
uniform float suru = 0.6;
varying vec2 hely;
const mat4 B = mat4(vec4(0., 8., 2., 10.), vec4(12., 4., 14., 6.), vec4(3., 11., 1., 9.), vec4(15., 7., 13., 5.));
void vertex() { hely = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
float tav(vec2 p) {      // a fényfolt szélétől mért távolság, befelé pozitív
	if (p.y < 205.0) return min(min(336.0 - p.x, p.x - 57.0), (p.x - 57.0) * 0.56 + 6.0 - (167.0 - p.y));
	return min(min(336.0 + (p.y - 205.0) * 0.3 - p.x, p.x - 60.0), min(6.0 + (p.x - 57.0) * 0.3, 44.0) - (p.y - 205.0));
}
void fragment() {
	vec2 p = floor(hely);
	float b = (B[int(mod(p.x, 4.0))][int(mod(p.y, 4.0))] + 0.5) / 16.0;
	float d = tav(p);
	float fenyes = step(b, clamp(d / 9.0, 0.0, 1.0)) * lampa;
	if (mit == 0) {
		float mag = 1.0 - smoothstep(60.0, 300.0, p.x);      // a lámpához közel erősebb
		vec4 s = vec4(0.03, 0.025, 0.08, 0.86);
		vec4 f = vec4(1.0, 0.86, 0.56, 0.1 + 0.07 * step(b, clamp(mag * 3.0 - 1.0, 0.0, 1.0)));
		COLOR = mix(s, f, fenyes);
		COLOR.a *= ero;
	} else if (mit == 1) {
		vec4 c = texture(TEXTURE, UV);
		bool szel = c.a > 0.9 && c.a < 0.9985;
		vec3 s = c.rgb * vec3(0.17, 0.16, 0.27) + (szel ? vec3(0.27, 0.19, 0.17) * lampa : vec3(0.0));
		vec3 f = c.rgb * vec3(1.1, 1.03, 0.92) + (szel ? vec3(0.1, 0.08, 0.03) : vec3(0.0));
		COLOR = vec4(mix(c.rgb, mix(s, f, fenyes), ero), step(0.5, c.a));
	} else {
		float a = texture(TEXTURE, UV).a;
		COLOR = vec4(0.11, 0.06, 0.15, step(0.5, a) * step(b, suru) * 0.52);
	}
}
