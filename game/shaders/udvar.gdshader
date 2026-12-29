shader_type canvas_item;
render_mode blend_add;
// A lámpák puha udvara (Virág, 2026-12-29: itt nem kell pixelartnak lennie, csak keveredjen el). Fényes mag, hosszú, halk lecsengés.
// Ezredlépésnyi szemcse tartja simán, hogy a halvány átmenet ne gyűrűzzön.
varying vec4 sz;
void vertex() { sz = COLOR; }
void fragment() {
	float d = length(UV * 2.0 - 1.0);
	float e = 0.5 * exp(-d * 6.0) + 0.5 * pow(max(0.0, 1.0 - d), 2.2);
	e *= 1.0 - smoothstep(0.85, 1.0, d);
	float n = fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	COLOR = vec4(sz.rgb, max(0.0, e * sz.a + n / 255.0 * step(0.002, e)));
}
