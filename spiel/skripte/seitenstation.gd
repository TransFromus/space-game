class_name Seitenstation
extends Node3D
## Ein Arbeitsplatz an der Seite der Brücke: drei Bildschirme und darunter je sechs Tasten. Mit ihnen wählt man, was der
## Bildschirm darüber zeigt. Das Möbel selbst gehört zur Einrichtung, seine Maße stehen in werkzeuge/schiff.py (station).

## Wo die drei Bildschirme stehen, von links nach rechts, und wie weit sie zur Mitte gedreht sind, in Grad.
const SCHIRME: Array[Vector2] = [Vector2(0.64, -12.0), Vector2(0.0, 0.0), Vector2(-0.64, 12.0)]
const HOEHE := 0.98
const TIEFE := -0.25
const KIPPUNG := 14.0
const GROESSE := Vector2(0.53, 0.25)
## Die Tasten liegen auf der Platte davor.
const TASTENORT := Vector3(0, 0.8, -0.46)
const TASTE := Vector2(0.056, 0.074)
const ABSTAND := 0.077

## Was die drei Bildschirme am Anfang zeigen, links und rechts vom Piloten.
const BILDER_LINKS: Array[Bordbild.Seite] = [Bordbild.Seite.LUFT, Bordbild.Seite.SCHIFF, Bordbild.Seite.SYSTEME]
const BILDER_RECHTS: Array[Bordbild.Seite] = [Bordbild.Seite.KARTE, Bordbild.Seite.LAGE, Bordbild.Seite.TRIEBWERK]

var platte := Tastenplatte.new()

@onready var pult: Bedienpult = $"../Bedienpult"
@onready var lichter: Raumlicht = $"../Raumlicht"


func _ready() -> void:
	# Wer davorsteht, schaut nach hinten (+z). Deshalb ist die Platte umgedreht, dann zählen ihre Tasten von links nach rechts.
	platte.transform = Transform3D(Basis(Vector3.UP, PI), TASTENORT)
	platte.strom = pult.strom
	for i in SCHIRME.size():
		var schirm := pult.bildschirm(GROESSE, (BILDER_LINKS if position.x < 0.0 else BILDER_RECHTS)[i])
		var lage := Basis(Vector3.UP, deg_to_rad(SCHIRME[i].y)) * Basis(Vector3.RIGHT, deg_to_rad(KIPPUNG))
		schirm.transform = Transform3D(lage * Basis(Vector3.UP, PI), Vector3(SCHIRME[i].x, HOEHE, TIEFE) - lage.z * 0.002)
		add_child(schirm)
		var orte: Array[Vector2] = []
		for k in 6:
			orte.append(Vector2(-SCHIRME[i].x + (k - 2.5) * ABSTAND, 0.0))
		Bordbild.wahltasten(platte, schirm, orte, TASTE)
	platte.aufbauen()
	add_child(platte)
	lichter.fest_beleuchten(platte, transform * (TASTENORT + Vector3(0.0, 0.2, 0.0)))
