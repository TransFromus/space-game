shader_type spatial;
render_mode cull_disabled;
// Wasser für Meer und Flüsse. Die Tiefe kommt aus der Höhenkarte des Geländes.

uniform sampler2D hoehen : filter_linear, repeat_disable;
uniform float kartenbreite = 400.0;
uniform vec3 flach_farbe : source_color = vec3(0.36, 0.60, 0.66);
uniform vec3 tief_farbe : source_color = vec3(0.11, 0.27, 0.36);
uniform vec3 schaumfarbe : source_color = vec3(0.90, 0.90, 0.86);

varying vec3 ort;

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

float wellen(vec2 p) {
	return rauschen(p * 0.5 + TIME * vec2(0.35, 0.2)) + 0.6 * rauschen(p * 1.1 - TIME * vec2(0.3, 0.5))
			+ 0.3 * rauschen(p * 2.7 + TIME * vec2(-0.6, 0.7));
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
	float weit = length(CAMERA_POSITION_WORLD - ort);
	float h = wellen(ort.xz);
	vec2 neigung = vec2(wellen(ort.xz + vec2(0.15, 0.0)) - h, wellen(ort.xz + vec2(0.0, 0.15)) - h) / 0.15;
	// Weit weg werden die Wellen ruhiger, sonst flimmert das Wasser.
	neigung *= 0.16 / (1.0 + weit * 0.03);
	NORMAL = normalize((VIEW_MATRIX * vec4(-neigung.x, 1.0, -neigung.y, 0.0)).xyz);

	float t = 1.0 - exp(-max(tiefe, 0.0) * 1.1);
	vec3 farbe = mix(flach_farbe, tief_farbe, t);
	// Schaum am Ufer
	float schaum = smoothstep(0.30, 0.0, tiefe + (h - 0.9) * 0.22) * 0.75;
	ALBEDO = mix(farbe, schaumfarbe, schaum);
	// Der Meeresgrund hört am Rand der Karte auf. Dort wird das Wasser undurchsichtig, damit man aus der Luft keine Kante sieht.
	vec2 zum_rand = abs(karte - 0.5) * 2.0;
	float draussen = smoothstep(0.85, 0.99, max(zum_rand.x, zum_rand.y));
	ALPHA = clamp(mix(mix(0.45, 0.93, t), 1.0, draussen) + schaum * 0.4, 0.0, 1.0);
	ROUGHNESS = 0.85;
	SPECULAR = 0.15;
}
