shader_type canvas_item;
// A „sötét” hangulat (beállítás): fakóbb, hűvösebb, tompább kép, a szélek felé simán sötétedik. A feliratokhoz nem ér.
uniform sampler2D kep : hint_screen_texture, filter_nearest, repeat_disable;
uniform float ero = 1.0;
void fragment() {
	vec3 c = texture(kep, SCREEN_UV).rgb;
	vec2 p = floor(SCREEN_UV * vec2(480.0, 270.0));
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	vec3 s = mix(vec3(l), c, 0.62) * vec3(0.74, 0.79, 0.88);
	vec2 g = (p - vec2(240.0, 140.0)) / vec2(480.0, 270.0) * vec2(1.05, 1.15);
	float d = length(g) + 0.018 * sin(atan(g.y, g.x) * 5.0 + 1.0) + 0.012 * sin(atan(g.y, g.x) * 11.0);      // szabálytalan szélű, sima átmenet
	s *= 1.0 - 0.36 * smoothstep(0.34, 0.7, d);
	COLOR = vec4(mix(c, s, ero), 1.0);
}
