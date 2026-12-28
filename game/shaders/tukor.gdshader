shader_type canvas_item;
// Vizes vagy fényes talaj: tükrözi, ami fölötte van (a figurákat is), sötétebben, soronként halkan megtörve.
// Egész pixeleken dolgozik, elmosás nincs.
uniform sampler2D kep : hint_screen_texture, filter_nearest;
uniform float vonal = 213.0;      // képernyősor, ahol a tükör kezdődik
uniform float mely = 57.0;
uniform float ero = 0.55;
uniform float hatar = 168.0;      // ettől balra kint van (nedves aszfalt), jobbra bent (fényes kő)
varying vec2 vilag;
void vertex() { vilag = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
float zaj(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void fragment() {
	vec2 meret = vec2(480.0, 270.0);
	vec2 p = floor(SCREEN_UV * meret);
	float m = p.y - vonal;
	float sor = floor(m / 2.0);
	float kint = step(vilag.x, hatar);
	float ing = floor((zaj(sor + 3.0) - 0.5) * (1.0 + m * 0.07 * (1.0 + kint)) + sin(TIME * 0.9 + sor * 1.7) * (0.4 + kint * 0.6));
	vec2 finom = SCREEN_UV * meret;
	vec2 forras = vec2(clamp(finom.x + ing, 0.0, meret.x - 0.5), 2.0 * vonal - finom.y);
	vec3 t = texture(kep, forras / meret).rgb;
	vec3 a = texture(kep, SCREEN_UV).rgb;
	float e = ero * (1.0 - m / mely * 0.75) * mix(0.7, 1.0, kint);
	e *= mix(1.0, 0.55, step(0.82, zaj(sor * 7.0 + 1.0)));
	COLOR = vec4(mix(a, t, e), 1.0);
}
