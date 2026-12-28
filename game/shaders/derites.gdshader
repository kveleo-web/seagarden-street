shader_type canvas_item;
// Egy tárgy enyhe, meleg fénye a saját körvonalán belül: a hely széléről vett mintáktól elütő képpontok világosodnak.
uniform sampler2D kep : hint_screen_texture, filter_nearest, repeat_disable;
varying float ero;

void vertex() { ero = COLOR.a; }

void fragment() {
	vec2 egy = vec2(dFdx(SCREEN_UV.x) / dFdx(UV.x), dFdy(SCREEN_UV.y) / dFdy(UV.y));      // a hely mérete a képen
	vec3 c = texture(kep, SCREEN_UV).rgb;
	float d = 9.0;
	for (int i = 0; i < 4; i++) {      // körben tizenhat minta a tárgy mögötti felületről
		float t = (float(i) + 0.5) / 4.0;
		vec2 k[4] = vec2[](vec2(t, 0.0), vec2(t, 1.0), vec2(0.0, t), vec2(1.0, t));
		for (int j = 0; j < 4; j++) d = min(d, distance(c, texture(kep, SCREEN_UV + (k[j] - UV) * egy).rgb));
	}
	vec2 q = abs(UV - 0.5) * 2.0;
	float szel = (1.0 - smoothstep(0.82, 1.0, q.x)) * (1.0 - smoothstep(0.82, 1.0, q.y));
	float puha = max(0.0, 1.0 - dot(q, q) * 0.8);
	float m = max(smoothstep(0.06, 0.2, d) * szel, puha * 0.3);
	m *= 1.0 - 0.65 * smoothstep(0.45, 0.95, dot(c, vec3(0.3, 0.59, 0.11)));      // ami eleve világos, az ne égjen ki
	float hely = 1.0 - 0.62 * max(c.r, max(c.g, c.b));      // telített színnél is marad hely fölötte (piros takaró, arc)
	COLOR = vec4(c + ero * m * (c * hely * vec3(0.72, 0.56, 0.34) + vec3(0.07, 0.05, 0.02)), 1.0);
}
