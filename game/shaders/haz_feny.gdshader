shader_type canvas_item;
render_mode blend_mul;
// A ház szintjeinek fénye: lámpafény, a tévé fénye a félhomályban, holdsugár a padláson. Kívül nem változtat semmin.
uniform vec3 szint = vec3(1.0);          // földszint, emelet, padlás: 0 sötét, 1 világos
uniform vec3 teve0 : source_color = vec3(0.0);
uniform vec3 teve1 : source_color = vec3(0.0);
uniform vec2 alak = vec2(-99.0);
uniform float hold = 0.0;
uniform vec3 figyel = vec3(1.0);         // közelről: amelyik szinten nem vagyunk, az hátrébb húzódik a félhomályba
uniform float n = 1.0;                 // közelről kétszeres sűrűségű a rács
void fragment() {
	vec2 p = floor(UV * vec2(480.0, 270.0) * n) / n;
	float teto = 20.0 + abs(p.x - 240.0) * 0.45;
	bool bent = p.x >= 64.0 && p.x < 416.0 && p.y < 258.0 && p.y > teto;
	vec3 c = vec3(1.0);
	if (bent) {
		float l = p.y < 118.0 ? szint.z : p.y < 190.0 ? szint.y : szint.x;
		// a szoba közepén a lámpa, a sarkok felé fogy a fény; a tapéta és a polc így nem egyforma hangos mindenhol
		if (p.y >= 118.0) { vec2 d = (p - vec2(268.0, p.y < 190.0 ? 152.0 : 222.0)) * vec2(1.0, 1.5); l *= 1.0 - 0.52 * smoothstep(46.0, 168.0, length(d)); }
		l *= p.y < 118.0 ? figyel.z : p.y < 190.0 ? figyel.y : figyel.x;
		vec3 plusz = vec3(0.0);
		if (p.y >= 124.0 && p.y < 190.0) plusz = teve1 * (1.0 - smoothstep(26.0, 150.0, length((p - vec2(190.0, 156.0)) * vec2(1.0, 1.3))));
		if (p.y >= 196.0) plusz = teve0 * (1.0 - smoothstep(26.0, 150.0, length((p - vec2(190.0, 224.0)) * vec2(1.0, 1.3))));
		if (p.y < 118.0) {
			float f = 1.0 - smoothstep(12.0, 58.0, length((p - alak) * vec2(1.0, 1.2)));
			f = max(f, (1.0 - smoothstep(10.0, 74.0, length(p - vec2(364.0, 122.0)))) * 0.9);
			float s = 322.0 - (p.y - 57.0) * 0.72;      // holdsugár az üvegcserépen át
			f = max(f, hold * 0.55 * (1.0 - smoothstep(5.0, 12.0, abs(p.x - s))));
			l = max(l, f * 0.85 * figyel.z);
		}
		l = floor(l * 28.0 + 0.5) / 28.0;      // finom lépcsők, raszter nélkül (Virág, 2026-12-28)
		c = min(mix(vec3(0.23, 0.19, 0.36), vec3(1.0, 0.95, 0.86), clamp(l, 0.0, 1.0)) + floor(plusz * 28.0 + 0.5) / 28.0 * (1.0 - l * 0.8), vec3(1.0));
	}
	COLOR = vec4(c, 1.0);
}
