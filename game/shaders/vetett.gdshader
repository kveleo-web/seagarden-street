shader_type canvas_item;
// Egy alak vetett árnyéka a padlón: a talpánál határozott, a feje felé lágyul és elfogy.
varying float ero;
void vertex() { ero = COLOR.a; }
void fragment() {
	float m = clamp((0.94 - UV.y) / 0.9, 0.0, 1.0);      // a figuralapok egysorosak: a kép alja a talp
	float a = 0.0;
	for (int i = -3; i <= 3; i++)
		for (int j = -1; j <= 1; j++)
			a += texture(TEXTURE, UV + vec2(float(i), float(j) * 1.5) * TEXTURE_PIXEL_SIZE * (0.25 + m * 1.3)).a;
	COLOR = vec4(0.045, 0.035, 0.11, a / 21.0 * ero * (1.0 - 0.85 * m));
}
