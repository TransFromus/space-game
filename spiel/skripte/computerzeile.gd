class_name Computerzeile
extends Label
## Schreibt mit, was der Bordcomputer gerade sagt. So bekommt man es auch ohne Ton mit.

var _rest: float = 0.0


func _ready() -> void:
	text = ""
	Klang.computer_sagt.connect(_zeigen)


func _zeigen(satz: String, dauer: float) -> void:
	text = "Bordcomputer: " + satz
	_rest = dauer + 0.8


func _process(delta: float) -> void:
	_rest -= delta
	modulate.a = clampf(_rest / 0.4, 0.0, 1.0)
