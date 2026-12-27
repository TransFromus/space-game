class_name Sauerstoff
extends Node
## Vorrat an Sauerstoff. Er sinkt draußen ständig und füllt sich beim Raumschiff wieder auf.

## Wird gesendet, wenn der Vorrat aufgebraucht ist.
signal leer

@export var maximum: float = 100.0
## Verbrauch pro Sekunde. Bei 100 Vorrat reicht 1.0 für 100 Sekunden.
@export var verbrauch: float = 1.0
## Wie viel pro Sekunde beim Raumschiff dazukommt.
@export var auffuellung: float = 25.0

var vorrat: float
## Die Luftzone am Raumschiff schaltet diesen Wert um.
var in_luftzone: bool = false


func _ready() -> void:
	vorrat = maximum


func _physics_process(delta: float) -> void:
	if in_luftzone:
		vorrat = minf(vorrat + auffuellung * delta, maximum)
		return
	vorrat = maxf(vorrat - verbrauch * delta, 0.0)
	if vorrat == 0.0:
		leer.emit()


func auffuellen() -> void:
	vorrat = maximum
