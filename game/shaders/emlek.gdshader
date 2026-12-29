shader_type canvas_item;
// A jelenetek levegője (Virág, 2026-12-29: „váltakozóan álomszerű és nosztalgikus”). A rajz marad éles pixelart, csak a fénye és a széle változik.
// nosztalgia: egy régi nyári fotó melege: a sötétje meleg barnába hajlik, az egyik sarokból lassan be-bejön a fény.
// alom: néha hűvösebb lesz a kép széle. Nem hullámzik (Virág, 2026-12-29: „ez a hullámos izé”).
uniform sampler2D kep : hint_screen_texture, filter_nearest, repeat_disable;
// derenges: az általános álomszerűség (Virág, 2026-12-29: „sokkal dreamybb”): a világos dolgoknak puha udvara van, a sötétek lilás-kékbe emelkednek,
// és nagyon lassú fényfoltok úsznak át a képen. A rajz alatta éles marad, semmi nem mosódik el.
uniform sampler2D puha : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float derenges = 0.0;
uniform float nosztalgia = 0.0;
uniform float alom = 0.0;
uniform vec2 kozep = vec2(240.0, 150.0);
uniform float ido = 0.0;
void fragment() {
	vec2 p = SCREEN_UV * vec2(480.0, 270.0);
	float t = smoothstep(0.35, 1.15, length((p - kozep) / vec2(260.0, 170.0)));
	vec3 c = texture(kep, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, mix(vec3(l), c, 0.86) * vec3(0.92, 0.98, 1.06) + vec3(0.008, 0.008, 0.022) * (1.0 - l), alom * (0.45 + 0.55 * t));
	if (derenges > 0.0) {
		vec3 f = max(textureLod(puha, SCREEN_UV, 3.0).rgb - 0.42, 0.0) * 0.5 + max(textureLod(puha, SCREEN_UV, 4.6).rgb - 0.32, 0.0) * 0.8;
		float s = (1.0 - l) * (1.0 - l);
		float usz = 0.5 + 0.5 * sin(p.x * 0.011 + ido * 0.17 + 1.6 * sin(p.y * 0.013 - ido * 0.09));
		usz *= 0.5 + 0.5 * sin(p.y * 0.017 - p.x * 0.006 - ido * 0.12);
		c += derenges * (f * 1.7 * (1.0 - max(c.r, max(c.g, c.b))) * (0.85 + 0.15 * sin(ido * 0.4)) + vec3(0.04, 0.03, 0.072) * s + vec3(0.09, 0.06, 0.105) * usz * (1.0 - l * 0.8));
	}
	// a meleg a sötétekre és a középtónusokra ül, a világos nem ég ki
	vec3 m = c * vec3(1.03, 1.0, 0.94) + vec3(0.028, 0.013, 0.006) * (1.0 - l) * (1.0 - l);
	float be = 1.0 - smoothstep(0.0, 1.0, length((p - vec2(-20.0 + 36.0 * sin(ido * 0.11), -30.0)) / vec2(360.0, 250.0)));
	m += vec3(0.12, 0.066, 0.02) * be * (0.62 + 0.38 * sin(ido * 0.23)) * (1.0 - l);
	c = mix(c, m, nosztalgia);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
