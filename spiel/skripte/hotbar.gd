class_name Hotbar
extends Node
## Die neun Plätze unten im Bild. Mausrad oder die Tasten 1 bis 9 wählen aus, was man in der Hand hält.

signal geaendert

const PLAETZE := 9

## Name des Werkzeugs auf jedem Platz, leer heißt: bloße Hand.
var plaetze: Array[String] = []
var gewaehlt: int = 0

@onready var spieler: Spieler = get_parent()
@onready var inventar: Inventar = $"../Inventar"


func _ready() -> void:
	plaetze.resize(PLAETZE)
	inventar.geaendert.connect(_neues_einsortieren)
	inventar.werkzeug_ersetzt.connect(_ersetzen)


func aktuelles() -> String:
	return plaetze[gewaehlt]


## Neue Werkzeuge kommen auf den ersten freien Platz.
func _neues_einsortieren() -> void:
	var neu := false
	for werkzeug in inventar.werkzeuge:
		if not plaetze.has(werkzeug) and plaetze.has(""):
			plaetze[plaetze.find("")] = werkzeug
			neu = true
	if neu:
		geaendert.emit()


## Das bessere Werkzeug kommt genau dorthin, wo das alte lag.
func _ersetzen(altes: String, neues: String) -> void:
	var platz := plaetze.find(altes)
	if platz >= 0:
		plaetze[platz] = "" if plaetze.has(neues) else neues
		geaendert.emit()


func waehlen(platz: int) -> void:
	# Mit einem Schiffsteil in den Händen kann man nichts anderes nehmen.
	if spieler.traegt_teil or platz == gewaehlt:
		return
	gewaehlt = wrapi(platz, 0, PLAETZE)
	geaendert.emit()


func tauschen(a: int, b: int) -> void:
	var gemerkt := plaetze[a]
	plaetze[a] = plaetze[b]
	plaetze[b] = gemerkt
	geaendert.emit()


## Nimmt dieses Werkzeug in die Hand, falls es in der Hotbar liegt.
func nehmen(werkzeug: String) -> void:
	if plaetze.has(werkzeug):
		waehlen(plaetze.find(werkzeug))


func laden(neu: Array, platz: int) -> void:
	for i in mini(neu.size(), PLAETZE):
		plaetze[i] = neu[i] if inventar.werkzeuge.has(neu[i]) else ""
	gewaehlt = clampi(platz, 0, PLAETZE - 1)
	_neues_einsortieren()
	geaendert.emit()


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or spieler.tot or spieler.fahrzeug or spieler.laser.rad_offen:
		return
	if event.is_action_pressed("hotbar_vor"):
		waehlen(gewaehlt - 1)
	elif event.is_action_pressed("hotbar_zurueck"):
		waehlen(gewaehlt + 1)
	for i in PLAETZE:
		if event.is_action_pressed("wahl_%d" % (i + 1)):
			waehlen(i)
