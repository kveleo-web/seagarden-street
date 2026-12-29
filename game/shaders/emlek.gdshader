shader_type canvas_item;
// A jelenetek levegője (Virág, 2026-12-29: „váltakozóan álomszerű és nosztalgikus”). A rajz marad éles pixelart, csak a fénye és a széle változik.
// nosztalgia: egy régi nyári fotó melege: a sötétje meleg barnába hajlik, az egyik sarokból lassan be-bejön a fény.
// alom: néha megindul a kép széle, mintha víz alatt lenne, és hűvösebb lesz; Bluem körül minden a helyén marad.
uniform sampler2D kep : hint_screen_texture, filter_nearest, repeat_disable;
uniform float nosztalgia = 0.0;
uniform float alom = 0.0;
uniform vec2 kozep = vec2(240.0, 150.0);
uniform float ido = 0.0;
void fragment() {
	vec2 p = SCREEN_UV * vec2(480.0, 270.0);
	float t = smoothstep(0.35, 1.15, length((p - kozep) / vec2(260.0, 170.0)));
	vec2 e = vec2(sin(p.y * 0.026 + ido * 0.8) + 0.6 * sin(p.x * 0.017 - ido * 0.5), 0.7 * sin(p.x * 0.021 + ido * 0.65)) * 1.4 * t * alom;
	vec3 c = texture(kep, clamp(SCREEN_UV + e / vec2(480.0, 270.0), vec2(0.001), vec2(0.999))).rgb;
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, mix(vec3(l), c, 0.86) * vec3(0.92, 0.98, 1.06) + vec3(0.008, 0.008, 0.022) * (1.0 - l), alom * (0.45 + 0.55 * t));
	// a meleg a sötétekre és a középtónusokra ül, a világos nem ég ki
	vec3 m = c * vec3(1.03, 1.0, 0.94) + vec3(0.028, 0.013, 0.006) * (1.0 - l) * (1.0 - l);
	float be = 1.0 - smoothstep(0.0, 1.0, length((p - vec2(-20.0 + 36.0 * sin(ido * 0.11), -30.0)) / vec2(360.0, 250.0)));
	m += vec3(0.12, 0.066, 0.02) * be * (0.62 + 0.38 * sin(ido * 0.23)) * (1.0 - l);
	c = mix(c, m, nosztalgia);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
