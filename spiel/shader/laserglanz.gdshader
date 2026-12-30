shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Der Glanz an der Mündung und dort, wo der Strahl auftrifft: ein heller Punkt mit weichem Schein und ein paar Strahlen, die zucken.

uniform vec3 laserfarbe = vec3(0.1, 0.85, 0.8);

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

void vertex() {
	// Ein Viereck, das immer zur Kamera zeigt.
	VERTEX = vec3(UV * 2.0 - 1.0, 0.0);
	float gross = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * gross, INV_VIEW_MATRIX[1] * gross, INV_VIEW_MATRIX[2] * gross, MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float winkel = atan(p.y, p.x);
	float zucken = 0.5 + 0.5 * sin(winkel * 5.0 + TIME * 3.0) * sin(winkel * 3.0 - TIME * 4.7);
	float strahlen = pow(zucken, 3.0) * pow(max(1.0 - r, 0.0), 2.0);
	float kern = exp(-r * r * 38.0);
	float schein = pow(max(1.0 - r, 0.0), 3.0) * 0.75 + strahlen * 0.6;
	vec3 hell = mix(laserfarbe, vec3(1.0, 0.97, 0.9), 0.9);
	ALBEDO = abgeben(laserfarbe * schein + hell * kern);
	ALPHA = clamp(schein * 0.6 + kern, 0.0, 1.0);
}
