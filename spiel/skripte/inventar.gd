class_name Inventar
extends Node
## Merkt sich, wie viel von jedem Rohstoff gesammelt wurde.

## Wird gesendet, sobald sich eine Zahl ändert. Die Anzeige hört darauf.
signal geaendert

var mengen: Dictionary[String, int] = {"Holz": 0, "Stein": 0}


func hinzufuegen(art: String, anzahl: int = 1) -> void:
	mengen[art] = mengen.get(art, 0) + anzahl
	geaendert.emit()
