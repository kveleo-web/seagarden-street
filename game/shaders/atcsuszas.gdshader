// Átcsúszás két kép között, pixelartosan: rendezett (Bayer) dither, nincs elmosás, nincs fény.
// mode 0: körkörösen a tál közepéből (uborka -> tavacska), a víz hullámzik
// mode 1: fentről lefelé, oszloponként csorogva (tavacska -> szélvédő), mint az eső az üvegen
// mode 2: egyenletes elsötétedés (elbóbiskolás)
shader_type canvas_item;

uniform sampler2D tex_a : filter_nearest;
uniform sampler2D tex_b : filter_nearest;
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform int mode = 0;
uniform float wobble = 0.0;      // a víz mozgása a kitartott képen (egész pixelekben)
uniform vec4 dark_color : source_color = vec4(0.051, 0.102, 0.118, 1.0);

const vec2 SIZE = vec2(480.0, 270.0);

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[y * 4 + x]) + 0.5) / 16.0;
}

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

vec2 ripple(vec2 px, float amp) {
	vec2 c = SIZE * 0.5;
	float d = distance(px, c);
	float s = sin(d * 0.22 - TIME * 2.4);
	vec2 dir = d > 0.0 ? (px - c) / d : vec2(0.0);
	return floor(px + dir * s * amp + 0.5); // egész pixelre kerekítve
}

vec4 at(sampler2D t, vec2 px) {
	px = clamp(px, vec2(0.0), SIZE - 1.0);
	return texture(t, (px + 0.5) / SIZE);
}

void fragment() {
	vec2 px = floor(UV * SIZE);
	float b = bayer4(px);
	if (mode == 0) {
		float t = distance(px, SIZE * 0.5) / length(SIZE * 0.5);
		float th = 0.6 * t + 0.4 * b;
		vec4 a = at(tex_a, ripple(px, 2.5 * progress));
		vec4 bb = at(tex_b, ripple(px, 2.5 * (1.0 - progress) + wobble));
		COLOR = progress > th ? bb : a;
	} else if (mode == 1) {
		float col = hash(floor(px.x / 3.0));
		float t = 0.6 * (px.y / SIZE.y) + 0.4 * col;
		float th = 0.55 * t + 0.45 * b;
		vec4 a = at(tex_a, ripple(px, wobble));
		vec4 bb = at(tex_b, px);
		COLOR = progress > th ? bb : a;
	} else {
		vec4 a = at(tex_a, px);
		COLOR = progress > b ? dark_color : a;
	}
}
