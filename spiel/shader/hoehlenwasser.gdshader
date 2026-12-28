shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
// Der stille See in einer Höhle. Farbe a an den Ecken ist die Tiefe in Metern, UV.x das Tageslicht an dieser Stelle.
// Der helle Spalt in der Decke spiegelt sich im Wasser. Das ist nur gerechnet und kostet fast nichts.

#include "res://shader/hoehlenlicht.gdshaderinc"

uniform vec3 flach_farbe : source_color = vec3(0.28, 0.46, 0.47);
uniform vec3 tief_farbe : source_color = vec3(0.05, 0.16, 0.21);
/// Ort des Spalts in der Höhle und seine halbe Breite.
uniform vec3 spalt = vec3(3.4, 7.2, -16.4);
uniform float spaltweite = 1.0;

varying vec3 ort;
varying vec3 auge;

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

float welle(vec2 p) {
	return sin(p.x * 2.1 + TIME * 0.7) + sin(p.y * 2.7 - TIME * 0.6) + 0.6 * sin((p.x + p.y) * 4.3 + TIME * 1.1) + 0.5 * sin((p.x - p.y) * 5.9 - TIME * 0.9);
}

void vertex() {
	ort = VERTEX;
	auge = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	vec2 neigung = vec2(welle(ort.xz + vec2(0.05, 0.0)) - welle(ort.xz - vec2(0.05, 0.0)), welle(ort.xz + vec2(0.0, 0.05)) - welle(ort.xz - vec2(0.0, 0.05))) * 0.05;
	vec3 n = normalize(vec3(-neigung.x, 1.0, -neigung.y));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n, 0.0)).xyz);
	vec3 blick = normalize(ort - auge);
	vec3 zurueck = reflect(blick, n);
	vec2 oben = ort.xz + zurueck.xz * (spalt.y - ort.y) / max(zurueck.y, 0.05) - spalt.xz;
	float hell = smoothstep(spaltweite * 1.5, spaltweite * 0.4, length(oben * vec2(0.8, 1.4))) * 2.6;
	float fresnel = 0.04 + 0.96 * pow(1.0 - clamp(dot(-blick, n), 0.0, 1.0), 5.0);
	float t = 1.0 - exp(-COLOR.a * 2.0);
	vec3 farbe = mix(flach_farbe, tief_farbe, t);
	ALBEDO = abgeben(farbe * 0.5);
	ROUGHNESS = 0.1;
	SPECULAR = 0.5;
	EMISSION = abgeben(farbe * hoehlenlicht(UV.x) + vec3(0.85, 0.95, 1.0) * fresnel * (hell + UV.x * 0.5));
	ALPHA = clamp(smoothstep(0.0, 0.08, COLOR.a) * mix(0.35, 0.9, t) + fresnel * 0.5, 0.0, 1.0);
}
