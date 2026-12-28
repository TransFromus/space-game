extends Node
## Geräusche der Landschaft: Wind, Vögel und Wasser. Wie laut sie sind, hängt vom Ort ab.
## In einer Höhle hört man davon nur noch wenig. Dort tropft es, und alles hallt.

var _wind: AudioStreamPlayer
var _voegel: AudioStreamPlayer
var _wasser: AudioStreamPlayer
var _tropfen: AudioStreamPlayer
## Der Hall liegt auf dem Bus mit allen Geräuschen und ist draußen ausgeschaltet.
var _bus: int = AudioServer.get_bus_index("Effekte")
var _hall: AudioEffectReverb = AudioServer.get_bus_effect(_bus, 0)

@onready var spieler: Spieler = $"../Spieler"
@onready var gelaende: Gelaende = $"../Boden"
@onready var hoehlen: Hoehlen = $"../Hoehlen"


func _ready() -> void:
	_wind = _anlegen("wind")
	_voegel = _anlegen("voegel")
	_wasser = _anlegen("fluss")
	_tropfen = _anlegen("hoehle")


## Der Hall soll nicht mit ins Titelbild kommen.
func _exit_tree() -> void:
	AudioServer.set_bus_effect_enabled(_bus, 0, false)


func _anlegen(ton: String) -> AudioStreamPlayer:
	var abspieler := Klang.dauerton(ton)
	abspieler.volume_linear = 0.0
	add_child(abspieler)
	abspieler.play()
	return abspieler


func _process(delta: float) -> void:
	var ort := spieler.global_position
	var flach := Vector2(ort.x, ort.z)
	var drinnen := hoehlen.drinnen
	var draussen := 1.0 - 0.9 * drinnen
	# Wind in den Bergen und am Meer, Vögel vor allem im Wald.
	var am_meer := smoothstep(195.0, 240.0, flach.length())
	_angleichen(_wind, draussen * (0.25 + 0.6 * maxf(smoothstep(8.0, 30.0, ort.y), am_meer)), delta)
	_angleichen(_voegel, draussen * (0.35 + 0.55 * gelaende.walddichte(ort.x, ort.z)) * (1.0 - smoothstep(18.0, 30.0, ort.y)), delta)
	var am_fluss := 1.0 - smoothstep(0.0, 26.0, gelaende.abstand_zum_fluss(flach))
	_angleichen(_wasser, draussen * maxf(am_fluss * am_fluss, am_meer * 0.6), delta)
	_angleichen(_tropfen, drinnen, delta)
	if AudioServer.is_bus_effect_enabled(_bus, 0) != (drinnen > 0.0):
		AudioServer.set_bus_effect_enabled(_bus, 0, drinnen > 0.0)
	_hall.wet = 0.28 * drinnen


func _angleichen(abspieler: AudioStreamPlayer, ziel: float, delta: float) -> void:
	abspieler.volume_linear = move_toward(abspieler.volume_linear, ziel, delta * 0.5)
