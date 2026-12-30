class_name Maler
extends Node
## Der Farbroller: Linke Maustaste streicht das angesehene Bauteil, gedrückt halten streicht eine ganze Reihe im Vorbeigehen.
## Die rechte Maustaste öffnet Farben und Muster (malfenster.gd). Streichen kostet nichts.

const GERAET := "Farbroller"

## Womit gerade gestrichen wird.
var wahl: Dictionary = {"farbe": "Blau", "muster": Anstrich.MUSTER[0]}

@onready var spieler: Spieler = get_parent()


func in_der_hand() -> bool:
	return spieler.hotbar.aktuelles() == GERAET and not spieler.traegt_teil and not spieler.tot and not spieler.sitzt()


## Kann man das streichen?
static func passt(ding: Object) -> bool:
	return ding is Bauteil and ding.rezept.get("streichbar", false) and not ding.is_queued_for_deletion()


func _physics_process(_delta: float) -> void:
	if not Input.is_action_pressed("abbauen") or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or not in_der_hand() \
			or not spieler.baumeister.auswahl.is_empty():
		return
	var ding := spieler.angesehenes()
	if passt(ding) and ding.anstrich != wahl:
		ding.streichen(wahl)
		spieler.hand.schwingen()
		Klang.spielen("schritt_gras", 1.5)


func waehlen(was: String, wert: String) -> void:
	wahl[was] = wert
	spieler.hand.auffrischen()


## Was auf dem Bildschirm steht, solange man den Farbroller hält.
func hinweis(ding: Object) -> String:
	var womit := "%s, %s" % [wahl.farbe, wahl.muster]
	if passt(ding):
		return "{abbauen}: streichen (%s), {abbrechen}: Farbe und Muster" % womit
	return "Schau eine Wand, einen Türrahmen oder eine Fensterwand an (%s)\n{abbrechen}: Farbe und Muster" % womit
