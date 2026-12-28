class_name Bauteil
extends StaticBody3D
## Etwas, das der Spieler gebaut hat. Merkt sich das Rezept, damit man es wieder abreißen kann.

var rezept: Dictionary


func _ready() -> void:
	add_to_group("bauteile")
	var wer := get_tree().get_first_node_in_group("spieler") as Spieler
	if wer and rezept:
		wer.verbesserungen.geaendert.connect(_anbauten_zeigen.bind(wer))
		_anbauten_zeigen(wer)


## Jede gekaufte Verbesserung sieht man am Gerät.
func _anbauten_zeigen(wer: Spieler) -> void:
	Anbauten.auffrischen(self, rezept.name, wer.verbesserungen.stufen)


## Was ein Bauteil zusätzlich im Spielstand speichert, zum Beispiel seinen Inhalt.
func daten() -> Dictionary:
	return {}


func daten_laden(_neu: Dictionary) -> void:
	pass


## Manche Geräte muss man erst leer räumen, bevor man sie abreißen darf.
func darf_weg() -> bool:
	return true


## Läuft, bevor das Bauteil abgerissen wird.
func abgerissen(_wer: Spieler) -> void:
	pass


func hinweis_text(_spieler: Spieler) -> String:
	return "{abreissen}: %s abreißen" % rezept.name
