class_name Raumschiff
extends StaticBody3D
## Das kaputte Raumschiff. Hier gibt man Teile ab, baut sie ein und fliegt am Ende weg.

## So schief liegt das Schiff nach dem Absturz (Drehung um die Längsachse).
const NEIGUNG := 0.175

## Im Titelbild ist das Schiff schon heil und fliegt.
@export var immer_heil: bool = false

@onready var reparatur: Reparatur = get_node_or_null("../Reparatur")
@onready var einbau: Node3D = $Neigung/Einbau


func _ready() -> void:
	for teil in Schiffsteile.LISTE:
		var bild := MeshInstance3D.new()
		bild.mesh = Modelle.netz(teil.modell)
		einbau.add_child(bild)
	if immer_heil:
		$Luftzone.aktiv = false
		$Rauch.emitting = false
		return
	if reparatur:
		reparatur.geaendert.connect(_auffrischen)
		_auffrischen()


func hinweis_text(spieler: Spieler) -> String:
	if reparatur == null:
		return ""
	if reparatur.getragen() >= 0:
		return "{benutzen}: %s ablegen" % Schiffsteile.LISTE[reparatur.getragen()].name
	var nummer := reparatur.naechstes()
	if nummer >= 0:
		var kosten := Schiffsteile.kosten(nummer)
		if spieler.inventar.reicht_fuer(kosten):
			return "{benutzen}: %s einbauen (%s)" % [Schiffsteile.titel(nummer), Rezepte.kosten_text(kosten)]
		return "%s einbauen kostet %s" % [Schiffsteile.titel(nummer), Rezepte.kosten_text(kosten)]
	if reparatur.fertig():
		return "{benutzen}: Starten und wegfliegen"
	return "Es fehlen noch %d Schiffsteile" % (reparatur.anzahl("verloren") + reparatur.anzahl("geladen"))


func benutzen(_spieler: Spieler) -> void:
	if reparatur == null:
		return
	if reparatur.getragen() >= 0:
		reparatur.abgeben()
	elif reparatur.anzahl("geborgen") > 0:
		reparatur.einbauen()
	elif reparatur.fertig():
		$"../Abflug".starten()


## Die Bilder unter Einbau haben dieselbe Reihenfolge wie die Liste in schiffsteile.gd.
func _auffrischen() -> void:
	# Beim Start ist die Reparatur noch nicht bereit. Sie meldet sich gleich noch einmal.
	if reparatur.zustand.is_empty():
		return
	# Der Rauch kommt aus dem Loch, in dem das Triebwerk fehlt.
	$Rauch.emitting = reparatur.zustand[-1] != "eingebaut"
	for i in reparatur.zustand.size():
		einbau.get_child(i).visible = reparatur.zustand[i] == "eingebaut"
