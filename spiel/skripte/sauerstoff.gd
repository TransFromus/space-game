class_name Sauerstoff
extends Node
## Vorrat an Sauerstoff. Er sinkt draußen ständig und füllt sich in einer Luftzone wieder auf.

## Wird gesendet, wenn der Vorrat aufgebraucht ist.
signal leer

@export var maximum: float = 100.0
## Verbrauch pro Sekunde. Bei 100 Vorrat reicht 1.0 für 100 Sekunden.
@export var verbrauch: float = 1.0
## Unter einem Dach wird der Verbrauch mit dieser Zahl malgenommen. 0.5 heißt: halb so viel.
@export var dach_faktor: float = 0.5
## Wie viel pro Sekunde in einer Luftzone dazukommt.
@export var auffuellung: float = 25.0

var vorrat: float
## Die Spielfigur trägt hier ein, ob sie gerade ein Dach über dem Kopf hat.
var unter_dach: bool = false

@onready var spieler: Node3D = get_parent()


func _ready() -> void:
	vorrat = maximum


func _physics_process(delta: float) -> void:
	if in_luftzone():
		vorrat = minf(vorrat + auffuellung * delta, maximum)
		return
	var faktor := dach_faktor if unter_dach else 1.0
	vorrat = maxf(vorrat - verbrauch * faktor * delta, 0.0)
	if vorrat == 0.0:
		leer.emit()


func in_luftzone() -> bool:
	for zone: Luftzone in get_tree().get_nodes_in_group("luftzonen"):
		if zone.enthaelt(spieler.global_position):
			return true
	return false


func auffuellen() -> void:
	vorrat = maximum
