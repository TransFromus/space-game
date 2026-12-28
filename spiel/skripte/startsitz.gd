extends StaticBody3D
## Der Pilotensitz auf dem Planeten. Ist alles repariert, fliegt man von hier aus weg.

@onready var schiff: Raumschiff = owner


func hinweis_text(_spieler: Spieler) -> String:
	if schiff.reparatur.fertig():
		return "{benutzen}: Starten und wegfliegen"
	return "Pilotensitz: Erst müssen alle Schiffsteile eingebaut sein"


func benutzen(_spieler: Spieler) -> void:
	schiff.starten()
