shader_type spatial;
render_mode unshaded, depth_draw_never;
// Ein Schiffsteil, das noch fehlt, auf der Karte: nur blass zu ahnen, am Rand etwas deutlicher.

uniform vec3 farbe : source_color = vec3(0.98, 0.95, 0.88);

void fragment() {
	float rand = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = farbe;
	ALPHA = 0.2 + 0.4 * rand * rand;
}
