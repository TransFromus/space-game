class_name LinkeHand
extends Node3D
## Die linke Hand. Ruft man den Begleiter, hebt sie sich ins Bild, und er schwebt darüber.

const UNTEN := Vector3(-0.6, -0.95, -0.55)
## Zwischen der Bildmitte und dem linken Rand.
const OBEN := Vector3(-0.6, -0.4, -0.85)
## So hoch über der Handfläche schwebt der Begleiter.
const SCHWEBEHOEHE := 0.27

var _bewegung: Tween


func _ready() -> void:
	position = UNTEN
	visible = false
	var bild := MeshInstance3D.new()
	bild.mesh = Modelle.netz("linke_hand")
	bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bild.layers = Begleiter.EIGENE_EBENE
	add_child(bild)


func heben(hoch: bool) -> void:
	if _bewegung:
		_bewegung.kill()
	visible = true
	_bewegung = create_tween()
	_bewegung.tween_property(self, "position", OBEN if hoch else UNTEN, 0.35) \
			.set_trans(Tween.TRANS_BACK if hoch else Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if not hoch:
		_bewegung.tween_callback(hide)
