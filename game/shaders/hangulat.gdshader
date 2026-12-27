shader_type canvas_item;
// A „sötét” hangulat (beállítás): fakóbb, hűvösebb, tompább kép, a szélek felé pöttyösen sötétedik. A feliratokhoz nem ér.
uniform sampler2D kep : hint_screen_texture, filter_nearest, repeat_disable;
uniform float ero = 1.0;
const float B4[16] = float[](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
void fragment() {
	vec3 c = texture(kep, SCREEN_UV).rgb;
	vec2 p = floor(SCREEN_UV * vec2(480.0, 270.0));
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	vec3 s = mix(vec3(l), c, 0.62) * vec3(0.74, 0.79, 0.88);
	float d = length((SCREEN_UV - vec2(0.5, 0.52)) * vec2(1.05, 1.15));
	float b = (B4[(int(p.y) & 3) * 4 + (int(p.x) & 3)] + 0.5) / 16.0;
	s *= 1.0 - 0.17 * step(b, smoothstep(0.3, 0.62, d)) - 0.17 * step(b, smoothstep(0.46, 0.78, d));
	COLOR = vec4(mix(c, s, ero), 1.0);
}
