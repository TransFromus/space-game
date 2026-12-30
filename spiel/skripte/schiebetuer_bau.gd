class_name SchiebetuerBau
extends Bauteil
## Eine Schiebetür zum Selberbauen. Steht jemand davor, fahren ihre beiden Hälften in die Wand.

## So nah muss man sein, in Metern, und so weit fährt jede Hälfte.
const NAH := 1.8
const WEG := 0.47
const DAUER := 0.35

var anteil: float = 0.0
var _offen: bool = false

@onready var _spieler: Spieler = get_tree().get_first_node_in_group("spieler")


func _physics_process(delta: float) -> void:
	if _spieler == null:
		return
	var ort := to_local(_spieler.global_position)
	var nah := absf(ort.y) < 2.0 and Vector2(ort.x, ort.z).length() < NAH
	if nah != _offen:
		_offen = nah
		Klang.spielen("tuer", 1.0 if nah else 0.85)
	if anteil == (1.0 if _offen else 0.0):
		return
	anteil = move_toward(anteil, 1.0 if _offen else 0.0, delta / DAUER)
	var weg := WEG * smoothstep(0.0, 1.0, anteil)
	$Rechts.position.x = weg
	$Links.position.x = -weg
