shader_type spatial;
// Bodenfarbe: Wiese, Waldboden, Fels und Sand. Wie viel wovon, steht in den Eckpunktfarben:
// rot = Sand, grün = Wald, blau = Fels.

uniform sampler2D muster : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 wiese : source_color = vec3(0.42, 0.60, 0.25);
uniform vec3 wiese_trocken : source_color = vec3(0.60, 0.64, 0.30);
uniform vec3 wald : source_color = vec3(0.30, 0.36, 0.18);
uniform vec3 fels : source_color = vec3(0.50, 0.49, 0.47);
uniform vec3 sand : source_color = vec3(0.80, 0.72, 0.52);

varying vec3 ort;

void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 nah = texture(muster, ort.xz / 4.0);
	vec4 fern = texture(muster, ort.zx / 23.0);
	vec4 m = mix(nah, fern, 0.4) - 0.5;
	// Das Muster verschiebt auch die Grenzen, so gehen die Böden ausgefranst ineinander über.
	float s = smoothstep(0.35, 0.65, COLOR.r + m.a * 0.5);
	float w = smoothstep(0.3, 0.7, COLOR.g + m.g * 0.6);
	float f = smoothstep(0.35, 0.6, COLOR.b + m.b * 0.5);
	vec3 farbe = mix(wiese, wiese_trocken, clamp(fern.r * 1.6 - 0.45, 0.0, 1.0) * 0.55) * (1.0 + m.r * 0.9);
	farbe = mix(farbe, wald * (1.0 + m.g * 1.1), w);
	farbe = mix(farbe, sand * (1.0 + m.a * 0.5), s);
	farbe = mix(farbe, fels * (1.0 + m.b * 1.1), f);
	// Unter Wasser wird der Boden dunkler.
	farbe *= mix(0.55, 1.0, smoothstep(-1.2, 0.15, ort.y));
	ALBEDO = farbe;
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
	// Kantige Flächen für den Low-Poly-Look, etwas abgemildert.
	vec3 flach = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	flach *= sign(dot(flach, NORMAL));
	NORMAL = normalize(mix(NORMAL, flach, 0.75));
}
