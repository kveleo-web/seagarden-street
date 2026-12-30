shader_type canvas_item;
// A mesetapéta a világ mögül bukkan elő: a kép a „kozep” körül nyílik föl, tépett szélű papírként (scripts/mesetapeta.gd). Képpontra pontos, nem mos össze semmit.
uniform float nyit = 0.0;
uniform vec2 kozep = vec2(240.0, 150.0);

float veletlen(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float zaj(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(veletlen(i), veletlen(i + vec2(1.0, 0.0)), f.x), mix(veletlen(i + vec2(0.0, 1.0)), veletlen(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = floor(UV * vec2(480.0, 270.0));
	float d = length((p - kozep) * vec2(1.0, 1.35)) + zaj(p / 34.0) * 74.0 + zaj(p / 9.0) * 16.0;
	float r = nyit * 560.0;
	if (d > r) {
		COLOR = vec4(0.0);
	} else if (d > r - 5.0) {      // a papír tépett, világos széle
		COLOR = vec4(0.957, 0.925, 0.847, 1.0);
	} else {
		vec3 c = texture(TEXTURE, UV).rgb;
		COLOR = vec4(mix(c, c * c, 0.62) * 0.96, 1.0);      // mélyebb színek, mert a jelenet fénye fölötte világosít
	}
}
