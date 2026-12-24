// Átcsúszás két kép között: a következő rajz a formái mentén rajzolódik ki.
// Előbb a körvonalak, aztán a foltok laposan (folt-kép), végül a részletek (a rajz maga).
// A sorrendet a tools/rajzolasi_sorrend.py számolja ki előre minden rajzhoz.
// mode 0: a tál közepéből körkörösen, a régi kép hullámzik (uborka -> tavacska)
// mode 1: fentről lefelé (tavacska -> szélvédő)
// mode 3: ködön át: A ködbe süllyed (a sötétjei oldódnak fel előbb, a legvilágosabb fény marad utoljára),
//         egy pillanatig szinte csak homály, aztán B a mélyéből bukkan elő (előbb a sötét foltok, utoljára a fény)
// mode 2: elbóbiskolás: a rajz előbb foltokká egyszerűsödik, aztán foltonként elsötétül
shader_type canvas_item;

uniform sampler2D tex_a : filter_nearest;
uniform sampler2D tex_b : filter_nearest;
uniform sampler2D flat_tex : filter_nearest;   // mode 0-1: a B folt-képe, mode 2: az A folt-képe
uniform sampler2D order_tex : filter_nearest;  // mode 0-1: a B sorrendje, mode 2: az A sorrendje
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform int mode = 0;
uniform float wobble = 0.0;
uniform vec4 fog_a : source_color = vec4(0.67, 0.71, 0.68, 1.0);
uniform vec4 fog_b : source_color = vec4(0.56, 0.70, 0.69, 1.0);
uniform vec4 dark_color : source_color = vec4(0.051, 0.102, 0.118, 1.0);

const vec2 SIZE = vec2(480.0, 270.0);
const float FLAT_SPAN = 0.18;   // meddig marad egy folt lapos, mielőtt megkapja a részleteit

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[y * 4 + x]) + 0.5) / 16.0;
}

vec2 ripple(vec2 px, float amp) {
	vec2 c = SIZE * 0.5;
	float d = distance(px, c);
	float s = sin(d * 0.22 - TIME * 2.4);
	vec2 dir = d > 0.0 ? (px - c) / d : vec2(0.0);
	return floor(px + dir * s * amp + 0.5);
}

vec4 at(sampler2D t, vec2 px) {
	px = clamp(px, vec2(0.0), SIZE - 1.0);
	return texture(t, (px + 0.5) / SIZE);
}

void fragment() {
	vec2 px = floor(UV * SIZE);
	float o = at(order_tex, px).r + (bayer4(px) - 0.5) * 0.04;
	float span = mode == 2 ? 0.3 : FLAT_SPAN;
	float p = progress * (1.0 + span + 0.04);
	if (mode == 3) {
		vec4 a3 = at(tex_a, px);
		vec4 b3 = at(tex_b, px);
		float d = bayer4(px);
		vec3 fog = mix(fog_a.rgb, fog_b.rgb, smoothstep(0.35, 0.65, progress));
		float la = dot(a3.rgb, vec3(0.299, 0.587, 0.114));
		float lb = dot(b3.rgb, vec3(0.299, 0.587, 0.114));
		float qo = smoothstep(0.0, 0.42, progress);
		float qi = smoothstep(0.58, 1.0, progress);
		if (progress < 0.5) {
			float f = clamp(qo * 1.6 - la * 0.6, 0.0, 1.0);
			f = clamp(floor(f * 4.0 + d) / 4.0, 0.0, 1.0);
			COLOR = vec4(mix(a3.rgb, fog, f), 1.0);
		} else {
			float f = 1.0 - clamp(qi * 1.6 - lb * 0.6, 0.0, 1.0);
			f = clamp(floor(f * 4.0 + d) / 4.0, 0.0, 1.0);
			COLOR = vec4(mix(b3.rgb, fog, f), 1.0);
		}
	} else {
	vec4 a = at(tex_a, mode == 0 ? ripple(px, 2.0 * progress) : ripple(px, wobble));
	if (mode == 2) {
		a = at(tex_a, px);
		COLOR = p < o ? a : (p < o + span ? at(flat_tex, px) : dark_color);
	} else {
		COLOR = p < o ? a : (p < o + span ? at(flat_tex, px) : at(tex_b, px));
	}
}
}
