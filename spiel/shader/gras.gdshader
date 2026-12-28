shader_type spatial;
render_mode cull_disabled, specular_disabled;
// Grashalme, die sich im Wind wiegen. Die Farbe jedes Büschels kommt aus dem MultiMesh. UV.y ist die Höhe am Halm.

uniform float sichtweite = 60.0;

void vertex() {
	vec3 ort = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float weit = distance(ort, CAMERA_POSITION_WORLD);
	// Am Rand der Sichtweite schrumpfen die Halme weg, statt plötzlich zu verschwinden.
	VERTEX.y *= 1.0 - smoothstep(sichtweite * 0.6, sichtweite, weit);
	float wind = sin(TIME * 1.7 + ort.x * 0.35 + ort.z * 0.25) + 0.5 * sin(TIME * 3.1 + ort.z * 0.8);
	vec3 welt = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	welt.xz += vec2(0.09, 0.05) * wind * UV.y * UV.y;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(welt, 1.0)).xyz;
	// Licht wie auf dem Boden darunter, sonst wirkt das Gras fleckig.
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}

void fragment() {
	ALBEDO = COLOR.rgb * mix(0.55, 1.25, UV.y);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}
