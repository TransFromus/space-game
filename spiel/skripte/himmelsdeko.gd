class_name Himmelsdeko
extends Node3D
## Kantige Wolken am Himmel, schwebende Felsen über dem Meer und Land am Horizont. Reine Dekoration ohne Kollision.
## Die Felsen liegen außerhalb der Flugzone, deshalb kann man nicht hineinfliegen.

const WOLKEN: Array[String] = ["wolke_a", "wolke_b", "wolke_c"]
const FELSEN: Array[String] = ["schwebefels_a", "schwebefels_b"]
## So schnell ziehen die Wolken um die Insel, in Radiant pro Sekunde.
const ZUG := 0.0012
## Näher als so viele Meter an der Mitte schwebt kein Fels.
const FELSABSTAND := 400.0
## Land am Horizont: Modell, Himmelsrichtung in Grad (0 ist -Z, 90 ist -X), Abstand und Größe in Metern.
## Es liegt nur an drei Seiten. Dazwischen ist offenes Meer, auch dort, wo die Sonne steht.
const LAND: Array[Array] = [
	["fernland_a", 38.0, 1150.0, 470.0], ["fernland_c", 62.0, 1000.0, 260.0],
	["fernland_b", 158.0, 1250.0, 520.0], ["fernland_c", 182.0, 1400.0, 400.0],
	["fernland_a", 287.0, 1350.0, 430.0], ["fernland_b", 268.0, 1050.0, 230.0],
]

@export var anzahl_wolken: int = 42
@export var anzahl_felsen: int = 16

var _zufall := RandomNumberGenerator.new()
var _wolken := Node3D.new()
var _felsen := Node3D.new()
var _zeit: float = 0.0


func _ready() -> void:
	_zufall.seed = 41
	add_child(_wolken)
	add_child(_felsen)
	for i in WOLKEN.size():
		var lagen: Array[Transform3D] = []
		for k in range(i, anzahl_wolken, WOLKEN.size()):
			# Jede dritte Wolke liegt als Bank tief am Horizont, die anderen ziehen darüber.
			var tief := k % 9 < 3
			var weit := _zufall.randf_range(900.0, 1500.0) if tief else _zufall.randf_range(420.0, 1100.0)
			var hoch := _zufall.randf_range(20.0, 70.0) if tief else weit * _zufall.randf_range(0.16, 0.42)
			var gross := weit * _zufall.randf_range(0.05, 0.10)
			lagen.append(_lage(weit, hoch, Vector3(gross * _zufall.randf_range(1.0, 1.5), gross * 0.8, gross)))
		_viele(_wolken, WOLKEN[i], lagen)
	for i in FELSEN.size():
		var lagen: Array[Transform3D] = []
		for k in range(i, anzahl_felsen, FELSEN.size()):
			var weit := _zufall.randf_range(FELSABSTAND, 760.0)
			lagen.append(_lage(weit, _zufall.randf_range(28.0, 130.0), Vector3.ONE * _zufall.randf_range(8.0, 30.0)))
		_viele(_felsen, FELSEN[i], lagen)
	for eintrag in LAND:
		var land := MeshInstance3D.new()
		land.mesh = Modelle.netz(eintrag[0])
		land.material_override = preload("res://szenen/material/fern.tres")
		land.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Vorn ist +z, und das zeigt zur Insel.
		land.basis = Basis(Vector3.UP, deg_to_rad(eintrag[1])).scaled(Vector3.ONE * eintrag[3])
		land.position = Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(eintrag[1])) * eintrag[2]
		add_child(land)


func _process(delta: float) -> void:
	_zeit += delta
	_wolken.rotation.y = _zeit * ZUG
	_felsen.position.y = sin(_zeit * 0.25) * 2.5


func _lage(weit: float, hoch: float, groesse: Vector3) -> Transform3D:
	var ort := Vector3.FORWARD.rotated(Vector3.UP, _zufall.randf() * TAU) * weit + Vector3.UP * hoch
	return Transform3D(Basis(Vector3.UP, _zufall.randf() * TAU) * Basis.from_scale(groesse), ort)


## Alle Kopien eines Modells kosten zusammen nur einen Zeichenaufruf.
func _viele(ziel: Node3D, modell: String, lagen: Array[Transform3D]) -> void:
	var viele := MultiMesh.new()
	viele.transform_format = MultiMesh.TRANSFORM_3D
	viele.mesh = Modelle.netz(modell)
	viele.instance_count = lagen.size()
	for i in lagen.size():
		viele.set_instance_transform(i, lagen[i])
	var knoten := MultiMeshInstance3D.new()
	knoten.multimesh = viele
	knoten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	knoten.material_override = preload("res://szenen/material/fern.tres")
	ziel.add_child(knoten)
