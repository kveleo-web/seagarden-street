shader_type canvas_item;
// A szélvédő az ablaktörlővel: ahol a lapát átment, ott a tiszta üveg látszik,
// és a cseppek pixelenként, rendezetlenül jönnek vissza (nincs elmosás, nincs csillogás).
uniform sampler2D tiszta : filter_nearest;
uniform float ido = 0.0;
uniform float t0 = -1000.0;      // a söprés kezdete
uniform float d = 0.9;           // fel, és ugyanennyi vissza
uniform float vissza = 2.2;      // ennyi idő alatt jön vissza az eső
uniform vec2 p1 = vec2(118.0, 214.0);
uniform vec2 p2 = vec2(292.0, 214.0);
uniform float hossz = 168.0;
uniform float a0 = 3.08;         // parkoló állás (balra fekszik)
uniform float a1 = 0.32;         // a legfelső állás

float utolso(vec2 p, vec2 pv) {
	vec2 v = p - pv;
	v.y = -v.y;
	if (length(v) > hossz || length(v) < 6.0) return -1000.0;
	float a = atan(v.y, v.x);
	float f = (a0 - a) / (a0 - a1);
	if (f < 0.0 || f > 1.0) return -1000.0;
	float k1 = t0 + f * d;
	float k2 = t0 + d + (1.0 - f) * d;
	if (ido >= k2) return k2;
	if (ido >= k1) return k1;
	return -1000.0;
}

varying vec4 szinezes;   // a Sprite2D modulate-je: enélkül nem működne az áttűnés és a kékítés
void vertex() { szinezes = COLOR; }

void fragment() {
	vec2 p = floor(UV * vec2(240.0, 135.0)) * 2.0 + 1.0;      // kétszeres képpont, mint a rajz
	float l = max(utolso(p, p1), utolso(p, p2));
	float a = l < -999.0 ? 1.0 : clamp((ido - l) / vissza, 0.0, 1.0);
	float r = fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
	COLOR = r < a ? texture(TEXTURE, UV) : texture(tiszta, UV);
	float voros = step(COLOR.g * 1.7, COLOR.r) * step(0.4, COLOR.r);   // a féklámpák nem kékülnek
	COLOR *= vec4(mix(szinezes.rgb, vec3(1.0), voros), szinezes.a);
}
