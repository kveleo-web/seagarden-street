// Vízfény Bluem asztalán: a fénycsíkban a napfény csendesen hullámozni kezd, mint a víz alatt.
// Falatonként erősödik (erosseg), és melegből a tenger zöldjébe fordul. Ez előre jelzi a tavacskát.
// Éles pixelek: a minta pixelrácsra van kerekítve, az átlátszóság rendezett ditherrel, nincs glow.
shader_type canvas_item;

uniform float erosseg : hint_range(0.0, 1.0) = 0.0;
uniform vec2 origin = vec2(132.0, 204.0);
uniform vec2 meret = vec2(178.0, 30.0);
const vec2 POHAR = vec2(238.0, 212.0);   // a pohár víz: innen indul a vízfény

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[y * 4 + x]) + 0.5) / 16.0;
}

void fragment() {
	vec2 p = floor(UV * meret) + origin;          // képernyőpixel
	float a = 176.0 + (p.y - 204.0) * 0.5;        // a fénycsík (ugyanaz, mint a festő-scriptben)
	bool bent = p.x >= a && p.x < a + 66.0 && p.y < 232.0;
	float t = TIME * 0.9;
	float c = sin(p.x * 0.31 + t + 1.7 * sin(p.y * 0.55 - t * 0.7))
	        + sin(p.y * 0.47 - t * 0.8 + 1.4 * sin(p.x * 0.23 + t * 0.5));
	float vonal = 1.0 - smoothstep(0.0, 0.4, abs(c));
	// a vonalak élesek; az erősséggel a minta sűrűsödik (rendezett dither), nem fénylik
	float kozel = 1.0 - clamp(distance(p * vec2(1.0, 2.2), POHAR * vec2(1.0, 2.2)) / 70.0, 0.0, 1.0);  // a pohár körül sűrűbb
	float mutat = bent && vonal > 0.45 && erosseg * (0.55 + 0.9 * kozel) > bayer4(p) ? 1.0 : 0.0;
	vec3 meleg = vec3(1.0, 0.94, 0.76);
	vec3 tenger = vec3(0.62, 0.96, 0.86);
	COLOR = vec4(mix(meleg, tenger, erosseg), 0.6 * mutat);
}
