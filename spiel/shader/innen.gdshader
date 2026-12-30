shader_type spatial;
render_mode cull_back, specular_disabled, fog_disabled;
// Wände, Möbel und Türen im Raumschiff. Das Licht jeder Lampe ist vorher ausgerechnet (werkzeuge/schiff.py), für jeden
// Stromkreis getrennt. Der Schalter an der Wand ändert hier nur eine Zahl. So geht kein Licht durch eine Wand, und wo
// keine Lampe hinkommt, ist es dunkel. Die Sonne scheint dagegen wirklich durch die Fenster, mit Schatten.
//
// Schatten aus der Grafikkarte sind dicht hinter einer Wand ungenau, dort bliebe ein heller Rand. Deshalb fragt sonne() für jede
// Stelle nach: Führt der gerade Weg zur Sonne durch ein Fenster oder die offene Luke? Wenn nicht, ist dort keine Sonne.
// Auch der Nebel bleibt draußen (fog_disabled), er wäre in einem dunklen Raum ein heller Schleier.
//
// Farbe an den Ecken: rgb ist der Lack, a sagt, wie viel Himmel man von dort durch die Fenster sieht (0 bis 1).
// UV, UV2 und CUSTOM0 bis CUSTOM2 sind zusammen 16 Zahlen: das Licht der 16 Stromkreise (skripte/raumlicht.gd).

#include "res://shader/innenlicht.gdshaderinc"

uniform sampler2D schmutz : filter_linear_mipmap, repeat_enable, hint_default_white;
/// 0 ist fabrikneu, 1 ist sehr abgenutzt.
uniform float abnutzung : hint_range(0.0, 1.0) = 0.05;
/// Farbe und Stärke jedes Kreises. Der letzte ist keine Lampe, sondern der Himmel, der durch die offene Luke hereinkommt.
uniform vec3 kreis[16];
/// Wie viel vom Himmel hinter den Fenstern hier ankommt. Schleuse und Bad haben keine, dort kommt er nur durch die offene Tür.
uniform float fensterlicht = 1.0;
/// Aus der Welt ins Schiff, denn es fliegt und liegt schief.
uniform mat4 ins_schiff;
/// Die Öffnungen des Schiffs. fenster: innere und äußere Seite der Wand, dann Mitte und halbe Breite der Öffnung.
/// fensterhoehe: Mitte und halbe Höhe, und 1, wenn die Wand quer zum Schiff steht. Die Zahlen stehen in raumlicht.gd.
uniform vec4 fenster[7];
uniform vec3 fensterhoehe[7];

varying vec3 ort;
varying vec3 richtung;
varying vec3 lack;
varying vec3 lampen;
varying float himmel;
varying vec3 im_schiff;

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

vec3 linear(vec3 farbe) {
	return mix(farbe / 12.92, pow((farbe + 0.055) / 1.055, vec3(2.4)), step(0.04045, farbe));
}

float sonne(vec3 zur_sonne) {
	for (int i = 0; i < 7; i++) {
		bool quer = fensterhoehe[i].z > 0.5;
		float schritt = quer ? zur_sonne.z : zur_sonne.x;
		if (schritt * fenster[i].x <= 0.0) {
			continue;
		}
		// Wo der Weg zur Sonne die innere und die äußere Seite der Wand trifft
		vec2 weit = max((fenster[i].xy - (quer ? im_schiff.z : im_schiff.x)) / schritt, 0.0);
		vec3 innen = im_schiff + zur_sonne * weit.x;
		vec3 aussen = im_schiff + zur_sonne * weit.y;
		vec2 seite = abs((quer ? vec2(innen.x, aussen.x) : vec2(innen.z, aussen.z)) - fenster[i].z) - fenster[i].w;
		vec2 hoch = abs(vec2(innen.y, aussen.y) - fensterhoehe[i].x) - fensterhoehe[i].y;
		if (max(max(seite.x, seite.y), max(hoch.x, hoch.y)) < 0.02) {
			return 1.0;
		}
	}
	return 0.0;
}

void vertex() {
	ort = VERTEX;
	im_schiff = (ins_schiff * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	richtung = NORMAL;
	lack = linear(COLOR.rgb);
	lampen = kreis[0] * UV.x + kreis[1] * UV.y + kreis[2] * UV2.x + kreis[3] * UV2.y
			+ kreis[4] * CUSTOM0.x + kreis[5] * CUSTOM0.y + kreis[6] * CUSTOM0.z + kreis[7] * CUSTOM0.w
			+ kreis[8] * CUSTOM1.x + kreis[9] * CUSTOM1.y + kreis[10] * CUSTOM1.z + kreis[11] * CUSTOM1.w
			+ kreis[12] * CUSTOM2.x + kreis[13] * CUSTOM2.y + kreis[14] * CUSTOM2.z;
	lampen *= HELLSTES;
	himmel = COLOR.a * fensterlicht + kreis[15].x * CUSTOM2.w * HELLSTES;
}

void fragment() {
	// Der Schmutz wird von der Seite aufgelegt, in die die Fläche zeigt, genau wie in lack.gdshader.
	vec3 w = abs(richtung);
	vec2 stelle = w.y > max(w.x, w.z) ? ort.xz : (w.x > w.z ? ort.zy : ort.xy);
	vec3 weit = texture(schmutz, stelle * 0.23).rgb;
	vec3 nah = texture(schmutz, stelle * 0.9 + 0.37).rgb;
	vec3 farbe = lack * (1.0 + (weit.r - 0.5) * 0.45 * abnutzung + (nah.g - 0.5) * 0.22 * abnutzung);
	float ab = nah.b * smoothstep(0.45, 0.75, weit.r) * abnutzung;
	farbe = mix(farbe, vec3(0.27, 0.27, 0.29), ab * 0.6);
	ALBEDO = abgeben(farbe);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	AO = min(himmel * VON_DRAUSSEN, 1.0);
	EMISSION = abgeben(farbe * lampen);
}

void light() {
	float staerke = ATTENUATION * max(dot(NORMAL, LIGHT), 0.0) / PI;
	if (LIGHT_IS_DIRECTIONAL && staerke > 0.0) {
		staerke *= sonne(normalize(mat3(ins_schiff) * (INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz));
	}
	DIFFUSE_LIGHT += LIGHT_COLOR * staerke;
}
