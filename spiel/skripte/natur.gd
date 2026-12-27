extends Node
## Geräusche der Landschaft: Wind, Vögel und Wasser. Wie laut sie sind, hängt vom Ort ab.

var _wind: AudioStreamPlayer
var _voegel: AudioStreamPlayer
var _wasser: AudioStreamPlayer

@onready var spieler: Spieler = $"../Spieler"
@onready var gelaende: Gelaende = $"../Boden"


func _ready() -> void:
	_wind = _anlegen("wind")
	_voegel = _anlegen("voegel")
	_wasser = _anlegen("fluss")


func _anlegen(ton: String) -> AudioStreamPlayer:
	var abspieler := Klang.dauerton(ton)
	abspieler.volume_linear = 0.0
	add_child(abspieler)
	abspieler.play()
	return abspieler


func _process(delta: float) -> void:
	var ort := spieler.global_position
	var flach := Vector2(ort.x, ort.z)
	# Wind in den Bergen und am Meer, Vögel vor allem im Wald.
	var am_meer := smoothstep(195.0, 240.0, flach.length())
	_angleichen(_wind, 0.25 + 0.6 * maxf(smoothstep(8.0, 30.0, ort.y), am_meer), delta)
	_angleichen(_voegel, (0.35 + 0.55 * gelaende.walddichte(ort.x, ort.z)) * (1.0 - smoothstep(18.0, 30.0, ort.y)), delta)
	var am_fluss := 1.0 - smoothstep(0.0, 26.0, gelaende.abstand_zum_fluss(flach))
	_angleichen(_wasser, maxf(am_fluss * am_fluss, am_meer * 0.6), delta)


func _angleichen(abspieler: AudioStreamPlayer, ziel: float, delta: float) -> void:
	abspieler.volume_linear = move_toward(abspieler.volume_linear, ziel, delta * 0.5)
