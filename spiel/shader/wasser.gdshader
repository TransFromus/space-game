shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Wasser für Meer, Seen und Flüsse. Die Oberfläche besteht aus Dreiecken, die sich mit den Wellen neigen. Sie werden
// hier nur gerechnet: Die Fläche selbst bleibt eben und hat nur zwei Dreiecke. Die Tiefe kommt aus der Höhenkarte.

uniform sampler2D hoehen : filter_linear, repeat_disable;
uniform float kartenbreite = 400.0;
uniform vec3 flach_farbe : source_color = vec3(0.56, 0.84, 0.78);
uniform vec3 tief_farbe : source_color = vec3(0.20, 0.56, 0.60);
uniform vec3 schaumfarbe : source_color = vec3(1.0, 0.97, 0.92);
/// Kantenlänge eines Dreiecks in Metern.
uniform float kachel = 1.7;
/// Diese drei setzt umgebung.gd.
uniform vec3 himmel : source_color = vec3(0.96, 0.75, 0.70);
uniform vec3 sonnenfarbe : source_color = vec3(1.0, 0.65, 0.36);
uniform vec3 zur_sonne = vec3(0.4, 0.3, 0.86);

varying vec3 ort;

/// Wie hoch eine Ecke gerade steht. Nur lange Wellen, dazu schaukelt jede Ecke ein wenig für sich. Kurze Wellen passen nicht
/// auf die Dreiecke: Sie ergaben gleichmäßige Streifen, die über das ganze Wasser liefen.
float welle(vec2 nummer, vec2 p) {
	float eigen = fract(sin(dot(nummer, vec2(127.1, 311.7))) * 43758.5453) * 6.2832;
	return 0.5 * sin(dot(p, vec2(0.31, 0.17)) + TIME * 0.9) + 0.35 * sin(dot(p, vec2(-0.22, 0.47)) + TIME * 1.2)
			+ 0.2 * sin(dot(p, vec2(0.61, -0.42)) - TIME * 1.4) + 0.3 * sin(eigen + TIME * 1.1);
}

void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 karte = ort.xz / kartenbreite + 0.5;
	float tiefe = ort.y - texture(hoehen, karte).r;
	if (karte.x < 0.0 || karte.y < 0.0 || karte.x > 1.0 || karte.y > 1.0) {
		tiefe = 9.0;
	}
	// In welchem gleichseitigen Dreieck liegt dieser Punkt? a, b und c sind seine Ecken.
	vec2 p = ort.xz / kachel;
	vec2 feld = floor(p + (p.x + p.y) * 0.366025);
	vec2 a = feld - (feld.x + feld.y) * 0.211325;
	vec2 zur_seite = (p - a).x > (p - a).y ? vec2(1.0, 0.0) : vec2(0.0, 1.0);
	vec2 b = a + zur_seite - 0.211325;
	vec2 c = a + 0.57735;
	float ha = welle(feld, a * kachel);
	float hb = welle(feld + zur_seite, b * kachel);
	float hc = welle(feld + 1.0, c * kachel);
	vec3 n = normalize(cross(vec3((b - a) * kachel, hb - ha).xzy, vec3((c - a) * kachel, hc - ha).xzy));
	n *= sign(n.y);
	// Zur Ferne hin werden die Dreiecke flacher, bis das Wasser ganz glatt ist. Sonst flimmert es und wirkt unruhig.
	float nah = 1.0 - smoothstep(0.03, 0.28, length(fwidth(p)));
	n = normalize(mix(vec3(0.0, 1.0, 0.0), n, 0.5 * nah));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);

	float t = 1.0 - exp(-max(tiefe, 0.0) * 0.55);
	vec3 farbe = mix(flach_farbe, tief_farbe, t) * (1.0 + 0.10 * nah * (ha + hb + hc) / 3.0);
	// Flach über das Wasser geschaut, spiegelt es den Himmel, zur Sonne hin ihren warmen Schein.
	vec3 blick = normalize(ort - CAMERA_POSITION_WORLD);
	float fresnel = pow(1.0 - clamp(dot(-blick, n), 0.0, 1.0), 4.0);
	float glanz = pow(max(dot(reflect(blick, n), normalize(zur_sonne)), 0.0), 24.0);
	farbe = mix(farbe, himmel, fresnel * 0.7);
	farbe = mix(farbe, sonnenfarbe * 1.15, glanz * 0.6);
	// Schaum: ein breiter Saum am Ufer und davor eine schmale Welle, die langsam anläuft.
	float zappeln = 0.10 * sin(ort.x * 0.9 + TIME * 0.8) + 0.10 * sin(ort.z * 1.1 - TIME * 0.7) + 0.05 * (ha + hb + hc) / 3.0;
	float rand = tiefe + zappeln;
	float weich = fwidth(rand) + 0.01;
	float schaum = 1.0 - smoothstep(0.22 - weich, 0.22 + weich, rand);
	float lauf = 0.95 - 0.55 * fract(TIME * 0.09);
	schaum = max(schaum, (1.0 - smoothstep(0.05, 0.05 + weich, abs(rand - lauf))) * 0.75 * smoothstep(0.0, 0.25, fract(TIME * 0.09)) * nah);
	farbe = mix(farbe, schaumfarbe, schaum);
	// Ein Teil der Farbe leuchtet von selbst, damit das warme Abendlicht das Türkis nicht grau macht.
	ALBEDO = farbe * 0.55;
	EMISSION = (OUTPUT_IS_SRGB ? pow(farbe, vec3(1.0 / 2.2)) : farbe) * 0.5;
	// Der Meeresgrund hört am Rand der Karte auf. Dort wird das Wasser undurchsichtig, damit man aus der Luft keine Kante sieht.
	vec2 zum_rand = abs(karte - 0.5) * 2.0;
	float draussen = smoothstep(0.85, 0.99, max(zum_rand.x, zum_rand.y));
	ALPHA = clamp(mix(mix(0.5, 0.95, t), 1.0, draussen) + schaum * 0.5 + glanz * 0.3, 0.0, 1.0);
	ROUGHNESS = 1.0;
}
