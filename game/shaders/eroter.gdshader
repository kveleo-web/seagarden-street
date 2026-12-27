shader_type canvas_item;
// Az erőtér a szörnyalakok körül: nagyon enyhe, egyszínű neonköd rezeg a kép fölött, és ritkán néhány sor egy-két képponttal elcsúszik.
// A feliratok fölötte vannak, azokhoz nem ér.
uniform sampler2D kep : hint_screen_texture, filter_nearest, repeat_disable;
uniform float ero = 0.0;
uniform float ido = 0.0;
uniform float csuszas = 0.0;                 // 0: semmi, 1: épp megcsúszik
uniform vec2 sav = vec2(90.0, 6.0);          // hol és hány soron
uniform vec3 szin : source_color = vec3(0.56, 0.38, 1.0);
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
	vec2 uv = SCREEN_UV;
	float el = 0.0;
	if (csuszas > 0.0 && p.y >= sav.x && p.y < sav.x + sav.y) el = csuszas;
	if (csuszas > 0.0 && p.y >= sav.x + 31.0 && p.y < sav.x + 33.0) el = -csuszas;
	vec3 c = texture(kep, uv + vec2(el / M.x, 0.0)).rgb;
	float k = felho(p / vec2(74.0, 30.0) + vec2(ido * 0.22, 0.0)) * 0.6 + felho(p / vec2(31.0, 13.0) - vec2(ido * 0.35, ido * 0.1)) * 0.4;
	k = smoothstep(0.42, 0.8, k) * (0.86 + 0.14 * sin(ido * 9.0 + p.y * 0.09));      // rezeg
	float b = (B4[(int(p.y) & 3) * 4 + (int(p.x) & 3)] + 0.5) / 16.0;
	float a = (0.032 + 0.072 * step(b, k)) * ero * (0.35 + 0.65 * k);
	COLOR = vec4(c + szin * a * (1.0 - c * 0.5), 1.0);
}
