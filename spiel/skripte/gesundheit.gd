class_name Gesundheit
extends Node
## Das Leben der Spielfigur. Ohne Sauerstoff hustet sie und verliert langsam Leben, auch Stürze tun weh.

signal gestorben

@export var maximum: float = 100.0
## Leben, das man pro Sekunde ohne Sauerstoff verliert.
@export var erstickungsschaden: float = 4.0
## Leben, das in einer Luftzone pro Sekunde zurückkommt.
@export var heilung: float = 3.0
## Ab diesem Tempo (Meter pro Sekunde) tut eine Landung weh. 11 entspricht etwa sechs Metern Höhe.
@export var sturz_ab: float = 11.0
## Schaden je Meter pro Sekunde darüber.
@export var sturzschaden: float = 9.0
## Sekunden zwischen zwei Hustern.
@export var hustenpause: float = 2.4

var leben: float
var _bis_husten: float = 0.0

@onready var spieler: Spieler = get_parent()


func _ready() -> void:
	leben = maximum


func _physics_process(delta: float) -> void:
	if leben <= 0.0:
		return
	if spieler.sauerstoff.vorrat <= 0.0:
		_bis_husten -= delta
		if _bis_husten <= 0.0:
			_bis_husten = hustenpause
			Klang.spielen("husten")
			spieler.erlebnis.emit("husten")
		verletzen(erstickungsschaden * delta)
	else:
		_bis_husten = 0.0
		if spieler.sauerstoff.atmet:
			leben = minf(leben + heilung * delta, maximum)


## Wird bei jeder Landung mit dem Tempo nach unten aufgerufen.
func landen(tempo: float) -> void:
	if tempo > sturz_ab:
		Klang.spielen("schmerz")
		verletzen((tempo - sturz_ab) * sturzschaden)
		if leben > 0.0:
			spieler.erlebnis.emit("sturz")


func verletzen(schaden: float) -> void:
	if leben <= 0.0:
		return
	leben = maxf(leben - schaden, 0.0)
	if leben == 0.0:
		gestorben.emit()
