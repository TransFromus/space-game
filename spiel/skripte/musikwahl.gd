class_name Musikwahl
extends Node
## Entscheidet auf dem Planeten, welche Musik gerade passt. Gefahr geht vor Bauen, Bauen vor Ruhe.
## Beim Abflug läuft ein eigenes Stück.

## So nah am Raumschiff ist Ruhe, in Metern. Erst etwas weiter weg endet sie, sonst wechselt die Musik ständig.
const NAH := 14.0
const WEG := 20.0
## So lange läuft die Baumusik nach dem letzten Bauen weiter, in Sekunden.
const NACHKLANG := 8.0

var _bauzeit: float = 0.0
var _ruhe: bool = false

@onready var spieler: Spieler = $"../Spieler"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var abflug: Abflug = $"../Abflug"
@onready var cockpit: Cockpit = $"../Cockpit"
@onready var hoehlen: Hoehlen = $"../Hoehlen"


func _process(delta: float) -> void:
	_bauzeit = NACHKLANG if not spieler.baumeister.auswahl.is_empty() else _bauzeit - delta
	var abstand := spieler.global_position.distance_to(raumschiff.global_position)
	_ruhe = abstand < (WEG if _ruhe else NAH)
	Musik.zustand = passend()


func passend() -> String:
	if abflug.laeuft:
		return "abflug"
	if spieler.sauerstoff.ist_knapp() and not spieler.tot:
		return "gefahr"
	if _bauzeit > 0.0:
		return "bau"
	if hoehlen.drinnen > 0.5:
		return "hoehle"
	if cockpit.fliegt():
		return "erkundung"
	return "ruhe" if _ruhe else "erkundung"
