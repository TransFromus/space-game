shader_type spatial;
render_mode specular_disabled;
// Wie boden.gdshader, aber für die Karte: rund abgeschnitten wie die Wasserscheibe.
// Papier. Wovon wie viel da ist, steht in den Eckpunktfarben (gelaende.gd): rot = Sand, grün = Wald, blau = Fels.

uniform vec3 wiese : source_color = vec3(0.66, 0.72, 0.46);
uniform vec3 wiese_trocken : source_color = vec3(0.80, 0.75, 0.50);
uniform vec3 wald : source_color = vec3(0.50, 0.60, 0.42);
uniform vec3 fels : source_color = vec3(0.62, 0.56, 0.56);
uniform vec3 sand : source_color = vec3(0.90, 0.77, 0.60);
/// So sieht der Grund unter Wasser aus.
uniform vec3 meeresgrund : source_color = vec3(0.45, 0.68, 0.64);

// flat heißt: Der Wert der ersten Ecke gilt für das ganze Dreieck.
varying flat vec4 anteile;
varying flat vec2 ecke;
varying float hoehe;
varying vec2 ort;

float zufall(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	anteile = COLOR;
	ecke = VERTEX.xz;
	hoehe = VERTEX.y;
	ort = VERTEX.xz;
}

void fragment() {
	if (length(ort) > 329.0) {
		discard;
	}
	vec3 flach = normalize(cross(dFdy(VERTEX), dFdx(VERTEX)));
	flach *= sign(dot(flach, NORMAL));
	NORMAL = flach;
	float z = zufall(ecke * 0.37);
	float weit = 0.5 + 0.5 * sin(ecke.x * 0.09 + 1.7 * sin(ecke.y * 0.06)) * sin(ecke.y * 0.08);
	vec3 farbe = mix(wiese, wiese_trocken, clamp(weit * 0.7 + z * 0.3 - 0.1, 0.0, 1.0));
	farbe = mix(farbe, wald, smoothstep(0.3, 0.7, anteile.g + (z - 0.5) * 0.3));
	farbe = mix(farbe, sand, step(0.5, anteile.r + (z - 0.5) * 0.35));
	farbe = mix(farbe, fels, step(0.5, anteile.b + (z - 0.5) * 0.2));
	farbe *= 0.91 + 0.18 * z;
	ALBEDO = mix(meeresgrund, farbe, smoothstep(-1.6, 0.1, hoehe));
	ROUGHNESS = 1.0;
}
