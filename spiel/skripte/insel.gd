class_name Insel
extends Node3D
## Baut die Landschaft auf und verteilt Bäume, Steine, Felsen und Schiffsteile darin.

## Auf jedem Feld dieser Größe (in Metern) steht höchstens ein Baum.
const BAUMABSTAND := 5.5
## Jede Baumart hat zwei Modelle. Das zweite heißt genauso, mit _2 am Ende.
const LAUBBAEUME: Array[String] = ["baum_eiche", "baum_buche", "baum_linde", "baum_ahorn", "baum_birke"]
const NADELBAEUME: Array[String] = ["baum_fichte", "baum_tanne", "baum_kiefer"]
const STEINE: Array[String] = ["stein_a", "stein_b", "stein_c", "stein_d"]
const ERZE: Dictionary[String, Array] = {"Eisen": ["eisenerz_a", "eisenerz_b"], "Kohle": ["kohle_a", "kohle_b"]}
const FELSEN: Array[String] = ["fels_a", "fels_b", "fels_c"]
const SCHIFFSTEIL := preload("res://szenen/schiffsteil.tscn")

@export var anzahl_steine: int = 290
## Eisen und Kohle gibt es an der Oberfläche nur selten. Das meiste liegt in den Höhlen (hoehlen.gd).
@export var anzahl_eisen: int = 8
@export var anzahl_kohle: int = 6
@export var anzahl_felsen: int = 80

var _zufall := RandomNumberGenerator.new()
## Schon geladene Szenen der Rohstoffe.
var _szenen: Dictionary[String, PackedScene] = {}
## Hier liegen Schiffsteile. Drumherum bleibt Platz frei.
var _freihalten: Array[Vector2] = []

@onready var gelaende: Gelaende = $Boden


## Läuft vor allen anderen Skripten der Szene, denn die brauchen den fertigen Boden.
func _enter_tree() -> void:
	# Wo Schiffsteile und Höhlen liegen, muss vor den Bäumen feststehen.
	var spielstand := ($Spielstand as Spielstand).lesen()
	$Boden.hoehen_berechnen()
	if spielstand.is_empty():
		Schiffsteile.auslosen()
		Hoehlen.auslosen($Boden)
	else:
		Schiffsteile.lage_laden(spielstand.fundorte)
		Hoehlen.lage_laden(spielstand.hoehlen)
	$Boden.bauen()


func _ready() -> void:
	_zufall.seed = gelaende.startzahl
	for nummer in Schiffsteile.LISTE.size():
		_schiffsteil_ablegen(nummer)
	_baeume_verteilen()
	_steine_verteilen()
	_erze_verteilen("Eisen", anzahl_eisen)
	_erze_verteilen("Kohle", anzahl_kohle)
	_hoehlen_fuellen()
	_felsen_verteilen()
	$Bewuchs.pflanzen(gelaende, $Spieler)


## Sucht rund um den geplanten Fundort die nächste ebene und trockene Stelle.
func _schiffsteil_ablegen(nummer: int) -> void:
	var wunsch: Vector2 = Schiffsteile.lage[nummer].ort
	var ort := wunsch
	for versuch in 400:
		if _ist_platz(ort, 0.3, 4.0):
			break
		# In einer Spirale nach außen suchen.
		ort = wunsch + Vector2.from_angle(versuch * 2.4) * sqrt(versuch) * 1.2
	_freihalten.append(ort)
	var teil: Schiffsteil = SCHIFFSTEIL.instantiate()
	teil.nummer = nummer
	# Ein unterwegs abgelegtes Teil liegt woanders. Der freie Platz bleibt trotzdem am ersten Fundort.
	ort = Schiffsteile.lage[nummer].get("liegt", ort)
	teil.position = Vector3(ort.x, gelaende.hoehe(ort.x, ort.y), ort.y)
	add_child(teil)


func _baeume_verteilen() -> void:
	var felder := int(Gelaende.BREITE / 2.0 / BAUMABSTAND)
	for x in range(-felder, felder):
		for z in range(-felder, felder):
			var ort := (Vector2(x, z) + Vector2(_zufall.randf(), _zufall.randf()) * 0.75) * BAUMABSTAND
			# Auf der Wiese stehen nur einzelne Bäume, im Wald ist fast jedes Feld besetzt.
			var chance := lerpf(0.045, 0.8, gelaende.walddichte(ort.x, ort.y))
			if _zufall.randf() > chance or not _ist_platz(ort, 0.6, 2.0):
				continue
			var hoehe := gelaende.hoehe(ort.x, ort.y)
			# Oben in den Bergen wachsen Nadelbäume, unten meist Laubbäume.
			var nadel := _zufall.randf() < smoothstep(4.0, 11.0, hoehe) * 0.9 + 0.12
			var sorten := NADELBAEUME if nadel else LAUBBAEUME
			_rohstoff_setzen("Holz", sorten, ort, _zufall.randf_range(0.8, 1.25), 0.08)


func _steine_verteilen() -> void:
	var gesetzt := 0
	while gesetzt < anzahl_steine:
		# Die Wurzel sorgt dafür, dass die Steine gleichmäßig verteilt sind und nicht in der Mitte klumpen.
		var ort := Vector2.from_angle(_zufall.randf() * TAU) * lerpf(12.0, 240.0, sqrt(_zufall.randf()))
		if _ist_platz(ort, 0.7, 2.5):
			_rohstoff_setzen("Stein", STEINE, ort, _zufall.randf_range(0.5, 0.75), 0.2)
			gesetzt += 1


## Erz liegt nicht am Raumschiff, sondern weiter draußen und vor allem in den Bergen.
func _erze_verteilen(art: String, anzahl: int) -> void:
	var gesetzt := 0
	while gesetzt < anzahl:
		var ort := Vector2.from_angle(_zufall.randf() * TAU) * lerpf(45.0, 240.0, sqrt(_zufall.randf()))
		if gelaende.hoehe(ort.x, ort.y) < 8.0 and _zufall.randf() > 0.12:
			continue
		if _ist_platz(ort, 0.8, 2.5):
			_rohstoff_setzen(art, ERZE[art], ort, _zufall.randf_range(0.7, 1.0), 0.15)
			gesetzt += 1


## An jeder Erzstelle einer Höhle wächst, was dafür ausgelost wurde.
func _hoehlen_fuellen() -> void:
	for hoehle: Hoehle in $Hoehlen.get_children():
		for nummer in hoehle.erze.size():
			var art: String = hoehle.erze[nummer]
			_rohstoff_setzen(art, ERZE[art], Vector2.ZERO, _zufall.randf_range(0.6, 0.85), 0.1, hoehle, nummer)


## Setzt einen Rohstoff ins Gelände. Mit hoehle und stelle kommt er stattdessen an diese Erzstelle.
func _rohstoff_setzen(art: String, sorten: Array, ort: Vector2, groesse: float, tief: float, hoehle: Hoehle = null, stelle: int = 0) -> void:
	if not _szenen.has(art):
		_szenen[art] = load(Rohstoffe.LISTE[art].szene)
	var rohstoff: Rohstoff = _szenen[art].instantiate()
	rohstoff.modell = sorten[_zufall.randi() % sorten.size()]
	rohstoff.hoehle = hoehle
	if art == "Holz" and _zufall.randf() < 0.5:
		rohstoff.modell += "_2"
	rohstoff.groesse = groesse
	# Direkt am Raumschiff ist alles sauber, damit der Anfang leicht ist.
	rohstoff.unrein = (hoehle != null or ort.length() > 22.0) and _zufall.randf() < Rohstoffe.ANTEIL_UNREIN
	# Etwas im Boden versenkt, damit am Hang nichts schwebt.
	var platz := hoehle.stelle(stelle) if hoehle else gelaende.auf_boden(Vector3(ort.x, 0, ort.y))
	rohstoff.position = platz + Vector3.DOWN * tief
	rohstoff.rotation.y = _zufall.randf() * TAU
	add_child(rohstoff)


## Große Felsen in den Bergen. Man kann sie nicht abbauen, nur drumherum gehen.
func _felsen_verteilen() -> void:
	for versuch in anzahl_felsen * 30:
		var ort := Vector2.from_angle(_zufall.randf() * TAU) * lerpf(30.0, 245.0, sqrt(_zufall.randf()))
		var hoehe := gelaende.hoehe(ort.x, ort.y)
		if hoehe < 10.0 and _zufall.randf() > 0.06 or not _ist_platz(ort, 1.2, 6.0) or Hoehlen.darunter(ort):
			continue
		var netz := Modelle.netz(FELSEN[_zufall.randi() % FELSEN.size()])
		var fels := StaticBody3D.new()
		fels.position = Vector3(ort.x, hoehe - 0.8 - gelaende.steigung(ort.x, ort.y) * 1.5, ort.y)
		fels.rotation.y = _zufall.randf() * TAU
		var groesse := Vector3.ONE * _zufall.randf_range(0.5, 1.1)
		var bild := MeshInstance3D.new()
		bild.mesh = netz
		bild.scale = groesse
		var form := CollisionShape3D.new()
		form.shape = Modelle.form(netz)
		form.scale = groesse
		fels.add_child(bild)
		fels.add_child(form)
		add_child(fels)
		_freihalten.append(ort)
		if _freihalten.size() >= anzahl_felsen + Schiffsteile.LISTE.size():
			return


func _ist_platz(ort: Vector2, steil: float, abstand: float) -> bool:
	# Rund um das Raumschiff und vor seiner Rampe bleibt es frei, genauso vor den Höhlen.
	if Raumschiff.im_weg(ort, 4.0) or ort.length() < 12.0 or Hoehlen.im_weg(ort, abstand * 0.5):
		return false
	if gelaende.hoehe(ort.x, ort.y) < 1.2 or gelaende.steigung(ort.x, ort.y) > steil:
		return false
	for frei in _freihalten:
		if ort.distance_to(frei) < abstand:
			return false
	return true
