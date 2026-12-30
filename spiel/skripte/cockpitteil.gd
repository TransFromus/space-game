class_name Cockpitteil
extends StaticBody3D
## Etwas auf dem Bedienpult, das man vom Pilotensitz aus ansehen und bedienen kann: ein Knopf, Schalter, Regler oder Hebel.

@onready var pult: Bedienpult = owner


## Schaut jemand mit diesen Augen genau darauf?
func getroffen(augen: Transform3D) -> bool:
	var von_hier: Transform3D = $Form.global_transform.affine_inverse() * augen
	var groesse: Vector3 = $Form.shape.size
	return AABB(-groesse / 2.0, groesse).intersects_ray(von_hier.origin, -von_hier.basis.z) != null


## Was in der Bildmitte steht, wenn man es ansieht.
func hinweis_text(_figur: Node3D) -> String:
	return ""


## Mit der Taste zum Benutzen oder der linken Maustaste.
func benutzen(_figur: Node3D) -> void:
	pass
