class_name Inventar
extends Node
## Merkt sich die gesammelten Rohstoffe und die gebauten Werkzeuge.

## Wird gesendet, sobald sich etwas ändert. Die Anzeige hört darauf.
signal geaendert

var mengen: Dictionary[String, int] = {"Holz": 0, "Stein": 0}
var werkzeuge: Array[String] = []


func hinzufuegen(art: String, anzahl: int = 1) -> void:
	mengen[art] = mengen.get(art, 0) + anzahl
	geaendert.emit()


func reicht_fuer(kosten: Dictionary) -> bool:
	for art in kosten:
		if mengen.get(art, 0) < kosten[art]:
			return false
	return true


## Zieht die Kosten ab. Gibt false zurück und nimmt nichts, wenn es nicht reicht.
func bezahlen(kosten: Dictionary) -> bool:
	if not reicht_fuer(kosten):
		return false
	for art in kosten:
		mengen[art] -= kosten[art]
	geaendert.emit()
	return true


func werkzeug_geben(werkzeug: String) -> void:
	werkzeuge.append(werkzeug)
	geaendert.emit()
