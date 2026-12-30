shader_type canvas_item;
// Vetett árnyék a földön (tools/vetulet.py). Ébren a széle mértani; ahogy a jelenet álomszerűvé válik (alom 0..1), lassan hullámozni kezd (Virág, 2026-12-30).
// Csak a szél mozdul, egész képpontonként: a kövek, a fű és a csíkok a helyükön maradnak.
uniform sampler2D fold : filter_nearest;      // felül a föld napfényben, alatta ugyanaz árnyékban
uniform float alom = 0.0;
const float FENT = 198.0;
varying vec4 szorzo;
void vertex() { szorzo = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE);
	if (alom > 0.01 && p.y >= FENT) {
		vec2 m = vec2(textureSize(fold, 0));
		float d = round((sin(p.y * 0.23 + TIME * 0.9) * 4.0 + sin(p.y * 0.61 - TIME * 0.6 + p.x * 0.03) * 2.5) * alom);
		float e = round(sin(p.x * 0.07 + TIME * 0.7) * 3.0 * alom);
		vec2 q = vec2(clamp(p.x + d, 0.0, m.x - 1.0), clamp(p.y + e, FENT, FENT + m.y / 2.0 - 1.0));
		vec3 itt = texelFetch(TEXTURE, ivec2(q), 0).rgb;
		vec3 nap = texelFetch(fold, ivec2(int(q.x), int(q.y - FENT)), 0).rgb;
		float fel = distance(itt, nap) > 0.02 ? m.y / 2.0 : 0.0;
		vec3 uj = texelFetch(fold, ivec2(int(p.x), int(p.y - FENT + fel)), 0).rgb;
		c = vec4(uj, 1.0);
	}
	COLOR = c * szorzo;
}
