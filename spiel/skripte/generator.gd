class_name Generator
extends Bauteil
## Verbrennt Holz und erzeugt dabei eine Luftzone.

## Wird gesendet, wenn das Holz verbraucht ist.
signal ausgegangen

## Ab dieser Restzeit in Sekunden nimmt er kein Holz mehr an.
@export var hoechstzeit: float = 180.0

var brennzeit: float = 0.0

@onready var luftzone: Luftzone = $Luftzone


func _process(delta: float) -> void:
	if brennzeit > 0.0:
		brennzeit = maxf(brennzeit - delta, 0.0)
		if brennzeit == 0.0:
			ausgegangen.emit()
	luftzone.aktiv = brennzeit > 0.0


func hat_platz() -> bool:
	return brennzeit < hoechstzeit


func nachlegen(sekunden: float) -> void:
	brennzeit += sekunden
