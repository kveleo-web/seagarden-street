shader_type canvas_item;
// Esti szoba: ami nincs lámpa alatt, az hűvösen, simán hátrébb húzódik. Legfeljebb öt lámpa: hely, sugár; erő külön.
uniform vec4 lampa[5];
uniform float ero[5];
uniform float sotet = 0.6;
uniform vec4 szin : source_color = vec4(0.045, 0.04, 0.12, 1.0);
varying vec2 hol;
void vertex() { hol = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	float f = 0.0;
	for (int i = 0; i < 5; i++) {
		if (ero[i] <= 0.0) continue;
		float d = length((hol - lampa[i].xy) / lampa[i].zw);
		f = max(f, ero[i] * (1.0 - smoothstep(0.25, 1.0, d)));
	}
	float kint = step(hol.x, 9.0) + step(470.0, hol.x);
	COLOR = vec4(szin.rgb, sotet * (1.0 - f) * (1.0 - 0.3 * min(1.0, kint)));
}
