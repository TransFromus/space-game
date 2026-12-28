shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Der Lichtkegel unter einem Spalt in der Höhlendecke. Farbe a an den Ecken: 1 oben, 0 unten.

uniform vec3 farbe = vec3(0.75, 0.88, 1.0);
uniform float staerke = 0.11;

void fragment() {
	// Am Rand des Kegels schaut man flach auf seine Fläche, dort wird er durchsichtig.
	float mitte = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = farbe;
	ALPHA = staerke * pow(mitte, 2.2) * pow(max(COLOR.a, 0.0), 1.3) * smoothstep(0.6, 3.0, length(VERTEX));
}
