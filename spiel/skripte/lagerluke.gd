class_name Lagerluke
extends StaticBody3D
## Das Lager im Raumschiff. Die Luke gibt es erst, wenn man das Upgrade "Lagerraum" gekauft hat.

@onready var spieler: Spieler = $"../Spieler"
@onready var fenster: Inventarfenster = $"../Inventarfenster"


func _ready() -> void:
	var bild := MeshInstance3D.new()
	bild.mesh = Modelle.netz("lagerluke")
	add_child(bild)
	# Der Boden steht erst fest, wenn das Gelände fertig ist.
	global_position.y = spieler.gelaende.hoehe(global_position.x, global_position.z)
	spieler.inventar.geaendert.connect(_auffrischen)
	_auffrischen()


func _auffrischen() -> void:
	var da := not spieler.inventar.lager.inhalt.is_empty()
	visible = da
	$Kollision.set_deferred("disabled", not da)


func hinweis_text(_spieler: Spieler) -> String:
	return "{benutzen}: Lager öffnen"


func benutzen(_spieler: Spieler) -> void:
	fenster.oeffnen(true)
