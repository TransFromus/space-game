class_name Luftzone
extends Node3D
## Bereich, in dem man atmen kann: eine Kugel um den Kraftfeldgenerator, die blaue Kuppel zeigt sie, oder ein Raum im Schiff.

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
## Wie viel Luft hier ist, von 0 bis 1. In der Schleuse ändert sie sich beim Druckausgleich (raumschiff.gd).
var dichte: float = 1.0
## Ist hier ein Kasten eingetragen, zählt er statt der Kugel.
@export var raum := AABB()


func _ready() -> void:
	add_to_group("luftzonen")
	visible = aktiv and mit_kuppel
	$Kuppel.scale = Vector3.ONE * radius
	Innenraum.aussperren($Lampe)


func enthaelt(punkt: Vector3) -> bool:
	if raum.has_volume():
		return aktiv and raum.has_point(to_local(punkt))
	return aktiv and global_position.distance_to(punkt) <= radius
