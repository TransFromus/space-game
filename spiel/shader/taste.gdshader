shader_type spatial;
render_mode cull_back, specular_disabled;
// Die flachen Tasten im Cockpit (skripte/tastenplatte.gd). Alle Tasten einer Platte sind ein einziges Netz mit vielen Kopien.
// Jede Kopie hat ihre eigene Farbe, und INSTANCE_CUSTOM.x sagt, wie stark sie von innen leuchtet.

#include "res://shader/innenlicht.gdshaderinc"

/// Das Licht im Raum an dieser Stelle (skripte/raumlicht.gd)
instance uniform vec3 raum_oben = vec3(0.0);
instance uniform vec3 raum_seite = vec3(0.0);
instance uniform vec3 raum_unten = vec3(0.0);
instance uniform float dunkel : hint_range(0.0, 1.0) = 1.0;

varying vec3 lack;
varying vec3 richtung;
varying float glut;

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

vec3 linear(vec3 farbe) {
	return mix(farbe / 12.92, pow((farbe + 0.055) / 1.055, vec3(2.4)), step(0.04045, farbe));
}

void vertex() {
	lack = linear(COLOR.rgb);
	richtung = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	// Oben leuchtet eine Taste am hellsten, an den Rändern weniger.
	glut = INSTANCE_CUSTOM.x * (NORMAL.y > 0.9 ? 1.0 : 0.5);
}

void fragment() {
	ALBEDO = abgeben(lack);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	AO = 1.0 - dunkel;
	EMISSION = abgeben(lack * (licht_im_raum(normalize(richtung), raum_oben, raum_seite, raum_unten) + glut));
}
