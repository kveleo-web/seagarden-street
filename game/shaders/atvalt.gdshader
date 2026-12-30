shader_type canvas_item;
// Két hely között (Virág, 2026-12-30: „legyenek az átmenetek simábbak”): az előző hely képpontonként pereg le az újról. Előbb a sötétje tűnik el, a lámpái és az ablakai maradnak a legtovább.
// Nem mos össze semmit: minden képpont vagy a régi, vagy az új.
uniform float u = 0.0;

float bayer(vec2 p) {
	vec2 a = mod(p, 2.0);
	vec2 b = mod(floor(p / 2.0), 2.0);
	return (4.0 * (2.0 * abs(a.x - a.y) + a.y) + 2.0 * abs(b.x - b.y) + b.y) / 16.0;
}

void fragment() {
	vec2 p = floor(UV * vec2(480.0, 270.0));
	vec3 c = texture(TEXTURE, UV).rgb;
	float feny = max(c.r, max(c.g, c.b));
	float g = (bayer(p) + bayer(floor(p / 4.0)) / 16.0) * 0.55 + smoothstep(0.1, 0.95, feny) * 0.45;
	COLOR = vec4(c, step(u * 1.02, g));
}
