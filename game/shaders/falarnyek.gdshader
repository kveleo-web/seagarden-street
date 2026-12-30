shader_type canvas_item;
// A falra vetülő árnyék: a figura sziluettje, szabályos, lépcsős képpontokból (Virág, 2026-12-29: az elkerekített szörny „gigagáz”), lefelé egyenletesen halványulva.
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
uniform float racs = 1.0;                    // ekkora egy képpontja a jelenetben: ugyanakkora, mint a figuráé (Virág, 2026-12-30)
varying vec2 hol;
varying flat vec2 nagy;
const float FENT = 28.0;                     // ennyi hely kell a szarvnak a cella fölött

void vertex() {
	if (UV.y < 0.01) {
		VERTEX.y -= FENT;
		UV.y -= FENT * TEXTURE_PIXEL_SIZE.y;
	}
	nagy = vec2(length(MODEL_MATRIX[0].xy), length(MODEL_MATRIX[1].xy));
	hol = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

// kis >= egy képpont fele: a hegye is összefüggő marad
bool szarv(vec2 p, float kis) {
	for (int o = -1; o <= 1; o += 2) {
		float s = float(o);
		for (int i = 0; i <= 28; i++) {
			float u = float(i) / 28.0;
			if (u > DEMON) break;
			vec2 a = vec2(s * 3.5, 2.5), b = vec2(s * 11.0, -1.5), c = vec2(s * 6.5, -12.0);
			vec2 q = mix(mix(a, b, u), mix(b, c, u), u) * meret + fej;
			if (distance(p, q) < mix(2.1, 0.35, u / max(DEMON, 0.01)) * meret + kis) return true;
		}
	}
	return false;
}

bool ujj(vec2 p, float kis) {
	if (kez.x < 0.0) return false;
	for (int f = 0; f < 4; f++) {
		float sz = 0.45 + float(f) * 0.36;
		float h = (f == 1 || f == 2 ? 11.0 : 8.5) * meret * DEMON;
		vec2 d = vec2(cos(sz), sin(sz)), v = p - kez;
		float t = dot(v, d);
		if (t > 0.0 && t < h && length(v - d * t) < mix(0.95, 0.25, t / h) * meret + kis) return true;
	}
	return false;
}

void fragment() {
	// a képpont közepén mintát vesz négy szomszédból, küszöbbel: a szél lépcsős, de nem csipkés
	vec2 px = UV / TEXTURE_PIXEL_SIZE;
	px = (floor(px * nagy / racs) + 0.5) * racs / nagy;
	vec2 t = px - 0.5;
	vec2 i = floor(t), f = t - i;
	vec2 e = TEXTURE_PIXEL_SIZE;
	float a = 0.0;
	if (px.y > 0.5) {
		a = mix(mix(texture(TEXTURE, (i + vec2(0.5, 0.5)) * e).a, texture(TEXTURE, (i + vec2(1.5, 0.5)) * e).a, f.x),
			mix(texture(TEXTURE, (i + vec2(0.5, 1.5)) * e).a, texture(TEXTURE, (i + vec2(1.5, 1.5)) * e).a, f.x), f.y);
	}
	bool bent = a > 0.5;
	if (!bent && DEMON > 0.02) bent = szarv(px, racs / nagy.x * 0.5) || ujj(px, racs / nagy.x * 0.3);
	float er = suru * (1.0 - smoothstep(fogy.x, fogy.y, hol.y) * 0.8);
	COLOR = vec4(szin.rgb, bent ? ero * clamp(er, 0.0, 1.0) : 0.0);
}
