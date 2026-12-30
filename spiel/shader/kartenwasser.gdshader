shader_type spatial;
render_mode unshaded;
// Das Wasser auf der Karte: ruhig, ohne Wellen und ohne Spiegelung. Am Ufer liegt ein schmaler heller Saum, davor wird es
// nach draußen hin weich dunkler. Die Farben sind dieselben wie beim Wasser der Welt (wasser.gdshader), nur gedämpfter.

uniform sampler2D hoehen : filter_linear, repeat_disable;
uniform float kartenbreite = 602.0;
uniform vec3 flach_farbe : source_color = vec3(0.62, 0.84, 0.79);
uniform vec3 tief_farbe : source_color = vec3(0.29, 0.59, 0.62);
uniform vec3 saumfarbe : source_color = vec3(1.0, 0.97, 0.92);

varying vec3 ort;

void vertex() {
	ort = VERTEX;
}

void fragment() {
	vec2 karte = ort.xz / kartenbreite + 0.5;
	float tiefe = -texture(hoehen, karte).r;
	// Der Mittelwert aus einem weiten Kreis macht aus dem steilen Meeresgrund einen breiten, ruhigen Verlauf.
	float weit = 0.0;
	for (int i = 0; i < 12; i++) {
		float winkel = float(i) * 2.39996;
		weit += -texture(hoehen, karte + vec2(cos(winkel), sin(winkel)) * sqrt(float(i) + 0.5) * 9.0 / kartenbreite).r / 12.0;
	}
	vec3 farbe = mix(flach_farbe, tief_farbe, smoothstep(0.0, 8.0, mix(tiefe, weit, 0.7)));
	float weich = fwidth(tiefe) + 0.02;
	ALBEDO = mix(farbe, saumfarbe, 0.85 * (1.0 - smoothstep(0.3 - weich, 0.3 + weich, tiefe)));
}
