class_name Luftzone
extends Node3D
## Kugelförmiger Bereich, in dem sich der Sauerstoff auffüllt. Die blaue Kuppel zeigt ihn an.

@export var radius: float = 6.0:
	set(wert):
		radius = wert
		if is_node_ready():
			$Kuppel.scale = Vector3.ONE * radius
## Ausgeschaltet verschwindet die Kuppel, und es gibt keine Luft.
@export var aktiv: bool = true:
	set(wert):
		aktiv = wert
		visible = wert and mit_kuppel
## Ohne Kuppel ist die Zone unsichtbar, zum Beispiel im Inneren des Raumschiffs.
@export var mit_kuppel: bool = true


func _ready() -> void:
	add_to_group("luftzonen")
	visible = aktiv and mit_kuppel
	$Kuppel.scale = Vector3.ONE * radius


func enthaelt(punkt: Vector3) -> bool:
	return aktiv and global_position.distance_to(punkt) <= radius
