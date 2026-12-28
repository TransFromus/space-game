extends StaticBody3D
## Die Werkbank im Raumschiff. Rechtsklick öffnet sie.


func hinweis_text(_spieler: Spieler) -> String:
	return "{abbrechen}: Werkbank öffnen"


func oeffnen(spieler: Spieler) -> void:
	(spieler.get_node("../Werkbankfenster") as Werkbankfenster).aufmachen()
