extends StaticBody3D
## Der Pilotensitz. In der Lobby fliegt man von hier aus, auf dem Planeten startet man das reparierte Schiff.
## Ansehen kann man den ganzen Sitz bis zur Kopfstütze. Anstoßen kann man nur am Körper des Sitzes, er ist schmaler. So kommt
## man auf beiden Seiten vorbei bis ans Pult.

@onready var raum: Innenraum = owner


func hinweis_text(_figur: Node3D) -> String:
	return raum.steuer.sitz_hinweis() if raum.steuer else "Pilotensitz"


func benutzen(_figur: Node3D) -> void:
	if raum.steuer:
		raum.steuer.hinsetzen()
