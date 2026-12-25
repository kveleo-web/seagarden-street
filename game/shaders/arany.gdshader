shader_type canvas_item;
// A napfény elönti az asztalt: a jobb felső sarokból, pöttyösen, három meleg árnyalatban (halasbode.gd).
uniform float k : hint_range(0.0, 1.0) = 0.0;
const float B4[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
void fragment() {
	vec2 h = floor(UV * vec2(480.0, 270.0));
	ivec2 p = ivec2(h);
	float b = (B4[(p.y & 3) * 4 + (p.x & 3)] + 0.5) / 16.0;
	// a sugarak közt kicsit gyengébb
	vec2 v = h - vec2(430.0, -30.0);
	float d = length(v) / 620.0 + 0.05 * sin(atan(v.y, v.x) * 17.0);
	float e = k * 2.1 - d * 1.1;
	vec3 c = e > 0.9 + b * 0.25 ? vec3(1.0, 0.98, 0.88) : e > 0.45 + b * 0.35 ? vec3(1.0, 0.9, 0.62) : vec3(0.96, 0.72, 0.35);
	COLOR = vec4(c, b < e ? (e > 0.7 ? 1.0 : 0.78) : 0.0);
}
