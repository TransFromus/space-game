class_name Bauteil
extends StaticBody3D
## Etwas, das der Spieler gebaut hat. Merkt sich das Rezept, damit man es wieder abreißen kann.

var rezept: Dictionary


func _ready() -> void:
	add_to_group("bauteile")


## Was ein Bauteil zusätzlich im Spielstand speichert, zum Beispiel seinen Inhalt.
func daten() -> Dictionary:
	return {}


func daten_laden(_neu: Dictionary) -> void:
	pass


## Läuft, bevor das Bauteil abgerissen wird.
func abgerissen(_wer: Spieler) -> void:
	pass


func hinweis_text(_spieler: Spieler) -> String:
	return "{abreissen}: %s abreißen" % rezept.name
