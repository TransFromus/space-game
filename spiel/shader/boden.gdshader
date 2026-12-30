shader_type spatial;
render_mode specular_disabled;
// Der Boden des Planeten: Wiese, Waldboden, Fels und Sand. Die Farbe steht in boden.gdshaderinc.

#include "res://shader/boden.gdshaderinc"

// flat heißt: Der Wert der ersten Ecke gilt für das ganze Dreieck.
varying flat vec2 je_dreieck;
varying flat vec2 ecke;
varying vec4 je_ecke;
varying vec3 ort;

void vertex() {
	je_dreieck = COLOR.ga;
	ecke = VERTEX.xz;
	je_ecke = vec4(COLOR.rb, UV);
	ort = VERTEX;
}

void fragment() {
	vec2 waagrecht = dFdx(ort.xz);
	vec2 senkrecht = dFdy(ort.xz);
	// Tief im Meer hat der Grund nur eine Farbe. Dort muss nichts gemischt werden, und das ist fast die Hälfte der Fläche.
	float ueber_wasser = smoothstep(-1.6, 0.1, ort.y);
	vec3 farbe = meeresgrund;
	if (ueber_wasser > 0.0) {
		farbe = mix(meeresgrund, bodenfarbe(je_ecke, je_dreieck, ecke, ort.xz, length(VERTEX), waagrecht, senkrecht), ueber_wasser);
	}
	ALBEDO = farbe;
	ROUGHNESS = 1.0;
}
