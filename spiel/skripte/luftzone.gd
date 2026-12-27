extends Area3D
## Bereich um das Raumschiff, in dem sich der Sauerstoff wieder auffüllt.


func _ready() -> void:
	body_entered.connect(_umschalten.bind(true))
	body_exited.connect(_umschalten.bind(false))


func _umschalten(koerper: Node3D, drinnen: bool) -> void:
	var sauerstoff := koerper.get_node_or_null("Sauerstoff") as Sauerstoff
	if sauerstoff:
		sauerstoff.in_luftzone = drinnen
