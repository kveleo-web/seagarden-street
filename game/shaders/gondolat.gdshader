shader_type canvas_item;
// A falon megnövő gondolat: a kiindulópontból terjed, pöttyös szélű folttal.
uniform float be = 0.0;
uniform vec2 innen = vec2(40.0, 90.0);
varying vec2 hely;
void vertex() { hely = VERTEX; }
void fragment() {
	vec2 p = floor(hely);
	ivec2 q = ivec2(mod(p, 4.0));
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	float b = (float(m[q.y * 4 + q.x]) + 0.5) / 16.0;
	vec4 c = texture(TEXTURE, UV);
	c.a *= step(b, (be * 290.0 - length(p - innen)) / 46.0);
	COLOR = c;
}
