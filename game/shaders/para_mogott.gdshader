shader_type canvas_item;
// Ami a párás üvegen át dereng: csak ott látszik, ahol van pára; ahol az ujj letörölte, ott nem takarja azt, ami mögötte van.
uniform sampler2D para : filter_nearest, repeat_disable;
uniform vec2 eltol = vec2(0.0);      // a párás kép bal felső sarka a jelenetben
uniform float ero = 0.55;
uniform bool arny = true;            // csak a sötét alakja
uniform float fedes = 0.0;           // 1: még csak sötét alak, 0: kivilágítva
uniform vec3 szin = vec3(1.0);
uniform float at = 1.0;               // áttűnés (0..1): az új előbb kitölti a helyét, a régi csak utána halványul el alóla, így közben sem lesz átlátszó
uniform bool fogy = false;           // ez a régi kép
uniform sampler2D alakok : filter_nearest;      // két távolságkép: a szörny utolsó alakja és az őr
uniform float alak = 1.0;             // 0: szörny, 1: őr; közte a körvonal folyamatosan alakul (Virág, 2026-12-28)
varying vec2 hol;
void vertex() { hol = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (alak < 1.0) {
		vec2 u = (floor(UV * vec2(160.0, 96.0)) + 0.5) / vec2(160.0, 96.0) * vec2(0.5, 1.0);      // alakulás közben is kétszeres képpontokból áll
		float t = mix(texture(alakok, u).r, texture(alakok, u + vec2(0.5, 0.0)).r, alak);
		float b = mix(texture(alakok, u - vec2(0.0032, 0.0)).r, texture(alakok, u + vec2(0.4968, 0.0)).r, alak);
		c = t < 0.5 ? vec4(0.0) : vec4(b < 0.5 ? vec3(0.27, 0.33, 0.49) * 0.7 : c.a > 0.5 ? c.rgb : vec3(0.03, 0.035, 0.07), 1.0);
	}
	if (arny) c.rgb = vec3(0.03, 0.035, 0.07);
	c.rgb *= szin;
	c.rgb = mix(c.rgb, vec3(0.04, 0.045, 0.08) + c.rgb * 0.12, fedes);
	c.a *= (fogy ? 1.0 - smoothstep(0.55, 1.0, at) : smoothstep(0.0, 0.6, at)) * ero * step(0.1, texture(para, (floor(hol - eltol) + 0.5) / vec2(480.0, 270.0)).a);
	COLOR = c;
}
