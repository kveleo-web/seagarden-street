shader_type canvas_item;
// A napfény elönti az asztalt: a jobb felső sarokból, sima átmenettel, három meleg árnyalatban (halasbode.gd).
uniform float k : hint_range(0.0, 1.0) = 0.0;
void fragment() {
	vec2 h = floor(UV * vec2(480.0, 270.0));
	// a sugarak közt kicsit gyengébb
	vec2 v = h - vec2(430.0, -30.0);
	float d = length(v) / 620.0 + 0.05 * sin(atan(v.y, v.x) * 17.0);
	float e = k * 2.1 - d * 1.1;
	vec3 c = mix(mix(vec3(0.96, 0.72, 0.35), vec3(1.0, 0.9, 0.62), smoothstep(0.4, 0.8, e)), vec3(1.0, 0.98, 0.88), smoothstep(0.85, 1.15, e));
	COLOR = vec4(c, smoothstep(0.0, 1.0, e));
}
