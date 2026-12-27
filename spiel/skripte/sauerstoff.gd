class_name Sauerstoff
extends Node
## Vorrat an Sauerstoff. Er sinkt draußen ständig und füllt sich in einer Luftzone wieder auf.

## Wird gesendet, sobald nur noch ein Viertel übrig ist.
signal wird_knapp
## Wird gesendet, wenn der Vorrat aufgebraucht ist.
signal leer

@export var maximum: float = 100.0
## Verbrauch pro Sekunde. Bei 100 Vorrat reicht 1.0 für 100 Sekunden.
@export var verbrauch: float = 1.0
## Unter einem Dach wird der Verbrauch mit dieser Zahl malgenommen. 0.5 heißt: halb so viel.
@export var dach_faktor: float = 0.5
## Ab dieser Entfernung vom Raumschiff (in Metern) braucht man mehr Sauerstoff ...
@export var ferne_ab: float = 30.0
## ... und zwar je so viele Meter weiter noch einmal den einfachen Verbrauch dazu.
@export var ferne_schritt: float = 25.0
## Wie viel pro Sekunde in einer Luftzone dazukommt.
@export var auffuellung: float = 25.0

var vorrat: float
## Die Spielfigur trägt hier ein, ob sie gerade ein Dach über dem Kopf hat.
var unter_dach: bool = false

@onready var spieler: Spieler = get_parent()


func _ready() -> void:
	vorrat = maximum


func _physics_process(delta: float) -> void:
	if in_luftzone():
		vorrat = minf(vorrat + auffuellung * delta, maximum)
		return
	var war_knapp := ist_knapp()
	var faktor := 1.0 + maxf(entfernung() - ferne_ab, 0.0) / ferne_schritt
	if unter_dach:
		faktor *= dach_faktor
	vorrat = maxf(vorrat - verbrauch * faktor * delta, 0.0)
	if ist_knapp() and not war_knapp:
		Klang.spielen("knapp")
		wird_knapp.emit()
	if vorrat == 0.0:
		leer.emit()


func ist_knapp() -> bool:
	return vorrat < maximum * 0.25


## Meter bis zum Raumschiff.
func entfernung() -> float:
	return spieler.global_position.distance_to(spieler.startpunkt.origin)


func in_luftzone() -> bool:
	for zone: Luftzone in get_tree().get_nodes_in_group("luftzonen"):
		if zone.enthaelt(spieler.global_position):
			return true
	return false


func auffuellen() -> void:
	vorrat = maximum
