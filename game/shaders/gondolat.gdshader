shader_type canvas_item;
// A falon megnövő gondolat: a kiindulópontból terjed, hullámzó, éles szélű folttal (raszter nélkül; Virág, 2026-12-28).
uniform float be = 0.0;
uniform vec2 innen = vec2(40.0, 90.0);
varying vec2 hely;
void vertex() { hely = VERTEX * abs(MODEL_MATRIX[0][0]); }
void fragment() {
	vec2 d = floor(hely * 2.0) / 2.0 - innen;
	float a = atan(d.y, d.x);
	float szel = sin(a * 7.0 + be * 5.0) * 5.0 + sin(a * 13.0 - be * 8.0) * 3.0 + sin(a * 29.0) * 1.5;
	vec4 c = texture(TEXTURE, UV);
	c.a *= step(length(d), be * 300.0 + szel * min(1.0, be * 6.0) - 6.0);
	COLOR = c;
}
