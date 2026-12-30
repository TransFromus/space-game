// Farbe des Bodens, für den Planeten (boden.gdshader) und die Karte (karte.gdshader).
//
// Die Wiese besteht aus Dreiecken wie gefaltetes Papier, jedes hat genau eine Farbe. Wo Wiese, Sand und Fels aneinander stoßen,
// gibt es keine Kante: Die Wiese wird erst trocken, dann stehen nur noch einzelne Büschel im Sand. Am Fels kommt zuerst Moos,
// an seinem Fuß liegt Kies. Wie viel wovon da ist, rechnet gelaende.gd für jede Ecke aus:
//   COLOR: rot = Sand, grün = Wald, blau = Fels, alpha = Zufall (grün und alpha sind im ganzen Dreieck gleich)
//   UV:    x = Kies, y = wie sehr die Kanten der Dreiecke verschwinden (0 auf der Wiese und am blanken Fels)

uniform vec3 wiese : source_color = vec3(0.66, 0.72, 0.46);
uniform vec3 wiese_trocken : source_color = vec3(0.80, 0.75, 0.50);
uniform vec3 wald : source_color = vec3(0.50, 0.60, 0.42);
uniform vec3 fels : source_color = vec3(0.62, 0.56, 0.56);
uniform vec3 sand : source_color = vec3(0.90, 0.77, 0.60);
/// Zwischen Wiese und Sand: trockenes Gras auf sandiger Erde.
uniform vec3 sandwiese : source_color = vec3(0.83, 0.755, 0.53);
/// Zwischen Wiese und Fels.
uniform vec3 moos : source_color = vec3(0.60, 0.61, 0.45);
/// Am Fuß der Felsen und vor den Höhlen: festgetretene Erde, darauf Kiesel.
uniform vec3 erde : source_color = vec3(0.70, 0.625, 0.525);
uniform vec3 kies : source_color = vec3(0.72, 0.655, 0.60);
/// So sieht der Grund unter Wasser aus.
uniform vec3 meeresgrund : source_color = vec3(0.45, 0.68, 0.64);
/// Flecken, Büschel und Kiesel aus werkzeuge/uebergangstextur.py. Was in den vier Kanälen steckt, steht dort.
uniform sampler2D muster : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;

/// Diese Menge m deckt den Boden zu, zuerst dort, wo im Muster eine kleine Zahl steht. In der Ferne wird daraus ein Mischton.
float decken(float menge, float platz, float weichheit, float fern) {
	return mix(smoothstep(platz - weichheit, platz + weichheit, menge * (1.0 + 2.0 * weichheit) - weichheit), smoothstep(0.1, 0.9, menge), fern);
}

/// je_ecke sind die weichen Anteile (Sand, Fels, Kies und wie weich), je_dreieck Wald und Zufall, ecke die erste Ecke des Dreiecks.
/// waagrecht und senkrecht sagen, wie weit es bis zum nächsten Bildpunkt ist (dFdx und dFdy von ort).
vec3 bodenfarbe(vec4 je_ecke, vec2 je_dreieck, vec2 ecke, vec2 ort, float entfernung, vec2 waagrecht, vec2 senkrecht) {
	float z = je_dreieck.y;
	float weit = 0.5 + 0.5 * sin(ecke.x * 0.09 + 1.7 * sin(ecke.y * 0.06)) * sin(ecke.y * 0.08);
	vec3 farbe = mix(wiese, wiese_trocken, clamp(weit * 0.7 + z * 0.3 - 0.1, 0.0, 1.0));
	farbe = mix(farbe, wald, smoothstep(0.3, 0.7, je_dreieck.x + (z - 0.5) * 0.3));
	farbe *= 0.91 + 0.18 * z;

	// Auf der reinen Wiese gibt es nichts zu mischen, dort ist die Grafikkarte hier schon fertig.
	if (max(max(je_ecke.x, je_ecke.y), je_ecke.z) < 0.001) {
		return farbe;
	}

	float bogen = textureGrad(muster, ort / 31.0, waagrecht / 31.0, senkrecht / 31.0).r - 0.5;
	vec2 fein = textureGrad(muster, ort.yx / 7.3 + 0.37, waagrecht.yx / 7.3, senkrecht.yx / 7.3).rg;
	vec2 stein = textureGrad(muster, ort / 5.2, waagrecht / 5.2, senkrecht / 5.2).ba;
	// Derselbe Stein, ein Stück zur Sonne hin gelesen: Dahin fällt sein Schatten.
	float hinter_stein = textureGrad(muster, ort / 5.2 + vec2(0.0045, 0.010), waagrecht / 5.2, senkrecht / 5.2).a;
	float fern = smoothstep(12.0, 70.0, entfernung);

	// Sand: Die Wiese trocknet aus, dann bleiben Büschel stehen, dann ist es Strand. Wo nur Wiese ist, ändert sich nichts.
	float s = je_ecke.x;
	s = clamp(s + (bogen * 0.42 + (fein.x - 0.5) * 0.12) * 4.0 * s * (1.0 - s), 0.0, 1.0);
	farbe = mix(farbe, sandwiese * (0.93 + 0.14 * fein.x), smoothstep(0.03, 0.42, s));
	float sandig = decken(smoothstep(0.26, 0.74, s), fein.y, 0.22, 0.25 + 0.75 * fern);
	farbe = mix(farbe, sand * (0.96 + 0.05 * z + 0.05 * bogen), sandig);

	// Fels: erst Moos und Erde, dann nackter Stein
	float f = je_ecke.y;
	f = clamp(f + (bogen * 0.3 + (fein.x - 0.5) * 0.3) * 4.0 * f * (1.0 - f), 0.0, 1.0);
	farbe = mix(farbe, moos * (0.92 + 0.16 * fein.x), smoothstep(0.02, 0.34, f) * (1.0 - 0.75 * sandig));
	float steinig = decken(smoothstep(0.3, 0.72, f), 1.0 - fein.y, 0.22, 0.3 + 0.7 * fern);
	farbe = mix(farbe, fels * mix(0.91 + 0.18 * z, 1.0, je_ecke.w * 0.8), steinig);

	// Kies: erst nackte Erde, dann einzelne Steine, die zum Fels hin dichter liegen
	float k = clamp(je_ecke.z * (1.0 + 0.9 * bogen), 0.0, 1.0);
	farbe = mix(farbe, mix(erde, farbe, 0.6 * sandig) * (0.93 + 0.14 * fein.x), decken(smoothstep(0.05, 0.6, k), fein.y, 0.3, 0.4 + 0.6 * fern) * 0.85 * (1.0 - steinig));
	float weg = smoothstep(4.0, 20.0, entfernung);
	farbe *= 1.0 - 0.2 * decken(k * 0.8, hinter_stein, 0.05, 1.0) * weg - 0.2 * decken(k * 0.8, hinter_stein, 0.05, 0.0) * (1.0 - weg);
	farbe = mix(farbe, kies * (0.80 + 0.42 * stein.x), decken(k * 0.8, stein.y, 0.03, weg) * 0.92);
	return farbe;
}
