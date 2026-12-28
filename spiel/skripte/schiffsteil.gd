class_name Schiffsteil
extends StaticBody3D
## Ein verlorenes Schiffsteil in der Welt. Ein Lichtstrahl zeigt von Weitem, wo es liegt.

## Platz in der Liste in schiffsteile.gd.
var nummer: int

@onready var reparatur: Reparatur = $"../Reparatur"


func _ready() -> void:
	var bild := Schiffsteile.einzeln(nummer)
	# Halb im Boden, als wäre es dort eingeschlagen.
	bild.position.y -= 0.12
	add_child(bild)
	reparatur.geaendert.connect(_auffrischen)
	_auffrischen()


func hinweis_text(spieler: Spieler) -> String:
	var titel: String = Schiffsteile.LISTE[nummer].name
	if not spieler.inventar.werkzeuge.has("Spitzhacke"):
		return "%s steckt fest. Du brauchst eine Spitzhacke." % titel
	if reparatur.getragen() >= 0:
		return "Du trägst schon ein Teil"
	return "{benutzen}: %s aufheben" % titel


func benutzen(spieler: Spieler) -> void:
	if spieler.inventar.werkzeuge.has("Spitzhacke"):
		reparatur.aufheben(nummer)


## Nur ein verlorenes Teil ist hier zu sehen.
func _auffrischen() -> void:
	var liegt_hier := reparatur.zustand[nummer] == "verloren"
	visible = liegt_hier
	$Kollision.set_deferred("disabled", not liegt_hier)
