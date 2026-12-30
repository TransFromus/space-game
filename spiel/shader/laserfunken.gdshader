shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Was am Strahl entlangfliegt: Beim Chronostrahl laufen offene Ringe rückwärts zur Waffe und drehen sich gegen den Uhrzeiger,
// beim Baumstrahl kreisen Blätter um den Strahl und fliegen zum Ziel. Jedes Stück ist ein Viereck, UV2.x ist seine Nummer
// (0 bis 1), UV2.y ein Zufallswert.

uniform vec3 laserfarbe = vec3(0.1, 0.85, 0.8);
uniform int art = 1;
uniform vec3 ende = vec3(0.0, 0.0, -5.0);
uniform vec3 quer = vec3(1.0, 0.0, 0.0);
/// Auf so viele Meter sind alle Stücke verteilt.
uniform float reihe = 13.0;

varying float da;

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

void vertex() {
	float ganz = length(ende);
	vec3 vorn = ende / max(ganz, 0.001);
	vec3 hoch = cross(quer, vorn);
	float weg = mod(UV2.x * reihe + TIME * (art == 1 ? -2.6 : 3.0), reihe);
	vec2 ecke = UV * 2.0 - 1.0;
	float drehung = art == 1 ? -TIME * 5.0 + UV2.y * 6.3 : TIME * 4.0 * (UV2.y - 0.5) + UV2.y * 40.0;
	float gross = art == 1 ? 0.045 + 0.013 * weg : 0.024 + 0.0085 * weg;
	ecke = mat2(vec2(cos(drehung), sin(drehung)), vec2(-sin(drehung), cos(drehung))) * ecke * gross;
	if (art == 2) {
		float kreis = weg * 5.0 - TIME * 6.0 + UV2.y * 6.3;
		ecke += vec2(cos(kreis), sin(kreis)) * (0.045 + 0.012 * weg);
	}
	da = art == 0 ? 0.0 : smoothstep(0.1, 0.5, weg) * (1.0 - smoothstep(ganz - 0.25, ganz, weg));
	VERTEX = da > 0.0 ? vorn * weg + quer * ecke.x + hoch * ecke.y : vec3(0.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float punkt = fwidth(p.x) + fwidth(p.y);
	float form;
	if (art == 1) {
		// Ein Ring mit einer Lücke, wie ein Pfeil im Kreis
		form = 1.0 - smoothstep(0.07, 0.07 + punkt, abs(length(p) - 0.8) - 0.04);
		form *= smoothstep(0.35, 0.5, abs(atan(p.y, p.x)));
		form *= 0.4 + 0.6 * smoothstep(-PI, PI, atan(p.y, p.x));
	} else {
		// Ein spitzes Blatt, eine Hälfte heller
		form = 1.0 - smoothstep(0.0, punkt, abs(p.x) - 0.42 * (1.0 - p.y * p.y));
	}
	vec3 farbe = mix(laserfarbe, vec3(1.0, 0.97, 0.9), art == 1 ? 0.45 : (p.x > 0.0 ? 0.45 : 0.1));
	ALBEDO = abgeben(farbe) * form * da * 1.3;
	ALPHA = clamp(form, 0.0, 1.0) * da * 0.9;
}
