class_name SchiebetuerBau
extends Bauteil
## Eine Schiebetür zum Selberbauen. Man öffnet und schließt sie mit E, ihre beiden Hälften fahren dann in die Wand.

## So weit fährt jede Hälfte, und so viele Sekunden dauert das.
const WEG := 0.47
const DAUER := 0.4

var offen: bool = false
var anteil: float = 0.0

@onready var _spieler: Spieler = get_tree().get_first_node_in_group("spieler")


func hinweis_text(_wer: Spieler) -> String:
	return "{benutzen}: Tür %s, {abreissen}: abreißen" % ("schließen" if offen else "öffnen")


func benutzen(_wer: Spieler) -> void:
	offen = not offen
	Klang.spielen("tuer_auf" if offen else "tuer_zu", 1.05)


## Wer in der Tür steht, wird nicht eingeklemmt: Dann wartet sie.
func _frei() -> bool:
	if _spieler == null:
		return true
	var ort := to_local(_spieler.global_position)
	return absf(ort.z) > 0.42 or absf(ort.x) > 0.9 or absf(ort.y) > 2.0


func _physics_process(delta: float) -> void:
	var ziel := 1.0 if offen else 0.0
	if anteil == ziel or not (offen or _frei()):
		return
	anteil = move_toward(anteil, ziel, delta / DAUER)
	_stellen()


func _stellen() -> void:
	var weg := WEG * smoothstep(0.0, 1.0, anteil)
	$Rechts.position.x = weg
	$Links.position.x = -weg


func daten() -> Dictionary:
	return {"offen": offen}


func daten_laden(neu: Dictionary) -> void:
	offen = neu.get("offen", false)
	anteil = 1.0 if offen else 0.0
	_stellen()
