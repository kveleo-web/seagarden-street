shader_type canvas_item;
// Egy réteg két irányba (Virág, 2026-12-27). feny: ahol a nyugatiak vannak, melegebb, élénkebb, világosabb; elmennek: kissé szürke (feny < 0).
// melyseg: a koromsötét fokozat: hideg, fojtott színek, szellemkép, és néha egy háromszög, amelyben a kép fejjel lefelé áll. A feliratok fölötte vannak.
uniform sampler2D kep : hint_screen_texture, filter_nearest, repeat_disable;
uniform float feny = 0.0;
uniform float melyseg = 0.0;
uniform float ido = 0.0;
uniform float szuk = 0.0;      // ahányszor visszajön, annyival szűkebb
uniform vec3 res = vec3(240.0, 120.0, 0.0);      // a háromszög közepe és mérete
const vec2 M = vec2(480.0, 270.0);
const float B4[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
void fragment() {
	vec2 p = floor(SCREEN_UV * M);
	float b = (B4[(int(p.y) & 3) * 4 + (int(p.x) & 3)] + 0.5) / 16.0;
	vec2 q = p;
	float bent = 0.0, el = 0.0;
	if (res.z > 1.0) {
		vec2 d = p - res.xy;
		float h = max(d.y, max(-d.y * 0.5 + d.x * 0.866, -d.y * 0.5 - d.x * 0.866));
		bent = step(h, res.z * 0.5);
		el = step(abs(h - res.z * 0.5), 1.0);
		if (bent > 0.5) q.y = clamp(2.0 * res.y - p.y, 0.0, 269.0);
	}
	vec3 c = texture(kep, (q + 0.5) / M).rgb;
	if (melyseg > 0.0) {
		vec3 m = texture(kep, (vec2(clamp(q.x + floor(3.0 + 2.0 * sin(ido * 0.7)), 0.0, 479.0), q.y) + 0.5) / M).rgb;
		c = mix(c, max(c, m * vec3(0.35, 0.8, 0.85)), 0.4 * melyseg);
		float l = dot(c, vec3(0.3, 0.55, 0.15));
		c = mix(c, mix(vec3(l), c, 0.62) * vec3(0.8, 0.86, 0.98) * 0.84, melyseg);
		float sz = length((p - vec2(240.0, 130.0)) / vec2(270.0, 165.0));
		c *= 1.0 - melyseg * 0.45 * step(b, smoothstep(0.62, 1.25, sz + 0.05 * sin(ido * 0.9)));
		if (bent > 0.5) c = c.brg * 0.9 + vec3(0.03, 0.0, 0.05);
		c = mix(c, vec3(0.55, 0.95, 0.9), el * 0.55);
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
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
