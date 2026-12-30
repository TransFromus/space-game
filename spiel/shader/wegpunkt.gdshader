shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Die Lichtsäule über einem Wegpunkt. Nach oben wird sie durchsichtig.

uniform vec3 farbe : source_color = vec3(0.5, 0.8, 0.8);
uniform float hoehe = 26.0;

varying float oben;

void vertex() {
	oben = VERTEX.y / hoehe + 0.5;
}

void fragment() {
	ALBEDO = farbe;
	ALPHA = 0.85 * (1.0 - smoothstep(0.45, 1.0, oben));
	FOG = vec4(0.0);
}
