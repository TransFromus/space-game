shader_type sky;
// Sternenhimmel mit einem großen Planeten am Horizont.

uniform vec3 planet_richtung = vec3(-0.6, 0.28, -0.75);
uniform float planet_groesse = 0.22;
uniform vec3 unten : source_color = vec3(0.006, 0.009, 0.014);
uniform vec3 oben : source_color = vec3(0.015, 0.024, 0.035);
uniform vec3 stern_kalt : source_color = vec3(0.7, 0.8, 1.0);
uniform vec3 stern_warm : source_color = vec3(1.0, 0.85, 0.7);
uniform vec3 planet_dunkel : source_color = vec3(0.13, 0.29, 0.37);
uniform vec3 planet_hell : source_color = vec3(0.24, 0.42, 0.50);

float zufall(vec3 p) {
	return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void sky() {
	vec3 blick = EYEDIR;
	vec3 farbe = mix(unten, oben, smoothstep(-0.2, 0.6, blick.y));

	// Der Himmel ist in kleine Zellen geteilt, in einigen davon leuchtet ein Stern.
	vec3 raster = blick * 70.0;
	vec3 zelle = floor(raster);
	float glueck = zufall(zelle);
	if (glueck > 0.965) {
		float abstand = length(fract(raster) - 0.5);
		float hell = smoothstep(0.32, 0.0, abstand) * (0.4 + 0.6 * zufall(zelle + 7.0));
		farbe += hell * mix(stern_kalt, stern_warm, zufall(zelle + 3.0));
	}

	vec3 mitte = normalize(planet_richtung);
	float rand = length(blick - mitte);
	if (dot(blick, mitte) > 0.0 && rand < planet_groesse) {
		float streifen = 0.5 + 0.5 * sin((blick.y - mitte.y) * 90.0 + sin(blick.x * 12.0));
		vec3 planet = mix(planet_dunkel, planet_hell, streifen);
		// Eine Seite liegt im Schatten, das macht aus dem Kreis eine Kugel.
		float licht = smoothstep(-0.18, 0.2, dot(blick - mitte, vec3(0.5, 0.7, 0.3)));
		farbe = mix(farbe, planet * (0.08 + 0.92 * licht), smoothstep(planet_groesse, planet_groesse - 0.004, rand));
	}
	COLOR = farbe;
}
