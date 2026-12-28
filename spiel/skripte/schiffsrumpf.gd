extends StaticBody3D
## Die Wände des Raumschiffs. Sie geben weiter, was man am Schiff tun kann.

@onready var schiff: Raumschiff = owner


func hinweis_text(spieler: Spieler) -> String:
	return schiff.hinweis_text(spieler)


func benutzen(spieler: Spieler) -> void:
	schiff.benutzen(spieler)
