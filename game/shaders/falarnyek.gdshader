shader_type canvas_item;
// A falra vetülő árnyék: a figura sziluettje, nagyítva is egypixeles, sima széllel, lefelé és kifelé pöttyösen fogyva.
uniform float ero : hint_range(0.0, 1.0) = 0.8;
uniform vec4 szin : source_color = vec4(0.027, 0.035, 0.075, 1.0);
varying vec2 hol;
const float B4[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void vertex() {
	hol = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// négy szomszéd súlyozva, küszöbbel: nagyítva sem lesz kockás a széle
	vec2 t = UV / TEXTURE_PIXEL_SIZE - 0.5;
	vec2 i = floor(t), f = t - i;
	vec2 e = TEXTURE_PIXEL_SIZE;
	float a = mix(mix(texture(TEXTURE, (i + vec2(0.5, 0.5)) * e).a, texture(TEXTURE, (i + vec2(1.5, 0.5)) * e).a, f.x),
			mix(texture(TEXTURE, (i + vec2(0.5, 1.5)) * e).a, texture(TEXTURE, (i + vec2(1.5, 1.5)) * e).a, f.x), f.y);
	ivec2 p = ivec2(floor(hol));
	float k = (B4[(p.y & 3) * 4 + (p.x & 3)] + 0.5) / 16.0;
	float er = 1.02 - smoothstep(128.0, 200.0, hol.y) * 0.8;
	COLOR = vec4(szin.rgb, (a > 0.5 && k < er) ? ero : 0.0);
}
