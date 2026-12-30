shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Der Strahl vom Lasergerät: ein Band von der Mündung bis zum Treffpunkt, das immer zur Kamera zeigt (skripte/laserstrahl.gd).
// In der Mitte ein weicher heller Kern, darum ein Schein in der Farbe des Lasers. Das Muster zeigt, was der Strahl macht:
// Beim Chronostrahl laufen helle Stöße zurück zur Waffe, beim Baumstrahl winden sich zwei Ranken nach vorn.

/// Wie im Licht gerechnet, nicht wie auf dem Bildschirm
uniform vec3 laserfarbe = vec3(0.1, 0.85, 0.8);
/// 0 ohne Laser, 1 Chronostrahl, 2 Baumstrahl
uniform int art = 0;
/// Das Ende von der Mündung aus und die Richtung, in die das Band breit ist
uniform vec3 ende = vec3(0.0, 0.0, -5.0);
uniform vec3 quer = vec3(1.0, 0.0, 0.0);

varying float weg;
/// Halbe Breite des Bandes an dieser Stelle, in Metern
varying float halb;

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

void vertex() {
	weg = UV.y * length(ende);
	// In der Ferne wird das Band breiter, sonst wäre es dort dünner als ein Bildpunkt.
	halb = 0.075 + 0.024 * weg;
	VERTEX = ende * UV.y + quer * (UV.x * 2.0 - 1.0) * halb;
}

void fragment() {
	float seite = UV.x * 2.0 - 1.0;
	float rand = abs(seite);
	float punkt = fwidth(seite);
	float stoss = 0.0;
	float ranke = 0.0;
	if (art == 1) {
		stoss = pow(fract(weg * 1.15 + TIME * 3.2), 5.0);
	} else if (art == 2) {
		float welle = weg * 7.0 - TIME * 9.0;
		for (int i = 0; i < 2; i++) {
			float bogen = welle + float(i) * PI;
			float breite = 0.05 + punkt;
			// Vorn herum ist eine Ranke hell, hinten herum verschwindet sie hinter dem Kern.
			ranke += exp(-pow((seite - sin(bogen) * 0.33) / breite, 2.0)) * (0.55 + 0.45 * cos(bogen));
		}
	} else {
		stoss = 0.35 + 0.25 * sin(TIME * 37.0) * sin(TIME * 23.0);
	}
	float kern = exp(-pow(rand / ((0.0045 + 0.0014 * weg) * (1.0 + stoss) / halb + punkt), 2.0));
	float schein = pow(1.0 - rand, 2.6) * (0.5 + 0.35 * stoss) + pow(1.0 - rand, 9.0) * 0.6;
	// Die Mündung selbst bleibt frei.
	float da = smoothstep(0.0, 0.05, weg);
	vec3 hell = mix(laserfarbe, vec3(1.0, 0.97, 0.9), 0.85);
	ALBEDO = abgeben(laserfarbe * (schein + ranke * 1.1) + hell * kern) * da;
	ALPHA = clamp(schein * 0.6 + kern + ranke * 0.6, 0.0, 1.0) * da;
}
