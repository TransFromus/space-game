class_name Hand
extends Node3D
## Zeigt das passende Werkzeug im Bild und lässt es beim Sammeln schwingen.

var _bewegung: Tween

@onready var werkzeuge: Dictionary[String, Node3D] = {
	"Holzaxt": $Holzaxt, "Holzspitzhacke": $Holzspitzhacke,
	"Steinaxt": $Steinaxt, "Steinspitzhacke": $Steinspitzhacke,
}


## Zeigt dieses Werkzeug und versteckt die anderen. Ein leerer Name versteckt alle.
func zeigen(werkzeug: String) -> void:
	for eintrag in werkzeuge:
		werkzeuge[eintrag].visible = eintrag == werkzeug


func schwingen() -> void:
	if _bewegung:
		_bewegung.kill()
	_bewegung = create_tween()
	_bewegung.tween_property(self, "rotation:x", -0.9, 0.1)
	_bewegung.tween_property(self, "rotation:x", 0.0, 0.2)
