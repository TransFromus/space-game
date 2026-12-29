shader_type spatial;
render_mode specular_disabled, shadows_disabled;
// Kantige Wolken und schwebende Felsen über dem Meer (himmelsdeko.gd). Der Dunst färbt sie nur zum Teil ein.

uniform vec3 nebelfarbe : source_color = vec3(0.95, 0.71, 0.59);
uniform float nebeldichte = 0.0028;
/// Welcher Teil des Dunstes ankommt.
uniform float dunst = 0.3;

void vertex() {
	COLOR.rgb = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb));
}

void fragment() {
	vec3 farbe = COLOR.rgb;
	ALBEDO = OUTPUT_IS_SRGB ? pow(farbe, vec3(1.0 / 2.2)) : farbe;
	ROUGHNESS = 1.0;
	// So wirken sie auch im Gegenlicht noch weich und hell.
	EMISSION = ALBEDO * 0.28;
	FOG = vec4(nebelfarbe, 1.0 - exp(-nebeldichte * dunst * length(VERTEX)));
}
