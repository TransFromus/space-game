extends Node3D
## Baut die Inseln aus grauen Würfeln und verteilt Bäume, Steine und Schiffsteile darauf.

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

## Kleinere Inseln rundherum. mitte und radius zählen in Würfeln, ein schmaler Weg führt hin.
const NEBENINSELN: Array[Dictionary] = [
	{"mitte": Vector2i(32, -6), "radius": 7},
	{"mitte": Vector2i(-30, 14), "radius": 8},
	{"mitte": Vector2i(5, -36), "radius": 7},
	{"mitte": Vector2i(-10, 40), "radius": 7},
]
const SCHIFFSTEIL := preload("res://szenen/schiffsteil.tscn")

var _zufall := RandomNumberGenerator.new()
var _rauschen := FastNoiseLite.new()
## Alle Würfel, die gezeichnet werden: Mitte und Farbe.
var _mitten: Array[Vector3] = []
var _farben: Array[Color] = []
## Merkt sich, auf welchen Feldern schon Boden ist.
var _belegt: Dictionary[Vector2i, bool] = {}

@onready var boden: StaticBody3D = $Boden
@onready var wuerfel: MultiMeshInstance3D = $Boden/Wuerfel


func _ready() -> void:
	_zufall.seed = startzahl
	_rauschen.seed = startzahl
	_rauschen.frequency = 0.12
	var freie_plaetze: Array[Array] = []

	var plaetze := _insel_bauen(Vector2i.ZERO, radius, freie_mitte)
	_verteilen(plaetze, baum, anzahl_baeume)
	_verteilen(plaetze, stein, anzahl_steine)
	freie_plaetze.append(plaetze)

	for insel in NEBENINSELN:
		plaetze = _insel_bauen(insel.mitte, insel.radius, -1)
		_verteilen(plaetze, baum, 4)
		_verteilen(plaetze, stein, 4)
		freie_plaetze.append(plaetze)
		_weg_bauen(insel.mitte)

	_wuerfel_zeichnen()
	_schiffsteile_verteilen(freie_plaetze)


## Baut eine Insel und gibt alle Stellen zurück, auf denen etwas stehen darf.
func _insel_bauen(mitte: Vector2i, groesse: int, flach_bis: int) -> Array[Vector3]:
	var plaetze: Array[Vector3] = []
	var erster := _mitten.size()
	for x in range(-groesse, groesse + 1):
		for z in range(-groesse, groesse + 1):
			var abstand := Vector2(x, z).length()
			var feld := mitte + Vector2i(x, z)
			var rauschwert := _rauschen.get_noise_2d(feld.x, feld.y)
			# Das Rauschen macht den Rand der Insel unregelmäßig.
			if abstand > groesse - 1.5 + rauschwert * 4.0:
				continue
			var oben := 0.0
			if abstand > flach_bis:
				# Stufen von einem halben Meter, damit man überall hochspringen kann.
				oben = clampf(roundf(rauschwert * 4.0 + 0.5), 0.0, 2.0) * 0.5
				if abstand < groesse - 3:
					plaetze.append(Vector3(feld.x * WUERFEL, oben, feld.y * WUERFEL))
			_wuerfel_setzen(feld, oben - WUERFEL / 2.0)
			# Weiter innen ist die Insel dicker, so wirkt sie von unten wie ein Felsbrocken.
			if abstand < groesse * 0.6:
				_wuerfel_setzen(feld, oben - WUERFEL * 1.5)
	_faerben(erster)
	return plaetze


## Legt einen Weg aus einzelnen Würfeln von der Hauptinsel zur Mitte einer Nebeninsel.
func _weg_bauen(ziel: Vector2i) -> void:
	var erster := _mitten.size()
	var feld := Vector2i.ZERO
	while feld != ziel:
		var rest := ziel - feld
		# Immer in die Richtung gehen, in der noch verhältnismäßig mehr Weg übrig ist.
		if absi(rest.x) * absi(ziel.y) > absi(rest.y) * absi(ziel.x) or rest.y == 0:
			feld.x += signi(rest.x)
		else:
			feld.y += signi(rest.y)
		if not _belegt.has(feld):
			_wuerfel_setzen(feld, -WUERFEL / 2.0)
	_faerben(erster)


func _wuerfel_setzen(feld: Vector2i, hoehe: float) -> void:
	_belegt[feld] = true
	_mitten.append(Vector3(feld.x * WUERFEL, hoehe, feld.y * WUERFEL))


## Gibt allen Würfeln ab dieser Nummer ein leicht unterschiedliches Grau.
func _faerben(erster: int) -> void:
	for i in range(erster, _mitten.size()):
		var grau := _zufall.randf_range(0.32, 0.46)
		_farben.append(Color(grau, grau, grau))


func _wuerfel_zeichnen() -> void:
	var form := BoxShape3D.new()
	form.size = Vector3.ONE * WUERFEL
	# Ein MultiMesh zeichnet alle Würfel auf einmal. Das ist viel schneller als einzelne Objekte.
	var netz := wuerfel.multimesh
	netz.instance_count = _mitten.size()
	for i in _mitten.size():
		var lage := Transform3D(Basis.IDENTITY, _mitten[i])
		netz.set_instance_transform(i, lage)
		netz.set_instance_color(i, _farben[i])
		var kollision := CollisionShape3D.new()
		kollision.shape = form
		kollision.transform = lage
		boden.add_child(kollision)


## Legt jedes Schiffsteil auf den freien Platz, der seinem geplanten Fundort am nächsten ist.
func _schiffsteile_verteilen(freie_plaetze: Array[Array]) -> void:
	for nummer in Schiffsteile.LISTE.size():
		var eintrag := Schiffsteile.LISTE[nummer]
		var mitte := Vector2i.ZERO
		if eintrag.insel > 0:
			mitte = NEBENINSELN[eintrag.insel - 1].mitte
		var wunsch := Vector3(mitte.x + eintrag.feld.x, 0, mitte.y + eintrag.feld.y) * WUERFEL
		var plaetze: Array = freie_plaetze[eintrag.insel]
		plaetze.sort_custom(func(a: Vector3, b: Vector3) -> bool:
			return a.distance_squared_to(wunsch) < b.distance_squared_to(wunsch))
		var teil: Schiffsteil = SCHIFFSTEIL.instantiate()
		teil.nummer = nummer
		teil.position = plaetze.pop_front()
		add_child(teil)


## Stellt eine Anzahl Rohstoffe auf zufällige freie Plätze. Jeder Platz wird nur einmal benutzt.
func _verteilen(plaetze: Array[Vector3], szene: PackedScene, anzahl: int) -> void:
	for i in mini(anzahl, plaetze.size()):
		var platz: Vector3 = plaetze.pop_at(_zufall.randi_range(0, plaetze.size() - 1))
		var rohstoff: Node3D = szene.instantiate()
		rohstoff.position = platz
		rohstoff.rotation.y = _zufall.randf_range(0.0, TAU)
		add_child(rohstoff)
