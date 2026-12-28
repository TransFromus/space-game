extends StaticBody3D
## Der Sitz im Cockpit. Wer sich setzt, steuert das Raumschiff (siehe lobby.gd).

@onready var lobby: Lobby = $".."


func hinweis_text() -> String:
	return "{benutzen}: hinsetzen und fliegen"


func benutzen(_figur: Lobbyfigur) -> void:
	lobby.hinsetzen()
