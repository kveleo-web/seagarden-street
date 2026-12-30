shader_type canvas_item;
// A mesetapéta a világ mögül bukkan elő: a kép a „kozep” körül nyílik föl, pöttyösen beszivárogva (scripts/mesetapeta.gd). Képpontra pontos, nem mos össze semmit.
uniform float nyit = 0.0;
uniform vec2 kozep = vec2(240.0, 150.0);
uniform float halvany = 0.0;      // mennyire húzódik háttérbe a minta, ha valaki áll előtte
uniform vec3 alak[4];               // xy: ki áll előtte, z: milyen széles; 0: senki

float veletlen(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float bayer(vec2 p) {
	vec2 a = mod(p, 2.0);
	vec2 b = mod(floor(p / 2.0), 2.0);
	return (4.0 * (2.0 * abs(a.x - a.y) + a.y) + 2.0 * abs(b.x - b.y) + b.y) / 16.0;
}

float bayer8(vec2 p) {
	vec2 c = mod(floor(p / 4.0), 2.0);
	return bayer(p) + (2.0 * abs(c.x - c.y) + c.y) / 64.0;
}

float zaj(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(veletlen(i), veletlen(i + vec2(1.0, 0.0)), f.x), mix(veletlen(i + vec2(0.0, 1.0)), veletlen(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = floor(UV * vec2(480.0, 270.0));
	// nincs széle: a „kozep”-től kifelé képpontonként szivárog be, előbb ritkás pöttyökben, aztán egyre sűrűbben (Virág, 2026-12-30: „ne ilyen kontúros legyen, hanem pixelartosabb”)
	float d = length((p - kozep) * vec2(1.0, 1.35)) + zaj(p / 46.0) * 60.0;
	float suru = (nyit * 740.0 - d) / 150.0;
	if (suru <= bayer8(p) + 0.008) {
		COLOR = vec4(0.0);
	} else {
		vec3 c = texture(TEXTURE, UV).rgb;
		c = mix(c, c * c, 0.62) * 0.96;      // mélyebb színek, mert a jelenet fénye fölötte világosít
		float k = 0.12;
		for (int i = 0; i < 4; i++) {      // aki előtte áll, a körül a minta halvány, kifakult papír
			if (alak[i].z > 0.0) {
				float e = length((p - alak[i].xy) / vec2(alak[i].z, 62.0));
				k = max(k, mix(0.12, 0.76, 1.0 - smoothstep(0.5, 1.6, e)));
			}
		}
		// pixeles átsejlés, elmosás nélkül: négy fokozat, köztük pöttyös (Bayer) átmenet (Virág, 2026-12-30: a blur a fényudvaroké)
		float l = (k - 0.12) / 0.64 * 3.0;
		k = 0.12 + (floor(l) + step(bayer(p) + 0.03, fract(l))) / 3.0 * 0.64;
		k *= halvany;
		c = mix(c, vec3(dot(c, vec3(0.3, 0.59, 0.11))), k * 0.45);
		COLOR = vec4(mix(c, vec3(0.70, 0.735, 0.655), k), 1.0);
	}
}
