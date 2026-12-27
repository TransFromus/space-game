shader_type spatial;
// Der erdähnliche Planet aus dem Weltraum gesehen: Meer, Land, Schnee, Wolken und blauer Rand.

varying vec3 ort;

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
	for (int i = 0; i < 6; i++) {
		summe += rauschen(p) * staerke;
		p = p * 2.07 + 11.3;
		staerke *= 0.5;
	}
	return summe;
}

void vertex() {
	ort = normalize(VERTEX);
}

void fragment() {
	float h = gebirge(ort * 3.2);
	float land = smoothstep(0.50, 0.515, h);
	vec3 gruen = mix(vec3(0.16, 0.30, 0.09), vec3(0.42, 0.38, 0.22), smoothstep(0.55, 0.68, h));
	vec3 farbe = mix(mix(vec3(0.01, 0.06, 0.16), vec3(0.03, 0.20, 0.30), smoothstep(0.40, 0.5, h)), gruen, land);
	farbe = mix(farbe, vec3(0.9), smoothstep(0.80, 0.9, abs(ort.y) + (h - 0.5) * 0.4));
	float wolken = smoothstep(0.50, 0.68, gebirge(ort * vec3(4.0, 7.0, 4.0) + 40.0 + TIME * 0.01));
	farbe = mix(farbe, vec3(0.95), wolken * 0.9);
	float rand = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = mix(farbe, vec3(0.35, 0.6, 1.0), rand * 0.7);
	EMISSION = vec3(0.12, 0.3, 0.7) * rand * 0.5;
	ROUGHNESS = mix(0.35, 0.95, max(land, wolken));
	SPECULAR = 0.3;
}
