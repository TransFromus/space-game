shader_type spatial;
render_mode blend_mul, unshaded, depth_draw_never, shadows_disabled, fog_disabled;
// Der weiche Schatten unter etwas, das im Schiff hin und her fährt. Er liegt knapp über dem Boden und macht ihn dunkler, egal
// welche Lampe gerade brennt. Wie viel Licht an jeder Ecke noch ankommt, hat werkzeuge/schiff.py ausgerechnet. Es steht in der
// Deckkraft der Eckenfarbe.

void fragment() {
	ALBEDO = vec3(COLOR.a);
}
