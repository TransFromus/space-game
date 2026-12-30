class_name Cockpitschalter
extends Cockpitteil
## Ein Bedienelement, das man nicht braucht, um zu fliegen: Kippschalter, Drehregler oder Hebel.
## Jeder Druck stellt es eine Stufe weiter, nach der letzten kommt wieder die erste. Man sieht ihm an, wo es steht.

signal gestellt(stufe: int)

## So heißt es in der Bildmitte, zum Beispiel "Scheinwerfer".
@export var bezeichnung: String = ""
## Die Namen der Stufen, zum Beispiel "aus" und "an".
@export var stufen: PackedStringArray = []
## Um diese Achse dreht sich das bewegliche Teil, und so steht es bei jeder Stufe, in Grad.
@export var achse := Vector3.RIGHT
@export var winkel: PackedFloat32Array = []
@export var stufe: int = 0

var _bewegung: Tween

@onready var teil: Node3D = $Teil


func _ready() -> void:
	teil.basis = Basis(achse, deg_to_rad(winkel[stufe]))


func hinweis_text(_figur: Node3D) -> String:
	if pult.steuer == null or not pult.steuer.besetzt():
		return "Setz dich erst in den Pilotensitz"
	return "{abbauen} oder {benutzen}: %s (%s)" % [bezeichnung, stufen[stufe]]


func benutzen(_figur: Node3D) -> void:
	if pult.steuer and pult.steuer.besetzt():
		Klang.spielen("klick", 1.2)
		stellen((stufe + 1) % stufen.size())
		gestellt.emit(stufe)


func stellen(neu: int) -> void:
	if neu == stufe:
		return
	stufe = neu
	if _bewegung:
		_bewegung.kill()
	_bewegung = create_tween()
	var ziel := Basis(achse, deg_to_rad(winkel[stufe])).get_rotation_quaternion()
	_bewegung.tween_property(teil, "quaternion", ziel, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
