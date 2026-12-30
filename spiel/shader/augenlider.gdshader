shader_type canvas_item;
render_mode unshaded;
// Die Augenlider beim Aufwachen (skripte/aufwachen.gd): oben und unten ein Lid mit weichem Rand.
// Solange die Augen noch müde sind, ist das Bild dazwischen unscharf.

uniform sampler2D bild : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec4 farbe : source_color = vec4(0.227, 0.29, 0.361, 1.0);
uniform float offen : hint_range(0.0, 1.0) = 0.0;
uniform float unscharf : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 ort = UV * 2.0 - 1.0;
	// Die Lider sind Bögen, in der Mitte gehen sie am weitesten auf. Das obere bewegt sich mehr als das untere.
	float rand = offen * 2.0 * sqrt(1.0 - ort.x * ort.x * 0.4);
	float lid = smoothstep(rand - mix(0.04, 0.5, offen), rand, abs(ort.y - 0.12 * (1.0 - offen)));
	// Unscharf heißt: der Mittelwert aus einem Kreis von Stellen, jede aus einer verkleinerten Fassung des Bildes.
	float stufe = unscharf * 3.0;
	vec3 mittel = vec3(0.0);
	for (int i = 0; i < 10; i++) {
		float winkel = float(i) * TAU / 10.0;
		mittel += textureLod(bild, SCREEN_UV + vec2(cos(winkel), sin(winkel)) * SCREEN_PIXEL_SIZE * 10.0 * unscharf, stufe).rgb;
	}
	COLOR = vec4(mix(mittel / 10.0, farbe.rgb, lid), max(lid, min(unscharf * 5.0, 1.0)));
}
