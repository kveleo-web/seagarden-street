shader_type canvas_item;
render_mode blend_mul;
// A ház szintjeinek fénye: lámpafény, a tévé fénye a félhomályban, holdsugár a padláson. Kívül nem változtat semmin.
uniform vec3 szint = vec3(1.0);          // földszint, emelet, padlás: 0 sötét, 1 világos
uniform vec3 teve0 : source_color = vec3(0.0);
uniform vec3 teve1 : source_color = vec3(0.0);
uniform vec2 alak = vec2(-99.0);
uniform float hold = 0.0;
float b4(vec2 p) {
	ivec2 q = ivec2(mod(p, 4.0));
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[q.y * 4 + q.x]) + 0.5) / 16.0;
}
void fragment() {
	vec2 p = floor(UV * vec2(480.0, 270.0));
	float teto = 20.0 + abs(p.x - 240.0) * 0.45;
	bool bent = p.x >= 64.0 && p.x < 416.0 && p.y < 258.0 && p.y > teto;
	vec3 c = vec3(1.0);
	if (bent) {
		float l = p.y < 118.0 ? szint.z : p.y < 190.0 ? szint.y : szint.x;
		vec3 plusz = vec3(0.0);
		if (p.y >= 124.0 && p.y < 190.0) plusz = teve1 * (1.0 - smoothstep(26.0, 150.0, length((p - vec2(190.0, 156.0)) * vec2(1.0, 1.3))));
		if (p.y >= 196.0) plusz = teve0 * (1.0 - smoothstep(26.0, 150.0, length((p - vec2(190.0, 224.0)) * vec2(1.0, 1.3))));
		if (p.y < 118.0) {
			float f = 1.0 - smoothstep(12.0, 58.0, length((p - alak) * vec2(1.0, 1.2)));
			f = max(f, (1.0 - smoothstep(10.0, 74.0, length(p - vec2(364.0, 122.0)))) * 0.9);
			float s = 322.0 - (p.y - 57.0) * 0.72;      // holdsugár az üvegcserépen át
			f = max(f, hold * 0.55 * (1.0 - smoothstep(5.0, 12.0, abs(p.x - s))));
			l = max(l, f * 0.85);
		}
		l = floor(l * 7.0 + b4(p)) / 7.0;
		c = min(mix(vec3(0.2, 0.21, 0.36), vec3(1.0, 0.96, 0.9), clamp(l, 0.0, 1.0)) + floor(plusz * 6.0 + b4(p)) / 6.0 * (1.0 - l * 0.8), vec3(1.0));
	}
	COLOR = vec4(c, 1.0);
}
