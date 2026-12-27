shader_type canvas_item;
// Ami a párás üvegen át dereng: csak ott látszik, ahol van pára; ahol az ujj letörölte, ott nem takarja azt, ami mögötte van.
uniform sampler2D para : filter_nearest, repeat_disable;
uniform vec2 eltol = vec2(0.0);      // a párás kép bal felső sarka a jelenetben
uniform float ero = 0.55;
uniform bool arny = true;            // csak a sötét alakja
uniform float fedes = 0.0;           // 1: még csak sötét alak, 0: kivilágítva
uniform vec3 szin = vec3(1.0);
uniform float at = 1.0;               // áttűnés: pöttyönként jelenik meg (0..1)
uniform bool fogy = false;           // ugyanazok a pöttyök, de eltűnőben
varying vec2 hol;
void vertex() { hol = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (arny) c.rgb = vec3(0.03, 0.035, 0.07);
	c.rgb *= szin;
	c.rgb = mix(c.rgb, vec3(0.04, 0.045, 0.08) + c.rgb * 0.12, fedes);
	ivec2 h = ivec2(mod(floor(hol), 4.0));
	int b = ((h.x ^ h.y) & 1) * 8 + (h.y & 1) * 4 + (((h.x ^ h.y) >> 1) & 1) * 2 + ((h.y >> 1) & 1);
	if (((float(b) + 0.5) / 16.0 < at) == fogy) c.a = 0.0;
	c.a *= ero * step(0.1, texture(para, (floor(hol - eltol) + 0.5) / vec2(480.0, 270.0)).a);
	COLOR = c;
}
