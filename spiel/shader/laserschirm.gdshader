shader_type spatial;
render_mode unshaded;
// Der kleine Bildschirm hinten auf dem Lasergerät. Er zeigt das Zeichen des gewählten Lasers, mit einem Rahmen in seiner Farbe.

uniform sampler2D zeichen : filter_linear_mipmap, repeat_disable, hint_default_transparent;
uniform vec3 laserfarbe = vec3(0.1, 0.85, 0.8);
uniform vec3 grund = vec3(0.021, 0.033, 0.05);
/// Breite durch Höhe
uniform float format = 1.25;

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

vec3 linear(vec3 farbe) {
	return mix(farbe / 12.92, pow((farbe + 0.055) / 1.055, vec3(2.4)), step(0.04045, farbe));
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(format, 1.0);
	// Abstand zum Rand mit runden Ecken
	vec2 ecke = abs(p) - vec2(format, 1.0) * 0.5 + 0.12;
	float rand = length(max(ecke, 0.0)) + min(max(ecke.x, ecke.y), 0.0) - 0.12;
	float glatt = fwidth(rand);
	vec3 farbe = grund + laserfarbe * 0.10 * (1.0 - smoothstep(0.0, 0.6, length(p)));
	farbe = mix(farbe, laserfarbe * 0.85, 1.0 - smoothstep(0.022, 0.022 + glatt, abs(rand + 0.055)));
	vec4 bild = texture(zeichen, p / 0.8 + 0.5);
	farbe = mix(farbe, linear(bild.rgb), bild.a);
	ALBEDO = abgeben(farbe);
}
