class_name Generator
extends Bauteil
## Verbrennt Holz und erzeugt dabei eine Luftzone.

## So viele Sekunden läuft der Generator mit einem Holz.
@export var sekunden_pro_holz: float = 20.0
## Mehr als diese Zeit passt nicht hinein.
@export var hoechstzeit: float = 180.0

var brennzeit: float = 0.0

@onready var luftzone: Luftzone = $Luftzone


func _process(delta: float) -> void:
	brennzeit = maxf(brennzeit - delta, 0.0)
	luftzone.aktiv = brennzeit > 0.0


func hat_platz() -> bool:
	return brennzeit + sekunden_pro_holz <= hoechstzeit


func nachlegen() -> void:
	brennzeit += sekunden_pro_holz
