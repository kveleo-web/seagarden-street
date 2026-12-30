shader_type canvas_item;
// Tévékép: egy kocka a műsorlapról, hóesés és szellemkép az antenna állása szerint.
uniform sampler2D lap : filter_nearest;
uniform sampler2D lap2 : filter_nearest;
uniform float n = 1.0;      // közelről a kétszeres lapból
uniform float kep = 0.0;
uniform float zaj = 0.0;
uniform float be = 1.0;
uniform float ido = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 mind(float x, float y) {
	if (n > 1.5) return texture(lap2, vec2((clamp(x, 0.0, 43.5) + 0.25 + floor(kep + 0.5) * 44.0) / 2112.0, (y + 0.25) / 33.0)).rgb;
	 return texture(lap, vec2((clamp(x, 0.0, 43.0) + 0.5 + floor(kep + 0.5) * 44.0) / 2112.0, (y + 0.5) / 33.0)).rgb; }
void fragment() {
	vec2 p = floor(UV * vec2(44.0, 33.0) * n) / n;
	float t = floor(ido * 16.0);
	float el = floor((h(vec2(p.y, t)) - 0.5) * zaj * 9.0);
	vec3 c = mix(mind(p.x + el, p.y), mind(p.x - 4.0, p.y), 0.35 * min(1.0, zaj * 2.0));
	float g = h(p + vec2(t * 7.0, t * 3.0));
	c = mix(c, vec3(0.16, 0.17, 0.2) + vec3(0.62, 0.63, 0.66) * floor(g * 4.0) / 3.0, step(h(p.yx + t), zaj * zaj * 1.02));
	c *= mod(p.y * n, 2.0) < 1.0 ? 1.0 : 0.93;
	vec2 s = abs(p - vec2(21.5, 16.0));
	if (s.x > 21.0 && s.y > 15.0) c *= 0.4;
	COLOR = vec4(mix(vec3(0.13, 0.13, 0.17), c, be), 1.0);
}
