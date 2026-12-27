extends Node3D
## Baut die Insel aus grauen Würfeln und verteilt Bäume und Steine darauf.

const WUERFEL := 2.0

## Gleiche Zahl, gleiche Insel. Eine andere Zahl ergibt eine andere Insel.
@export var startzahl: int = 7
## Größe der Insel, gemessen in Würfeln von der Mitte bis zum Rand.
@export var radius: int = 12
## In diesem Umkreis um die Mitte bleibt der Boden flach und frei für das Raumschiff.
@export var freie_mitte: int = 4
@export var anzahl_baeume: int = 14
@export var anzahl_steine: int = 14
@export var baum: PackedScene
@export var stein: PackedScene

var _zufall := RandomNumberGenerator.new()
var _rauschen := FastNoiseLite.new()

@onready var boden: StaticBody3D = $Boden
@onready var wuerfel: MultiMeshInstance3D = $Boden/Wuerfel


func _ready() -> void:
	_zufall.seed = startzahl
	_rauschen.seed = startzahl
	_rauschen.frequency = 0.12
	var plaetze := _boden_bauen()
	_verteilen(plaetze, baum, anzahl_baeume)
	_verteilen(plaetze, stein, anzahl_steine)


## Setzt die Würfel und gibt alle Stellen zurück, auf denen etwas stehen darf.
func _boden_bauen() -> Array[Vector3]:
	var mitten: Array[Vector3] = []
	var plaetze: Array[Vector3] = []
	for x in range(-radius, radius + 1):
		for z in range(-radius, radius + 1):
			var abstand := Vector2(x, z).length()
			var rauschwert := _rauschen.get_noise_2d(x, z)
			# Das Rauschen macht den Rand der Insel unregelmäßig.
			if abstand > radius - 1.5 + rauschwert * 4.0:
				continue
			var oben := 0.0
			if abstand > freie_mitte:
				# Stufen von einem halben Meter, damit man überall hochspringen kann.
				oben = clampf(roundf(rauschwert * 4.0 + 0.5), 0.0, 2.0) * 0.5
				if abstand < radius - 3:
					plaetze.append(Vector3(x * WUERFEL, oben, z * WUERFEL))
			mitten.append(Vector3(x * WUERFEL, oben - WUERFEL / 2.0, z * WUERFEL))
			# Weiter innen ist die Insel dicker, so wirkt sie von unten wie ein Felsbrocken.
			if abstand < radius * 0.6:
				mitten.append(Vector3(x * WUERFEL, oben - WUERFEL * 1.5, z * WUERFEL))

	var form := BoxShape3D.new()
	form.size = Vector3.ONE * WUERFEL
	# Ein MultiMesh zeichnet alle Würfel auf einmal. Das ist viel schneller als einzelne Objekte.
	var netz := wuerfel.multimesh
	netz.instance_count = mitten.size()
	for i in mitten.size():
		var lage := Transform3D(Basis.IDENTITY, mitten[i])
		netz.set_instance_transform(i, lage)
		var grau := _zufall.randf_range(0.32, 0.46)
		netz.set_instance_color(i, Color(grau, grau, grau))
		var kollision := CollisionShape3D.new()
		kollision.shape = form
		kollision.transform = lage
		boden.add_child(kollision)
	return plaetze


## Stellt eine Anzahl Rohstoffe auf zufällige freie Plätze. Jeder Platz wird nur einmal benutzt.
func _verteilen(plaetze: Array[Vector3], szene: PackedScene, anzahl: int) -> void:
	for i in mini(anzahl, plaetze.size()):
		var platz: Vector3 = plaetze.pop_at(_zufall.randi_range(0, plaetze.size() - 1))
		var rohstoff: Node3D = szene.instantiate()
		rohstoff.position = platz
		rohstoff.rotation.y = _zufall.randf_range(0.0, TAU)
		add_child(rohstoff)
