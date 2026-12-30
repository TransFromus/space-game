class_name Kraftfeldgenerator
extends Bauteil
## Spannt ein großes Kraftfeld auf, das die Luft festhält. Nur hier kann man draußen atmen.
## Er braucht Strom über ein Kabel. Fällt der Strom aus, bricht das Kraftfeld zusammen.

const RADIUS := 14.0
## So viele Meter mehr gibt jede Stufe des Upgrades "Größeres Kraftfeld".
const MEHR_JE_STUFE := 4.0

@onready var luftzone: Luftzone = $Luftzone
@onready var spieler: Spieler = get_tree().get_first_node_in_group("spieler")


func _ready() -> void:
	super()
	spieler.verbesserungen.geaendert.connect(_auffrischen)
	_auffrischen()


func _process(_delta: float) -> void:
	var strom := hat_strom()
	if strom == luftzone.aktiv:
		return
	luftzone.aktiv = strom
	Modelle.beleuchten($Modell, 1.0 if strom else 0.0, 1.0 if strom else 0.12)
	if strom:
		Klang.spielen("kraftfeld")


func _auffrischen() -> void:
	luftzone.radius = RADIUS + MEHR_JE_STUFE * spieler.verbesserungen.stufe("Größeres Kraftfeld")


func hinweis_text(_spieler: Spieler) -> String:
	if not luftzone.aktiv:
		return "Kein Strom. Verbinde ihn per Stromkabel mit einem laufenden Generator\n{abreissen}: abreißen"
	return "Kraftfeld: %d Meter mit Luft, {abreissen}: abreißen" % roundi(luftzone.radius)
