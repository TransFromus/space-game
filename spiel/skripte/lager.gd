class_name Lager
extends Bauteil
## Das Lagergerät. Rechtsklick öffnet es. Was darin liegt, steht in inventar.gd.


func hinweis_text(spieler: Spieler) -> String:
	if spieler.inventar.lager.ist_leer():
		return "{abbrechen}: Lager öffnen, {abreissen}: abreißen"
	return "{abbrechen}: Lager öffnen"


func oeffnen(spieler: Spieler) -> void:
	(spieler.get_node("../Inventarfenster") as Inventarfenster).oeffnen(true)


func darf_weg() -> bool:
	return (get_tree().get_first_node_in_group("spieler") as Spieler).inventar.lager.ist_leer()
