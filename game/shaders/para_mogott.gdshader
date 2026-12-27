shader_type canvas_item;
// Ami a párás üvegen át dereng: csak ott látszik, ahol van pára; ahol az ujj letörölte, ott nem takarja azt, ami mögötte van.
uniform sampler2D para : filter_nearest, repeat_disable;
uniform vec2 eltol = vec2(0.0);      // a párás kép bal felső sarka a jelenetben
uniform float ero = 0.55;
uniform bool arny = true;            // csak a sötét alakja
varying vec2 hol;
void vertex() { hol = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (arny) c.rgb = vec3(0.03, 0.035, 0.07);
	c.a *= ero * step(0.1, texture(para, (floor(hol - eltol) + 0.5) / vec2(480.0, 270.0)).a);
	COLOR = c;
}
