shader_type spatial;
render_mode cull_disabled, specular_disabled, world_vertex_coords;
// Bäume, Pflanzen und Steine aus werkzeuge/natur.py. Blätter wiegen sich im Wind und lassen Sonne durch.
//
// Farbe an den Ecken: rgb, a sagt, wie viel Himmel man von dort sieht. UV.x ist die Bewegung im Wind,
// UV.y das Durchlicht (0 bei Holz und Stein, 1 bei Blättern).

#include "res://shader/hoehlenlicht.gdshaderinc"

uniform float wind : hint_range(0.0, 3.0) = 1.0;
uniform vec3 schmutzfarbe : source_color = vec3(0.45, 0.30, 0.22);
/// 1 heißt verunreinigt: braune Flecken über dem ganzen Modell (rohstoff.gd).
instance uniform float unrein : hint_range(0.0, 1.0) = 0.0;
/// In einer Höhle ist dunkel 1, und statt des Himmels zählt das Licht der Höhle (hoehlen.gd).
instance uniform float dunkel : hint_range(0.0, 1.0) = 0.0;
instance uniform float tageslicht : hint_range(0.0, 1.0) = 1.0;

varying vec3 farbe;
varying vec3 ort;
varying float oben;
varying float erz;

/// So viel heller ist Erz als alles andere.
const float ERZSCHIMMER = 0.22;

// Siehe lack.gdshader: Der einfache Renderer erwartet die Farbe so, wie der Bildschirm sie zählt.
vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

void vertex() {
	vec3 fuss = MODEL_MATRIX[3].xyz;
	farbe = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb));
	// Kein Baum hat genau dieselbe Farbe wie der nächste.
	vec2 zufall = fract(sin(vec2(dot(fuss.xz, vec2(12.99, 78.23)), dot(fuss.xz, vec2(39.35, 11.13)))) * 43758.55);
	farbe *= mix(vec3(1.0), mix(vec3(0.88, 0.95, 0.97), vec3(1.14, 1.04, 0.90), zufall.x) * mix(0.93, 1.07, zufall.y), 0.25 + 0.75 * UV.y);
	// Langsame Böen für die ganze Pflanze, dazu ein schnelles Zittern jedes Blatts.
	float boee = sin(TIME * 0.9 + fuss.x * 0.13 + fuss.z * 0.1) + 0.5 * sin(TIME * 2.3 + fuss.z * 0.31);
	vec3 zittern = sin(TIME * vec3(3.1, 4.3, 3.7) + VERTEX.yzx * 2.7);
	VERTEX += (vec3(0.075, 0.0, 0.05) * boee + zittern * 0.018) * UV.x * wind;
	ort = VERTEX - fuss;
	oben = NORMAL.y;
	// Erz trägt in UV.y genau 0,03 (ERZ in werkzeuge/natur.py).
	erz = 1.0 - step(0.005, abs(UV.y - 0.03));
}

void fragment() {
	vec3 f = farbe;
	float fleck = smoothstep(-0.35, 0.75, sin(ort.x * 3.7 + 1.3 * sin(ort.y * 2.9)) + sin(ort.z * 4.1 + 1.1 * sin(ort.y * 3.3 + ort.x)));
	f = mix(f, schmutzfarbe * (0.55 + dot(f, vec3(0.8))), unrein * mix(0.55, 0.92, fleck));
	ALBEDO = abgeben(f);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	// Auch mitten in der Krone kommt noch etwas Himmelslicht an, sonst wäre sie von unten schwarz.
	AO = mix(0.55, 1.0, COLOR.a) * (1.0 - dunkel);
	AO_LIGHT_AFFECT = 0.35 * (1.0 - dunkel);
	EMISSION = abgeben(f * hoehlenlicht(tageslicht) * COLOR.a * (0.85 + 0.15 * oben) * dunkel + f * erz * ERZSCHIMMER * (1.0 - 0.7 * dunkel));
	BACKLIGHT = abgeben(f * 0.55 * UV.y);
	// Beide Seiten eines Blatts bekommen dasselbe Licht.
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}
