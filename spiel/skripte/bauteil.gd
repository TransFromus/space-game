class_name Bauteil
extends StaticBody3D
## Etwas, das der Spieler gebaut hat. Merkt sich das Rezept, damit man es wieder abreißen kann.

var rezept: Dictionary
## Farbe und Muster, mit denen gestrichen wurde (anstrich.gd). Leer heißt: wie frisch gebaut.
var anstrich: Dictionary = {}


func _ready() -> void:
	add_to_group("bauteile")
	if not anstrich.is_empty():
		Anstrich.zeigen(self, anstrich)
	var bewuchs := get_node_or_null("../Bewuchs") as Bewuchs
	if bewuchs and rezept and rezept.art != "dach":
		# Unter und im Bauteil wächst nichts mehr. Reißt man es ab, kommt alles zurück.
		bewuchs.verdecken(self, rezept.groesse)
		tree_exiting.connect(bewuchs.aufdecken.bind(get_instance_id()))
	var netz := get_node_or_null("../Stromnetz") as Stromnetz
	if netz and rezept.has("strom"):
		tree_exiting.connect(netz.abnehmen.bind(self))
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


## Strom kommt nur über Kabel von einem laufenden Generator (stromnetz.gd).
func hat_strom() -> bool:
	var netz := get_tree().get_first_node_in_group("stromnetz") as Stromnetz
	return netz != null and netz.versorgt(self)


func braucht_strom() -> bool:
	return rezept.get("strom", "") == "verbraucher"


func streichen(neu: Dictionary) -> void:
	anstrich = neu.duplicate()
	Anstrich.zeigen(self, anstrich)


## Manche Geräte muss man erst leer räumen, bevor man sie abreißen darf.
func darf_weg() -> bool:
	return true


## Läuft, bevor das Bauteil abgerissen wird.
func abgerissen(_wer: Spieler) -> void:
	pass


func hinweis_text(_spieler: Spieler) -> String:
	return "{abreissen}: %s abreißen" % rezept.name
