extends AnimatableBody3D
## Die Tür der Toilette. Sie geht von selbst auf, wenn jemand davorsteht.

@export var figur: Node3D
## So nah muss man sein, in Metern.
@export var reichweite: float = 1.7
## So weit fährt sie zur Seite.
@export var weg: float = 0.88

var _offen: bool = false
var _anteil: float = 0.0

@onready var _zu: Vector3 = position


func _physics_process(delta: float) -> void:
	if figur == null:
		return
	# Auf dem Planeten liegt das Schiff schief. Deshalb zählt, wo die Figur vom Schiff aus gesehen ist.
	var ort: Vector3 = get_parent().to_local(figur.global_position)
	var nah := Vector2(ort.x - _zu.x, ort.z - _zu.z).length() < reichweite
	if nah != _offen:
		_offen = nah
		Klang.spielen("tuer")
	_anteil = move_toward(_anteil, 1.0 if _offen else 0.0, delta * 2.5)
	position = _zu + Vector3(0, 0, weg * smoothstep(0.0, 1.0, _anteil))
	($"../Raumlicht" as Raumlicht).bad_offen = _anteil
