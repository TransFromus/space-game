class_name Helmlampen
extends Node3D
## Zwei Lampen am Helm, eine links und eine rechts. Eine Taste schaltet beide zusammen ein und aus.
## Vorher muss man sie herstellen, als Verbesserung im Inventar (verbesserungen.gd). Dort sieht man sie auch am Helm.
##
## Licht kostet Rechenzeit. Deshalb sind es nur zwei Kegel ohne Schatten. Die Lampen sitzen direkt neben den Augen, da
## würde man Schatten ohnehin kaum sehen. Ausgeschaltet gibt es sie für die Grafikkarte gar nicht.

const AUSBAU := "Helmlampen"

var an: bool = false

@onready var spieler: Spieler = owner


func _ready() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("helmlampen") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED \
			and not spieler.tot and spieler.fahrzeug == null:
		umschalten()


## Im Fahrzeug sitzt man hinter der Scheibe, da bleiben sie aus.
func _process(_delta: float) -> void:
	visible = an and spieler.fahrzeug == null


func hat() -> bool:
	return spieler.verbesserungen.stufe(AUSBAU) > 0


func umschalten() -> void:
	if not hat():
		spieler.anzeige.melden("Du hast noch keine Helmlampen. Mit {inventar} kannst du sie herstellen")
		return
	an = not an
	Klang.spielen("klick", 1.3 if an else 1.0)
