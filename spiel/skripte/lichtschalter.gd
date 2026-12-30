class_name Lichtschalter
extends StaticBody3D
## Ein Lichtschalter an der Wand. Die Wippe kippt sichtbar um. raumlicht.gd stellt ihn auf.
## Mit kasten gehört er zu einer kleinen Lampe: Dann hat er keine Wippe, man schaltet die Lampe selbst.

const KIPPWINKEL := deg_to_rad(14.0)
const GROESSE := Vector3(0.16, 0.22, 0.06)

var nummer: Raumlicht.Kreis
var lichter: Raumlicht
## Die Größe der kleinen Lampe, die man ansieht.
var kasten := Vector3.ZERO

var _wippe := MeshInstance3D.new()


func _ready() -> void:
	var form := CollisionShape3D.new()
	form.shape = BoxShape3D.new()
	add_child(form)
	if kasten != Vector3.ZERO:
		(form.shape as BoxShape3D).size = kasten
		return
	(form.shape as BoxShape3D).size = GROESSE
	form.position.z = -0.02
	var platte := MeshInstance3D.new()
	platte.mesh = Modelle.netz("lichtschalter")
	_wippe.mesh = Modelle.netz("lichtwippe")
	_wippe.position = Vector3(0.0, -0.006, -0.015)
	for bild: MeshInstance3D in [platte, _wippe]:
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bild)
	lichter.geschaltet.connect(_stellen)
	_stellen()


func _stellen() -> void:
	_wippe.rotation.x = KIPPWINKEL if lichter.ist_an(nummer) else -KIPPWINKEL


func hinweis_text(_figur: Node3D) -> String:
	return "{benutzen}: Licht %s %s" % [Raumlicht.NAMEN[nummer], "ausschalten" if lichter.ist_an(nummer) else "einschalten"]


func benutzen(_figur: Node3D) -> void:
	Klang.spielen("klick", 0.9)
	lichter.umschalten(nummer)
