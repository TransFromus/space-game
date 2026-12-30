shader_type spatial;
render_mode cull_disabled, specular_disabled, unshaded, depth_draw_never, shadows_disabled;
// Fensterglas: ein Hauch Blau, der am flachen Blickwinkel stärker wird. Die Deckkraft steht in der Eckenfarbe.

/// Wie hell es draußen ist. Bei Nacht schimmert eine Scheibe nicht.
uniform float himmel : hint_range(0.0, 1.0) = 1.0;
/// Scheiben mitten im Schiff bekommen kein Tageslicht. Bei ihnen ist drinnen 1, und sie schimmern nur so hell, wie es
/// davor und dahinter ist (skripte/schleuse.gd).
instance uniform float drinnen : hint_range(0.0, 1.0) = 0.0;
instance uniform vec3 raumlicht = vec3(0.0);

void fragment() {
	float schraeg = 1.0 - abs(dot(NORMAL, VIEW));
	ALBEDO = vec3(0.36, 0.55, 0.64) * mix(vec3(himmel), raumlicht, drinnen);
	ALPHA = COLOR.a * (0.35 + 1.6 * schraeg * schraeg);
}
