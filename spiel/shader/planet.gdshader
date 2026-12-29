shader_type spatial;
// Ein Planet aus dem Weltraum gesehen: Meer, Land, Schnee, Wolken und ein heller Rand.
// Ohne Änderungen ist es der erdähnliche erste Planet. Die Kugel besteht aus ebenen Dreiecken (Planeten.kugel), jedes hat eine Farbe.

uniform vec3 meer_tief : source_color = vec3(0.23, 0.55, 0.61);
uniform vec3 meer_flach : source_color = vec3(0.50, 0.80, 0.76);
uniform vec3 land_tief : source_color = vec3(0.60, 0.69, 0.47);
uniform vec3 land_hoch : source_color = vec3(0.87, 0.77, 0.60);
uniform vec3 rand : source_color = vec3(0.98, 0.78, 0.66);
uniform vec3 schnee : source_color = vec3(1.0, 0.96, 0.91);
uniform float wolken : hint_range(0.0, 1.0) = 0.9;
// Verschiebt das Muster, damit jeder Planet andere Kontinente hat.
uniform float versatz = 0.0;

// Die Mitte des Dreiecks. Bei einer Kugel zeigt seine Senkrechte genau dorthin.
varying flat vec3 ort;

float zufall(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float rauschen(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
			mix(mix(zufall(i), zufall(i + vec3(1, 0, 0)), f.x), mix(zufall(i + vec3(0, 1, 0)), zufall(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(zufall(i + vec3(0, 0, 1)), zufall(i + vec3(1, 0, 1)), f.x), mix(zufall(i + vec3(0, 1, 1)), zufall(i + vec3(1, 1, 1)), f.x), f.y),
			f.z);
}

float gebirge(vec3 p) {
	float summe = 0.0;
	float staerke = 0.5;
	for (int i = 0; i < 3; i++) {
		summe += rauschen(p) * staerke;
		p = p * 2.07 + 11.3;
		staerke *= 0.5;
	}
	return summe;
}

void vertex() {
	ort = NORMAL;
}

void fragment() {
	float h = gebirge(ort * 3.2 + versatz);
	float land = step(0.505, h);
	vec3 gruen = mix(land_tief, land_hoch, smoothstep(0.55, 0.68, h));
	vec3 farbe = mix(mix(meer_tief, meer_flach, smoothstep(0.40, 0.5, h)), gruen, land);
	farbe = mix(farbe, schnee, smoothstep(0.80, 0.9, abs(ort.y) + (h - 0.5) * 0.4));
	float wolke = wolken * smoothstep(0.50, 0.68, gebirge(ort * vec3(2.6, 5.0, 2.6) + 40.0 + versatz + TIME * 0.01));
	farbe = mix(farbe, schnee, wolke);
	float kante = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = mix(farbe, rand, kante * 0.45);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
