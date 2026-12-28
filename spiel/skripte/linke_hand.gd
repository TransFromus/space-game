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
	var stoff := _farbe(Farben.PAPIER)
	var handschuh := _farbe(Farben.SIGNAL)
	# Unterarm, Handfläche nach oben, vier Finger und der Daumen.
	_klotz(Vector3(0.0, -0.1, 0.27), Vector3(0.13, 0.12, 0.4), stoff, Vector3(0.35, 0, 0))
	_klotz(Vector3(0.0, -0.025, 0.09), Vector3(0.15, 0.09, 0.06), handschuh, Vector3(0.35, 0, 0))
	_klotz(Vector3.ZERO, Vector3(0.15, 0.045, 0.16), handschuh)
	for i in 4:
		_klotz(Vector3(-0.057 + i * 0.038, 0.012, -0.125), Vector3(0.032, 0.036, 0.1), handschuh, Vector3(0.3, 0, 0))
	_klotz(Vector3(0.095, 0.015, -0.02), Vector3(0.036, 0.038, 0.1), handschuh, Vector3(0.2, -0.6, 0))


func _farbe(farbe: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = farbe
	material.roughness = 0.85
	return material


func _klotz(ort: Vector3, groesse: Vector3, material: Material, drehung := Vector3.ZERO) -> void:
	var netz := BoxMesh.new()
	netz.size = groesse
	netz.material = material
	var bild := MeshInstance3D.new()
	bild.mesh = netz
	bild.position = ort
	bild.rotation = drehung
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
