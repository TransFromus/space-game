shader_type spatial;
render_mode specular_disabled;
// Der Boden auf der Karte: dieselbe Farbe wie auf dem Planeten. Unter dem Wasser gibt es ihn hier nicht.

#include "res://shader/boden.gdshaderinc"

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
	if (ort.y < -0.4) {
		discard;
	}
	// Von so weit oben sieht man keine Kiesel, nur Farbtöne.
	vec3 farbe = bodenfarbe(je_ecke, je_dreieck, ecke, ort.xz, 1000.0, waagrecht, senkrecht);
	ALBEDO = farbe;
	ROUGHNESS = 1.0;
}
