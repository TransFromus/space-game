shader_type spatial;
render_mode cull_disabled, ambient_light_disabled;
// Fels der Höhlen aus werkzeuge/hoehlen.py. Wie weit das Tageslicht hineinreicht, steht schon im Modell. So wird es
// drinnen dunkel, ohne dass die Grafikkarte dafür rechnen muss, und nur Lampen machen es wieder hell.
//
// Farbe an den Ecken: rgb, a sagt, wie viel Himmel man von dort sieht. UV.x ist das Tageslicht, das bis hierher kommt.
// UV.y und UV2 sind die Abstände zu den Graten des Dreiecks in Metern (9 heißt: keiner). Dort ist der Fels abgestoßen.

#include "res://shader/hoehlenlicht.gdshaderinc"

uniform sampler2D muster : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 kantenfarbe : source_color = vec3(0.86, 0.79, 0.74);
uniform vec3 moos : source_color = vec3(0.47, 0.56, 0.38);
uniform vec3 moos_hell : source_color = vec3(0.64, 0.71, 0.45);
/// Farbe und Dichte des Nebels draußen, setzt umgebung.gd.
uniform vec3 nebelfarbe : source_color = vec3(0.64, 0.75, 0.82);
uniform float nebeldichte = 0.0014;
/// Licht des Himmels draußen am Tor, setzt umgebung.gd.
uniform vec3 himmelslicht = vec3(0.30, 0.34, 0.38);

varying vec3 ort;
varying vec3 richtung;
varying vec3 fels;
varying float offen;

// Siehe lack.gdshader: Der einfache Renderer erwartet die Farbe so, wie der Bildschirm sie zählt.
vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

void vertex() {
	ort = VERTEX;
	richtung = NORMAL;
	fels = mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb));
	// Nur wo man ein Stück Himmel sieht, dürfen Sonne und Himmelslicht hin.
	offen = smoothstep(0.02, 0.14, COLOR.a);
}

void fragment() {
	// Das Muster wird von der Seite aufgelegt, in die die Fläche zeigt.
	vec3 w = abs(richtung);
	vec2 stelle = w.y > max(w.x, w.z) ? ort.xz : (w.x > w.z ? ort.zy : ort.xy);
	float nah = texture(muster, stelle * 0.42).b - 0.5;
	float weit = texture(muster, stelle.yx * 0.09 + 0.3).b - 0.5;
	vec3 farbe = fels * (1.0 + nah * 0.14 + weit * 0.18);
	float kante = min(UV.y, min(UV2.x, UV2.y));
	farbe = mix(farbe, kantenfarbe * (0.92 + nah * 0.3), smoothstep(0.05, 0.015, kante + nah * 0.1 + max(weit, 0.0) * 0.12) * mix(0.26, 0.45, offen));
	// Moos wächst oben auf den Steinen und nur, wo Tageslicht hinkommt.
	vec4 fleck = texture(muster, ort.xz * 0.31) - 0.5;
	float gruen = smoothstep(0.62, 0.74, richtung.y + fleck.g * 0.75) * smoothstep(0.14, 0.3, COLOR.a + fleck.b * 0.25) * smoothstep(0.1, 0.35, ort.y);
	farbe = mix(farbe, mix(moos, moos_hell, clamp(0.5 + fleck.r * 1.8, 0.0, 1.0)), gruen);
	ALBEDO = abgeben(farbe);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	vec3 draussen = himmelslicht * mix(0.7, 1.0, COLOR.a);
	EMISSION = abgeben(farbe * mix(hoehlenlicht(UV.x), draussen, offen));
	// Drinnen stört der Nebel, er zählt erst ab einiger Entfernung.
	FOG = vec4(nebelfarbe, 1.0 - exp(-nebeldichte * max(length(VERTEX) - 25.0, 0.0)));
}

void light() {
	float an = LIGHT_IS_DIRECTIONAL ? offen : 1.0;
	DIFFUSE_LIGHT += max(dot(NORMAL, LIGHT), 0.0) * ATTENUATION * LIGHT_COLOR / PI * an;
}
