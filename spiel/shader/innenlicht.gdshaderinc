// Das Licht in den Räumen des Schiffs. Für Wände und Möbel steht es in den Modellen (innen.gdshader), für alles, was sich
// bewegt, im Lichtgitter (skripte/lichtgitter.gd). Beides rechnet werkzeuge/schiff.py aus.

// Das hellste Licht, das in den Modellen stehen kann. Dieselbe Zahl steht in werkzeuge/formen.py.
const float HELLSTES = 4.0;

// Von draußen kommt nicht nur der Himmel herein, sondern auch das Licht, das der Boden zurückwirft. Dieselbe Zahl steht in
// skripte/lichtgitter.gd.
const float VON_DRAUSSEN = 2.5;

// Wie viel Lampenlicht eine Fläche bekommt, die in diese Richtung zeigt. Die drei Werte sagen, was von oben, von den
// Seiten und von unten kommt.
vec3 licht_im_raum(vec3 richtung, vec3 von_oben, vec3 von_der_seite, vec3 von_unten) {
	float hoch = max(richtung.y, 0.0);
	float tief = max(-richtung.y, 0.0);
	return von_oben * hoch * hoch + von_unten * tief * tief + von_der_seite * (1.0 - richtung.y * richtung.y);
}
