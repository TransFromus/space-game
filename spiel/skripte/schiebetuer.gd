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
	var nah := Vector2(figur.position.x - _zu.x, figur.position.z - _zu.z).length() < reichweite
	if nah != _offen:
		_offen = nah
		Klang.spielen("tuer")
	_anteil = move_toward(_anteil, 1.0 if _offen else 0.0, delta * 2.5)
	position = _zu + Vector3(0, 0, weg * smoothstep(0.0, 1.0, _anteil))
