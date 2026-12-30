shader_type canvas_item;
// Egy alak napárnyéka a földön (napos.gd): a saját körvonala, éles széllel, ugyanazzal a dőléssel, mint a házaké (tools/vetulet.py).
// Nem sötétít rá semmire: a föld árnyékos változatát mutatja, ezért ahol már árnyék van, ott nem látszik kétszer.
uniform sampler2D kep : filter_nearest;
uniform vec4 reg;            // a kocka helye a lapon
uniform vec2 talp;
uniform float bal;           // a kocka bal széle a talphoz képest
uniform float also;          // a kocka alja ennyivel van a föld fölött
uniform bool tukor;
uniform sampler2D fold0 : filter_nearest;
uniform sampler2D fold1 : filter_nearest;
const float FENT = 198.0;
varying vec2 v;
void vertex() { v = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
float van(vec2 w, float h) {
	float x = w.x - talp.x + 0.42 * h;
	if (tukor) x = -x;
	vec2 p = vec2(x - bal, reg.w - (h - also));
	if (p.x < 0.0 || p.y < 0.0 || p.x >= reg.z || p.y >= reg.w) return 0.0;
	return texelFetch(kep, ivec2(reg.xy + p), 0).a;
}
void fragment() {
	vec2 w = floor(v) + 0.5;
	float h = (w.y - talp.y) / 0.28;
	if (w.y < FENT || van(w, h - 0.9) + van(w, h + 0.9) < 0.5) discard;
	ivec2 m = textureSize(fold0, 0);
	ivec2 q = ivec2(int(w.x), int(w.y - FENT) + m.y / 2);
	COLOR = vec4(q.x < m.x ? texelFetch(fold0, q, 0).rgb : texelFetch(fold1, q - ivec2(m.x, 0), 0).rgb, 1.0) * COLOR;
}
