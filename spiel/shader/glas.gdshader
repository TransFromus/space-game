shader_type spatial;
render_mode cull_disabled, specular_disabled, unshaded, depth_draw_never, shadows_disabled;
// Fensterglas: ein Hauch Blau, der am flachen Blickwinkel stärker wird. Die Deckkraft steht in der Eckenfarbe.

void fragment() {
	float schraeg = 1.0 - abs(dot(NORMAL, VIEW));
	ALBEDO = vec3(0.36, 0.55, 0.64);
	ALPHA = COLOR.a * (0.35 + 1.6 * schraeg * schraeg);
}
