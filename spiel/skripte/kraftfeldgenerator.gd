class_name Kraftfeldgenerator
extends Bauteil
## Spannt ein großes Kraftfeld auf, das die Luft festhält. Er läuft immer und braucht kein Holz.

const RADIUS := 14.0
## So viele Meter mehr gibt jede Stufe des Upgrades "Größeres Kraftfeld".
const MEHR_JE_STUFE := 4.0

@onready var luftzone: Luftzone = $Luftzone
@onready var spieler: Spieler = get_tree().get_first_node_in_group("spieler")


func _ready() -> void:
	super()
	spieler.verbesserungen.geaendert.connect(_auffrischen)
	_auffrischen()


func _auffrischen() -> void:
	luftzone.radius = RADIUS + MEHR_JE_STUFE * spieler.verbesserungen.stufe("Größeres Kraftfeld")


func hinweis_text(_spieler: Spieler) -> String:
	return "Kraftfeld: %d Meter mit Luft, {abreissen}: abreißen" % roundi(luftzone.radius)
