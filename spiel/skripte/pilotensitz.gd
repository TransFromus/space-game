extends StaticBody3D
## Der Pilotensitz. In der Lobby fliegt man von hier aus, auf dem Planeten startet man das reparierte Schiff.

@onready var raum: Innenraum = owner


func hinweis_text(_figur: Node3D) -> String:
	return raum.steuer.sitz_hinweis() if raum.steuer else "Pilotensitz"


func benutzen(_figur: Node3D) -> void:
	if raum.steuer:
		raum.steuer.hinsetzen()
