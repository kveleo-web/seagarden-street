shader_type canvas_item;
// A falra vetülő árnyék: a figura sziluettje, nagyítva is egypixeles, sima széllel, lefelé és kifelé pöttyösen fogyva.
// Egy-egy bántó mondatnál szarva nő és megnyúlnak az ujjai (demon 0..1), aztán visszahúzódik. A figura maga nem változik.
uniform float ero : hint_range(0.0, 1.0) = 0.8;
uniform float suru = 1.02;                   // fent ennyire tömör
uniform vec2 fogy = vec2(128.0, 200.0);      // e két sor közt halványul el
uniform vec4 szin : source_color = vec4(0.027, 0.035, 0.075, 1.0);
uniform float demon = 0.0;
global uniform float demon_ero;      // a hangulat beállítása (beall.gd)
#define DEMON (demon * demon_ero)
uniform vec2 fej = vec2(48.0, 6.0);          // a fejtető a textúrán, képpontban
uniform vec2 kez = vec2(-99.0, 0.0);         // a kéz ugyanott
uniform float meret = 1.0;                   // a figura mérete: 1 = 64 képpontos cella
varying vec2 hol;
const float B4[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
const float FENT = 28.0;                     // ennyi hely kell a szarvnak a cella fölött

void vertex() {
	if (UV.y < 0.01) {
		VERTEX.y -= FENT;
		UV.y -= FENT * TEXTURE_PIXEL_SIZE.y;
	}
	hol = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

bool szarv(vec2 p) {
	for (int o = -1; o <= 1; o += 2) {
		float s = float(o);
		for (int i = 0; i <= 14; i++) {
			float u = float(i) / 14.0;
			if (u > DEMON) break;
			vec2 a = vec2(s * 3.5, 2.5), b = vec2(s * 11.0, -1.5), c = vec2(s * 6.5, -12.0);
			vec2 q = mix(mix(a, b, u), mix(b, c, u), u) * meret + fej;
			if (distance(p, q) < mix(2.1, 0.35, u / max(DEMON, 0.01)) * meret) return true;
		}
	}
	return false;
}

bool ujj(vec2 p) {
	if (kez.x < 0.0) return false;
	for (int f = 0; f < 4; f++) {
		float sz = 0.45 + float(f) * 0.36;
		float h = (f == 1 || f == 2 ? 11.0 : 8.5) * meret * DEMON;
		vec2 d = vec2(cos(sz), sin(sz)), v = p - kez;
		float t = dot(v, d);
		if (t > 0.0 && t < h && length(v - d * t) < mix(0.95, 0.25, t / h) * meret) return true;
	}
	return false;
}

void fragment() {
	// négy szomszéd súlyozva, küszöbbel: nagyítva sem lesz kockás a széle
	vec2 px = UV / TEXTURE_PIXEL_SIZE;
	vec2 t = px - 0.5;
	vec2 i = floor(t), f = t - i;
	vec2 e = TEXTURE_PIXEL_SIZE;
	float a = 0.0;
	if (px.y > 0.5) {
		a = mix(mix(texture(TEXTURE, (i + vec2(0.5, 0.5)) * e).a, texture(TEXTURE, (i + vec2(1.5, 0.5)) * e).a, f.x),
			mix(texture(TEXTURE, (i + vec2(0.5, 1.5)) * e).a, texture(TEXTURE, (i + vec2(1.5, 1.5)) * e).a, f.x), f.y);
	}
	bool bent = a > 0.5;
	if (!bent && DEMON > 0.02) bent = szarv(px) || ujj(px);
	ivec2 p = ivec2(floor(hol));
	float k = (B4[(p.y & 3) * 4 + (p.x & 3)] + 0.5) / 16.0;
	float er = suru * (1.0 - smoothstep(fogy.x, fogy.y, hol.y) * 0.8);
	COLOR = vec4(szin.rgb, (bent && k < er) ? ero : 0.0);
}
