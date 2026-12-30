shader_type spatial;
render_mode unshaded;
// Alles Leuchtende am Lasergerät: die Röhren an den Seiten, der Ring am Lauf, die Linse und der Ring hinten.
// UV.y sagt, wie hell eine Stelle ist (werkzeuge/geraete.py). Farbe und Kraft stellt lasergeraet.gd ein.

/// Wie im Licht gerechnet, nicht wie auf dem Bildschirm
uniform vec3 laserfarbe = vec3(0.1, 0.85, 0.8);
/// 0 ist in Ruhe, 1 heißt: Der Strahl ist an.
uniform float kraft : hint_range(0.0, 1.0) = 0.0;
/// So viele Meter ist die Energie schon zur Düse geflossen.
uniform float geflossen = 0.0;

varying float laengs;

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

void vertex() {
	laengs = VERTEX.z + VERTEX.y * 0.35;
}

void fragment() {
	// Hellere und dunklere Stücke mit klaren Rändern, die durch die Röhre laufen
	float stueck = fract((laengs + geflossen) * 24.0);
	float hell = 0.62 + 0.38 * smoothstep(0.0, 0.08, stueck) * (1.0 - smoothstep(0.5, 0.58, stueck));
	// Wo man gerade darauf schaut, ist es am hellsten, am Rand der Röhre dunkler.
	float mitte = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	hell *= mix(0.45, 1.0, mitte) * mix(0.75, 1.25, kraft) * clamp(UV.y * 0.75, 0.0, 1.6);
	vec3 farbe = mix(laserfarbe, vec3(1.0, 0.97, 0.9), (0.2 + 0.45 * kraft) * mitte * mitte);
	ALBEDO = abgeben(min(farbe * hell, vec3(1.0)));
}
