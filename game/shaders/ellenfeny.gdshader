shader_type canvas_item;
// Szemből süt a nap: az alak sötét, a ruha színe épp csak dereng, a nap felőli szélén egy pixelnyi fény.
uniform float jobbrol = 1.0;   // merre van a nap az alakhoz képest: 1 jobbra, -1 balra
uniform float ero = 1.0;       // naplementével gyengül
uniform float szines = 0.5;     // mennyi látszik a ruha és a bőr saját színéből
uniform vec3 sotet : source_color = vec3(0.17, 0.11, 0.2);
uniform vec3 fenyszin : source_color = vec3(1.0, 0.8, 0.5);
varying vec4 szin;

void vertex() { szin = COLOR; }

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	// tükrözött képnél az UV is fordul, ezért a képernyőn mért irányból indulunk
	float ir = jobbrol * sign(dFdx(UV.x));
	float oldal = texture(TEXTURE, UV + vec2(ir * TEXTURE_PIXEL_SIZE.x, 0.0)).a;
	float fent = texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a;
	vec3 c = mix(sotet, t.rgb, szines);
	if (oldal < 0.5) c = mix(c, fenyszin, 0.9 * ero);
	else if (fent < 0.5) c = mix(c, fenyszin, 0.55 * ero);
	COLOR = vec4(c, t.a) * szin;
}
