shader_type sky;
// Der eine Himmel für alles: Abendhimmel auf den Planeten und Sternenhimmel im Weltraum. Was man sieht, bestimmen nur
// die Werte aus planetenstil.gd. Die Wolken sind echte Modelle (himmelsdeko.gd), hier gibt es nur Farben.

uniform vec3 horizont : source_color = vec3(0.96, 0.69, 0.53);
uniform vec3 mitte : source_color = vec3(0.96, 0.75, 0.70);
uniform vec3 oben : source_color = vec3(0.99, 0.89, 0.84);
/// Farbe und Größe der Sonnenscheibe und wie weit ihr Schein reicht. Größe 0 schaltet sie aus.
uniform vec3 sonnenfarbe : source_color = vec3(1.0, 0.72, 0.42);
uniform float sonnengroesse = 0.045;
uniform float sonnenschein = 0.5;
/// 0 ist Tag, 1 zeigt Sterne.
uniform float sterne : hint_range(0.0, 1.0) = 0.0;
uniform vec3 stern_kalt : source_color = vec3(0.80, 0.88, 1.0);
uniform vec3 stern_warm : source_color = vec3(1.0, 0.85, 0.72);
// Noch offen: Sind andere Planeten am Himmel zu sehen? Bis dahin bleibt der eine von früher, nur blass. 0 schaltet ihn aus.
uniform float mond : hint_range(0.0, 1.0) = 1.0;
uniform vec3 mondfarbe : source_color = vec3(1.0, 0.95, 0.90);
uniform vec3 mond_richtung = vec3(-0.6, 0.38, -0.75);
uniform float mond_groesse = 0.085;

float zufall(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void sky() {
	vec3 blick = EYEDIR;
	float hoehe = max(blick.y, 0.0);
	vec3 farbe = mix(horizont, mitte, smoothstep(0.0, 0.22, hoehe));
	farbe = mix(farbe, oben, smoothstep(0.12, 0.75, hoehe));
	if (sterne > 0.0) {
		// Im All gibt es kein Unten: Der Schimmer am Horizont läuft nach beiden Seiten gleich aus.
		farbe = mix(farbe, mix(mix(horizont, mitte, smoothstep(0.0, 0.22, abs(blick.y))), oben, smoothstep(0.1, 0.7, abs(blick.y))), sterne);
		// Der Himmel ist in kleine Zellen geteilt, in einigen davon leuchtet ein Stern.
		vec3 raster = blick * 70.0;
		vec3 zelle = floor(raster);
		if (zufall(zelle) > 0.965) {
			float hell = smoothstep(0.32, 0.0, length(fract(raster) - 0.5)) * (0.4 + 0.6 * zufall(zelle + 7.0));
			farbe += sterne * hell * mix(stern_kalt, stern_warm, zufall(zelle + 3.0));
		}
	}
	vec3 weg = blick - normalize(mond_richtung);
	if (mond > 0.0 && length(weg) < mond_groesse) {
		farbe = mix(farbe, mondfarbe, 0.5 * mond * smoothstep(-0.1, 0.12, dot(weg, vec3(0.5, 0.7, 0.3))));
	}
	if (LIGHT0_ENABLED && sonnengroesse > 0.0) {
		float abstand = length(blick - LIGHT0_DIRECTION);
		// Ein weiter Schein, ein enger Hof und die Scheibe mit klarem Rand.
		farbe = mix(farbe, sonnenfarbe, sonnenschein * exp(-abstand * abstand * 3.5) * 0.75);
		farbe = mix(farbe, sonnenfarbe * 1.25, sonnenschein * exp(-max(abstand - sonnengroesse, 0.0) * 14.0) * 0.8);
		farbe = mix(farbe, mix(sonnenfarbe, vec3(1.0, 0.93, 0.78), 0.45) * 1.5, smoothstep(sonnengroesse, sonnengroesse * 0.94, abstand));
	}
	COLOR = farbe;
}
