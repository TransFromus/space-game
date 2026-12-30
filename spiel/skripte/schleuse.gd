class_name Schleuse
extends Node3D
## Die Schleuse am Heck des Raumschiffs: ein kleiner Raum mit einer Tür nach innen und einer nach draußen.
## Die Tür, vor der man steht, geht von selbst auf. Vorher muss die andere ganz zu sein, so bleibt die Luft im Schiff.
## In der Schleuse kann man atmen, draußen nicht mehr.
##
## Jede Tür besteht aus zwei Hälften, die zur Seite in die Wand fahren.

## Wo die Türen sind, vom Schiff aus gesehen. Dieselben Zahlen stehen in werkzeuge/schiff.py.
const INNEN := 2.5
const AUSSEN := 4.71
## So nah muss man vor einer Tür stehen, zur Seite und von vorn, in Metern.
const NAH_SEITE := 1.5
const NAH_VORN := 1.9
## So weit fährt jede Hälfte zur Seite, und so viele Sekunden dauert das.
const WEG := 0.6
const DAUER := 0.4

## Für diese Figur gehen die Türen auf.
var figur: Node3D
## Im Weltraum und beim Fliegen bleibt die äußere Tür zu.
var verriegelt: bool = false
## Wie weit die Türen offen sind, von 0 bis 1.
var innen: float = 0.0
var aussen: float = 0.0
@onready var lichter: Raumlicht = $"../Raumlicht"
var _will_innen: bool = false
var _will_aussen: bool = false


func _physics_process(delta: float) -> void:
	if figur == null:
		return
	var ort := to_local(figur.global_position)
	var seitlich := absf(ort.x) < NAH_SEITE and absf(ort.y) < 2.5
	# Zwischen den Türen zählt die, der man näher ist.
	var mitte := (INNEN + AUSSEN) / 2.0
	var vor_innen := seitlich and absf(ort.z - INNEN) < NAH_VORN and ort.z < mitte
	var vor_aussen := seitlich and absf(ort.z - AUSSEN) < NAH_VORN and ort.z >= mitte and not verriegelt
	_melden(_will_innen, vor_innen and aussen == 0.0)
	_melden(_will_aussen, vor_aussen and innen == 0.0)
	_will_innen = vor_innen and aussen == 0.0
	_will_aussen = vor_aussen and innen == 0.0
	innen = move_toward(innen, 1.0 if _will_innen else 0.0, delta / DAUER)
	aussen = move_toward(aussen, 1.0 if _will_aussen else 0.0, delta / DAUER)
	stellen()


func _melden(war: bool, ist: bool) -> void:
	if war != ist:
		Klang.spielen("tuer", 1.0 if ist else 0.85)


## Schiebt die vier Hälften dorthin, wo sie gerade hingehören.
func stellen() -> void:
	for seite: int in [1, -1]:
		var name_ := "Rechts" if seite > 0 else "Links"
		get_node("Innen" + name_).position.x = seite * WEG * smoothstep(0.0, 1.0, innen)
		get_node("Aussen" + name_).position.x = seite * WEG * smoothstep(0.0, 1.0, aussen)
	# Durch eine offene Tür kommt auch Licht: von einem Raum in den anderen und von draußen herein.
	lichter.innen_offen = smoothstep(0.0, 1.0, innen)
	lichter.aussen_offen = smoothstep(0.0, 1.0, aussen)


## Schließt alles sofort, zum Beispiel bevor das Schiff losfliegt.
func zu() -> void:
	innen = 0.0
	aussen = 0.0
	stellen()
