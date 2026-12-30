shader_type spatial;
render_mode specular_disabled;
// Bäume auf der Karte. Das Raumschiff ist dort größer als in echt. Wo es steht, verschwinden die Bäume, sonst ragten sie hindurch.

uniform vec3 farbe : source_color = vec3(0.42, 0.55, 0.4);
/// Mitte des Schiffs (x und z in Metern), seine halbe Länge und wie viel Platz es rundherum braucht.
uniform vec2 schiff = vec2(0.0, -10.0);
uniform float halbe_laenge = 12.0;
uniform float umkreis = 10.0;

void vertex() {
	vec2 weg = abs(MODEL_MATRIX[3].xz - schiff);
	if (length(vec2(weg.x, max(weg.y - halbe_laenge, 0.0))) < umkreis) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	ALBEDO = farbe;
	ROUGHNESS = 1.0;
}
