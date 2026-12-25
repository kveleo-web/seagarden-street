shader_type canvas_item;
// Élfény: minden alak és tárgy azon a szélén kap fényt, amelyik a fényforrás felé néz.
// Képpontonként számol: merre van a fény, milyen messze, és ott véget ér-e az alak. A fény a távolsággal gyengül.
// Használat: Jelenet.fenyforras(). Legfeljebb négy fényforrás; világkoordinátában vannak, így a kamera nem számít.
const int DB = 4;
uniform vec3 feny[DB];                    // x, y, hatósugár
uniform vec4 fenyszin[DB] : source_color; // az alfa az erő
varying vec4 szin;
varying vec2 hely;

void vertex() {
	szin = COLOR;
	hely = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float van(sampler2D kep, vec2 uv) { return step(0.5, texture(kep, uv).a); }

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	// tükrözött képnél az UV is fordul: a képernyő jobbra-iránya az UV-ben
	vec2 jobbra = vec2(sign(dFdx(UV.x)) * TEXTURE_PIXEL_SIZE.x, 0.0);
	vec2 le = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
	float nj = 1.0 - van(TEXTURE, UV + jobbra), nb = 1.0 - van(TEXTURE, UV - jobbra);
	float nf = 1.0 - van(TEXTURE, UV - le), na = 1.0 - van(TEXTURE, UV + le);
	// a második képpont halványabb: így a fény ráfut az alakra, nem csak körberajzolja
	float mj = 1.0 - van(TEXTURE, UV + jobbra * 2.0), mb = 1.0 - van(TEXTURE, UV - jobbra * 2.0);
	vec3 c = t.rgb * szin.rgb;
	for (int i = 0; i < DB; i++) {
		if (fenyszin[i].a <= 0.0) continue;
		vec2 d = feny[i].xy - hely;
		float tav = length(d);
		float ero = fenyszin[i].a * (1.0 - smoothstep(feny[i].z * 0.25, feny[i].z, tav));
		vec2 n = d / max(tav, 1.0);
		// közel a fényhez, előtte állva mindkét oldalt átüt a szélén (ellenfény)
		float mogul = 0.45 * (1.0 - smoothstep(10.0, 60.0, abs(d.x)));
		float wj = max(n.x, 0.0) + mogul, wb = max(-n.x, 0.0) + mogul;
		float el = max(max(nj, mj * 0.35) * wj, max(nb, mb * 0.35) * wb);
		el = max(el, max(nf * max(-n.y, 0.0), na * max(n.y, 0.0)) * 0.8);
		// a fény a ruha saját színén szóródik, nem fehér vonal
		c = mix(c, fenyszin[i].rgb * (0.45 + 0.75 * t.rgb), clamp(el * ero, 0.0, 0.9));
	}
	COLOR = vec4(c, t.a * szin.a);
}
