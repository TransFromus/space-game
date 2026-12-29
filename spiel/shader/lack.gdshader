shader_type spatial;
render_mode cull_back, specular_disabled;
// Matter, abgenutzter Lack für alle selbst gebauten Modelle. Das Licht der Lampen ist im Modell eingerechnet
// (werkzeuge/formen.py), so ist es im Raumschiff hell, ohne dass die Grafikkarte viele Lampen rechnen muss.
//
// Farbe an den Ecken: rgb ist der Lack, a sagt, wie viel Himmel man von dort sieht (0 bis 1).
// UV.x ist warmes Lampenlicht, UV.y das blaue Licht von Bildschirmen.

#include "res://shader/hoehlenlicht.gdshaderinc"

uniform sampler2D schmutz : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec3 lampenfarbe = vec3(1.0, 0.89, 0.73);
uniform vec3 schirmfarbe = vec3(0.35, 0.86, 0.85);
uniform float lampen : hint_range(0.0, 2.0) = 1.0;
uniform float schirme : hint_range(0.0, 2.0) = 1.0;
/// Damit gehen Feuer und Bildschirm eines einzelnen Geräts an und aus (Modelle.beleuchten).
instance uniform float lampen_an : hint_range(0.0, 2.0) = 1.0;
instance uniform float schirme_an : hint_range(0.0, 2.0) = 1.0;
/// In einer Höhle ist dunkel 1, und statt des Himmels zählt das Licht der Höhle (hoehlen.gd).
instance uniform float dunkel : hint_range(0.0, 1.0) = 0.0;
instance uniform float tageslicht : hint_range(0.0, 1.0) = 1.0;
/// 0 ist fabrikneu, 1 ist sehr abgenutzt.
uniform float abnutzung : hint_range(0.0, 1.0) = 0.22;

varying vec3 ort;
varying vec3 richtung;
varying vec3 lack;

// Gerechnet wird mit echter Lichtstärke. Der einfache Renderer (Compatibility) erwartet das Ergebnis so,
// wie der Bildschirm es zählt, der normale (Forward+) nicht.
vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

void vertex() {
	ort = VERTEX;
	richtung = NORMAL;
	lack = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb));
}

void fragment() {
	// Das Muster wird von der Seite aufgelegt, in die die Fläche zeigt.
	vec3 w = abs(richtung);
	vec2 stelle = w.y > max(w.x, w.z) ? ort.xz : (w.x > w.z ? ort.zy : ort.xy);
	vec3 weit = texture(schmutz, stelle * 0.23).rgb;
	vec3 nah = texture(schmutz, stelle * 0.9 + 0.37).rgb;
	vec3 farbe = lack * (1.0 + (weit.r - 0.5) * 0.45 * abnutzung + (nah.g - 0.5) * 0.22 * abnutzung);
	// Wo der Lack ab ist, schaut graues Blech heraus.
	float ab = nah.b * smoothstep(0.45, 0.75, weit.r) * abnutzung;
	farbe = mix(farbe, vec3(0.27, 0.27, 0.29), ab * 0.6);
	ALBEDO = abgeben(farbe);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	AO = COLOR.a * (1.0 - dunkel);
	vec3 licht = lampenfarbe * UV.x * lampen * lampen_an + schirmfarbe * UV.y * schirme * schirme_an;
	licht += hoehlenlicht(tageslicht) * COLOR.a * (0.85 + 0.15 * richtung.y) * dunkel;
	EMISSION = abgeben(farbe * licht);
}
