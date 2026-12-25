shader_type canvas_item;
// A terem elsötétül Bluem körül: a kép szélétől befelé, rendezett ditherrel. Az egyik ablaktábla világos marad.
uniform float mennyi : hint_range(0.0, 1.0) = 0.0;
uniform vec2 kozep = vec2(239.0, 186.0);
uniform vec4 ablak = vec4(214.0, 64.0, 280.0, 173.0);
uniform vec3 szin : source_color = vec3(0.03, 0.045, 0.085);
float bayer4(vec2 p) {
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[int(mod(p.y, 4.0)) * 4 + int(mod(p.x, 4.0))]) + 0.5) / 16.0;
}
void fragment() {
	vec2 p = floor(UV * vec2(480.0, 270.0));
	float t = length((p - kozep) * vec2(1.0, 1.5));
	float hatar = mix(360.0, 44.0, mennyi);
	float a = clamp((t - hatar) / mix(60.0, 26.0, mennyi), 0.0, 1.0);
	bool uveg = p.x >= ablak.x && p.x < ablak.z && p.y >= ablak.y && p.y < ablak.w;
	if (uveg) a = 0.0;
	// lépcsős sötétség, a lépcsők között dither
	a = floor(a * 4.0 + bayer4(p)) / 4.0;
	COLOR = vec4(szin, min(a, 1.0) * mix(0.8, 1.0, mennyi));
}
