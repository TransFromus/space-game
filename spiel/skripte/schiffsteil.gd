class_name Schiffsteil
extends StaticBody3D
## Ein verlorenes Schiffsteil in der Welt. Ein Lichtstrahl zeigt von Weitem, wo es liegt.

## Platz in der Liste in schiffsteile.gd.
var nummer: int

@onready var reparatur: Reparatur = $"../Reparatur"


func _ready() -> void:
	add_to_group("schiffsteile")
	var bild := Schiffsteile.einzeln(nummer)
	# Halb im Boden, als wäre es dort eingeschlagen.
	bild.position.y -= 0.12
	if Schiffsteile.lage[nummer].schaden == "Totalschaden":
		bild.material_overlay = _russ()
	add_child(bild)
	reparatur.geaendert.connect(_auffrischen)
	_auffrischen()


## Ein Totalschaden sieht verbrannt aus.
func _russ() -> StandardMaterial3D:
	var russ := StandardMaterial3D.new()
	russ.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	russ.albedo_color = Color(0.06, 0.05, 0.05, 0.62)
	return russ


func liegt_hier() -> bool:
	return reparatur.zustand[nummer] == "verloren"


func hinweis_text(spieler: Spieler) -> String:
	var titel := Schiffsteile.titel(nummer)
	if Schiffsteile.LISTE[nummer].groesse != "klein":
		return "%s: zu schwer zum Tragen. Du brauchst ein Fahrzeug mit Kran." % titel
	if spieler.inventar.bestes("Spitzhacke").is_empty():
		return "%s steckt fest. Du brauchst eine Spitzhacke." % titel
	if reparatur.getragen() >= 0:
		return "Du trägst schon ein Teil"
	return "{benutzen}: %s aufheben" % titel


func benutzen(spieler: Spieler) -> void:
	if not spieler.inventar.bestes("Spitzhacke").is_empty():
		reparatur.aufheben(nummer)


## Nur ein verlorenes Teil ist hier zu sehen.
func _auffrischen() -> void:
	visible = liegt_hier()
	$Kollision.set_deferred("disabled", not liegt_hier())
