shader_type spatial;
render_mode cull_back, specular_disabled;
// Matter, abgenutzter Lack für alle selbst gebauten Modelle. Das Licht der Lampen ist im Modell eingerechnet
// (werkzeuge/formen.py), so ist es im Raumschiff hell, ohne dass die Grafikkarte viele Lampen rechnen muss.
//
// Farbe an den Ecken: rgb ist der Lack, a sagt, wie viel Himmel man von dort sieht (0 bis 1).
// UV.x ist warmes Lampenlicht, UV.y das blaue Licht von Bildschirmen.

#include "res://shader/hoehlenlicht.gdshaderinc"
#include "res://shader/innenlicht.gdshaderinc"

uniform sampler2D schmutz : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec3 lampenfarbe = vec3(1.0, 0.89, 0.73);
uniform vec3 schirmfarbe = vec3(0.35, 0.86, 0.85);
uniform float lampen : hint_range(0.0, 2.0) = 1.0;
uniform float schirme : hint_range(0.0, 2.0) = 1.0;
/// Damit gehen Feuer und Bildschirm eines einzelnen Geräts an und aus (Modelle.beleuchten).
instance uniform float lampen_an : hint_range(0.0, 2.0) = 1.0;
instance uniform float schirme_an : hint_range(0.0, 2.0) = 1.0;
/// In einer Höhle ist dunkel 1, und statt des Himmels zählt das Licht der Höhle (hoehlen.gd).
/// Im Schiff sagt dunkel, wie wenig Himmel durch die Fenster kommt. tageslicht ist dort -1, denn es ist keine Höhle.
instance uniform float dunkel : hint_range(0.0, 1.0) = 0.0;
instance uniform float tageslicht : hint_range(-1.0, 1.0) = 1.0;
/// Im Schiff kommt hier das Licht der Lampen an: von oben, von den Seiten und von unten (skripte/raumlicht.gd).
instance uniform vec3 raum_oben = vec3(0.0);
instance uniform vec3 raum_seite = vec3(0.0);
instance uniform vec3 raum_unten = vec3(0.0);
/// 0 ist fabrikneu, 1 ist sehr abgenutzt.
uniform float abnutzung : hint_range(0.0, 1.0) = 0.05;
/// Farbslots (skripte/kleidung.gd): Der Spieler wählt slotfarbe. slotvorgabe ist die Farbe, mit der das Modell gebaut ist.
/// Ist eine Stelle im Modell heller oder dunkler als die Vorgabe, bleibt sie das auch in der neuen Farbe.
uniform bool farbslot = false;
/// Beide kommen als Vector3 so herein, wie der Bildschirm sie zählt. Mit source_color wären sie im einfachen Renderer falsch.
uniform vec3 slotfarbe = vec3(1.0);
uniform vec3 slotvorgabe = vec3(1.0);

/// Bemalbar sind nur Wände, Türrahmen und Fensterwände (skripte/anstrich.gd). a ist 0, solange niemand gestrichen hat.
uniform bool bemalbar = false;
instance uniform vec4 anstrich = vec4(0.0);
/// Welches Muster darauf ist. Die Zahl ist die Reihenfolge in anstrich.gd.
instance uniform int muster = 0;

/// Aufgemalte Einzelheiten für das Lasergerät (werkzeuge/lasertextur.py). Im Bild liegen drei Streifen untereinander:
/// das Gerät von links, von rechts und von oben. 0,4 Meter sind eine ganze Bildbreite.
uniform bool bemalt = false;
uniform sampler2D bemalung : filter_linear_mipmap_anisotropic, repeat_disable, hint_default_transparent;

varying vec3 ort;
varying vec3 richtung;
varying vec3 lack;
varying vec3 lampen_im_raum;

// Gerechnet wird mit echter Lichtstärke. Der einfache Renderer (Compatibility) erwartet das Ergebnis so,
// wie der Bildschirm es zählt, der normale (Forward+) nicht.
vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

vec3 linear(vec3 farbe) {
	return mix(farbe / 12.92, pow((farbe + 0.055) / 1.055, vec3(2.4)), step(0.04045, farbe));
}

/// Wo das Muster den zweiten Ton hat (1) und wo den ersten (0). stelle ist in Metern: entlang der Wand und nach oben.
float zweiter_ton(vec2 stelle) {
	if (muster == 1) {
		return step(0.5, fract(stelle.x * 2.0));
	}
	if (muster == 2) {
		return step(fract(stelle.y * 4.0), 0.09);
	}
	if (muster == 3) {
		vec2 ziegel = stelle * vec2(3.0, 7.5);
		ziegel.x += 0.5 * mod(floor(ziegel.y), 2.0);
		vec2 fuge = fract(ziegel);
		return max(step(fuge.x, 0.05), step(fuge.y, 0.12));
	}
	if (muster == 4) {
		vec2 feld = floor(stelle * 3.0);
		return mod(feld.x + feld.y, 2.0);
	}
	if (muster == 5) {
		vec2 reihe = stelle * 4.0;
		reihe.x += 0.5 * mod(floor(reihe.y), 2.0);
		return 1.0 - step(0.24, length(fract(reihe) - 0.5));
	}
	return 0.0;
}

void vertex() {
	ort = VERTEX;
	richtung = NORMAL;
	lampen_im_raum = licht_im_raum(normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz), raum_oben, raum_seite, raum_unten);
	lack = linear(COLOR.rgb);
	bool gestrichen = bemalbar && anstrich.a > 0.5;
	if (farbslot || gestrichen) {
		const vec3 HELL = vec3(0.2126, 0.7152, 0.0722);
		float stufe = dot(lack, HELL) / dot(linear(slotvorgabe), HELL);
		vec3 neu = linear(gestrichen ? anstrich.rgb : slotfarbe);
		// Abgewetzte Kanten sind heller als die Fläche. Bei dunklen Farben sollen sie nicht grell werden.
		lack = neu * min(stufe, 1.0) + max(stufe - 1.0, 0.0) * 0.5 * dot(neu, HELL);
	}
}

void fragment() {
	// Das Muster wird von der Seite aufgelegt, in die die Fläche zeigt.
	vec3 w = abs(richtung);
	vec2 stelle = w.y > max(w.x, w.z) ? ort.xz : (w.x > w.z ? ort.zy : ort.xy);
	vec3 weit = texture(schmutz, stelle * 0.23).rgb;
	vec3 nah = texture(schmutz, stelle * 0.9 + 0.37).rgb;
	vec3 grund = lack;
	if (bemalbar && muster > 0) {
		// Auf hellen Farben ist der zweite Ton dunkler, auf dunklen heller.
		vec3 zweite = dot(grund, vec3(0.2126, 0.7152, 0.0722)) > 0.12 ? grund * 0.62 : grund * 1.5 + 0.05;
		grund = mix(grund, zweite, zweiter_ton(stelle));
	}
	if (bemalt && w.z < max(w.x, w.y) && (w.x > w.y || richtung.y > 0.0)) {
		float streifen = w.x > w.y ? (0.26 - ort.y) / 0.4 + (richtung.x > 0.0 ? 0.375 : 0.0) : (ort.x + 0.05) / 0.4 + 0.75;
		vec4 gemalt = texture(bemalung, vec2((ort.z + 0.23) / 0.4, streifen));
		grund = mix(grund, linear(gemalt.rgb), gemalt.a);
	}
	vec3 farbe = grund * (1.0 + (weit.r - 0.5) * 0.45 * abnutzung + (nah.g - 0.5) * 0.22 * abnutzung);
	// Wo der Lack ab ist, schaut graues Blech heraus.
	float ab = nah.b * smoothstep(0.45, 0.75, weit.r) * abnutzung;
	farbe = mix(farbe, vec3(0.27, 0.27, 0.29), ab * 0.6);
	ALBEDO = abgeben(farbe);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	AO = COLOR.a * (1.0 - dunkel);
	vec3 licht = lampenfarbe * UV.x * lampen * lampen_an + schirmfarbe * UV.y * schirme * schirme_an;
	licht += lampen_im_raum * COLOR.a;
	if (tageslicht >= 0.0) {
		licht += hoehlenlicht(tageslicht) * COLOR.a * (0.85 + 0.15 * richtung.y) * dunkel;
	}
	EMISSION = abgeben(farbe * licht);
}
