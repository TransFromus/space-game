extends StaticBody3D
## Die Werkbank im Raumschiff. Rechtsklick öffnet sie. In der Lobby hat man noch nichts, womit man bauen könnte.


func hinweis_text(figur: Node3D) -> String:
	return "{abbrechen}: Werkbank öffnen" if figur is Spieler else "Werkbank. Benutzen kannst du sie auf dem Planeten"


func oeffnen(spieler: Spieler) -> void:
	(spieler.get_node("../Werkbankfenster") as Werkbankfenster).aufmachen()
