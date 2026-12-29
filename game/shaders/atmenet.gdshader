shader_type canvas_item;
// Két jelenet közti átmenet (Virág, 2026-12-29: „álomszerű és nosztalgikus”). Bluem rövidlátó: a jelenet úgy tűnik el, ahogy ő látná szemüveg nélkül.
// A szélek felől elúszik és ellágyul, a végén csak a saját színe marad sötéten; az új a körül élesedik ki, ahol Bluem áll. Az erőt a COLOR.a adja (0–1).
uniform sampler2D kep : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform vec2 kozep = vec2(240.0, 150.0);
uniform vec3 arnyalat : source_color = vec3(1.0);      // gyerekkor: meleg, jelen: hűvös
uniform float ido = 0.0;
varying float ero;
void vertex() { ero = COLOR.a; }
void fragment() {
	if (ero >= 0.999) {
		COLOR = vec4(0.03, 0.03, 0.05, 1.0);
	} else {
		vec2 p = SCREEN_UV * vec2(480.0, 270.0);
		float t = length((p - kozep) / vec2(330.0, 230.0));
		float k = smoothstep(0.0, 1.0, ero * 1.8 - 0.8 + 0.8 * clamp(t, 0.0, 1.0));
		vec2 hull = vec2(sin(p.y * 0.021 + ido * 0.9) + sin(p.x * 0.013 - ido * 0.6), sin(p.x * 0.017 + ido * 0.7)) * 5.0 * k;
		vec2 uv = clamp(SCREEN_UV + hull / vec2(480.0, 270.0), vec2(0.002), vec2(0.998));
		vec2 f = 7.0 * k / vec2(480.0, 270.0);
		vec3 c = vec3(0.0);
		for (int i = 0; i < 12; i++) {      // lágy folt, rács nélkül
			float r = sqrt((float(i) + 0.5) / 12.0), w = float(i) * 2.4;
			c += textureLod(kep, clamp(uv + vec2(cos(w), sin(w)) * r * f, vec2(0.002), vec2(0.998)), 3.2 * k).rgb;
		}
		c = c / 12.0 * mix(vec3(1.0), arnyalat, k);
		float sotet = smoothstep(0.45, 1.0, ero);
		COLOR = vec4(mix(c, vec3(0.03, 0.03, 0.05), sotet), smoothstep(0.0, 0.12, k + sotet));
	}
}
