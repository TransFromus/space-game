shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Der Schein um eine leuchtende Taste oder Lampe im Cockpit. Er liegt flach auf der Platte und wird nach außen weich dunkler
// (skripte/tastenplatte.gd). INSTANCE_CUSTOM: wie hell, halbe Breite und halbe Tiefe des Leuchtenden und wie weit der Schein
// reicht, alles in Metern.

varying vec2 stelle;
varying vec3 farbe;
varying vec3 masse;

vec3 abgeben(vec3 licht) {
	return OUTPUT_IS_SRGB ? mix(licht * 12.92, 1.055 * pow(licht, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, licht)) : licht;
}

vec3 linear(vec3 farbe_) {
	return mix(farbe_ / 12.92, pow((farbe_ + 0.055) / 1.055, vec3(2.4)), step(0.04045, farbe_));
}

void vertex() {
	masse = INSTANCE_CUSTOM.yzw;
	stelle = VERTEX.xz * 2.0 * (masse.xy + masse.z);
	farbe = linear(COLOR.rgb) * INSTANCE_CUSTOM.x;
}

void fragment() {
	float weg = length(max(abs(stelle) - masse.xy, 0.0)) / masse.z;
	float hell = pow(max(1.0 - weg, 0.0), 2.2);
	ALBEDO = abgeben(farbe * hell);
}
