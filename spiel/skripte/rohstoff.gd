class_name Rohstoff
extends StaticBody3D
## Etwas zum Sammeln, zum Beispiel ein Baum oder ein Stein. Wächst nach einer Weile nach.

## Name im Inventar, also "Holz" oder "Stein".
@export var art: String = "Holz"
## Mit diesem Werkzeug bekommt man mehr.
@export var werkzeug: String = "Axt"
## Wie oft man hier zuschlagen kann, bevor nichts mehr übrig ist.
@export var schlaege: int = 3
## Sekunden, bis der Rohstoff wieder da ist.
@export var nachwachsen: float = 60.0

## Wie schnell er nachwächst. 2.0 heißt doppelt so schnell.
var wachstum: float = 1.0
## Eine Drohne ist schon unterwegs hierher.
var vergeben: bool = false
var uebrig: int
var _wartezeit: float = 0.0

@onready var netz: Node3D = $Netz
@onready var kollision: CollisionShape3D = $Kollision


func _ready() -> void:
	add_to_group("rohstoffe")
	uebrig = schlaege
	set_physics_process(false)


func hinweis_text(_spieler: Spieler) -> String:
	return "E: %s sammeln" % art


## Ein Schlag. Gibt false zurück, wenn schon alles abgebaut ist.
func abbauen() -> bool:
	if uebrig <= 0:
		return false
	uebrig -= 1
	if uebrig == 0:
		# Unsichtbar und ohne Kollision warten, bis der Rohstoff nachgewachsen ist.
		netz.visible = false
		kollision.set_deferred("disabled", true)
		_wartezeit = nachwachsen
		set_physics_process(true)
	else:
		# Nur das Aussehen schrumpft, damit man sieht, dass etwas fehlt.
		netz.scale *= 0.85
	return true


func _physics_process(delta: float) -> void:
	_wartezeit -= delta * wachstum
	if _wartezeit > 0.0:
		return
	if _platz_belegt():
		# Dort steht jetzt ein Bauteil oder der Spieler. In fünf Sekunden noch einmal schauen.
		_wartezeit = 5.0
		return
	uebrig = schlaege
	netz.scale = Vector3.ONE
	netz.visible = true
	kollision.disabled = false
	set_physics_process(false)


func _platz_belegt() -> bool:
	var frage := PhysicsShapeQueryParameters3D.new()
	frage.shape = kollision.shape
	frage.transform = kollision.global_transform
	for treffer in get_world_3d().direct_space_state.intersect_shape(frage):
		if not treffer.collider.is_in_group("gelaende"):
			return true
	return false
