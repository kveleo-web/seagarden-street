shader_type canvas_item;
render_mode unshaded;
// Két kor között: minden képpontnak saját életkora van, a hullám a hajon fut végig (hajido.gd)
uniform sampler2D szinek : filter_nearest;      // 48 kor × 8 sor: négy haj, négy ruha
uniform float tol = 42.0;
uniform float ig = 4.0;
uniform float u = 0.0;                            // 0..1
uniform float be = 1.0;                           // beúszás, pöttyösen
varying vec2 hely;
void vertex() { hely = VERTEX; }
float b2(vec2 p) { p = mod(p, 2.0); return p.x + p.y == 0.0 ? 0.0 : p.x == p.y ? 0.25 : p.x > p.y ? 0.5 : 0.75; }
float b4(vec2 p) { return b2(floor(p * 0.5)) * 0.25 + b2(p); }
void fragment() {
	vec2 p = floor(hely);
	float r = b4(p);
	// előre a tövétől a vége felé, vissza a végétől a töve felé
	// a test egyben nő, a hullám közepén tartó korral, pöttyös áttűnéssel; csak a haj színe hullámzik
	float nyul = min(0.7, 8.0 / abs(ig - tol));      // egyszerre legfeljebb nyolc év látszik a haján
	float test = mix(tol, ig, clamp(u * (1.0 + nyul) - nyul * 0.5, 0.0, 1.0));
	test = clamp(test + (r - 0.5) * 0.04 * abs(ig - tol), min(tol, ig), max(tol, ig));
	float lap = test < 11.0 ? 0.0 : test < 18.0 ? 1.0 : 2.0;
	vec4 t = texture(TEXTURE, vec2((p.x + 0.5) / 480.0, (p.y + 0.5 + lap * 270.0) / 810.0));
	float h = clamp((p.y - 26.0) / 232.0, 0.0, 1.0) + (t.b - 0.5) * 0.13;
	if (ig < tol) h = 1.0 - h;
	float k = clamp(u * (1.0 + nyul * 1.2) - (h + 0.08) * nyul, 0.0, 1.0);
	float kor = floor(mix(tol, ig, k) + 0.25 + r * 0.5);
	kor = clamp(kor, min(tol, ig), max(tol, ig));
	// a háttér: jobbról egy halk ablakfény
	float f = 1.0 - length((p - vec2(420.0, 90.0)) / vec2(300.0, 210.0));
	float s = floor(clamp(f * 3.0 + r * 0.9, 0.0, 3.0));
	vec3 c = mix(vec3(0.047, 0.043, 0.075), vec3(0.15, 0.14, 0.21), s / 3.0);
	if (t.a > 0.5) {
		float a = floor(t.r * 255.0 / 60.0 + 0.5);
		c = texture(szinek, vec2(((t.g > 0.75 ? kor : floor(test + 0.5)) + 0.5) / 48.0, (a + (t.g > 0.75 ? 0.0 : 4.0) + 0.5) / 8.0)).rgb;
	}
	COLOR = vec4(c, be);
}
