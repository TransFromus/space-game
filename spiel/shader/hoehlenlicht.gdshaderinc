// Wie hell es in den Höhlen ist. Alle Shader, die dort etwas zeichnen, benutzen dieselben Zahlen.

// Farbe und Stärke des Tageslichts, das durch Eingang und Spalten hereinkommt.
const vec3 TAGESLICHT = vec3(1.05, 1.13, 1.20);
// So viel sieht man auch in der dunkelsten Ecke noch.
const vec3 GRUNDLICHT = vec3(0.095, 0.108, 0.130);

// anteil sagt, wie viel Tageslicht hier noch ankommt, von 0 bis 1.
vec3 hoehlenlicht(float anteil) {
	return TAGESLICHT * pow(max(anteil, 0.0), 0.7) + GRUNDLICHT;
}
