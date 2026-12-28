class_name Bauteil
extends StaticBody3D
## Etwas, das der Spieler gebaut hat. Merkt sich das Rezept, damit man es wieder abreißen kann.

var rezept: Dictionary


func _ready() -> void:
	add_to_group("bauteile")


func hinweis_text(_spieler: Spieler) -> String:
	return "{abreissen}: %s abreißen" % rezept.name
