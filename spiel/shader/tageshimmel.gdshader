shader_type sky;
// Blauer Himmel mit Sonne und ziehenden Wolken.

uniform vec3 oben : source_color = vec3(0.16, 0.40, 0.75);
uniform vec3 horizont : source_color = vec3(0.66, 0.80, 0.90);
uniform float wolken : hint_range(0.0, 1.0) = 0.5;
uniform vec3 wolke_hell : source_color = vec3(0.98, 0.98, 0.98);
uniform vec3 wolke_dunkel : source_color = vec3(0.72, 0.78, 0.86);
uniform vec3 mondfarbe : source_color = vec3(0.85, 0.88, 0.95);
uniform vec3 sonnenschein : source_color = vec3(1.0, 0.92, 0.79);
// Noch offen: Sind andere Planeten am Himmel zu sehen? Bis dahin bleibt der eine von früher, nur blass.
// 0 schaltet ihn aus.
uniform float planet_sichtbar : hint_range(0.0, 1.0) = 1.0;
uniform vec3 planet_richtung = vec3(-0.6, 0.38, -0.75);
uniform float planet_groesse = 0.085;

float zufall(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float rauschen(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(zufall(i), zufall(i + vec2(1, 0)), f.x),
			mix(zufall(i + vec2(0, 1)), zufall(i + vec2(1, 1)), f.x), f.y);
}

float wolkendichte(vec2 p) {
	float summe = 0.0;
	float staerke = 0.5;
	for (int i = 0; i < 5; i++) {
		summe += rauschen(p) * staerke;
		p = p * 2.03 + 17.0;
		staerke *= 0.5;
	}
	return summe;
}

void sky() {
	vec3 blick = EYEDIR;
	float hoehe = max(blick.y, 0.0);
	vec3 farbe = mix(horizont, oben, pow(hoehe, 0.55));
	vec3 mitte = normalize(planet_richtung);
	float rand = length(blick - mitte);
	if (planet_sichtbar > 0.0 && rand < planet_groesse) {
		float licht = smoothstep(-0.1, 0.12, dot(blick - mitte, vec3(0.5, 0.7, 0.3)));
		farbe = mix(farbe, mondfarbe, 0.5 * licht * planet_sichtbar);
	}
	if (LIGHT0_ENABLED) {
		float sonne = max(dot(blick, LIGHT0_DIRECTION), 0.0);
		farbe += sonnenschein * (pow(sonne, 700.0) * 6.0 + pow(sonne, 24.0) * 0.18);
	}
	if (blick.y > 0.01) {
		vec2 p = blick.xz / (blick.y + 0.12) * 1.6 + TIME * 0.006;
		float d = smoothstep(1.0 - wolken, 1.35 - wolken, wolkendichte(p) * 1.25);
		vec3 weiss = mix(wolke_hell, wolke_dunkel, smoothstep(0.3, 1.0, d) * 0.6);
		farbe = mix(farbe, weiss, d * smoothstep(0.02, 0.25, blick.y) * 0.9);
	}
	COLOR = mix(farbe, horizont * 0.8, smoothstep(0.0, -0.15, blick.y));
}
