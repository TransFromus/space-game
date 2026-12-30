class_name Cockpitschalter
extends StaticBody3D
## Ein Bedienelement auf dem Pult, das man nicht braucht, um zu fliegen: Kippschalter, Drehregler oder Hebel.
## Jeder Druck stellt es eine Stufe weiter, nach der letzten kommt wieder die erste. Man sieht ihm an, wo es steht, und kleine
## Lampen daneben zeigen es auch.

signal gestellt(stufe: int)

## So heißt es in der Bildmitte, zum Beispiel "Scheinwerfer".
@export var bezeichnung: String = ""
## Die Namen der Stufen, zum Beispiel "aus" und "an".
@export var stufen: PackedStringArray
## Um diese Achse dreht sich das bewegliche Teil, und so steht es bei jeder Stufe, in Grad.
@export var achse := Vector3.RIGHT
@export var winkel: PackedFloat32Array
@export var stufe: int = 0

## Die Lampen daneben, für jede Stufe eine Liste. Es leuchten alle bis zu der Stufe, auf der er steht.
var lampen: Array[Array] = []
var lampenfeld: Lampenfeld

var _bewegung: Tween

@onready var teil: Node3D = $Teil


func _ready() -> void:
	teil.basis = Basis(achse, deg_to_rad(winkel[stufe]))


func lampen_stellen() -> void:
	for i in lampen.size():
		for lampe: Tastenplatte.Taste in lampen[i]:
			lampe.an = i <= stufe
	lampenfeld.auffrischen()


## Schaut jemand mit diesem Auge genau darauf?
func getroffen(auge: Transform3D) -> bool:
	var von_hier: Transform3D = $Form.global_transform.affine_inverse() * auge
	var groesse: Vector3 = $Form.shape.size
	return AABB(-groesse / 2.0, groesse).intersects_ray(von_hier.origin, -von_hier.basis.z) != null


func hinweis_text(_figur: Node3D) -> String:
	return "{benutzen}: %s (%s)" % [bezeichnung, stufen[stufe]]


func benutzen(_figur: Node3D) -> void:
	Klang.spielen("klick", 1.2)
	stellen((stufe + 1) % stufen.size())
	gestellt.emit(stufe)


func stellen(neu: int) -> void:
	if neu == stufe:
		return
	stufe = neu
	lampen_stellen()
	if _bewegung:
		_bewegung.kill()
	_bewegung = create_tween()
	var ziel := Basis(achse, deg_to_rad(winkel[stufe])).get_rotation_quaternion()
	_bewegung.tween_property(teil, "quaternion", ziel, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
